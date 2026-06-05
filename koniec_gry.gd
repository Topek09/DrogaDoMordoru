# koniec_gry.gd
extends Control

func _ready():
	# pobierz dane z GameState
	zbuduj_ui()

func zbuduj_ui():
	# tło
	var tlo = ColorRect.new()
	tlo.color = Color(0.05, 0.05, 0.08)
	tlo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(tlo)

	var vbox = VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 16)
	vbox.offset_left = 60
	vbox.offset_right = -60
	vbox.offset_top = 40
	vbox.offset_bottom = -40
	add_child(vbox)

	# tytuł zależny od wyniku
	var tytul = Label.new()
	if GameState.wynik_gry == "wygrana":
		tytul.text = "🏆 PIERŚCIEŃ ZNISZCZONY!"
		tytul.modulate = Color(1.0, 0.85, 0.1)
	else:
		tytul.text = "💀 POLEGŁEŚ W MROKU"
		tytul.modulate = Color(0.8, 0.2, 0.2)
	tytul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tytul.add_theme_font_size_override("font_size", 36)
	vbox.add_child(tytul)

	# postać
	var label_postac = Label.new()
	label_postac.text = "Grałeś jako: %s" % GameState.wybrana_postac
	label_postac.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_postac.add_theme_font_size_override("font_size", 18)
	label_postac.modulate = Color(0.8, 0.8, 0.8)
	vbox.add_child(label_postac)

	# separator
	vbox.add_child(HSeparator.new())

	# statystyki
	var stats_data = [
		["📍 Pola przebyte",     str(GameState.stat_pola)],
		["⚔️  Walki stoczone",    str(GameState.stat_walki)],
		["💀 Wrogów pokonanych", str(GameState.stat_wrogowie)],
		["💰 Monety zebrane",    str(GameState.stat_monety)],
		["🎲 Tury",              str(GameState.stat_tury)],
		["💔 Razy pokonany",     str(GameState.stat_zgony)],
	]

	var grid = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 40)
	grid.add_theme_constant_override("v_separation", 8)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox.add_child(grid)

	for para in stats_data:
		var l1 = Label.new()
		l1.text = para[0]
		l1.add_theme_font_size_override("font_size", 15)
		l1.modulate = Color(0.7, 0.7, 0.7)
		grid.add_child(l1)

		var l2 = Label.new()
		l2.text = para[1]
		l2.add_theme_font_size_override("font_size", 15)
		l2.modulate = Color(1.0, 1.0, 1.0)
		grid.add_child(l2)

	vbox.add_child(HSeparator.new())

	# przyciski
	var hbox = HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 20)
	vbox.add_child(hbox)

	var btn_menu = Button.new()
	btn_menu.text = "🏠 Menu główne"
	btn_menu.custom_minimum_size = Vector2(200, 50)
	btn_menu.pressed.connect(func(): get_tree().change_scene_to_file("res://menu.tscn"))
	hbox.add_child(btn_menu)

	var btn_ponownie = Button.new()
	btn_ponownie.text = "🔄 Zagraj ponownie"
	btn_ponownie.custom_minimum_size = Vector2(200, 50)
	btn_ponownie.pressed.connect(func():
		GameState.resetuj_statystyki()
		get_tree().change_scene_to_file("res://WyborPostaci.tscn")
	)
	hbox.add_child(btn_ponownie)
