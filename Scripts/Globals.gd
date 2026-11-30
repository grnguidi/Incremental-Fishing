extends Node

var money : int
func _process(delta: float) -> void:
	print()
	if FishTank.oldFished.has("Hungry-fish"):	
		print(FishTank.oldFished)
		
