  # character_data.gd — AutoLoad (Singleton) lub dołącz do głównej sceny
extends Node
const POSTACIE = {
	"Frodo": {
		"rola": "Łotr",
		"opis": "Hobbit z Shire. Zwinny i nieuchwytny, słaby fizycznie.",
		"hp": 80,
		"atak": 18,
		"obrona": 8,
		"psyche": 30,
		"kolor": Color(0.4, 0.75, 0.2),
		"perki": {
			"ZWYKLY":              "Niewidoczny — 30% szansy na ominięcie walki",
			"WYDARZENIE_LOSOWE":   "Szczęście hobbita — podwójna szansa na nagrodę",
			"PRZECIWNIK":          "Unik — 25% szansy na uniknięcie ataku",
			"SPRZEDAWCA":          "Targowanie — 10% zniżki w sklepie",
		},
		"ruchy_bojowe": [
			{"nazwa": "Ukłucie Żądłem",  "obrazenia": 22, "efekt": "krwawienie", "opis": "Zadaje krwawienie na 2 tury"},
			{"nazwa": "Unik i Cios",      "obrazenia": 15, "efekt": "unik",       "opis": "25% szansy na uniknięcie następnego ataku"},
			{"nazwa": "Zarzucenie Pierścienia", "obrazenia": 0, "efekt": "ucieczka", "opis": "50% szansy na ucieczkę z walki"},
		]
	},

	"Gandalf": {
		"rola": "Mag",
		"opis": "Czarodziej Istari. Potężna magia, kruche ciało.",
		"hp": 70,
		"atak": 30,
		"obrona": 5,
		"psyche": 50,
		"kolor": Color(0.9, 0.9, 0.3),
		"perki": {
			"ZWYKLY":              "Wiedza — odkrywa typ następnego pola",
			"WYDARZENIE_LOSOWE":   "Mądrość — neutralizuje negatywne zdarzenia",
			"BOSS":                "Nie przejdziesz! — +15 do ataku przeciwko bossom",
			"CHECKPOINT":          "Odnowa — regeneruje +10 psyche extra",
		},
		"ruchy_bojowe": [
			{"nazwa": "Piorun Anoru",   "obrazenia": 40, "efekt": "ogłuszenie",  "opis": "Ogłusza wroga na 1 turę"},
			{"nazwa": "Tarcza Światła", "obrazenia": 0,  "efekt": "tarcza",      "opis": "Blokuje następny atak wroga"},
			{"nazwa": "Spalenie Cienia","obrazenia": 25, "efekt": "zatrucie",    "opis": "Zatruwa wroga na 3 tury"},
		]
	},

	"Aragorn": {
		"rola": "Tank",
		"opis": "Król Gondoru. Wytrzymały wojownik z mieczem Andúril.",
		"hp": 130,
		"atak": 22,
		"obrona": 20,
		"psyche": 35,
		"kolor": Color(0.6, 0.35, 0.1),
		"perki": {
			"ZWYKLY":              "Władczy krok — +2 do ruchu na zwykłych polach",
			"PRZECIWNIK_ELITARNY": "Pogromca — +20% obrażeń przeciwko elitom",
			"CHECKPOINT":          "Przywódca — pełna regeneracja HP na checkpointach",
			"BOSS":                "Przeznaczenie — nie może zginąć od jednego ciosu",
		},
		"ruchy_bojowe": [
			{"nazwa": "Cios Andúrila",  "obrazenia": 28, "efekt": "krwawienie",  "opis": "Głęboka rana — krwawienie na 2 tury"},
			{"nazwa": "Tarcza Gondoru", "obrazenia": 0,  "efekt": "tarcza",      "opis": "Redukuje obrażenia o 15 przez 2 tury"},
			{"nazwa": "Ostatni Król",   "obrazenia": 35, "efekt": "brak",        "opis": "Potężne uderzenie, wymaga 1 tury odpoczynku"},
		]
	}
}

# ================================================
# PRZECIWNICY ZWYKLI
# ================================================
const PRZECIWNICY = {
	"Goblin": {
		"typ": "zwykly",
		"opis": "Małe, szybkie stworzenie z jaskiń Morii.",
		"hp": 35,
		"atak": 10,
		"obrona": 3,
		"nagroda_monety": [5, 15],   # losowo między min-max
		"szansa_na_loot": 0.20,
		"efekty": [],
		"kolor": Color(0.3, 0.5, 0.1),
		"ruchy": [
			{"nazwa": "Szpony",       "obrazenia": 10, "efekt": "brak"},
			{"nazwa": "Ugryzienie",   "obrazenia": 7,  "efekt": "zatrucie"},
		]
	},

	"Ork": {
		"typ": "zwykly",
		"opis": "Brutalna siła na usługach Saurona.",
		"hp": 60,
		"atak": 16,
		"obrona": 8,
		"nagroda_monety": [10, 25],
		"szansa_na_loot": 0.30,
		"efekty": [],
		"kolor": Color(0.5, 0.2, 0.1),
		"ruchy": [
			{"nazwa": "Maczuga",      "obrazenia": 18, "efekt": "ogłuszenie"},
			{"nazwa": "Szarża",       "obrazenia": 14, "efekt": "krwawienie"},
		]
	}
}

# ================================================
# PRZECIWNICY ELITARNI
# ================================================
const ELITARNI = {
	"Smok": {
		"typ": "elitarny",
		"opis": "Pradawny smok — ogień i terror.",
		"hp": 120,
		"atak": 30,
		"obrona": 18,
		"nagroda_monety": [50, 100],
		"szansa_na_loot": 0.70,
		"efekty": ["zatrucie"],      # może aplikować przy ataku
		"kolor": Color(0.8, 0.3, 0.0),
		"ruchy": [
			{"nazwa": "Zionięcie Ogniem", "obrazenia": 35, "efekt": "zatrucie"},
			{"nazwa": "Uderzenie Ogonem", "obrazenia": 28, "efekt": "ogłuszenie"},
			{"nazwa": "Pancerz Łusek",    "obrazenia": 0,  "efekt": "tarcza"},
		]
	},

	"Gang Orków": {
		"typ": "elitarny",
		"opis": "Zorganizowana banda orków z kapitanem na czele.",
		"hp": 90,
		"atak": 24,
		"obrona": 12,
		"nagroda_monety": [35, 70],
		"szansa_na_loot": 0.50,
		"efekty": ["krwawienie"],
		"kolor": Color(0.4, 0.15, 0.05),
		"ruchy": [
			{"nazwa": "Natarcie Bandy",  "obrazenia": 26, "efekt": "krwawienie"},
			{"nazwa": "Cios Kapitana",   "obrazenia": 30, "efekt": "ogłuszenie"},
			{"nazwa": "Okrzyk Wojenny",  "obrazenia": 15, "efekt": "brak"},
		]
	}
}

# ================================================
# FUNKCJE POMOCNICZE
# ================================================

func losuj_przeciwnika_zwyklego() -> Dictionary:
	var klucze = PRZECIWNICY.keys()
	return PRZECIWNICY[klucze[randi() % klucze.size()]].duplicate()

func losuj_przeciwnika_elitarnego() -> Dictionary:
	var klucze = ELITARNI.keys()
	return ELITARNI[klucze[randi() % klucze.size()]].duplicate()

func pobierz_postac(nazwa: String) -> Dictionary:
	return POSTACIE[nazwa].duplicate()

func losuj_monety(przeciwnik: Dictionary) -> int:
	var min_m = przeciwnik["nagroda_monety"][0]
	var max_m = przeciwnik["nagroda_monety"][1]
	return randi_range(min_m, max_m)
