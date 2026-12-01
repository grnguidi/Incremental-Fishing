extends Node2D
@export var spawn_width: float = 200.0   # how far left/right from the tank's center a home can be
@export var spawn_height: float = 100.0  # how far up/down from the tank's center a home can be
@export var swim_range: float = 80.0     # how far left/right it swims when NOT in an aquarium
@export var swim_speed: float = 40.0     # pixels per second
@export var bob_height: float = 6.0      # size of the up-and-down wave
@export var bob_speed: float = 3.0       # speed of the up-and-down wave
@export var max_rest: float = 1.0        # longest pause between swims, in seconds

@onready var sprite: Sprite2D = $Sprite2D

var fish_name: String = ""   # set by the fish tank, e.g. "Hungry-fish"
var aquarium: Node2D = null  # the aquarium it lives in; null = not assigned yet
var tank: Node2D = null      # the fish tank it spawned in, if any

var origin: Vector2      # home spot
var base_pos: Vector2    # where the fish is, not counting the bob
var target: Vector2      # where it's swimming to right now
var going_out := true    # true = swimming away, false = swimming home
var rest := 0.0
var time := 0.0
var pick := false
var grab_offset := Vector2.ZERO

func _ready() -> void:
	add_to_group("fish")
	
	if get_parent().has_method("random_point_in_circle"):
		tank = get_parent()
		origin = tank.random_point_in_circle()
	else:
		origin = Vector2(
			randf_range(-spawn_width, spawn_width),
			randf_range(-spawn_height, spawn_height)
		)
		
	base_pos = origin
	position = origin
	time = randf() * TAU
	_pick_new_target()

func _pick_new_target() -> void:
	# inside an aquarium, stay within its swim area; otherwise use swim_range
	var reach := Vector2(swim_range, 10)
	if aquarium:
		reach = aquarium.swim_area
	
	target = origin + Vector2(randf_range(-reach.x, reach.x), randf_range(-reach.y, reach.y))
	if tank and !aquarium:
		target = tank.clamp_to_circle(target)  # never swim past the border
	
	going_out = true

func _process(delta: float) -> void:
	time += delta * bob_speed

	# while held, stick to the mouse and skip the swimming
	if pick:
		position = get_parent().get_local_mouse_position() + grab_offset
		return

	if rest > 0:
		rest -= delta
	else:
		# face the direction it's swimming
		var dir := target.x - base_pos.x
		if abs(dir) > 1:
			sprite.flip_h = dir < 0  # if your fish art faces LEFT, change this to dir > 0

		base_pos = base_pos.move_toward(target, swim_speed * delta)

		# reached the target?
		if base_pos.distance_to(target) < 1:
			if going_out:
				target = origin       # now swim back home
				going_out = false
			else:
				_pick_new_target()    # home again, so pick a new spot
			rest = randf_range(0.3, max_rest)

	# add the wave bob on top of the swimming
	position = base_pos + Vector2(0, sin(time) * bob_height)

func _on_area_2d_mouse_entered() -> void:
	sprite.modulate = Color(1.3, 1.3, 1.3)

func _on_area_2d_mouse_exited() -> void:
	sprite.modulate = Color.WHITE

func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		pick = true
		grab_offset = position - get_parent().get_local_mouse_position()

func _input(event: InputEvent) -> void:
	if pick and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and !event.pressed:
		pick = false
		_drop()

func _drop() -> void:
	var tank := _aquarium_under_fish()
	if tank and tank != aquarium:
		reparent(tank)          # move into the aquarium, staying where it is on screen
		aquarium = tank
		origin = Vector2.ZERO   # home = the aquarium's center
	# swim home from wherever it was dropped
	base_pos = position
	target = origin
	going_out = false
	rest = 0.0

func _aquarium_under_fish() -> Node2D:
	for tank in get_tree().get_nodes_in_group("aquariums"):
		if tank.contains_point(global_position):
			return tank
	return null
