extends GdUnitTestSuite

const GameScene = preload("res://Ekran_Gry.tscn")

var game: Node2D


func before_test() -> void:
	GameState.resetuj_statystyki()
	GameState.wybrana_postac = "Aragorn"
	game = auto_free(GameScene.instantiate())
	add_child(game)
	await get_tree().process_frame


func test_board_generation_creates_150_fields_start_and_mordor() -> void:
	assert_int(game.sciezka.size()).is_equal(150)
	assert_int(game.typy_pol.size()).is_equal(150)
	assert_int(game.typy_pol[0]).is_equal(7)
	assert_int(game.typy_pol[149]).is_equal(8)


func test_board_contains_checkpoints_and_merchants_from_rules() -> void:
	assert_int(game.typy_pol.count(4)).is_greater_equal(1)
	assert_int(game.typy_pol.count(5)).is_greater_equal(1)


func test_board_contains_random_events_and_enemy_fields() -> void:
	assert_int(game.typy_pol.count(1) + game.typy_pol.count(2)).is_greater_equal(1)
	assert_int(game.typy_pol.count(6)).is_greater_equal(1)


func test_board_checkpoint_positions_follow_generation_rules() -> void:
	for index in range(15, game.sciezka.size() - 1, 15):
		assert_int(game.typy_pol[index]).is_equal(4)


func test_checkpoint_rest_regenerates_hp_and_costs_one_turn() -> void:
	game.hp = 40
	game.psyche = 10
	game.tura = 5
	game.popup_checkpoint = PanelContainer.new()
	game.add_child(game.popup_checkpoint)

	game._on_checkpoint_odpoczynek(30, 20)

	assert_int(game.hp).is_equal(game.postac["hp"])
	assert_int(game.tura).is_equal(6)
	assert_bool(game.przycisk_kostki.disabled).is_false()


func test_checkpoint_continue_keeps_player_on_board_and_unlocks_dice() -> void:
	game.pozycja_gracza = 15
	game.popup_checkpoint = PanelContainer.new()
	game.add_child(game.popup_checkpoint)
	game.przycisk_kostki.disabled = true

	game._on_checkpoint_dalej()

	assert_int(game.pozycja_gracza).is_equal(15)
	assert_bool(game.przycisk_kostki.disabled).is_false()
	assert_bool(game.popup_checkpoint == null).is_true()


func test_lost_fight_returns_player_to_last_checkpoint_and_removes_coins() -> void:
	game.pozycja_gracza = 40
	game.ostatni_checkpoint = 30
	game.monety = 20
	game.system_walki.hp_gracz = 0
	GameState.stat_zgony = 0

	game._on_walka_zakonczona("przegrana")

	assert_int(game.pozycja_gracza).is_equal(30)
	assert_int(game.monety).is_equal(10)
	assert_int(GameState.stat_zgony).is_equal(1)


func test_event_coin_and_hp_effects_are_applied_to_player() -> void:
	game.monety = 5
	game.hp = 20

	game._on_wydarzenie_zakonczone({"monety": 15, "hp": 25})

	assert_int(game.monety).is_equal(20)
	assert_int(game.hp).is_equal(45)


func test_negative_event_values_do_not_drop_hp_or_coins_below_zero() -> void:
	game.monety = 5
	game.hp = 4

	game._on_wydarzenie_zakonczone({"monety": -50, "hp": -50})

	assert_int(game.monety).is_equal(0)
	assert_int(game.hp).is_equal(0)


func test_status_event_is_saved_for_next_fight() -> void:
	GameState.efekty_przed_walka.clear()

	game._on_wydarzenie_zakonczone({"efekt_statusu": "zatrucie"})

	assert_bool(GameState.efekty_przed_walka.has("zatrucie")).is_true()
	assert_int(GameState.efekty_przed_walka["zatrucie"]).is_equal(2)


func test_gollum_event_steals_one_inventory_item() -> void:
	game.system_ekwipunku.ekwipunek.clear()
	assert_bool(game.system_ekwipunku.dodaj_przedmiot("Kolczuga")).is_true()
	assert_bool(game.system_ekwipunku.dodaj_przedmiot("Mikstura Leczenia")).is_true()

	game._on_wydarzenie_zakonczone({"kradnij_przedmiot": true})

	assert_int(game.system_ekwipunku.ekwipunek.size()).is_equal(1)


func test_specific_loot_event_adds_expected_item() -> void:
	game.system_ekwipunku.ekwipunek.clear()

	game._on_wydarzenie_zakonczone({"loot_konkretny": "Lembas"})

	assert_int(game.system_ekwipunku.ekwipunek.size()).is_equal(1)
	assert_str(game.system_ekwipunku.ekwipunek[0]["nazwa"]).is_equal("Lembas")
