# wybor_postaci.gd
extends Control

const POSTACIE_INFO = {
	"Frodo": {
		"rola": "Łotr",
		"opis": "Zwinny i nieuchwytny.\n30% szansy na ominięcie walki.\nSzczęście hobbita na zdarzeniach.",
		"hp": 80, "atak": 18, "obrona": 8, "psyche": 30,
		"kolor": Color(0.4, 0.75, 0.2)
	},
	"Gandalf": {
		"rola": "Mag",
		"opis": "Potężna magia, kruche ciało.\n+15 ataku przeciwko bossom.\nNeutralizuje negatywne zdarzenia.",
		"hp": 70, "atak": 30, "obrona": 5, "psyche": 50,
		"kolor": Color(0.9, 0.9, 0.3)
	},
	"Aragorn": {
		"rola": "Tank",
		"opis": "Wytrzymały wojownik.\nPełna regeneracja HP na checkpointach.\nNie może zginąć od jednego ciosu.",
		"hp": 130, "atak": 22, "obrona": 20, "psyche": 35,
		"kolor": Color(0.6, 0.35, 0.1)
	}
}

var wybrana_postac: String = ""

func _ready():
	DisplayServer.window_set_size(Vector2i(800, 500))
	zbuduj_ui()

func zbuduj_ui():
	# tło
	var tlo = ColorRect.new()
	tlo.color = Color(0.1, 0.1, 0.15)
	tlo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(tlo)

	var vbox = VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 16)
	vbox.offset_left = 40
	vbox.offset_right = -40
	vbox.offset_top = 20
	vbox.offset_bottom = -20
	add_child(vbox)

	# tytuł
	var tytul = Label.new()
	tytul.text = "Wybierz Postać"
	tytul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tytul.add_theme_font_size_override("font_size", 28)
	tytul.modulate = Color(1.0, 0.85, 0.3)
	vbox.add_child(tytul)

	# karty postaci
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 20)
	hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(hbox)

	for nazwa in POSTACIE_INFO.keys():
		hbox.add_child(stworz_karte(nazwa))

	# przycisk wstecz
	var btn_wstecz = Button.new()
	btn_wstecz.text = "← Wróć do Menu"
	btn_wstecz.custom_minimum_size = Vector2(200, 40)
	btn_wstecz.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn_wstecz.pressed.connect(func(): get_tree().change_scene_to_file("res://menu.tscn"))
	vbox.add_child(btn_wstecz)

func stworz_karte(nazwa: String) -> PanelContainer:
	var info = POSTACIE_INFO[nazwa]

	var panel = PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL

	# obramowanie kolorem postaci
	var styl = StyleBoxFlat.new()
	styl.bg_color = Color(0.15, 0.15, 0.2)
	styl.border_color = info["kolor"]
	styl.set_border_width_all(3)
	styl.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", styl)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	panel.add_child(vbox)

	# kolorowy pasek z nazwą
	var pasek = ColorRect.new()
	pasek.color = info["kolor"]
	pasek.custom_minimum_size = Vector2(0, 50)
	vbox.add_child(pasek)

	var label_nazwa = Label.new()
	label_nazwa.text = nazwa
	label_nazwa.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_nazwa.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label_nazwa.add_theme_font_size_override("font_size", 22)
	label_nazwa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pasek.add_child(label_nazwa)

	# rola
	var label_rola = Label.new()
	label_rola.text = "[ %s ]" % info["rola"]
	label_rola.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_rola.modulate = info["kolor"]
	label_rola.add_theme_font_size_override("font_size", 14)
	vbox.add_child(label_rola)

	# statystyki
	var stats = Label.new()
	stats.text = "❤️  HP: %d\n⚔️  Atak: %d\n🛡️  Obrona: %d\n🧠 Psyche: %d" \
		% [info["hp"], info["atak"], info["obrona"], info["psyche"]]
	stats.add_theme_font_size_override("font_size", 13)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(stats)

	# opis / perki
	var opis = Label.new()
	opis.text = info["opis"]
	opis.add_theme_font_size_override("font_size", 11)
	opis.autowrap_mode = TextServer.AUTOWRAP_WORD
	opis.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	opis.modulate = Color(0.8, 0.8, 0.8)
	vbox.add_child(opis)

	# przycisk wyboru
	var btn = Button.new()
	btn.text = "Wybierz %s" % nazwa
	btn.custom_minimum_size = Vector2(0, 44)
	btn.pressed.connect(_on_wybor_postaci.bind(nazwa))
	vbox.add_child(btn)

	return panel

func _on_wybor_postaci(nazwa: String):
	# zapisz wybór globalnie
	GameState.wybrana_postac = nazwa
	get_tree().change_scene_to_file("res://Ekran_Gry.tscn")
