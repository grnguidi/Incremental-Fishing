class_name FishTank
extends FishContainer
# The fish tank: newly caught fish appear here, inside its circle, and can't swim past it.
# Its fish limit (max_fish, from FishContainer) is set in the Inspector.

@export var edge_margin := 30.0  # keep fish this far inside the border (about half a fish)

# The circle shape in the scene that marks where fish can swim.
@onready var swim_circle: CollisionShape2D = $SwimArea/CollisionShape2D


func _ready() -> void:
	# Join the "fish_tank" group so upgrades can find the tank (see fishTankUpgrade.gd).
	add_to_group("fish_tank")
	# When fish overlap, only the one on top gets grabbed by a click.
	get_viewport().physics_object_picking_sort = true
	get_viewport().physics_object_picking_first_only = true


# ---------------------------------------------------------------------------
# Circle helpers (used by the fish to stay inside)
# ---------------------------------------------------------------------------

# The circle's center, in the fish tank's own coordinates.
func _circle_center() -> Vector2:
	return to_local(swim_circle.global_position)  # still right if you move the circle


# The circle's radius minus the margin, so fish don't poke over the edge.
func _usable_radius() -> float:
	return swim_circle.shape.radius - edge_margin


# A random spot inside the circle, for a new fish's home.
func random_point_in_circle() -> Vector2:
	var distance := _usable_radius() * sqrt(randf())  # sqrt spreads fish evenly, not bunched in the middle
	return _circle_center() + Vector2.from_angle(randf() * TAU) * distance


# If a point is outside the circle, pulls it back to the edge.
func clamp_to_circle(point: Vector2) -> Vector2:
	var from_center := point - _circle_center()
	return _circle_center() + from_center.limit_length(_usable_radius())


# ---------------------------------------------------------------------------
# Spawning and removing fish
# ---------------------------------------------------------------------------

# Connected to the fish button's FishingTimer: when fishing ends, show the new fish.
func _on_fishing_timer_timeout() -> void:
	spawn_missing_fish()


# Spawns a fish node for every fish in Fishes.owned_fish that doesn't have one yet.
func spawn_missing_fish() -> void:
	for fish_type in Fishes.owned_fish:
		var missing: int = Fishes.owned_fish[fish_type] - _count_fish_everywhere(fish_type)
		for _i in missing:
			var fish := Fishes.scene_for(fish_type).instantiate() as Fish
			fish.fish_type = fish_type
			add_child(fish)  # the fish's _ready() then picks a home inside the circle


# Removes every fish node in the game, in the tank and in every aquarium.
func remove_all_fish() -> void:
	for fish in get_tree().get_nodes_in_group("fish"):
		fish.queue_free()


# How many fish of this type exist anywhere in the game.
func _count_fish_everywhere(fish_type: String) -> int:
	var count := 0
	for fish in get_tree().get_nodes_in_group("fish"):
		if fish.fish_type == fish_type and !fish.is_queued_for_deletion():
			count += 1
	return count
