extends Label
# Shows the player's money, e.g. "$42".


func _process(_delta: float) -> void:
	text = "$%d" % Globals.money
