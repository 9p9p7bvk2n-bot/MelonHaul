class_name GameTheme
extends RefCounted
## Оформление игры: цвета мира, вид машины и груз. Физика во всех темах одинаковая.

const SAVE := "user://settings.cfg"
const ORDER := ["classic", "light", "dark", "candy"]
const DATA := {
	"classic": {
		"cargo": "melons", "wagon": false, "button": "2e9e4f",
		"line": "f6e7b4", "bump": "d9822b", "road_a": "5b5f6b", "road_b": "585c68", "side": "c9a066", "cliff": "9a7b5a",
		"grass_a": "7fb04a", "grass_b": "5f9440", "trunk": "6b4a2f", "crown": "3f7d3a", "rock": "8d8f98",
		"sky_top": "3f8fd6", "sky_low": "f3cfa0", "ground_low": "ffdcae", "ground": "b98d62",
		"sun": "fff0d2", "sun_power": 0.8, "ambient": "a9c4e6", "ambient_power": 0.42, "fog": "e8c79c", "fog_power": 0.0022,
		"body": "d8402f", "frame": "2b2d36", "burst": "ef3b3b",
	},
	"light": {
		"cargo": "knights", "wagon": true, "button": "7c6cf0",
		"line": "fff3c4", "bump": "e9b44c", "road_a": "8f8399", "road_b": "887c93", "side": "d8b878", "cliff": "a99bc9",
		"grass_a": "6fbf62", "grass_b": "3f9f78", "trunk": "8a5f4a", "crown": "ff7fbd", "rock": "35c4f0",
		"sky_top": "4aa8f0", "sky_low": "ffd3ec", "ground_low": "ffd3ec", "ground": "b9a5dd",
		"sun": "fff2d8", "sun_power": 0.72, "ambient": "c5c6ff", "ambient_power": 0.4, "fog": "f3cdea", "fog_power": 0.0026,
		"body": "a8683a", "frame": "6b4226", "trim": "ffcf4a", "horse": "f7f3ee", "mane": "ffb7e0",
		"steel": "c9d3e2", "plume": "3d7bff", "castle": "f3ecff", "roof": "5b8def", "glow": "ffe27a", "burst": "ffd84a",
	},
	"dark": {
		"cargo": "knights", "wagon": true, "button": "8a1c2f",
		"line": "8f8496", "bump": "7a2e35", "road_a": "3d3a48", "road_b": "373441", "side": "4a4350", "cliff": "4b3f5c",
		"grass_a": "3f5248", "grass_b": "2f3f3d", "trunk": "2a2230", "crown": "4a3266", "rock": "b3202f",
		"sky_top": "150f2b", "sky_low": "8c2f45", "ground_low": "8c2f45", "ground": "1b1428",
		"sun": "b7c4ff", "sun_power": 0.75, "ambient": "8b7fc4", "ambient_power": 0.62, "fog": "5a2b48", "fog_power": 0.0045,
		"body": "4a3340", "frame": "241c28", "trim": "9c2536", "horse": "2c2733", "mane": "ff4a3a",
		"steel": "6a7088", "plume": "e0233a", "castle": "3a3148", "roof": "1f1830", "glow": "ff5a36", "burst": "ff6a3a",
	},
	"candy": {
		"cargo": "candies", "wagon": false, "button": "ff5fa2",
		"line": "ffffff", "bump": "ff8a3d", "road_a": "6e4434", "road_b": "643c2d", "side": "f0cf98", "cliff": "7ad3bd",
		"grass_a": "f58fbd", "grass_b": "f7a9c9", "trunk": "fffaf2", "crown": "ff4f8b", "rock": "8e6bff",
		"sky_top": "6fc8ff", "sky_low": "fff0c9", "ground_low": "fff0c9", "ground": "ffc6dd",
		"sun": "fff6e6", "sun_power": 0.68, "ambient": "ffdcec", "ambient_power": 0.36, "fog": "ffe3ee", "fog_power": 0.0022,
		"body": "35c9c0", "frame": "fff4e0", "burst": "ffe14a",
	},
}
static var id := "classic"
## Игрок уже выбрал тему в этом запуске: повторный заезд начинается сразу.
static var picked := false

static func load_saved() -> void:
	var f := ConfigFile.new()
	if f.load(SAVE) == OK:
		var v: String = str(f.get_value("game", "theme", "classic"))
		if DATA.has(v): id = v

static func pick(v: String) -> void:
	id = v
	picked = true
	var f := ConfigFile.new()
	f.set_value("game", "theme", v)
	f.save(SAVE)

static func col(key: String) -> Color: return Color(DATA[id][key])
static func num(key: String) -> float: return DATA[id][key]
static func wagon() -> bool: return DATA[id].wagon
static func cargo() -> String: return DATA[id].cargo
