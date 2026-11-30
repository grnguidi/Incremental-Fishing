extends Node2D

# which scene to spawn for each fish name
const FISH_SCENES : Dictionary = {
	"Hungry-fish": preload("res://Props/hungryFish.tscn"),
	"Swordfish": preload("res://Props/hungryFish.tscn"),  # placeholder until you make a swordfish scene
}

var butt := false
var oldFished : Dictionary = {}

func _ready() -> void:
	oldFished = Fishes.yourFished.duplicate()  # a real copy, not the same dictionary

func _reloadSprites() -> void:
	# everything was sold: clear the tank and reset the memory
	if Fishes.yourFished.is_empty():
		for i in get_children():
			i.queue_free()
		oldFished.clear()
		return

	# spawn only the difference for each fish type
	for fishName in Fishes.yourFished:
		var newCount = Fishes.yourFished[fishName] - oldFished.get(fishName, 0)
		for j in newCount:
			var instance = FISH_SCENES[fishName].instantiate()
			add_child(instance)

	# remember what's drawn now, once, after the loop
	oldFished = Fishes.yourFished.duplicate()

func _on_button_pressed() -> void:
	butt = true

func _on_timer_timeout() -> void:
	if butt:
		butt = false
		_reloadSprites()
