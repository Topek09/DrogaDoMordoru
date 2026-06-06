# game.gd — główna scena gry
extends Node2D

# ================================================
# STAŁE PLANSZY (muszą być zgodne z board.gd)
# ================================================
const KOLUMNY = 15
const WIERSZE = 10
const ROZMIAR_POLA = 64
const ODSTEP = 4

# ================================================
# STAN GRY
# ================================================
var sciezka: Array = []          # Vector2 — pozycje pól (z board.gd)
var typy_pol: Array = []         # TypPola — typy pól (z board.gd)
var system_walki: Node
var pozycja_gracza: int = 0      # indeks w sciezka[]
var pionek: TextureRect            # wizualny pionek
var monety: int = 20
var tura: int = 1
var postac: Dictionary = {}
var hp: int = 0  # pobrane z postaci
var ostatni_checkpoint: int = 0
var psyche: int = 0  # dodaj jeśli jeszcze nie masz
var animacja_trwa: bool = false  # blokada przycisku podczas ruchu

# UI
var przycisk_kostki: Button
var label_kostka: Label
var label_info: Label
var label_stats: Label
var system_ekwipunku: Node
var system_wydarzen: Node
var system_sprzedawcy: Node
# ================================================
# INICJALIZACJA
# ================================================
func _ready():
	randomize()
	postac = CharacterData.pobierz_postac(GameState.wybrana_postac)  # ← z GameState
	hp = postac["hp"]
	monety = 20
	psyche = postac["psyche"]
	system_ekwipunku = get_node("Ekwipunek")  # nazwa węzła w Scene Tree
	system_ekwipunku.position = Vector2(KOLUMNY * (ROZMIAR_POLA + ODSTEP) + 5, 0)
	system_ekwipunku.przedmiot_uzyty.connect(_on_przedmiot_uzyty)
	system_wydarzen = get_node("Wydarzenia")
	system_wydarzen.wydarzenie_zakonczone.connect(_on_wydarzenie_zakonczone)
	# dodaj startowy ekwipunek
	system_ekwipunku.dodaj_przedmiot("Kolczuga")
	generuj_plansze()
	stworz_ui()
	stworz_pionek()
	stworz_system_walki()
	aktualizuj_stats()
	system_sprzedawcy = get_node("Sprzedawca")
	system_sprzedawcy.sprzedawca_zamkniety.connect(_on_sprzedawca_zamkniety)
func generuj_plansze():
	# --- skopiuj logikę z board.gd lub wywołaj skrypt planszy ---
	sciezka.clear()
	for wiersz in range(WIERSZE):
		if wiersz % 2 == 0:
			for kol in range(KOLUMNY):
				sciezka.append(Vector2(kol, wiersz))
		else:
			for kol in range(KOLUMNY - 1, -1, -1):
				sciezka.append(Vector2(kol, wiersz))

	typy_pol.resize(sciezka.size())
	przypisz_typy_pol()
	rysuj_plansze()

func przypisz_typy_pol():
	# (ta sama logika co wcześniej)
	for i in range(typy_pol.size()):
		typy_pol[i] = 0  # ZWYKLY domyślnie

	typy_pol[0] = 7                          # START
	typy_pol[sciezka.size() - 1] = 8        # MORDOR

	for i in range(15, sciezka.size() - 1, 15):
		typy_pol[i] = 4                      # CHECKPOINT
	for i in range(20, sciezka.size() - 1, 20):
		if typy_pol[i] == 0:
			typy_pol[i] = 5                  # SPRZEDAWCA

	for i in range(1, sciezka.size() - 1):
		if typy_pol[i] == 0:
			var los = randi() % 10
			if los < 3:   typy_pol[i] = 1   # PRZECIWNIK
			elif los < 4: typy_pol[i] = 2   # PRZECIWNIK_ELITARNY
			elif los < 6: typy_pol[i] = 6   # WYDARZENIE_LOSOWE

