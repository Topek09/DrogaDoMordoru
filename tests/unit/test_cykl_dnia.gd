extends GdUnitTestSuite


func before_test() -> void:
	CyklDnia.pora = CyklDnia.Pora.RANEK


func test_day_cycle_changes_every_eight_turns() -> void:
	CyklDnia.aktualizuj(0)
	assert_int(CyklDnia.pora).is_equal(CyklDnia.Pora.RANEK)

	CyklDnia.aktualizuj(8)
	assert_int(CyklDnia.pora).is_equal(CyklDnia.Pora.DZIEN)

	CyklDnia.aktualizuj(16)
	assert_int(CyklDnia.pora).is_equal(CyklDnia.Pora.WIECZOR)

	CyklDnia.aktualizuj(24)
	assert_int(CyklDnia.pora).is_equal(CyklDnia.Pora.NOC)


func test_day_cycle_wraps_back_to_morning() -> void:
	CyklDnia.aktualizuj(32)

	assert_int(CyklDnia.pora).is_equal(CyklDnia.Pora.RANEK)


func test_night_is_harder_and_gives_better_rewards_than_day() -> void:
	CyklDnia.pora = CyklDnia.Pora.DZIEN
	var day_difficulty = CyklDnia.pobierz_trudnosc()
	var day_rewards = CyklDnia.pobierz_mnoznik_nagrod()

	CyklDnia.pora = CyklDnia.Pora.NOC

	assert_bool(CyklDnia.czy_noc()).is_true()
	assert_float(CyklDnia.pobierz_trudnosc()).is_greater(day_difficulty)
	assert_float(CyklDnia.pobierz_mnoznik_nagrod()).is_greater(day_rewards)


func test_morning_is_easier_than_day() -> void:
	CyklDnia.pora = CyklDnia.Pora.RANEK
	var morning_difficulty = CyklDnia.pobierz_trudnosc()

	CyklDnia.pora = CyklDnia.Pora.DZIEN

	assert_float(morning_difficulty).is_less(CyklDnia.pobierz_trudnosc())


func test_each_day_phase_has_name_difficulty_and_reward_multiplier() -> void:
	for phase in [CyklDnia.Pora.RANEK, CyklDnia.Pora.DZIEN, CyklDnia.Pora.WIECZOR, CyklDnia.Pora.NOC]:
		CyklDnia.pora = phase

		assert_str(CyklDnia.pobierz_nazwe()).is_not_empty()
		assert_float(CyklDnia.pobierz_trudnosc()).is_greater(0.0)
		assert_float(CyklDnia.pobierz_mnoznik_nagrod()).is_greater(0.0)
