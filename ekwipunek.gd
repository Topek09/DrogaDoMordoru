# ekwipunek.gd — nowy skrypt, dodaj jako węzeł Control do Ekran_Gry.tscn
extends Control

signal przedmiot_uzyty(przedmiot: Dictionary)

# ================================================
# DANE PRZEDMIOTÓW
# ================================================
const PRZEDMIOTY = {
	# BRONIE
	"Żądło": {
		"typ": "bron", "rzadkosc": "zwykle",
		"opis": "+5 do ataku", "wartosc": 20,
		"efekt": {"atak": 5}
	},
	"Andúril": {
		"typ": "bron", "rzadkosc": "legendarne",
		"opis": "+15 do ataku, krwawienie przy ataku", "wartosc": 120,
		"efekt": {"atak": 15, "efekt_statusu": "krwawienie"}
	},
	"Łuk Lothlorien": {
		"typ": "bron", "rzadkosc": "rzadkie",
		"opis": "+8 do ataku, +10% szansy na trafienie", "wartosc": 55,
		"efekt": {"atak": 8}
	},
	"Laska Gandalfa": {
		"typ": "bron", "rzadkosc": "epickie",
		"opis": "+12 do ataku magicznego, ogłuszenie", "wartosc": 90,
		"efekt": {"atak": 12, "efekt_statusu": "ogłuszenie"}
	},

	# ZBROJE
	"Kolczuga": {
		"typ": "zbroja", "rzadkosc": "zwykle",
		"opis": "+5 do obrony", "wartosc": 25,
		"efekt": {"obrona": 5}
	},
	"Mithril": {
		"typ": "zbroja", "rzadkosc": "legendarne",
		"opis": "+20 do obrony, odporność na krwawienie", "wartosc": 150,
		"efekt": {"obrona": 20, "odpornosc": "krwawienie"}
	},
	"Płaszcz Elfów": {
		"typ": "zbroja", "rzadkosc": "rzadkie",
		"opis": "+8 obrony, +15% szansy na unik", "wartosc": 60,
		"efekt": {"obrona": 8}
	},

	# MIKSTURY
	"Mikstura Leczenia": {
		"typ": "mikstura", "rzadkosc": "zwykle",
		"opis": "Przywraca 30 HP", "wartosc": 15,
		"efekt": {"hp": 30}, "jednorazowy": true
	},
	"Lembas": {
		"typ": "mikstura", "rzadkosc": "rzadkie",
		"opis": "Przywraca 60 HP i 20 Psyche", "wartosc": 40,
		"efekt": {"hp": 60, "psyche": 20}, "jednorazowy": true
	},
	"Antidotum": {
		"typ": "mikstura", "rzadkosc": "zwykle",
		"opis": "Usuwa zatrucie i krwawienie", "wartosc": 20,
		"efekt": {"usun_efekt": ["zatrucie", "krwawienie"]}, "jednorazowy": true
	},
	"Mikstura Siły": {
		"typ": "mikstura", "rzadkosc": "epickie",
		"opis": "+20 do ataku przez 3 tury walki", "wartosc": 70,
		"efekt": {"atak_tymczasowy": 20, "tury": 3}, "jednorazowy": true
	},

	# ARTEFAKTY
	"Jeden Pierścień": {
		"typ": "artefakt", "rzadkosc": "legendarne",
		"opis": "50% szansy ucieczki z każdej walki", "wartosc": 200,
		"efekt": {"ucieczka_bonus": 0.5}
	},
	"Palantír": {
		"typ": "artefakt", "rzadkosc": "epickie",
		"opis": "Odkrywa typ następnych 3 pól", "wartosc": 80,
		"efekt": {"odkryj_pola": 3}, "jednorazowy": true
	},
}

const KOLORY_RZADKOSCI = {
	"zwykle":     Color(0.8, 0.8, 0.8),
	"rzadkie":    Color(0.2, 0.5, 1.0),
	"epickie":    Color(0.6, 0.1, 0.9),
	"legendarne": Color(1.0, 0.6, 0.0),
}

# ================================================
# STAN EKWIPUNKU
# ================================================
var ekwipunek: Array = []        # max 6 przedmiotów
var wyposazony: Dictionary = {   # aktualnie założone
	"bron": null,
	"zbroja": null,
	"artefakt": null,
}
const MAX_EKWIPUNEK = 6

var panel_glowny: PanelContainer
var vbox_przedmioty: VBoxContainer
var label_wyposazony: Label
var walka_aktywna: bool = false   # czy pokazywać przyciski "użyj"

# ================================================
# BUDOWANIE UI
# ================================================
func _ready():
	zbuduj_panel()

