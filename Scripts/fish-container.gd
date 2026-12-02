class_name FishContainer
extends Node2D
# Anything that holds fish (the fish tank, aquariums) and has a fish limit.

@export var max_fish := 5  # set it per tank/aquarium in the Inspector

# The fish living here right now (they're its children in the "fish" group).
func get_fish() -> Array:
	var result := []
	for child in get_children():
		if child.is_in_group("fish") and !child.is_queued_for_deletion():
			result.append(child)
	return result

func fish_count() -> int:
	return get_fish().size()

func has_room() -> bool:
	return fish_count() < max_fish
	
func get_fish_of_type(type: String) -> Array:
	var result := []
	for fish in get_fish():
		if fish.fish_name == type:
			result.append(fish)
	return result
