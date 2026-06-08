extends GdUnitTestSuite


func test_all_characters_have_required_stats_perks_and_moves() -> void:
	for character_name in CharacterData.POSTACIE.keys():
		var character = CharacterData.pobierz_postac(character_name)

		assert_str(character_name).is_not_empty()
		for key in ["rola", "hp", "atak", "obrona", "psyche", "perki", "ruchy_bojowe"]:
			assert_bool(character.has(key)).is_true()
		assert_int(character["hp"]).is_greater(0)
		assert_int(character["atak"]).is_greater(0)
		assert_int(character["obrona"]).is_greater_equal(0)
		assert_int(character["psyche"]).is_greater(0)
		assert_int(character["ruchy_bojowe"].size()).is_equal(3)
		assert_int(character["perki"].size()).is_greater_equal(4)


func test_character_combat_moves_have_complete_data() -> void:
	for character_name in CharacterData.POSTACIE.keys():
		var character = CharacterData.pobierz_postac(character_name)

		for move in character["ruchy_bojowe"]:
			for key in ["nazwa", "obrazenia", "efekt", "opis"]:
				assert_bool(move.has(key)).is_true()
			assert_str(move["nazwa"]).is_not_empty()
			assert_int(move["obrazenia"]).is_greater_equal(0)
			assert_str(move["efekt"]).is_not_empty()


func test_character_duplicate_does_not_modify_source_data() -> void:
	var frodo = CharacterData.pobierz_postac("Frodo")
	frodo["hp"] = 1

	assert_int(CharacterData.pobierz_postac("Frodo")["hp"]).is_equal(100)


func test_enemy_rewards_are_inside_configured_range() -> void:
	seed(12345)
	var enemy = CharacterData.PRZECIWNICY["Goblin"].duplicate()

	for i in range(20):
		var coins = CharacterData.losuj_monety(enemy)
		assert_int(coins).is_greater_equal(enemy["nagroda_monety"][0])
		assert_int(coins).is_less_equal(enemy["nagroda_monety"][1])


func test_regular_and_elite_enemy_rolls_return_valid_enemy_data() -> void:
	seed(7)
	var regular = CharacterData.losuj_przeciwnika_zwyklego()
	var elite = CharacterData.losuj_przeciwnika_elitarnego()

	for key in ["typ", "hp", "atak", "obrona", "nagroda_monety", "ruchy"]:
		assert_bool(regular.has(key)).is_true()
	assert_str(regular["typ"]).is_equal("zwykly")
	assert_int(regular["ruchy"].size()).is_greater_equal(2)

	for key in ["typ", "hp", "atak", "obrona", "nagroda_monety", "ruchy"]:
		assert_bool(elite.has(key)).is_true()
	assert_str(elite["typ"]).is_equal("elitarny")
	assert_int(elite["ruchy"].size()).is_greater_equal(3)


func test_enemy_definitions_have_valid_stats_rewards_and_loot_chances() -> void:
	var enemy_groups = [CharacterData.PRZECIWNICY, CharacterData.ELITARNI]

	for group in enemy_groups:
		for enemy_name in group.keys():
			var enemy: Dictionary = group[enemy_name]

			assert_str(enemy_name).is_not_empty()
			assert_int(enemy["hp"]).is_greater(0)
			assert_int(enemy["atak"]).is_greater(0)
			assert_int(enemy["obrona"]).is_greater_equal(0)
			assert_int(enemy["nagroda_monety"][0]).is_less_equal(enemy["nagroda_monety"][1])
			assert_float(enemy["szansa_na_loot"]).is_greater_equal(0.0)
			assert_float(enemy["szansa_na_loot"]).is_less_equal(1.0)
			assert_int(enemy["ruchy"].size()).is_greater_equal(2)


func test_enemy_moves_have_supported_status_effects() -> void:
	var enemy_groups = [CharacterData.PRZECIWNICY, CharacterData.ELITARNI]

	for group in enemy_groups:
		for enemy_name in group.keys():
			for move in group[enemy_name]["ruchy"]:
				assert_str(move["nazwa"]).is_not_empty()
				assert_int(move["obrazenia"]).is_greater_equal(0)
				assert_str(move["efekt"]).is_not_empty()
