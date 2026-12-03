extends Node
# Autoload "Fishes": every fish type, and how many of each the player owns.
enum Rarity { COMMON, UNCOMMON, RARE, LEGENDARY }
const RARITY_WEIGHTS := {
	Rarity.COMMON: 70,
	Rarity.UNCOMMON: 22,
	Rarity.RARE: 7,
	Rarity.LEGENDARY: 1,
}
# Emitted by the fish button when a fish is caught.
signal fish_caught

# Every fish type: its sell price and its scene.
# To add a new fish: make its scene (a script that extends Fish + a sprite), then add one line here.
# Scenes are stored as paths and loaded with load(): a preload() here would cause a cyclic
# reference, because the fish scripts use this autoload too.
const FISH_TYPES: Dictionary = {
	"Hungry-fish": {"scene": "res://Props/hungryFish.tscn", "rarity" : Rarity.COMMON },
	"Swordfish": {"scene": "res://Props/swordfish.tscn", "rarity" : Rarity.UNCOMMON},
}

# How many fish of each type the player owns, e.g. {"Hungry-fish": 3}.
# The labels, the fish tank and selling all read this. Every fish node in the game must be
# counted here, so change it with add_fish() / remove_fish() whenever a fish appears or goes.
var owned_fish: Dictionary = {}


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
	return load(FISH_TYPES[fish_type].scene) as PackedScene


# A random fish type: first roll a rarity tier, then pick any fish of that tier.
func random_fish_type() -> String:
	# Only tiers that have at least one fish can be rolled.
	var tier_weights := {}
	for fish_type in FISH_TYPES:
		var rarity = FISH_TYPES[fish_type].rarity
		tier_weights[rarity] = RARITY_WEIGHTS[rarity]

	var rarity = _weighted_pick(tier_weights)
	var fish_of_that_rarity := FISH_TYPES.keys().filter(
		func(fish_type): return FISH_TYPES[fish_type].rarity == rarity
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
