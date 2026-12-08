extends Node
# Autoload "Fishes": every fish type, and how many of each the player owns.
enum Rarity { COMMON, UNCOMMON, RARE, LEGENDARY }
# How often each rarity tier is rolled when you catch a fish.
const RARITY_WEIGHTS := {
	Rarity.COMMON: 70,
	Rarity.UNCOMMON: 22,
	Rarity.RARE: 7,
	Rarity.LEGENDARY: 1,
}

# Emitted by the fish button when a fish is caught.
signal fish_caught
const FISH_TABLE_PATH := "res://Data/fish.csv"
const SPRITE_FOLDER := "res://Sprites/Fish/"
const GENERIC_FISH_SCENE := "res://Props/fish.tscn"

# The words used in the table's "rarity" column, and the tier each one means.
const RARITY_NAMES := {
	"common": Rarity.COMMON,
	"uncommon": Rarity.UNCOMMON,
	"rare": Rarity.RARE,
	"legendary": Rarity.LEGENDARY,
}

# Every fish type, built from Data/fish.csv when the game starts.
# To add a fish: draw Sprites/Fish/<id>.png and add a row to the table. No code needed.
var fish_types: Dictionary = {}
# How many fish of each type the player owns, e.g. {"Hungry-fish": 3}.
# The labels, the fish tank and selling all read this. Every fish node in the game must be
# counted here, so change it with add_fish() / remove_fish() whenever a fish appears or goes.
var owned_fish: Dictionary = {}

func _ready() -> void:
	_load_fish_table()


# Reads Data/fish.csv: the first line has the column names, every other line is one fish.
func _load_fish_table() -> void:
	var file := FileAccess.open(FISH_TABLE_PATH, FileAccess.READ)
	if file == null:
		push_error("Can't open the fish table at " + FISH_TABLE_PATH)
		return

	var headers := file.get_csv_line()
	while !file.eof_reached():
		var values := file.get_csv_line()
		if values.size() < headers.size():
			continue  # skip empty lines
		var row := {}
		for i in headers.size():
			# strip_edges() removes spaces and the hidden \r that Windows adds at line ends
			row[headers[i].strip_edges()] = values[i].strip_edges()
		_add_fish_type(row)


# Turns one row of text into a fish type with real numbers.
func _add_fish_type(row: Dictionary) -> void:
	var id: String = row["id"]
	var sprite_path := SPRITE_FOLDER + id + ".png"
	if !ResourceLoader.exists(sprite_path):
		push_warning("Fish '%s' has no sprite at %s" % [id, sprite_path])

	fish_types[id] = {
		"name": row["name"],
		"rarity": RARITY_NAMES.get(row["rarity"].to_lower(), Rarity.COMMON),
		"min_price": row["min_price"].to_int(),
		"max_price": row["max_price"].to_int(),
		"swim_speed": row["swim_speed"].to_float(),
		"breed_chance": row["breed_chance"].to_float(),
		"breed_interval": row["breed_interval"].to_float(),
		"sprite": sprite_path,
		# an optional "scene" column lets a special fish use its own scene
		"scene": row.get("scene", "") if row.get("scene", "") != "" else GENERIC_FISH_SCENE,
	}


# The fish's display name from the table, e.g. "Elephant shark".
func display_name(fish_type: String) -> String:
	return fish_types.get(fish_type, {}).get("name", fish_type)
	
# One more fish of this type (or more, with amount).
func add_fish(fish_type: String, amount := 1) -> void:
	owned_fish[fish_type] = owned_fish.get(fish_type, 0) + amount


# One fewer fish of this type; the type disappears from the list at zero.
func remove_fish(fish_type: String, amount := 1) -> void:
	owned_fish[fish_type] = owned_fish.get(fish_type, 0) - amount
	if owned_fish[fish_type] <= 0:
		owned_fish.erase(fish_type)

# The scene for a fish type, ready to instantiate().
func scene_for(fish_type: String) -> PackedScene:
	return load(fish_types[fish_type].scene) as PackedScene


# A random fish type: first roll a rarity tier, then pick any fish of that tier.
func random_fish_type() -> String:
	# Only tiers that have at least one fish can be rolled.
	var tier_weights := {}
	for fish_type in fish_types:
		var rarity = fish_types[fish_type].rarity
		tier_weights[rarity] = RARITY_WEIGHTS[rarity]

	var rarity = _weighted_pick(tier_weights)
	var fish_of_that_rarity := fish_types.keys().filter(
		func(fish_type): return fish_types[fish_type].rarity == rarity
	)
	return fish_of_that_rarity.pick_random()


# Picks a key from {key: weight}; bigger weights come up more often.
func _weighted_pick(weights: Dictionary) -> Variant:
	var total := 0.0
	for key in weights:
		total += weights[key]
	var roll := randf() * total
	for key in weights:
		roll -= weights[key]
		if roll < 0:
			return key
	return weights.keys().back()  # only reached by rounding errors
