extends Label

func _process(delta: float) -> void:
	var count := 0
	for child in get_parent().get_children():  # the parent is FishTank
		if child.is_in_group("fish") and !child.is_queued_for_deletion():
			count += 1
			Globals.fishInTank = count
	text = str(count, " / ", Globals.fishTankSize)
