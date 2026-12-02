extends Label
# Shows your current money.


# Show the money as soon as the game starts...
func _ready() -> void:
	text = str(Globals.money)

# ...and keep it updated every frame.
func _process(delta: float) -> void:
	text = str(Globals.money)
