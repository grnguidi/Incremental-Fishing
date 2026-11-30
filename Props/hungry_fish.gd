extends Node2D
var spawnpointx
var spawnpointy


func _ready() -> void:
	spawnpointx = global_position.x
	spawnpointy = global_position.y
	
	

func _process(delta: float) -> void:
	if (global_position.x - spawnpointx) < 20 && (global_position.y - spawnpointy) < 20:
		global_position.x += randi_range(-1, 1)
		global_position.y += randi_range(-1, 1)
	
