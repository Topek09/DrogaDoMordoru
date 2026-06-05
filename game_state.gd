# game_state.gd — dodaj jako AutoLoad pod nazwą "GameState"
extends Node

var wybrana_postac: String = "Aragorn"  # domyślna
var efekty_przed_walka: Dictionary = {}
var wynik_gry: String = ""
var stat_pola: int = 0
var stat_walki: int = 0
var stat_wrogowie: int = 0
var stat_monety: int = 0
var stat_tury: int = 0
var stat_zgony: int = 0

func resetuj_statystyki():
	wynik_gry = ""
	stat_pola = 0
	stat_walki = 0
	stat_wrogowie = 0
	stat_monety = 0
	stat_tury = 0
	stat_zgony = 0
