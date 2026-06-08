extends GdUnitTestSuite

const CombatScript = preload("res://walka.gd")

var combat: Control


func before_test() -> void:
	combat = auto_free(CombatScript.new())
	add_child(combat)
	await get_tree().process_frame
	combat.gracz = CharacterData.pobierz_postac("Gandalf")
	combat.przeciwnik = CharacterData.PRZECIWNICY["Goblin"].duplicate()
	combat.przeciwnik["nazwa"] = "Goblin"
	combat.hp_gracz = combat.gracz["hp"]
	combat.hp_przeciwnik = combat.przeciwnik["hp"]


func test_damage_calculation_has_minimum_one_damage() -> void:
	seed(1)
	var damage = combat.oblicz_obrazenia(0, 1, 999)

	assert_int(damage).is_equal(1)


func test_damage_calculation_uses_attack_and_enemy_defense() -> void:
	seed(1)
	var low_attack = combat.oblicz_obrazenia(10, 5, 10)
	var high_attack = combat.oblicz_obrazenia(10, 100, 10)

	assert_int(high_attack).is_greater(low_attack)


func test_damage_calculation_uses_enemy_defense_reduction() -> void:
	seed(3)
	var low_defense = combat.oblicz_obrazenia(30, 30, 0)
	var high_defense = combat.oblicz_obrazenia(30, 30, 40)

	assert_int(low_defense).is_greater(high_defense)


func test_poison_effect_deals_damage_and_loses_one_turn() -> void:
	var effects = {"zatrucie": 2}
	var hp_before = combat.hp_gracz

	combat.zastosuj_efekty(effects, true)

	assert_int(combat.hp_gracz).is_equal(hp_before - 5)
	assert_int(effects["zatrucie"]).is_equal(1)


func test_bleeding_effect_deals_damage_to_enemy_and_loses_one_turn() -> void:
	var effects = {"krwawienie": 2}
	var hp_before = combat.hp_przeciwnik

	combat.zastosuj_efekty(effects, false)

	assert_int(combat.hp_przeciwnik).is_equal(hp_before - 3)
	assert_int(effects["krwawienie"]).is_equal(1)


func test_combined_status_effects_stack_damage() -> void:
	var effects = {"zatrucie": 1, "krwawienie": 1}
	var hp_before = combat.hp_gracz

	combat.zastosuj_efekty(effects, true)

	assert_int(combat.hp_gracz).is_equal(hp_before - 8)
	assert_int(effects["zatrucie"]).is_equal(0)
	assert_int(effects["krwawienie"]).is_equal(0)


func test_expired_status_effects_do_not_deal_damage() -> void:
	var effects = {"zatrucie": 0, "krwawienie": 0}
	var hp_before = combat.hp_gracz

	combat.zastosuj_efekty(effects, true)

	assert_int(combat.hp_gracz).is_equal(hp_before)


func test_reward_is_scaled_by_day_cycle_multiplier() -> void:
	seed(9)
	combat.przeciwnik["nagroda_monety"] = [10, 10]

	CyklDnia.pora = CyklDnia.Pora.DZIEN
	var day_reward = combat.losuj_nagrode()

	CyklDnia.pora = CyklDnia.Pora.NOC
	var night_reward = combat.losuj_nagrode()

	assert_int(day_reward).is_equal(10)
	assert_int(night_reward).is_equal(15)


func test_combat_end_hides_panel_and_emits_result() -> void:
	var emitted_results: Array = []
	combat.walka_zakonczona.connect(func(result: String): emitted_results.append(result))
	combat.panel_walki.visible = true
	combat.walka_aktywna = true

	combat.zakoncz_walke("wygrana")

	assert_bool(combat.walka_aktywna).is_false()
	assert_bool(combat.panel_walki.visible).is_false()
	assert_int(emitted_results.size()).is_equal(1)
	assert_str(emitted_results[0]).is_equal("wygrana")
