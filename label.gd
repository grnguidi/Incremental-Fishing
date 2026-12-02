extends Label
# Shows the player's money.


func _process(_delta: float) -> void:
	text = str(Globals.money)
