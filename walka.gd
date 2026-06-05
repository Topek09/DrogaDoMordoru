# walka.gd — osobny skrypt, dodaj jako węzeł do głównej sceny
extends Control

# ================================================
# SYGNAŁY
# ================================================
signal walka_zakonczona(wynik: String)  # "wygrana" lub "przegrana"

# ================================================
# REFERENCJE DO UI (tworzone w kodzie)
# ================================================
var panel_walki: PanelContainer
var label_przeciwnik: Label
var label_hp_przeciwnik: Label
var label_hp_gracz: Label
var label_log: Label
var przyciski_ruchow: Array = []

# ================================================
# STAN WALKI
# ================================================
var gracz: Dictionary = {}
var przeciwnik: Dictionary = {}
var hp_gracz: int = 0
var hp_przeciwnik: int = 0
var efekty_gracza: Dictionary = {}   # {"zatrucie": 2, "tarcza": 1, ...}
var efekty_wroga: Dictionary = {}
var walka_aktywna: bool = false

# ================================================
# BUDOWANIE UI
# ================================================
func _ready():
	# panel walki na dole ekranu
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	panel_walki = PanelContainer.new()
	panel_walki.visible = false
	add_child(panel_walki)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel_walki.add_child(vbox)

	# --- nagłówek ---
	var hbox_top = HBoxContainer.new()
	vbox.add_child(hbox_top)

	label_przeciwnik = Label.new()
	label_przeciwnik.add_theme_font_size_override("font_size", 16)
	label_przeciwnik.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox_top.add_child(label_przeciwnik)

	label_hp_przeciwnik = Label.new()
	label_hp_przeciwnik.add_theme_font_size_override("font_size", 14)
	hbox_top.add_child(label_hp_przeciwnik)

	label_hp_gracz = Label.new()
	label_hp_gracz.add_theme_font_size_override("font_size", 14)
	vbox.add_child(label_hp_gracz)

	# --- log walki ---
	label_log = Label.new()
	label_log.autowrap_mode = TextServer.AUTOWRAP_WORD
	label_log.add_theme_font_size_override("font_size", 12)
	label_log.custom_minimum_size = Vector2(0, 48)
	vbox.add_child(label_log)

	# --- przyciski ruchów bojowych ---
	var hbox_ruchy = HBoxContainer.new()
	hbox_ruchy.add_theme_constant_override("separation", 6)
	vbox.add_child(hbox_ruchy)

	for i in range(3):
		var btn = Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 44)
		btn.pressed.connect(_on_ruch_bojowy.bind(i))
		hbox_ruchy.add_child(btn)
		przyciski_ruchow.append(btn)

# ================================================
# ROZPOCZĘCIE WALKI
# ================================================
func rozpocznij_walke(dane_gracza: Dictionary, dane_przeciwnika: Dictionary, pozycja_panelu: Vector2, szerokosc: float):
	gracz = dane_gracza
	przeciwnik = dane_przeciwnika
	hp_gracz = gracz["hp"]
	hp_przeciwnik = przeciwnik["hp"]
	efekty_gracza = {}
	efekty_wroga = {}
	walka_aktywna = true

	# pozycja panelu pod planszą
	panel_walki.position = pozycja_panelu
	panel_walki.custom_minimum_size = Vector2(szerokosc, 180)
	panel_walki.visible = true

	# wypełnij przyciski ruchami postaci
	for i in range(3):
		var ruch = gracz["ruchy_bojowe"][i]
		przyciski_ruchow[i].text = "%s\n(%d dmg)" % [ruch["nazwa"], ruch["obrazenia"]]
		przyciski_ruchow[i].disabled = false

	aktualizuj_ui()
	dodaj_log("⚔️  Walka rozpoczęta! Wybierz ruch bojowy.")
	for ef in GameState.efekty_przed_walka:
		efekty_gracza[ef] = GameState.efekty_przed_walka[ef]
	GameState.efekty_przed_walka.clear()