func rysuj_plansze():
	const NAZWY = ["","Wróg","Elita","Boss","Checkpoint","Sklep","Zdarzenie","Start","Mordor"]

	for i in range(sciezka.size()):
		var gp = sciezka[i]
		var pp = Vector2(gp.x * (ROZMIAR_POLA + ODSTEP), gp.y * (ROZMIAR_POLA + ODSTEP))

		if i < sciezka.size() - 1:
			var lin = Line2D.new()
			lin.width = 4.0
			lin.default_color = Color(0.2, 0.2, 0.2, 0.3)
			var off = Vector2(ROZMIAR_POLA / 2.0, ROZMIAR_POLA / 2.0)
			lin.add_point(pp + off)
			lin.add_point(Vector2(sciezka[i+1].x*(ROZMIAR_POLA+ODSTEP),
								  sciezka[i+1].y*(ROZMIAR_POLA+ODSTEP)) + off)
			add_child(lin)

		var pole = TextureRect.new()
		pole.size = Vector2(ROZMIAR_POLA, ROZMIAR_POLA)
		pole.position = pp
		pole.texture = load("res://textures/pole_%d.png" % typy_pol[i])
		pole.stretch_mode = TextureRect.STRETCH_SCALE
		pole.name = "Pole_%d" % i
		add_child(pole)

		var nr = Label.new()
		nr.text = str(i + 1)
		nr.position = pp + Vector2(2, 2)
		nr.add_theme_font_size_override("font_size", 11)
		nr.modulate = Color.WHITE
		add_child(nr)

		if typy_pol[i] != 0:
			var lbl = Label.new()
			lbl.text = NAZWY[typy_pol[i]]
			lbl.position = pp + Vector2(2, 18)
			lbl.add_theme_font_size_override("font_size", 9)
			lbl.modulate = Color.WHITE
			lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
			lbl.size = Vector2(ROZMIAR_POLA - 4, ROZMIAR_POLA - 22)
			add_child(lbl)

# ================================================
# UI
# ================================================
func stworz_ui():
	var panel = PanelContainer.new()
	panel.position = Vector2(10, WIERSZE * (ROZMIAR_POLA + ODSTEP) + 10)
	panel.size = Vector2(KOLUMNY * (ROZMIAR_POLA + ODSTEP) - 20, 110)
	add_child(panel)

	var vbox = VBoxContainer.new()
	panel.add_child(vbox)

	# górny rząd: stats + kostka
	var hbox = HBoxContainer.new()
	vbox.add_child(hbox)

	label_stats = Label.new()
	label_stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(label_stats)

	label_kostka = Label.new()
	label_kostka.text = "🎲 ?"
	label_kostka.add_theme_font_size_override("font_size", 28)
	label_kostka.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label_kostka.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hbox.add_child(label_kostka)

	przycisk_kostki = Button.new()
	przycisk_kostki.text = "Rzuć kostką"
	przycisk_kostki.custom_minimum_size = Vector2(160, 50)
	przycisk_kostki.pressed.connect(_on_rzut_kostka)
	hbox.add_child(przycisk_kostki)

	# info o polu
	label_info = Label.new()
	label_info.text = "Pole startowe — naciśnij przycisk aby zacząć!"
	label_info.add_theme_font_size_override("font_size", 13)
	label_info.autowrap_mode = TextServer.AUTOWRAP_WORD
	vbox.add_child(label_info)

	# rozmiar okna
	var szerokosc = KOLUMNY * (ROZMIAR_POLA + ODSTEP)
	var wysokosc  = WIERSZE  * (ROZMIAR_POLA + ODSTEP) + 140 + 200  # +200 na walkę
	DisplayServer.window_set_size(Vector2i(szerokosc, wysokosc))

# ================================================
# PIONEK
# ================================================
func stworz_pionek():
	pionek = TextureRect.new()
	pionek.size = Vector2(ROZMIAR_POLA - 10, ROZMIAR_POLA - 10)
	pionek.texture = load("res://textures/pionek_%s.png" % postac["rola"])
	pionek.stretch_mode = TextureRect.STRETCH_SCALE
	pionek.z_index = 10
	add_child(pionek)
	ustaw_pionek_na(0)

func ustaw_pionek_na(indeks: int):
	var gp = sciezka[indeks]
	pionek.position = Vector2(
		gp.x * (ROZMIAR_POLA + ODSTEP) + 5,
		gp.y * (ROZMIAR_POLA + ODSTEP) + 5
	)

