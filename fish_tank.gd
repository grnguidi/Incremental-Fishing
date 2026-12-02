extends FishContainer
# The fish tank: spawns caught fish inside its circle and keeps them from swimming out.
@export var edge_margin := 30.0  # keep fish this far from the border (about half a fish)
# NOTE: only used by _process and _on_button_pressed below, which don't count correctly
# (see the notes there).
var count:= 0
# The circle shape in the scene that marks where fish can swim.
@onready var circle: CollisionShape2D = $Area2D2/CollisionShape2D


# The circle's center, in the fish tank's own coordinates.
func _circle_center() -> Vector2:
	return to_local(circle.global_position)  # works even if you move the circle

# The circle's radius minus the margin, so fish don't poke over the edge.
func _usable_radius() -> float:
	return circle.shape.radius - edge_margin

# a random spot inside the circle, for a new fish's home
func random_point_in_circle() -> Vector2:
	var distance := _usable_radius() * sqrt(randf())  # sqrt spreads fish evenly, not bunched in the middle
	return _circle_center() + Vector2.from_angle(randf() * TAU) * distance

# if a point is outside the circle, pull it back to the edge
func clamp_to_circle(point: Vector2) -> Vector2:
	var from_center := point - _circle_center()
	return _circle_center() + from_center.limit_length(_usable_radius())
# (Which scene to spawn for each fish type now lives in Fishes.FISHESPOOL, in Scripts/fishes.gd.)

# true while the fish button's timer is running after a click.
var butt := false

func _ready() -> void:
	# when fish overlap, only the top one gets grabbed
	get_viewport().physics_object_picking_sort = true
	get_viewport().physics_object_picking_first_only = true

# how many fish of this type are already in the game, in ANY aquarium
func _count_drawn(fish_name: String) -> int:
	var count := 0
	for fish in get_tree().get_nodes_in_group("fish"):
		if fish.fish_name == fish_name and !fish.is_queued_for_deletion():
			count += 1
	return count

# Called when the fishing timer ends: makes the fish sprites match Fishes.yourFished.
func _reloadSprites() -> void:
	# everything was sold: remove every fish, wherever it is
	if Fishes.yourFished.is_empty():
		for fish in get_tree().get_nodes_in_group("fish"):
			fish.queue_free()
		return

	# spawn only the fish that aren't drawn yet
	for fishName in Fishes.yourFished:
		var newCount = Fishes.yourFished[fishName] - _count_drawn(fishName)
		for j in newCount:
			# Create a new fish, tell it its type, and add it to the tank
			# (its _ready then picks a home inside the circle).
			var instance = load(Fishes.FISHESPOOL[fishName].scene).instantiate()
			instance.fish_name = fishName
			add_child(instance)

# Connected to the fish button's pressed signal.
func _on_button_pressed() -> void:
	# NOTE: count never finds any fish (see _process), so this check is always true.
	# The fish button already checks the limit, so this can be just: butt = true
	if count <= Globals.fishTankSize:
		butt = true

# Connected to the fish button's Timer: when it ends, spawn the new fish.
func _on_timer_timeout() -> void:
	if butt:
		butt = false
		_reloadSprites()
		
# NOTE: this doesn't work and can be deleted. get_parent() is Main, not the fish tank,
# so it never finds any fish, and count is never reset to 0.
# tank_counter.gd already counts the fish in the tank.
func _process(delta: float) -> void:

	for child in get_parent().get_children():  # the parent is FishTank
		if child.is_in_group("fish") and !child.is_queued_for_deletion():
			count += 1
