extends Label
# Lists how many fish of each type the player owns, one per line, e.g. "Hungry-fish: 3".


func _process(_delta: float) -> void:
	if Fishes.owned_fish.is_empty():
		text = "empty tank!"
		return

	var lines := PackedStringArray()
	for fish_type in Fishes.owned_fish:
		lines.append("%s: %d" % [Fishes.display_name(fish_type), Fishes.owned_fish[fish_type]])
	text = "\n".join(lines)
