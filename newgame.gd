extends Button
# Testing helper: deletes the save and restarts with an empty game.

func _pressed() -> void:
	SaveGame.new_game()