func animuj_skok(cel_pos: Vector2):
	var start_pos = pionek.position
	var czas_skoku = 0.18
	var wysokosc_skoku = 20.0
	
	var tween = create_tween()
	tween.set_parallel(true)
	
	# ruch poziomy/pionowy
	tween.tween_property(pionek, "position:x", cel_pos.x, czas_skoku)\
		.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(pionek, "position:y", cel_pos.y, czas_skoku)\
		.set_ease(Tween.EASE_IN_OUT)
	
	# łuk skoku — góra potem dół
	tween.tween_method(func(t: float):
		var arc = sin(t * PI) * wysokosc_skoku
		pionek.position.y = lerp(start_pos.y, cel_pos.y, t) - arc,
		0.0, 1.0, czas_skoku)
	
	await tween.finished

# ================================================
# RZUT KOSTKĄ I RUCH
# ================================================
func _on_rzut_kostka():
	if animacja_trwa:
		return
	animacja_trwa = true
	przycisk_kostki.disabled = true
	
	var wynik = randi_range(1, 6)
	label_kostka.text = "🎲 %d" % wynik
	rusz_gracza(wynik)
	
func rusz_gracza(kroki: int):
	var cel = min(pozycja_gracza + kroki, sciezka.size() - 1)
	przesun_krok_po_kroku(pozycja_gracza + 1, cel)

func przesun_krok_po_kroku(od: int, do_: int):
	if od > do_:
		animacja_trwa = false
		przycisk_kostki.disabled = false
		aktywuj_pole(pozycja_gracza)
		return

	pozycja_gracza = od
	podswietl_pole(pozycja_gracza)
	tura += 1

	if typy_pol[pozycja_gracza] == 4 and pozycja_gracza != do_:
		ostatni_checkpoint = pozycja_gracza

	if pozycja_gracza == sciezka.size() - 1:
		animacja_trwa = false
		GameState.wynik_gry = "wygrana"
		GameState.stat_monety = monety
		GameState.stat_tury = tura
		get_tree().change_scene_to_file("res://KoniecGry.tscn")
		return

	# animacja skoku do następnego pola
	var gp = sciezka[pozycja_gracza]
	var cel = Vector2(
		gp.x * (ROZMIAR_POLA + ODSTEP) + 5,
		gp.y * (ROZMIAR_POLA + ODSTEP) + 5
	)
	await animuj_skok(cel)

	GameState.stat_pola += 1
	przesun_krok_po_kroku(od + 1, do_)

func podswietl_pole(indeks: int):
	# resetuj poprzednie podświetlenie
	for i in range(sciezka.size()):
		var node = get_node_or_null("Pole_%d" % i)
		if node:
			node.modulate = Color.WHITE

	var node = get_node_or_null("Pole_%d" % indeks)
	if node:
		node.modulate = Color(1.5, 1.5, 0.5)   # złote podświetlenie

