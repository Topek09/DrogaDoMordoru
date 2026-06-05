# wydarzenia.gd — nowy skrypt, dodaj jako węzeł Control do Ekran_Gry.tscn
extends Control

signal wydarzenie_zakonczone(efekty: Dictionary)

var popup: PanelContainer

const WYDARZENIA = {
	"nagroda_monety": {
		"tytul": "💰 Znaleziony skarb!",
		"opisy": [
			"Przy drodze leży porzucona sakiewka.",
			"Pokonany wcześniej wróg zostawił monety.",
			"Znajomy hobbit pożycza ci trochę grosza.",
		],
		"efekt": {"monety": 15},
		"typ": "pozytywne"
	},
	"nagroda_loot": {
		"tytul": "🎁 Znaleziony przedmiot!",
		"opisy": [
			"W starej skrzynce odkrywasz coś użytecznego.",
			"Poległy wojownik zostawił swój ekwipunek.",
		],
		"efekt": {"loot": "zwykle"},
		"typ": "pozytywne"
	},
	"nagroda_hp": {
		"tytul": "🌿 Zioła lecznicze",
		"opisy": [
			"Przy szlaku rośnie athelas — ziele królów.",
			"Elficki wędrowiec opatruje twoje rany.",
		],
		"efekt": {"hp": 25},
		"typ": "pozytywne"
	},
	"gollum": {
		"tytul": "👁️  Gollum!",
		"opisy": [
			"Ssskarb! Mój skarb! Gollum wykrada ci przedmiot!",
			"Wyczułeś go za późno — zwinął coś z twojego plecaka.",
		],
		"efekt": {"kradnij_przedmiot": true},
		"typ": "negatywne"
	},
	"pulapka_ostrzowa": {
		"tytul": "⚠️  Pułapka!",
		"opisy": [
			"Deptasz na ukrytą pułapkę — ostrza ranią cię boleśnie.",
			"Sznur napinający się pod nogą — lecisz w kolce.",
		],
		"efekt": {"hp": -20, "efekt_statusu": "krwawienie"},
		"typ": "negatywne"
	},
	"pulapka_trucizna": {
		"tytul": "☠️  Zatruta strzałka!",
		"opisy": [
			"Z zarośli wylatuje zatruta strzałka.",
			"Sauron zastawił na ciebie pułapkę.",
		],
		"efekt": {"hp": -10, "efekt_statusu": "zatrucie"},
		"typ": "negatywne"
	},
	"pulapka_monety": {
		"tytul": "💸 Zasadzka złodziei!",
		"opisy": [
			"Banda opryszków okrada cię przy drodze.",
			"Ktoś podciął ci sakiewkę w tłumie.",
		],
		"efekt": {"monety": -20},
		"typ": "negatywne"
	},
	"npc_aragorn": {
		"tytul": "🧙 Przyjazny wędrowiec",
		"opisy": [
			"Spotkany ranger z Północy udziela ci wskazówek.",
			"Tajemniczy podróżnik leczy twoje rany i daje radę.",
		],
		"efekt": {"hp": 15, "monety": 5},
		"typ": "neutralne"
	},
	"npc_gandalf_rada": {
		"tytul": "🔮 Wizja Gandalfa",
		"opisy": [
			"Przez chwilę widzisz to co przed tobą — 3 następne pola odkryte.",
			"Jakaś moc objawia ci najbliższy fragment drogi.",
		],
		"efekt": {"odkryj_pola": 3},
		"typ": "neutralne"
	},
	"npc_handel": {
		"tytul": "🛒 Wędrowny kupiec",
		"opisy": [
			"Przy drodze rozbił obóz handlarz z rzadkim towarem.",
			"Krasnolud oferuje ci specjalny przedmiot w dobrej cenie.",
		],
		"efekt": {"loot": "rzadkie"},
		"typ": "pozytywne"
	},
	"npc_lembas": {
		"tytul": "🍞 Elficki chleb",
		"opisy": [
			"Elficka posłanniczka wręcza ci porcję lembas.",
			"Na skraju lasu czeka na ciebie dar od Galadrieli.",
		],
		"efekt": {"loot_konkretny": "Lembas"},
		"typ": "pozytywne"
	},
}

# wagi losowania — negatywne rzadsze niż pozytywne
const WAGI = {
	"nagroda_monety":    15,
	"nagroda_loot":      10,
	"nagroda_hp":        12,
	"gollum":            8,
	"pulapka_ostrzowa":  8,
	"pulapka_trucizna":  7,
	"pulapka_monety":    7,
	"npc_aragorn":       12,
	"npc_gandalf_rada":  8,
	"npc_handel":        8,
	"npc_lembas":        5,
}