func zbuduj_panel():
	panel_glowny = PanelContainer.new()
	panel_glowny.custom_minimum_size = Vector2(200, 0)

	var styl = StyleBoxFlat.new()
	styl.bg_color = Color(0.08, 0.08, 0.12)
	styl.border_color = Color(0.3, 0.3, 0.5)
	styl.set_border_width_all(2)
	panel_glowny.add_theme_stylebox_override("panel", styl)
	add_child(panel_glowny)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	panel_glowny.add_child(vbox)

	# tytuł
	var tytul = Label.new()
	tytul.text = "🎒 Ekwipunek"
	tytul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tytul.add_theme_font_size_override("font_size", 14)
	tytul.modulate = Color(1.0, 0.85, 0.3)
	vbox.add_child(tytul)

	# wyposażone sloty
	label_wyposazony = Label.new()
	label_wyposazony.add_theme_font_size_override("font_size", 10)
	label_wyposazony.modulate = Color(0.7, 0.9, 0.7)
	label_wyposazony.autowrap_mode = TextServer.AUTOWRAP_WORD
	vbox.add_child(label_wyposazony)

	var separator = HSeparator.new()
	vbox.add_child(separator)

	# lista przedmiotów
	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 300)
	vbox.add_child(scroll)

	vbox_przedmioty = VBoxContainer.new()
	vbox_przedmioty.add_theme_constant_override("separation", 3)
	vbox_przedmioty.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(vbox_przedmioty)

	aktualizuj_panel()

# ================================================
# AKTUALIZACJA PANELU
# ================================================
func aktualizuj_panel():
	# wyczyść listę
	for child in vbox_przedmioty.get_children():
		child.queue_free()

	# wyposażone
	var wyr_tekst = ""
	wyr_tekst += "⚔️  %s\n" % (wyposazony["bron"]["nazwa"] if wyposazony["bron"] else "—")
	wyr_tekst += "🛡️  %s\n" % (wyposazony["zbroja"]["nazwa"] if wyposazony["zbroja"] else "—")
	wyr_tekst += "💍 %s" % (wyposazony["artefakt"]["nazwa"] if wyposazony["artefakt"] else "—")
	label_wyposazony.text = wyr_tekst

	if ekwipunek.is_empty():
		var pusty = Label.new()
		pusty.text = "Brak przedmiotów"
		pusty.modulate = Color(0.5, 0.5, 0.5)
		pusty.add_theme_font_size_override("font_size", 11)
		vbox_przedmioty.add_child(pusty)
		return

	for i in range(ekwipunek.size()):
		vbox_przedmioty.add_child(stworz_wiersz_przedmiotu(i))

func stworz_wiersz_przedmiotu(indeks: int) -> PanelContainer:
	var p = ekwipunek[indeks]
	var kolor = KOLORY_RZADKOSCI.get(p.get("rzadkosc", "zwykle"), Color.WHITE)

	var panel = PanelContainer.new()
	var styl = StyleBoxFlat.new()
	styl.bg_color = Color(0.12, 0.12, 0.18)
	styl.border_color = kolor
	styl.set_border_width_all(2)
	styl.set_corner_radius_all(4)
	panel.add_theme_stylebox_override("panel", styl)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	panel.add_child(vbox)

	# nazwa + ikona
	var hbox_nazwa = HBoxContainer.new()
	hbox_nazwa.add_theme_constant_override("separation", 4)
	vbox.add_child(hbox_nazwa)

	var ikona = TextureRect.new()
	ikona.custom_minimum_size = Vector2(32, 32)
	ikona.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ikona.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var sciezka_ikony = "res://textures/items/%s.png" % p["nazwa"].replace(" ", "_")
	if ResourceLoader.exists(sciezka_ikony):
		ikona.texture = load(sciezka_ikony)
	hbox_nazwa.add_child(ikona)

	var nazwa = Label.new()
	nazwa.text = p["nazwa"]
	nazwa.add_theme_font_size_override("font_size", 11)
	nazwa.modulate = kolor
	nazwa.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox_nazwa.add_child(nazwa)

	# opis
	var opis = Label.new()
	opis.text = p["opis"]
	opis.add_theme_font_size_override("font_size", 9)
	opis.modulate = Color(0.7, 0.7, 0.7)
	opis.autowrap_mode = TextServer.AUTOWRAP_WORD
	vbox.add_child(opis)

	# przyciski akcji
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 3)
	vbox.add_child(hbox)

	# przycisk "Wyposażone/Załóż" dla broni/zbroi/artefaktów
	if p["typ"] in ["bron", "zbroja", "artefakt"]:
		var czy_zalozone = wyposazony[p["typ"]] != null and wyposazony[p["typ"]]["nazwa"] == p["nazwa"]
		var btn_zaloz = Button.new()
		btn_zaloz.text = "✓ Zał." if czy_zalozone else "Załóż"
		btn_zaloz.add_theme_font_size_override("font_size", 9)
		btn_zaloz.custom_minimum_size = Vector2(50, 22)
		btn_zaloz.pressed.connect(_on_zaloz.bind(indeks))
		hbox.add_child(btn_zaloz)

	# przycisk "Użyj" tylko podczas walki
	if walka_aktywna and p["typ"] == "mikstura":
		var btn_uzyj = Button.new()
		btn_uzyj.text = "Użyj"
		btn_uzyj.add_theme_font_size_override("font_size", 9)
		btn_uzyj.custom_minimum_size = Vector2(44, 22)
		btn_uzyj.pressed.connect(_on_uzyj.bind(indeks))
		hbox.add_child(btn_uzyj)

	# przycisk "Wyrzuć"
	var btn_wyrzuc = Button.new()
	btn_wyrzuc.text = "🗑"
	btn_wyrzuc.add_theme_font_size_override("font_size", 9)
	btn_wyrzuc.custom_minimum_size = Vector2(28, 22)
	btn_wyrzuc.pressed.connect(_on_wyrzuc.bind(indeks))
	hbox.add_child(btn_wyrzuc)

	return panel

