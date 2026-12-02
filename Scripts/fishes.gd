extends Node
# Autoload "Fishes": every fish type, and how many of each the player owns.

# Emitted by the fish button when a fish is caught.
signal fish_caught

# Every fish type: its sell price and its scene.
# To add a new fish: make its scene (a script that extends Fish + a sprite), then add one line here.
# Scenes are stored as paths and loaded with load(): a preload() here would cause a cyclic
# reference, because the fish scripts use this autoload too.
const FISH_TYPES: Dictionary = {
	"Hungry-fish": {"price": 1, "scene": "res://Props/hungryFish.tscn"},
	"Swordfish": {"price": 2, "scene": "res://Props/swordfish.tscn"},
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


func price_of(fish_type: String) -> int:
	return FISH_TYPES[fish_type].price


# The scene for a fish type, ready to instantiate().
func scene_for(fish_type: String) -> PackedScene:
	return load(FISH_TYPES[fish_type].scene) as PackedScene


# A random fish type, for catching. Every type has the same chance.
func random_fish_type() -> String:
	return FISH_TYPES.keys().pick_random()