# ================================================
# AKTYWACJA POLA
# ================================================
func aktywuj_pole(indeks: int):
	var typ = typy_pol[indeks]
	aktualizuj_stats()

	match typ:
		0:  # ZWYKLY
			label_info.text = "Pole %d — zwykła droga. Nic się nie dzieje." % (indeks + 1)
		1:  # PRZECIWNIK
			var wrog = CharacterData.losuj_przeciwnika_zwyklego()
			wrog["nazwa"] = ["Goblin","Ork"][randi() % 2]
			var dane_gracza = postac.duplicate()
			dane_gracza["hp"] = hp          # ← aktualne HP gracza, nie z chardata
			dane_gracza["nazwa"] = postac.keys()[0]  # imię postaci
			var pozycja_panelu = Vector2(0, WIERSZE * (ROZMIAR_POLA + ODSTEP) + 150)
			var szerokosc = KOLUMNY * (ROZMIAR_POLA + ODSTEP)
			system_ekwipunku.ustaw_tryb_walki(true)
			system_walki.rozpocznij_walke(dane_gracza, wrog, pozycja_panelu, szerokosc)
			przycisk_kostki.disabled = true

		2:  # ELITARNY
			var wrog = CharacterData.losuj_przeciwnika_elitarnego()
			wrog["nazwa"] = ["Smok","Gang Orków"][randi() % 2]
			var dane_gracza = postac.duplicate()
			dane_gracza["hp"] = hp
			dane_gracza["nazwa"] = postac.keys()[0]
			var pozycja_panelu = Vector2(0, WIERSZE * (ROZMIAR_POLA + ODSTEP) + 150)
			var szerokosc = KOLUMNY * (ROZMIAR_POLA + ODSTEP)
			system_ekwipunku.ustaw_tryb_walki(true)
			system_walki.rozpocznij_walke(dane_gracza, wrog, pozycja_panelu, szerokosc)
			przycisk_kostki.disabled = true
		3:  # BOSS
			label_info.text = "👹 Pole %d — BOSS! Musisz go pokonać!" % (indeks + 1)
		4: # CHECKPOINT
			ostatni_checkpoint = pozycja_gracza
			pokazz_popup_checkpoint()
			przycisk_kostki.disabled = true
		5:  # SPRZEDAWCA
				system_sprzedawcy.pokaz(monety, system_ekwipunku.ekwipunek)
				przycisk_kostki.disabled = true
		6:  # WYDARZENIE
				var klucz = system_wydarzen.losuj_wydarzenie()
				system_wydarzen.pokaz_wydarzenie(klucz, postac)
				przycisk_kostki.disabled = true
		7:  # START
			label_info.text = "🏁 Pole startowe."
		8:  # MORDOR
			label_info.text = "🏆 MORDOR! Wygrałeś!"

func aktualizuj_stats():
	CyklDnia.aktualizuj(tura)
	label_stats.text = "Tura: %d  %s  ❤️ %d/%d  🧠 %d/%d  💰 %d  📍 %d/150" \
		% [tura, CyklDnia.pobierz_nazwe(), hp, postac["hp"],
		   psyche, postac["psyche"], monety, pozycja_gracza + 1]
func stworz_system_walki():
	system_walki = get_node("Walka")
	system_walki.walka_zakonczona.connect(_on_walka_zakonczona)

func _on_walka_zakonczona(wynik: String):
	if wynik == "wygrana":
		hp = system_walki.hp_gracz    # ← pobierz aktualne HP po walce
		monety += system_walki.losuj_nagrode()
		GameState.stat_walki += 1
		GameState.stat_wrogowie += 1
		GameState.stat_monety += system_walki.losuj_nagrode()
		label_info.text = "✅ Wygrana! Monety: %d" % monety
	elif wynik == "przegrana":
		GameState.stat_zgony += 1
		if GameState.stat_zgony >= 3:
			GameState.wynik_gry = "przegrana"
			GameState.stat_monety = monety
			GameState.stat_tury = tura
			get_tree().change_scene_to_file("res://KoniecGry.tscn")
			return
		else:
			hp = max(10, system_walki.hp_gracz - 20)
			monety = max(0, monety - 10)
			cofnij_do_checkpointu()
			label_info.text = "💔 Przegrana! Życia pozostałe: %d/3" % (3 - GameState.stat_zgony)
	elif wynik == "ucieczka":
		hp = system_walki.hp_gracz
		label_info.text = "🏃 Uciekłeś z walki!"
	przycisk_kostki.disabled = false
	system_ekwipunku.ustaw_tryb_walki(false)
	GameState.stat_tury = tura
	aktualizuj_stats()

func cofnij_do_checkpointu():
	var ostatni = 0
	for i in range(pozycja_gracza, -1, -1):
		if typy_pol[i] == 4:  # CHECKPOINT
			ostatni = i
			break
	pozycja_gracza = ostatni_checkpoint
	ustaw_pionek_na(pozycja_gracza)
# ================================================
# CHECKPOINT
# ================================================
var popup_checkpoint: PanelContainer

