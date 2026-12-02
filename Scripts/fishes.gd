extends Node
# Autoload "Fishes": the fish types and how many of each you own.

# Every fish type: its sell price and the scene to spawn for it.
# To add a new fish: make its scene (a script that extends Fish + a sprite), then add one line here.
# Scenes are stored as paths and loaded with load() when needed: a preload() here would make a
# cyclic reference, because the fish scripts read FISHESPOOL too.
const FISHESPOOL : Dictionary = {
	"Hungry-fish": {"price": 1, "scene": "res://Props/hungryFish.tscn"},
	"Swordfish": {"price": 2, "scene": "res://Props/swordfish.tscn"},
}

# How many fish of each type you own, e.g. {"Hungry-fish": 3}.
# This is the main record: the labels, the fish tank and both kinds of selling read it.
var yourFished : Dictionary = {
	
}

# Emitted by the fish button when a fish is caught.
signal FishAdded
	
