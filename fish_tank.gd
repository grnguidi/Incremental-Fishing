extends Node2D
const HUNGRY = preload("res://Props/hungryFish.tscn")




func _reloadSprites() -> void:
	for i in get_children():
		i.queue_free()
	
	for j in Fishes.yourFished.size():
			var instance = HUNGRY.instantiate()
			#var randPos = Vector2($".".position.x + randi_range(-5, 5), $".".position.y + randi_range(-5, 5))
			#var randPos = Vector2($".".position.x , $".".position.y )
			#instance.position = Vector2(global_position.x + randi_range(5, -5),global_position.y + randi_range(5, -5))
			add_child(instance)
			


func _on_button_pressed() -> void:
	_reloadSprites()# Replace with function body.
