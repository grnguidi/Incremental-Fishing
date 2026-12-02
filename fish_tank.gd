extends Node2D
@export var edge_margin := 30.0  # keep fish this far from the border (about half a fish)
var count:= 0
@onready var circle: CollisionShape2D = $Area2D2/CollisionShape2D


func _circle_center() -> Vector2:
	return to_local(circle.global_position)  # works even if you move the circle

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
# which scene to spawn for each fish name
const FISH_SCENES : Dictionary = {
	"Hungry-fish": preload("res://Props/hungryFish.tscn"),
	"Swordfish": preload("res://Props/hungryFish.tscn"),  # placeholder until you make a swordfish scene
}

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
			var instance = FISH_SCENES[fishName].instantiate()
			instance.fish_name = fishName
			add_child(instance)

func _on_button_pressed() -> void:
	if count <= Globals.fishTankSize:
		butt = true

func _on_timer_timeout() -> void:
	if butt:
		butt = false
		_reloadSprites()
		
func _process(delta: float) -> void:

	for child in get_parent().get_children():  # the parent is FishTank
		if child.is_in_group("fish") and !child.is_queued_for_deletion():
			count += 1
