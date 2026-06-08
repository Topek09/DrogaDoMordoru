extends GdUnitTestSuite

const InventoryScript = preload("res://ekwipunek.gd")

var inventory: Control


func before_test() -> void:
	inventory = auto_free(InventoryScript.new())
	add_child(inventory)
	await get_tree().process_frame


func test_add_known_item_and_reject_unknown_item() -> void:
	assert_bool(inventory.dodaj_przedmiot("Kolczuga")).is_true()
	assert_bool(inventory.dodaj_przedmiot("Nieistniejacy przedmiot")).is_false()

	assert_int(inventory.ekwipunek.size()).is_equal(1)
	assert_str(inventory.ekwipunek[0]["nazwa"]).is_equal("Kolczuga")


func test_item_catalog_contains_valid_types_rarities_values_and_effects() -> void:
	var valid_types = ["bron", "zbroja", "artefakt", "mikstura"]
	var valid_rarities = ["zwykle", "rzadkie", "epickie", "legendarne"]

	for item_name in inventory.PRZEDMIOTY.keys():
		var item: Dictionary = inventory.PRZEDMIOTY[item_name]

		assert_str(item_name).is_not_empty()
		assert_bool(valid_types.has(item["typ"])).is_true()
		assert_bool(valid_rarities.has(item["rzadkosc"])).is_true()
		assert_int(item["wartosc"]).is_greater(0)
		assert_bool(item["efekt"].is_empty()).is_false()


func test_inventory_capacity_is_limited_to_six_items() -> void:
	for i in range(inventory.MAX_EKWIPUNEK):
		assert_bool(inventory.dodaj_przedmiot("Mikstura Leczenia")).is_true()

	assert_bool(inventory.dodaj_przedmiot("Mikstura Leczenia")).is_false()
	assert_int(inventory.ekwipunek.size()).is_equal(inventory.MAX_EKWIPUNEK)


func test_equipped_weapon_and_armor_change_attack_and_defense_bonus() -> void:
	assert_bool(inventory.dodaj_przedmiot("Anduril")).is_false()
	assert_bool(inventory.dodaj_przedmiot("Kolczuga")).is_true()

	inventory._on_zaloz(0)

	assert_int(inventory.pobierz_bonus_obrony()).is_equal(5)
	assert_int(inventory.pobierz_bonus_ataku()).is_equal(0)


func test_equipping_same_item_twice_unequips_it() -> void:
	assert_bool(inventory.dodaj_przedmiot("Kolczuga")).is_true()

	inventory._on_zaloz(0)
	inventory._on_zaloz(0)

	assert_bool(inventory.wyposazony["zbroja"] == null).is_true()
	assert_int(inventory.pobierz_bonus_obrony()).is_equal(0)


func test_dropping_equipped_item_clears_equipment_slot() -> void:
	assert_bool(inventory.dodaj_przedmiot("Kolczuga")).is_true()
	inventory._on_zaloz(0)

	inventory._on_wyrzuc(0)

	assert_int(inventory.ekwipunek.size()).is_equal(0)
	assert_bool(inventory.wyposazony["zbroja"] == null).is_true()


func test_using_single_use_potion_removes_it_from_inventory_and_emits_signal() -> void:
	assert_bool(inventory.dodaj_przedmiot("Mikstura Leczenia")).is_true()
	var emitted_items: Array = []
	inventory.przedmiot_uzyty.connect(func(item: Dictionary): emitted_items.append(item))

	inventory._on_uzyj(0)

	assert_int(emitted_items.size()).is_equal(1)
	assert_str(emitted_items[0]["nazwa"]).is_equal("Mikstura Leczenia")
	assert_int(inventory.ekwipunek.size()).is_equal(0)


func test_gollum_removes_one_item_from_inventory() -> void:
	assert_bool(inventory.dodaj_przedmiot("Kolczuga")).is_true()
	assert_bool(inventory.dodaj_przedmiot("Mikstura Leczenia")).is_true()

	var removed = inventory.usun_losowy_przedmiot()

	assert_str(removed).is_not_empty()
	assert_int(inventory.ekwipunek.size()).is_equal(1)


func test_gollum_prefers_not_equipped_item_when_possible() -> void:
	assert_bool(inventory.dodaj_przedmiot("Kolczuga")).is_true()
	assert_bool(inventory.dodaj_przedmiot("Mikstura Leczenia")).is_true()
	inventory._on_zaloz(0)

	var removed = inventory.usun_losowy_przedmiot()

	assert_str(removed).is_equal("Mikstura Leczenia")
	assert_int(inventory.ekwipunek.size()).is_equal(1)
	assert_bool(inventory.wyposazony["zbroja"] != null).is_true()


func test_loot_roll_returns_item_from_requested_rarity() -> void:
	seed(55)
	var item_name = inventory.losuj_loot("rzadkie")

	assert_str(item_name).is_not_empty()
	assert_str(inventory.PRZEDMIOTY[item_name]["rzadkosc"]).is_equal("rzadkie")


func test_loot_roll_returns_empty_string_for_missing_rarity() -> void:
	var item_name = inventory.losuj_loot("mityczne")

	assert_str(item_name).is_equal("")
