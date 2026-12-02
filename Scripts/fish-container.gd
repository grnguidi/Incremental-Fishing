class_name FishContainer
extends Node2D
# Anything that holds fish and has a fish limit: the fish tank (fish_tank.gd) and the
# aquariums (aquarium.gd) both extend this class.
# A container's fish are its children in the "fish" group.

@export var max_fish := 5  # the limit; set it per tank/aquarium in the Inspector


# The fish living here right now.
func get_fish() -> Array:
	var result := []
	for child in get_children():
		if child.is_in_group("fish") and !child.is_queued_for_deletion():
			result.append(child)
	return result


# The fish of one type living here, e.g. get_fish_of_type("Swordfish").
func get_fish_of_type(type: String) -> Array:
	var result := []
	for fish in get_fish():
		if fish.fish_type == type:
			result.append(fish)
	return result


func fish_count() -> int:
	return get_fish().size()


func has_room() -> bool:
	return fish_count() < max_fish
