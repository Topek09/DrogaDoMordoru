# cykl_dnia.gd — AutoLoad, dodaj w Project → Project Settings → AutoLoad jako "CyklDnia"
extends Node

enum Pora { RANEK, DZIEN, WIECZOR, NOC }

var pora: Pora = Pora.RANEK
var tura_ostatniej_zmiany: int = 0
const TURY_NA_PORE = 8  # co 8 tur zmienia się pora

const NAZWY = {
	Pora.RANEK:   "🌅 Ranek",
	Pora.DZIEN:   "☀️  Dzień",
	Pora.WIECZOR: "🌇 Wieczór",
	Pora.NOC:     "🌙 Noc",
}

# mnożniki trudności — wpływają na obrażenia przeciwników
const TRUDNOSC = {
	Pora.RANEK:   0.8,   # łatwiej
	Pora.DZIEN:   1.0,   # normalnie
	Pora.WIECZOR: 1.2,   # trudniej
	Pora.NOC:     1.5,   # bardzo trudno
}

# mnożniki nagród — w nocy więcej ale trudniej
const NAGRODY = {
	Pora.RANEK:   0.8,
	Pora.DZIEN:   1.0,
	Pora.WIECZOR: 1.2,
	Pora.NOC:     1.5,
}

func aktualizuj(tura: int):
	var index_pory = (tura / TURY_NA_PORE) % 4
	pora = index_pory as Pora

func pobierz_nazwe() -> String:
	return NAZWY[pora]

func pobierz_trudnosc() -> float:
	return TRUDNOSC[pora]

func pobierz_mnoznik_nagrod() -> float:
	return NAGRODY[pora]

func czy_noc() -> bool:
	return pora == Pora.NOC
