class_name Fish
extends Node2D
# Shared behavior for EVERY fish type: swimming around its home (origin), being dragged
# with the mouse, and moving into an aquarium when dropped inside one.
# Each fish type has its own script that extends Fish (hungry_fish.gd, swordfish.gd)
# and its own scene with its sprite and Inspector values.
@export var spawn_width: float = 200.0   # how far left/right from the tank's center a home can be
@export var spawn_height: float = 100.0  # how far up/down from the tank's center a home can be
@export var swim_range: float = 80.0     # how far left/right it swims when NOT in an aquarium
@export var baseSwim_speed: float = 40.0     # pixels per second
var offHomeSpeed
var swim_speed
@export var bob_height: float = 6.0      # size of the up-and-down wave
@export var bob_speed: float = 3.0       # speed of the up-and-down wave
@export var max_rest: float = 1.0        # longest pause between swims, in seconds
@export var mate_time: float = 2         # seconds between breeding tries
@export var mate_chance: float = 50.0    # % chance to breed on each try (0 to 100)
# The fish's picture, used to flip it and make it glow.
@onready var sprite: Sprite2D = $Sprite2D

var fish_name: String = ""   # set by the fish tank, e.g. "Hungry-fish"
var aquarium: Node2D = null  # the aquarium it lives in; null = not assigned yet
var tank: Node2D = null      # the fish tank it spawned in, if any
var fish_timer : Timer
var origin: Vector2      # home spot
var base_pos: Vector2    # where the fish is, not counting the bob
var target: Vector2      # where it's swimming to right now
var going_out := true    # true = swimming away, false = swimming home
var rest := 0.0
var time := 0.0
var pick := false
var grab_offset := Vector2.ZERO
var offHome := false
var baseMateInterval : float


# Runs once when the fish is added to the game.
func _ready() -> void:
	# Join the "fish" group so other scripts can find every fish.
	add_to_group("fish")
	swim_speed = baseSwim_speed
	offHomeSpeed = swim_speed * 30
	
	# Spawned in the fish tank: home is a random spot in its circle.
	# Spawned anywhere else: home is a random spot nearby.
	if get_parent().has_method("random_point_in_circle"):
		tank = get_parent()
		origin = tank.random_point_in_circle()
	else:
		origin = Vector2(
			randf_range(-spawn_width, spawn_width),
			randf_range(-spawn_height, spawn_height)
		)
		
	# Start at home, at a random point in the bob wave, and pick where to swim first.
	base_pos = origin
	position = origin
	time = randf() * TAU
	_pick_new_target()
	
	fish_timer = Timer.new()                     # make a Timer node
	fish_timer.wait_time = mate_time        # how often it fires
	fish_timer.autostart = true                  # start automatically
	fish_timer.timeout.connect(_on_fish_timer)   # what to run when it fires
	add_child(fish_timer)                        # attach it to this fish
	

func _pick_new_target() -> void:
	# inside an aquarium, stay within its swim area; otherwise use swim_range
	var reach := Vector2(swim_range, 10)
	if aquarium:
		reach = aquarium.swim_area
	
	target = origin + Vector2(randf_range(-reach.x, reach.x), randf_range(-reach.y, reach.y))
	if tank and !aquarium:
		target = tank.clamp_to_circle(target)  # never swim past the border
	
	going_out = true

# Runs every frame: follow the mouse while held, otherwise swim.
func _process(delta: float) -> void:
	time += delta * bob_speed

	# while held, stick to the mouse and skip the swimming
	if pick:
		position = get_parent().get_local_mouse_position() + grab_offset
		return

	# Pausing between swims? Count down the rest time.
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
			
		if base_pos.distance_to(target) > 50:
			offHome = true
			swim_speed = offHomeSpeed
			target = origin
		else:
			offHome = false
			swim_speed = baseSwim_speed
		
		if has_same_type_partner() and aquarium:
			print(fish_name, " has a partner!")
			

	# add the wave bob on top of the swimming
	position = base_pos + Vector2(0, sin(time) * bob_height)

# Glow while the mouse is over the fish.
func _on_area_2d_mouse_entered() -> void:
	sprite.modulate = Color(1.3, 1.3, 1.3)

func _on_area_2d_mouse_exited() -> void:
	sprite.modulate = Color.WHITE

# Clicked on the fish: start holding it.
# grab_offset keeps the spot you grabbed under the mouse.
func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		pick = true
		grab_offset = position - get_parent().get_local_mouse_position()

# Mouse released anywhere while holding the fish: drop it.
func _input(event: InputEvent) -> void:
	if pick and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and !event.pressed:
		pick = false
		_drop()

# Decide where the dropped fish lives now.
func _drop() -> void:
	var new_aquarium := _aquarium_under_fish()
	if new_aquarium and new_aquarium != aquarium and new_aquarium.has_room():
		reparent(new_aquarium)          # move into the aquarium, staying where it is on screen
		aquarium = new_aquarium
		origin = Vector2.ZERO   # home = the aquarium's center
	# swim home from wherever it was dropped
	base_pos = position
	target = origin
	going_out = false
	rest = 0.0

# Returns the aquarium the fish is over, or null if it's over none.
func _aquarium_under_fish() -> Node2D:
	for candidate in get_tree().get_nodes_in_group("aquariums"):
		if candidate.contains_point(global_position):
			return candidate
	return null
	
func has_same_type_partner() -> bool:
	var home := get_parent() as FishContainer
	if home == null:
		return false
	for other in home.get_fish_of_type(fish_name):
		if other != self:  # don't count myself
			return true
	return false

func _on_fish_timer() -> void:
	# only breed inside an aquarium, with a partner, and with luck
	if aquarium and has_same_type_partner() and randf() * 100.0 < mate_chance:
		make_copy()

func make_copy() -> Fish:
	var home := get_parent() as FishContainer
	if home == null or !home.has_room():
		return null

	# a new fish from the same scene as this one
	var copy := load(Fishes.FISHESPOOL[fish_name].scene).instantiate() as Fish
	copy.fish_name = fish_name
	copy.aquarium = aquarium
	home.add_child(copy)

	# _ready() ran inside add_child and picked a random home,
	# so move the copy next to this fish now
	copy.origin = origin
	copy.base_pos = position
	copy.position = position
	copy._pick_new_target()

	# keep the records in sync: one more fish of this type
	Fishes.yourFished[fish_name] = Fishes.yourFished.get(fish_name, 0) + 1
	return copy
