extends Control
# Script on the root "Main" node: loads the saved game once the whole scene is ready.


# A parent's _ready() runs after all its children's, so by now the fish tank,
# the aquariums and the slots all exist.
func _ready() -> void:
	SaveGame.load_game()