# ================================================
# TURA GRACZA
# ================================================
func _on_ruch_bojowy(indeks: int):
	if not walka_aktywna:
		return

	# zablokuj przyciski na czas tury
	ustaw_przyciski(false)

	var ruch = gracz["ruchy_bojowe"][indeks]
	var obrazenia = oblicz_obrazenia(ruch["obrazenia"], gracz["atak"], przeciwnik["obrona"])

	# specjalna logika efektów
	match ruch["efekt"]:
		"tarcza":
			efekty_gracza["tarcza"] = 2
			dodaj_log("🛡️  %s — Tarcza aktywna przez 2 tury!" % ruch["nazwa"])
		"ucieczka":
			if randf() < 0.5:
				dodaj_log("🏃 Udało się uciec!")
				await get_tree().create_timer(1.0).timeout
				zakoncz_walke("ucieczka")
				return
			else:
				dodaj_log("❌ Ucieczka nieudana!")
		_:
			hp_przeciwnik -= obrazenia
			if ruch["efekt"] != "brak":
				efekty_wroga[ruch["efekt"]] = 2
				dodaj_log("⚔️  %s — %d obrażeń + %s!" % [ruch["nazwa"], obrazenia, ruch["efekt"]])
			else:
				dodaj_log("⚔️  %s — %d obrażeń!" % [ruch["nazwa"], obrazenia])

	aktualizuj_ui()

	if hp_przeciwnik <= 0:
		dodaj_log("💀 %s pokonany! Zdobywasz %d monet!" % [przeciwnik["nazwa"] if przeciwnik.has("nazwa") else "Wróg", losuj_nagrode()])
		await get_tree().create_timer(1.2).timeout
		zakoncz_walke("wygrana")
		return

	# tura przeciwnika po krótkiej pauzie
	await get_tree().create_timer(0.8).timeout
	tura_przeciwnika()

# ================================================
# TURA PRZECIWNIKA
# ================================================
func tura_przeciwnika():
	if not walka_aktywna:
		return

	# efekty statusu na wrogu
	zastosuj_efekty(efekty_wroga, false)

	if hp_przeciwnik <= 0:
		dodaj_log("💀 Wróg padł od efektu statusu!")
		await get_tree().create_timer(1.0).timeout
		zakoncz_walke("wygrana")
		return

	# wybierz losowy ruch wroga
	var ruchy = przeciwnik["ruchy"]
	var ruch = ruchy[randi() % ruchy.size()]
	var obrazenia_bazowe = ruch["obrazenia"]

	# sprawdź tarczę gracza
	var redukcja = gracz["obrona"]
	if efekty_gracza.has("tarcza") and efekty_gracza["tarcza"] > 0:
		redukcja += 15
		efekty_gracza["tarcza"] -= 1
		dodaj_log("🛡️  Tarcza absorbuje część ciosu!")

	var obrazenia = max(1, int((obrazenia_bazowe - redukcja) * CyklDnia.pobierz_trudnosc()))

	match ruch["efekt"]:
		"zatrucie":
			efekty_gracza["zatrucie"] = 3
			dodaj_log("🐍 %s: %s — %d obrażeń + zatrucie!" % [przeciwnik.get("nazwa","Wróg"), ruch["nazwa"], obrazenia])
		"ogłuszenie":
			efekty_gracza["ogłuszenie"] = 1
			dodaj_log("💫 %s: %s — %d obrażeń + ogłuszenie!" % [przeciwnik.get("nazwa","Wróg"), ruch["nazwa"], obrazenia])
		"krwawienie":
			efekty_gracza["krwawienie"] = 2
			dodaj_log("🩸 %s: %s — %d obrażeń + krwawienie!" % [przeciwnik.get("nazwa","Wróg"), ruch["nazwa"], obrazenia])
		_:
			dodaj_log("🗡️  %s: %s — %d obrażeń!" % [przeciwnik.get("nazwa","Wróg"), ruch["nazwa"], obrazenia])

	hp_gracz -= obrazenia

	# efekty statusu na graczu
	zastosuj_efekty(efekty_gracza, true)

	aktualizuj_ui()

	if hp_gracz <= 0:
		dodaj_log("💔 Zostałeś pokonany! Wracasz do checkpointu...")
		await get_tree().create_timer(1.2).timeout
		zakoncz_walke("przegrana")
		return

	# odblokuj przyciski — ogłuszenie pomija turę
	if efekty_gracza.has("ogłuszenie") and efekty_gracza["ogłuszenie"] > 0:
		efekty_gracza["ogłuszenie"] -= 1
		dodaj_log("💫 Jesteś ogłuszony — tracisz turę!")
		await get_tree().create_timer(0.8).timeout
		tura_przeciwnika()
	else:
		ustaw_przyciski(true)

