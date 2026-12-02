extends Node
# Autoload "Globals": values shared across the whole game.

# The player's money.
var money : int
# How many fish fit in the fish tank.
var fishTankSize : int = 5
# How many fish are in the fish tank right now (updated by tank_counter.gd).
var fishInTank : int = 0

# Unused for now.
func _process(delta: float) -> void:
	pass
		
