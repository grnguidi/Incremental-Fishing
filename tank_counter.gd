extends Label
# The "5 / 5" label under the fish tank: counts the fish still in the tank (not in an aquarium).

func _process(delta: float) -> void:
	# Count the fish that are direct children of FishTank.
	# Fish moved into an aquarium become the aquarium's children, so they free up space.
	var count := 0
	for child in get_parent().get_children():  # the parent is FishTank
		if child.is_in_group("fish") and !child.is_queued_for_deletion():
			count += 1
	
	Globals.fishInTank = count
	# Show it as "count / size".
	text = str(count, " / ", Globals.fishTankSize)