func pokazz_popup_checkpoint():
	if popup_checkpoint:
		popup_checkpoint.queue_free()

	popup_checkpoint = PanelContainer.new()
	popup_checkpoint.custom_minimum_size = Vector2(400, 280)

	# wyśrodkowanie na ekranie
	var rozmiar_okna = DisplayServer.window_get_size()
	popup_checkpoint.position = Vector2(
		(rozmiar_okna.x - 400) / 2.0,
		(rozmiar_okna.y - 280) / 2.0
	)

	# styl
	var styl = StyleBoxFlat.new()
	styl.bg_color = Color(0.1, 0.15, 0.1)
	styl.border_color = Color(0.2, 0.7, 0.3)
	styl.set_border_width_all(3)
	styl.set_corner_radius_all(8)
	popup_checkpoint.add_theme_stylebox_override("panel", styl)
	popup_checkpoint.z_index = 20
	add_child(popup_checkpoint)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	popup_checkpoint.add_child(vbox)

	# tytuł
	var tytul = Label.new()
	tytul.text = "✅ CHECKPOINT"
	tytul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tytul.add_theme_font_size_override("font_size", 22)
	tytul.modulate = Color(0.2, 0.9, 0.3)
	vbox.add_child(tytul)

	# info o stanie gracza
	var info = Label.new()
	info.text = "❤️  HP: %d/%d\n🧠 Psyche: %d/%d\n💰 Monety: %d" \
		% [hp, postac["hp"], psyche, postac["psyche"], monety]
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.add_theme_font_size_override("font_size", 14)
	vbox.add_child(info)

	# co zyskasz przy odpoczynku
	var regeneracja_hp = min(30, postac["hp"] - hp)
	var regeneracja_psyche = min(20, postac["psyche"] - psyche)
	# Gandalf dostaje bonus do psyche
	if GameState.wybrana_postac == "Gandalf":
		regeneracja_psyche = min(regeneracja_psyche + 10, postac["psyche"] - psyche)

	var opis_odpoczynek = Label.new()
	opis_odpoczynek.text = "Odpoczynek daje:\n+%d HP   +%d Psyche\n(tracisz następną turę)" \
		% [regeneracja_hp, regeneracja_psyche]
	opis_odpoczynek.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	opis_odpoczynek.add_theme_font_size_override("font_size", 12)
	opis_odpoczynek.modulate = Color(0.8, 0.8, 0.8)
	vbox.add_child(opis_odpoczynek)

	# przyciski
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(hbox)

	var btn_dalej = Button.new()
	btn_dalej.text = "Idź dalej →"
	btn_dalej.custom_minimum_size = Vector2(160, 44)
	btn_dalej.pressed.connect(_on_checkpoint_dalej)
	hbox.add_child(btn_dalej)

	var btn_odpoczynek = Button.new()
	btn_odpoczynek.text = "Odpoczywaj 🏕️"
	btn_odpoczynek.custom_minimum_size = Vector2(160, 44)
	btn_odpoczynek.pressed.connect(_on_checkpoint_odpoczynek.bind(regeneracja_hp, regeneracja_psyche))
	hbox.add_child(btn_odpoczynek)

	# hazard (tylko na checkpoincie)
	var btn_hazard = Button.new()
	btn_hazard.text = "🎰 Hazard"
	btn_hazard.custom_minimum_size = Vector2(120, 44)
	btn_hazard.pressed.connect(_on_checkpoint_hazard)
	hbox.add_child(btn_hazard)

func _on_checkpoint_dalej():
	popup_checkpoint.queue_free()
	popup_checkpoint = null
	label_info.text = "✅ Checkpoint %d zaliczony — idziesz dalej!" % (pozycja_gracza + 1)
	przycisk_kostki.disabled = false

func _on_checkpoint_odpoczynek(reg_hp: int, reg_psyche: int):
	# Aragorn dostaje pełną regenerację HP
	if GameState.wybrana_postac == "Aragorn":
		hp = postac["hp"]
		label_info.text = "🏕️  Aragorn regeneruje PEŁNE HP! Tracisz następną turę."
	else:
		hp = min(hp + reg_hp, postac["hp"])
		psyche = min(psyche + reg_psyche, postac["psyche"])
		label_info.text = "🏕️  Odpoczynek: +%d HP, +%d Psyche. Tracisz następną turę." \
			% [reg_hp, reg_psyche]

	# tracisz turę — tura się liczy ale pionek się nie rusza
	tura += 1
	popup_checkpoint.queue_free()
	popup_checkpoint = null
	aktualizuj_stats()
	przycisk_kostki.disabled = false

