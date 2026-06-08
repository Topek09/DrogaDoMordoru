extends GdUnitTestSuite

const EventsScript = preload("res://wydarzenia.gd")

var events: Control


func before_test() -> void:
	events = auto_free(EventsScript.new())
	add_child(events)
	await get_tree().process_frame


func test_all_weighted_events_exist_in_event_table() -> void:
	for event_key in events.WAGI.keys():
		assert_bool(events.WYDARZENIA.has(event_key)).is_true()
		for key in ["tytul", "opisy", "efekt", "typ"]:
			assert_bool(events.WYDARZENIA[event_key].has(key)).is_true()


func test_event_weights_are_positive() -> void:
	for event_key in events.WAGI.keys():
		assert_int(events.WAGI[event_key]).is_greater(0)


func test_events_have_valid_type_title_and_description() -> void:
	var valid_types = ["pozytywne", "negatywne", "neutralne"]

	for event_key in events.WYDARZENIA.keys():
		var event_data: Dictionary = events.WYDARZENIA[event_key]

		assert_bool(valid_types.has(event_data["typ"])).is_true()
		assert_str(event_data["tytul"]).is_not_empty()
		assert_int(event_data["opisy"].size()).is_greater(0)
		for description in event_data["opisy"]:
			assert_str(description).is_not_empty()


func test_random_event_returns_known_event_key() -> void:
	seed(2026)

	for i in range(30):
		var event_key = events.losuj_wydarzenie()
		assert_bool(events.WYDARZENIA.has(event_key)).is_true()


func test_event_description_for_coins_hp_status_gollum_and_loot() -> void:
	var effect = {
		"monety": 15,
		"hp": -10,
		"efekt_statusu": "zatrucie",
		"kradnij_przedmiot": true,
		"loot": "zwykle",
		"loot_konkretny": "Lembas",
	}

	var description = events.opisz_efekt(effect, {})

	assert_str(description).contains("+15 monet")
	assert_str(description).contains("-10 HP")
	assert_str(description).contains("zatrucie")
	assert_str(description).contains("Gollum")
	assert_str(description).contains("zwykle")
	assert_str(description).contains("Lembas")


func test_negative_events_have_negative_or_harmful_effects() -> void:
	for event_key in events.WYDARZENIA.keys():
		var event_data: Dictionary = events.WYDARZENIA[event_key]
		if event_data["typ"] != "negatywne":
			continue

		var effect: Dictionary = event_data["efekt"]
		var is_harmful = (
			effect.get("hp", 0) < 0
			or effect.get("monety", 0) < 0
			or effect.has("efekt_statusu")
			or effect.has("kradnij_przedmiot")
		)

		assert_bool(is_harmful).is_true()


func test_ok_button_emits_selected_effect_and_clears_popup() -> void:
	var emitted_effects: Array = []
	var effect = {"monety": 15}
	events.popup = PanelContainer.new()
	events.add_child(events.popup)
	events.wydarzenie_zakonczone.connect(func(received: Dictionary): emitted_effects.append(received))

	events._on_ok(effect)

	assert_int(emitted_effects.size()).is_equal(1)
	assert_int(emitted_effects[0]["monety"]).is_equal(15)
	assert_bool(events.popup == null).is_true()
