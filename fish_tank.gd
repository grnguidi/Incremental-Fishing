extends Node2D
const HUNGRY = preload("res://Props/hungryFish.tscn")
var butt
var oldFished : Dictionary = {}

func _ready() -> void:
	oldFished = Fishes.yourFished

func _reloadSprites() -> void:
	if Fishes.yourFished.size() == 0:
		for i in get_children():
			i.queue_free()
	if oldFished.has("Hungry-fish"):
		for j in Fishes.yourFished["Hungry-fish"] - oldFished["Hungry-fish"] :
				var instance = HUNGRY.instantiate()
				add_child(instance)
				oldFished = Fishes.yourFished
	

func _on_button_pressed() -> void:
	butt = true
	
func _on_timer_timeout() -> void:
	if butt:
		butt = false
		_reloadSprites()