# ================================================
# EFEKTY STATUSU
# ================================================
func zastosuj_efekty(efekty: Dictionary, na_graczu: bool):
	var cel_nazwa = "Gracz" if na_graczu else przeciwnik.get("nazwa", "Wróg")

	if efekty.has("zatrucie") and efekty["zatrucie"] > 0:
		var dmg = 5
		if na_graczu:
			hp_gracz -= dmg
		else:
			hp_przeciwnik -= dmg
		efekty["zatrucie"] -= 1
		dodaj_log("🐍 Zatrucie: %s traci %d HP! (zostało %d tur)" % [cel_nazwa, dmg, efekty["zatrucie"]])

	if efekty.has("krwawienie") and efekty["krwawienie"] > 0:
		var dmg = 3
		if na_graczu:
			hp_gracz -= dmg
		else:
			hp_przeciwnik -= dmg
		efekty["krwawienie"] -= 1
		dodaj_log("🩸 Krwawienie: %s traci %d HP! (zostało %d tur)" % [cel_nazwa, dmg, efekty["krwawienie"]])

# ================================================
# POMOCNICZE
# ================================================
# w walka.gd — zmodyfikuj oblicz_obrazenia:
func oblicz_obrazenia(baza: int, atak: int, obrona_wroga: int) -> int:
	var bonus_ekwipunek = 0
	# pobierz bonus z ekwipunku przez ekran_gry
	var ekran = get_parent()
	if ekran and ekran.has_method("pobierz_bonus_ataku"):
		bonus_ekwipunek = ekran.pobierz_bonus_ataku()
	var bonus_ataku = int((atak + bonus_ekwipunek) * 0.2)
	var redukcja = int(obrona_wroga * 0.5)
	var wynik = baza + bonus_ataku - redukcja
	return max(1, int(wynik * randf_range(0.85, 1.15)))
func losuj_nagrode() -> int:
	var min_m = przeciwnik["nagroda_monety"][0]
	var max_m = przeciwnik["nagroda_monety"][1]
	var base = randi_range(min_m, max_m)
	return int(base * CyklDnia.pobierz_mnoznik_nagrod())

func ustaw_przyciski(aktywne: bool):
	for btn in przyciski_ruchow:
		btn.disabled = not aktywne

func dodaj_log(tekst: String):
	label_log.text = tekst

func aktualizuj_ui():
	var nazwa_wroga = przeciwnik.get("nazwa", "Wróg")
	label_przeciwnik.text = "👹 %s  [%s]" % [nazwa_wroga, przeciwnik.get("typ","?").to_upper()]
	label_hp_przeciwnik.text = "❤️  %d / %d HP" % [max(0, hp_przeciwnik), przeciwnik["hp"]]

	var efekty_str = ""
	for ef in efekty_gracza:
		if efekty_gracza[ef] > 0:
			efekty_str += " [%s:%d]" % [ef, efekty_gracza[ef]]

	label_hp_gracz.text = "🧑 %s — %d HP%s" % [gracz.get("nazwa","Gracz"), max(0, hp_gracz), efekty_str]

func zakoncz_walke(wynik: String):
	walka_aktywna = false
	panel_walki.visible = false
	walka_zakonczona.emit(wynik)
