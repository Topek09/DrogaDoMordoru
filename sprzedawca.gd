# sprzedawca.gd
extends Control

signal sprzedawca_zamkniety(monety: int)

var monety_gracza: int = 0
var ekwipunek_gracza: Array = []
var popup: PanelContainer
var label_monety: Label

# oferta — losowana przy każdej wizycie
var oferta: Array = []
const ROZMIAR_OFERTY = 4

func pokaz(monety: int, ekwipunek: Array):
	monety_gracza = monety
	ekwipunek_gracza = ekwipunek.duplicate()
	losuj_oferte()
	zbuduj_popup()

func losuj_oferte():
	oferta.clear()
	var wszystkie = []
	# pobierz przedmioty z ekwipunek.gd
	# zakładamy że masz dostęp przez get_node
	var sys_ekw = get_parent().get_node_or_null("Ekwipunek")
	if sys_ekw == null:
		return
	var przedmioty = sys_ekw.PRZEDMIOTY

	for nazwa in przedmioty.keys():
		wszystkie.append(nazwa)
	wszystkie.shuffle()

	for i in range(min(ROZMIAR_OFERTY, wszystkie.size())):
		var nazwa = wszystkie[i]
		var p = przedmioty[nazwa].duplicate()
		p["nazwa"] = nazwa
		oferta.append(p)

func zbuduj_popup():
	if popup:
		popup.queue_free()

	popup = PanelContainer.new()
	popup.custom_minimum_size = Vector2(500, 400)
	popup.z_index = 30

	var styl = StyleBoxFlat.new()
	styl.bg_color = Color(0.1, 0.08, 0.05)
	styl.border_color = Color(0.95, 0.80, 0.10)
	styl.set_border_width_all(3)
	styl.set_corner_radius_all(8)
	popup.add_theme_stylebox_override("panel", styl)
	add_child(popup)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	popup.add_child(vbox)

	# tytuł
	var tytul = Label.new()
	tytul.text = "🛒 Sprzedawca"
	tytul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tytul.add_theme_font_size_override("font_size", 22)
	tytul.modulate = Color(0.95, 0.80, 0.10)
	vbox.add_child(tytul)

	# monety gracza
	label_monety = Label.new()
	label_monety.text = "💰 Twoje monety: %d" % monety_gracza
	label_monety.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_monety.add_theme_font_size_override("font_size", 14)
	vbox.add_child(label_monety)

	var separator = HSeparator.new()
	vbox.add_child(separator)

	# --- KARTA: KUP ---
	var label_kup = Label.new()
	label_kup.text = "Kup przedmiot:"
	label_kup.add_theme_font_size_override("font_size", 13)
	label_kup.modulate = Color(0.8, 0.8, 0.8)
	vbox.add_child(label_kup)

	for p in oferta:
		vbox.add_child(stworz_wiersz_kupna(p))

	var sep2 = HSeparator.new()
	vbox.add_child(sep2)

	# --- KARTA: SPRZEDAJ ---
	var label_sprzedaj = Label.new()
	label_sprzedaj.text = "Sprzedaj przedmiot:"
	label_sprzedaj.add_theme_font_size_override("font_size", 13)
	label_sprzedaj.modulate = Color(0.8, 0.8, 0.8)
	vbox.add_child(label_sprzedaj)

	if ekwipunek_gracza.is_empty():
		var pusty = Label.new()
		pusty.text = "Brak przedmiotów do sprzedania."
		pusty.modulate = Color(0.5, 0.5, 0.5)
		pusty.add_theme_font_size_override("font_size", 11)
		vbox.add_child(pusty)
	else:
		for p in ekwipunek_gracza:
			vbox.add_child(stworz_wiersz_sprzedazy(p))

	# przycisk zamknięcia
	var btn_zamknij = Button.new()
	btn_zamknij.text = "Zamknij sklep"
	btn_zamknij.custom_minimum_size = Vector2(180, 40)
	btn_zamknij.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn_zamknij.pressed.connect(_on_zamknij)
	vbox.add_child(btn_zamknij)

	# wyśrodkowanie
	await get_tree().process_frame
	var rozmiar_okna = DisplayServer.window_get_size()
	popup.position = Vector2(
		(rozmiar_okna.x - popup.size.x) / 2.0,
		(rozmiar_okna.y - popup.size.y) / 2.0
	)

func stworz_wiersz_kupna(p: Dictionary) -> HBoxContainer:
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)

	var sys_ekw = get_parent().get_node_or_null("Ekwipunek")
	var kolor = sys_ekw.KOLORY_RZADKOSCI.get(p.get("rzadkosc","zwykle"), Color.WHITE) if sys_ekw else Color.WHITE

	var label = Label.new()
	label.text = "%s — %s" % [p["nazwa"], p["opis"]]
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", 11)
	label.modulate = kolor
	hbox.add_child(label)

	var cena = p["wartosc"]
	var btn = Button.new()
	btn.text = "Kup (%d 💰)" % cena
	btn.custom_minimum_size = Vector2(110, 30)
	btn.disabled = monety_gracza < cena
	btn.pressed.connect(_on_kup.bind(p, cena, btn))
	hbox.add_child(btn)

	return hbox

func stworz_wiersz_sprzedazy(p: Dictionary) -> HBoxContainer:
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)

	var label = Label.new()
	label.text = p["nazwa"]
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", 11)
	hbox.add_child(label)

	var cena_sprzedazy = int(p["wartosc"] * 0.5)  # 50% wartości
	var btn = Button.new()
	btn.text = "Sprzedaj (+%d 💰)" % cena_sprzedazy
	btn.custom_minimum_size = Vector2(130, 30)
	btn.pressed.connect(_on_sprzedaj.bind(p, cena_sprzedazy, hbox))
	hbox.add_child(btn)

	return hbox

func _on_kup(p: Dictionary, cena: int, btn: Button):
	if monety_gracza < cena:
		return
	var sys_ekw = get_parent().get_node_or_null("Ekwipunek")
	if sys_ekw == null:
		return
	if not sys_ekw.dodaj_przedmiot(p["nazwa"]):
		# ekwipunek pełny
		btn.text = "Ekwip. pełny!"
		btn.disabled = true
		return
	monety_gracza -= cena
	label_monety.text = "💰 Twoje monety: %d" % monety_gracza
	btn.text = "Kupiono ✓"
	btn.disabled = true

func _on_sprzedaj(p: Dictionary, cena: int, wiersz: HBoxContainer):
	var sys_ekw = get_parent().get_node_or_null("Ekwipunek")
	if sys_ekw == null:
		return
	# usuń z ekwipunku gracza
	for i in range(sys_ekw.ekwipunek.size()):
		if sys_ekw.ekwipunek[i]["nazwa"] == p["nazwa"]:
			sys_ekw.ekwipunek.remove_at(i)
			if sys_ekw.wyposazony[p["typ"]] != null and \
			   sys_ekw.wyposazony[p["typ"]]["nazwa"] == p["nazwa"]:
				sys_ekw.wyposazony[p["typ"]] = null
			sys_ekw.aktualizuj_panel()
			break
	monety_gracza += cena
	label_monety.text = "💰 Twoje monety: %d" % monety_gracza
	wiersz.queue_free()

func _on_zamknij():
	popup.queue_free()
	popup = null
	sprzedawca_zamkniety.emit(monety_gracza)