# ================================================
# AKCJE
# ================================================
func _on_zaloz(indeks: int):
	var p = ekwipunek[indeks]
	var slot = p["typ"]
	if wyposazony[slot] != null and wyposazony[slot]["nazwa"] == p["nazwa"]:
		wyposazony[slot] = null   # zdejmij
	else:
		wyposazony[slot] = p      # załóż
	aktualizuj_panel()

func _on_uzyj(indeks: int):
	var p = ekwipunek[indeks]
	przedmiot_uzyty.emit(p)
	if p.get("jednorazowy", false):
		ekwipunek.remove_at(indeks)
	aktualizuj_panel()

func _on_wyrzuc(indeks: int):
	var p = ekwipunek[indeks]
	if wyposazony[p["typ"]] != null and wyposazony[p["typ"]]["nazwa"] == p["nazwa"]:
		wyposazony[p["typ"]] = null
	ekwipunek.remove_at(indeks)
	aktualizuj_panel()

# ================================================
# PUBLICZNE FUNKCJE
# ================================================
func dodaj_przedmiot(nazwa: String) -> bool:
	if ekwipunek.size() >= MAX_EKWIPUNEK:
		return false   # pełny ekwipunek
	if not PRZEDMIOTY.has(nazwa):
		return false
	var p = PRZEDMIOTY[nazwa].duplicate()
	p["nazwa"] = nazwa
	ekwipunek.append(p)
	aktualizuj_panel()
	return true

func losuj_loot(rzadkosc: String = "zwykle") -> String:
	var pula = []
	for nazwa in PRZEDMIOTY.keys():
		if PRZEDMIOTY[nazwa]["rzadkosc"] == rzadkosc:
			pula.append(nazwa)
	if pula.is_empty():
		return ""
	return pula[randi() % pula.size()]

func pobierz_bonus_ataku() -> int:
	if wyposazony["bron"] == null:
		return 0
	return wyposazony["bron"]["efekt"].get("atak", 0)

func pobierz_bonus_obrony() -> int:
	if wyposazony["zbroja"] == null:
		return 0
	return wyposazony["zbroja"]["efekt"].get("obrona", 0)

func ustaw_tryb_walki(aktywna: bool):
	walka_aktywna = aktywna
	aktualizuj_panel()

func usun_losowy_przedmiot() -> String:
	if ekwipunek.is_empty():
		return ""
	
	# nie kradnij wyposażonych przedmiotów jeśli są inne
	var niezalozone = []
	for i in range(ekwipunek.size()):
		var p = ekwipunek[i]
		var czy_zalozone = wyposazony.has(p["typ"]) and wyposazony[p["typ"]] != null \
			and wyposazony[p["typ"]]["nazwa"] == p["nazwa"]
		if not czy_zalozone:
			niezalozone.append(i)
	
	var indeks = -1
	if niezalozone.is_empty():
		# wszystko założone — kradnie losowy
		indeks = randi() % ekwipunek.size()
	else:
		indeks = niezalozone[randi() % niezalozone.size()]
	
	var nazwa = ekwipunek[indeks]["nazwa"]
	var typ = ekwipunek[indeks]["typ"]
	if wyposazony.has(typ) and wyposazony[typ] != null and wyposazony[typ]["nazwa"] == nazwa:
		wyposazony[typ] = null
	ekwipunek.remove_at(indeks)
	aktualizuj_panel()
	return nazwa