func _on_checkpoint_hazard():
	if monety < 10:
		label_info.text = "💸 Za mało monet na hazard! (minimum 10)"
		return

	popup_checkpoint.queue_free()
	popup_checkpoint = null

	# rzut — 40% wygrywasz x2, 60% tracisz
	var stawka = 10
	if randf() < 0.4:
		monety += stawka
		label_info.text = "🎰 Hazard: WYGRAŁEŚ! +%d monet (teraz: %d)" % [stawka, monety]
	else:
		monety -= stawka
		label_info.text = "🎰 Hazard: Przegrałeś... -%d monet (teraz: %d)" % [stawka, monety]

	aktualizuj_stats()
	przycisk_kostki.disabled = false
func _on_przedmiot_uzyty(przedmiot: Dictionary):
	var efekt = przedmiot["efekt"]
	if efekt.has("hp"):
		hp = min(hp + efekt["hp"], postac["hp"])
		# przekaż też do systemu walki
		system_walki.hp_gracz = min(system_walki.hp_gracz + efekt["hp"], postac["hp"])
	if efekt.has("psyche"):
		psyche = min(psyche + efekt["psyche"], postac["psyche"])
	if efekt.has("usun_efekt"):
		for ef in efekt["usun_efekt"]:
			system_walki.efekty_gracza.erase(ef)
	aktualizuj_stats()
	system_walki.aktualizuj_ui()
func pobierz_bonus_ataku() -> int:
	return system_ekwipunku.pobierz_bonus_ataku()

func pobierz_bonus_obrony() -> int:
	return system_ekwipunku.pobierz_bonus_obrony()
func _on_wydarzenie_zakonczone(efekt: Dictionary):
	if efekt.has("monety"):
		monety = max(0, monety + efekt["monety"])
	if efekt.has("hp"):
		hp = clamp(hp + efekt["hp"], 0, postac["hp"])
	if efekt.has("efekt_statusu"):
		# zapisz do GameState — przyda się przy następnej walce
		GameState.efekty_przed_walka[efekt["efekt_statusu"]] = 2
		label_info.text = "⚠️  Masz efekt: %s!" % efekt["efekt_statusu"]
	if efekt.has("kradnij_przedmiot"):
		if system_ekwipunku.ekwipunek.is_empty():
			label_info.text = "👁️  Gollum szukał ale nic nie znalazł!"
		else:
			var skradziony = system_ekwipunku.usun_losowy_przedmiot()
			if skradziony != "":
				label_info.text = "👁️  Gollum ukradł: %s!" % skradziony
			else:
				label_info.text = "👁️  Gollum szukał ale nic nie znalazł!"
	if efekt.has("loot"):
		var nazwa = system_ekwipunku.losuj_loot(efekt["loot"])
		if system_ekwipunku.dodaj_przedmiot(nazwa):
			label_info.text = "🎁 Otrzymałeś: %s!" % nazwa
		else:
			label_info.text = "🎒 Ekwipunek pełny — nie możesz wziąć przedmiotu!"
	if efekt.has("loot_konkretny"):
		if system_ekwipunku.dodaj_przedmiot(efekt["loot_konkretny"]):
			label_info.text = "🎁 Otrzymałeś: %s!" % efekt["loot_konkretny"]
	if efekt.has("odkryj_pola"):
		odkryj_nastepne_pola(efekt["odkryj_pola"])

	aktualizuj_stats()
	przycisk_kostki.disabled = false

func odkryj_nastepne_pola(ile: int):
	const NAZWY = ["","Wróg","Elita","Boss","Checkpoint","Sklep","Zdarzenie","Start","Mordor"]
	var tekst = "🔮 Następne pola: "
	for i in range(1, ile + 1):
		var idx = pozycja_gracza + i
		if idx < sciezka.size():
			tekst += "pole %d→%s  " % [idx + 1, NAZWY[typy_pol[idx]]]
	label_info.text = tekst
func wyjdz():
	get_tree().quit()
func _on_sprzedawca_zamkniety(nowe_monety: int):
	monety = nowe_monety
	przycisk_kostki.disabled = false
	aktualizuj_stats()
	label_info.text = "🛒 Dziękujemy za zakupy!"