# ================================================
# LOSOWANIE WYDARZENIA
# ================================================
func losuj_wydarzenie() -> String:
	var suma = 0
	for k in WAGI:
		suma += WAGI[k]
	var rzut = randi() % suma
	var narastajaca = 0
	for k in WAGI:
		narastajaca += WAGI[k]
		if rzut < narastajaca:
			return k
	return "nagroda_monety"

# ================================================
# POKAZANIE POP-UPU
# ================================================
func pokaz_wydarzenie(klucz_wydarzenia: String, dane_gracza: Dictionary):
	if popup:
		popup.queue_free()

	var w = WYDARZENIA[klucz_wydarzenia]
	var opis = w["opisy"][randi() % w["opisy"].size()]

	popup = PanelContainer.new()
	popup.custom_minimum_size = Vector2(420, 0)
	popup.z_index = 25

	var kolor_ramki = Color(0.2, 0.7, 0.3)
	match w["typ"]:
		"negatywne": kolor_ramki = Color(0.8, 0.2, 0.2)
		"neutralne":  kolor_ramki = Color(0.6, 0.6, 0.2)

	var styl = StyleBoxFlat.new()
	styl.bg_color = Color(0.1, 0.1, 0.15)
	styl.border_color = kolor_ramki
	styl.set_border_width_all(3)
	styl.set_corner_radius_all(8)
	popup.add_theme_stylebox_override("panel", styl)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	popup.add_child(vbox)

	# tytuł
	var tytul = Label.new()
	tytul.text = w["tytul"]
	tytul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tytul.add_theme_font_size_override("font_size", 20)
	tytul.modulate = kolor_ramki
	vbox.add_child(tytul)

	# opis
	var label_opis = Label.new()
	label_opis.text = opis
	label_opis.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_opis.autowrap_mode = TextServer.AUTOWRAP_WORD
	label_opis.add_theme_font_size_override("font_size", 13)
	label_opis.modulate = Color(0.85, 0.85, 0.85)
	vbox.add_child(label_opis)

	# opis efektu
	var label_efekt = Label.new()
	label_efekt.text = opisz_efekt(w["efekt"], dane_gracza)
	label_efekt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_efekt.add_theme_font_size_override("font_size", 14)
	label_efekt.modulate = kolor_ramki
	vbox.add_child(label_efekt)

	# przycisk OK
	var btn = Button.new()
	btn.text = "Rozumiem"
	btn.custom_minimum_size = Vector2(160, 44)

	# Zapewnia, że guzik zajmuje obszar i blokuje kliknięcia przechodzące "pod" niego
	btn.mouse_filter = Control.MOUSE_FILTER_STOP 

	# Zmień na SIZE_EXPAND_FILL, jeśli guzik ma być klikalny na całej szerokości
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER 

	btn.pressed.connect(_on_ok.bind(w["efekt"]))
	vbox.add_child(btn)

	add_child(popup)

	# wyśrodkowanie
	await get_tree().process_frame
	var rozmiar_okna = DisplayServer.window_get_size()
	popup.position = Vector2(
		(rozmiar_okna.x - popup.size.x) / 2.0,
		(rozmiar_okna.y - popup.size.y) / 2.0
	)

func opisz_efekt(efekt: Dictionary, gracz: Dictionary) -> String:
	var opis = ""
	if efekt.has("monety"):
		opis += "%s%d monet\n" % ["+" if efekt["monety"] > 0 else "", efekt["monety"]]
	if efekt.has("hp"):
		opis += "%s%d HP\n" % ["+" if efekt["hp"] > 0 else "", efekt["hp"]]
	if efekt.has("efekt_statusu"):
		opis += "Efekt: %s\n" % efekt["efekt_statusu"]
	if efekt.has("kradnij_przedmiot"):
		opis += "Gollum kradnie losowy przedmiot!"
	if efekt.has("loot"):
		opis += "Otrzymujesz losowy przedmiot (%s)!" % efekt["loot"]
	if efekt.has("loot_konkretny"):
		opis += "Otrzymujesz: %s!" % efekt["loot_konkretny"]
	if efekt.has("odkryj_pola"):
		opis += "Odkrywasz %d następne pola!" % efekt["odkryj_pola"]
	return opis.strip_edges()

# ================================================
# ZAMKNIĘCIE
# ================================================
func _on_ok(efekt: Dictionary):
	popup.queue_free()
	popup = null
	wydarzenie_zakonczone.emit(efekt)
