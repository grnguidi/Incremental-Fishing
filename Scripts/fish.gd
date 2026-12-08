class_name Fish
extends Node2D
# Shared behavior for EVERY fish type:
#   - swimming around its home spot, with an up-and-down bob
#   - being dragged with the mouse and dropped into an aquarium
#   - breeding with a partner of the same type inside an aquarium
# Each fish type has a script that extends Fish (hungry_fish.gd, swordfish.gd) and a scene
# that sets its sprite and its own values for the @export settings below.

# How many times faster than normal a fish swims when it's far from home (e.g. just dropped).
const RETURN_SPEED_MULTIPLIER := 30.0

# --- Settings: change them per fish type in its scene's Inspector ---
@export var spawn_width: float = 200.0      # how far left/right a home can be (when NOT spawned in the fish tank)
@export var spawn_height: float = 100.0     # how far up/down a home can be (when NOT spawned in the fish tank)
@export var swim_range: float = 80.0        # how far left/right it swims from home in the fish tank
@export var base_swim_speed: float = 40.0   # normal swimming speed, in pixels per second
@export var bob_height: float = 6.0         # size of the up-and-down wave
@export var bob_speed: float = 3.0          # speed of the up-and-down wave
@export var max_rest: float = 1.0           # longest pause between swims, in seconds
@export var breed_interval: float = 2.0     # seconds between breeding tries
@export var breed_chance: float = 50.0      # % chance to breed on each try (0 to 100)
@export var min_price: int
@export var max_price: int

# --- Where the fish lives ---
var fish_type: String = ""        # e.g. "Hungry-fish"; set by whoever spawns the fish
var fish_tank: FishTank = null    # the fish tank it was spawned in, if any
var aquarium: Aquarium = null     # the aquarium it lives in; null while it's in the fish tank

# --- Swimming ---
var home_position: Vector2        # the spot it swims around
var swim_position: Vector2        # where it is, not counting the bob
var swim_target: Vector2          # where it's swimming to right now
var is_heading_out := true        # true = swimming away from home, false = swimming back
var swim_speed: float             # current speed: normal, or faster when returning home
var return_speed: float           # speed used when it's far from home
var rest_time_left := 0.0         # seconds left in the current pause
var bob_time := 0.0               # drives the up-and-down wave

# --- Dragging ---
var is_held := false              # true while the player is dragging this fish
var grab_offset := Vector2.ZERO   # where on the fish the player grabbed it
var is_paused := false  # true while this fish's info popup is open

# --- Breeding ---
var breed_timer: Timer            # created in _ready, so every fish type gets one

# The fish's picture, used to flip it and make it glow.
@onready var sprite: Sprite2D = $Sprite2D

# --- Selling ---
var price : int

# Runs once when the fish is added to the game.
# (A fish type that needs its own _ready() must call super() first, or none of this runs.)
func _ready() -> void:
	_apply_fish_table_row()
	# Join the "fish" group so other scripts can find every fish.
	add_to_group("fish")
	swim_speed = base_swim_speed
	return_speed = base_swim_speed * RETURN_SPEED_MULTIPLIER

	# Pick a home: a random spot inside the fish tank's circle, or a random spot nearby.
	if get_parent() is FishTank:
		fish_tank = get_parent() as FishTank
		home_position = fish_tank.random_point_in_circle()
	else:
		home_position = Vector2(
			randf_range(-spawn_width, spawn_width),
			randf_range(-spawn_height, spawn_height)
		)

	# Start at home, at a random point in the bob wave, and pick where to swim first.
	swim_position = home_position
	position = home_position
	bob_time = randf() * TAU
	_pick_new_swim_target()

	# Every fish gets its own repeating timer for breeding tries.
	breed_timer = Timer.new()
	breed_timer.wait_time = breed_interval
	breed_timer.autostart = true
	breed_timer.timeout.connect(_on_breed_timer_timeout)
	add_child(breed_timer)
	
	price = randi_range(min_price, max_price)


# ---------------------------------------------------------------------------
# Swimming
# ---------------------------------------------------------------------------

# Runs every frame: follow the mouse while held, otherwise rest or swim.
func _process(delta: float) -> void:
	bob_time += delta * bob_speed

	# While held, stick to the mouse and skip the swimming.
	if is_held:
		position = get_parent().get_local_mouse_position() + grab_offset
		return

	if is_paused:
		pass  # its info popup is open: stay in place
	elif rest_time_left > 0:
		rest_time_left -= delta
	else:
		_swim(delta)

	# Add the up-and-down wave on top of the swimming.
	position = swim_position + Vector2(0, sin(bob_time) * bob_height)


# Moves the fish one step toward its target, and picks the next target when it arrives.
func _swim(delta: float) -> void:
	# Far from home (for example right after being dropped)? Rush straight home.
	var too_far_from_home := _swim_reach().length() + 10.0
	if swim_position.distance_to(home_position) > too_far_from_home:
		swim_speed = return_speed
		swim_target = home_position
		is_heading_out = false
	else:
		swim_speed = base_swim_speed

	# Face the direction it's swimming.
	var direction := swim_target.x - swim_position.x
	if abs(direction) > 1:
		sprite.flip_h = direction < 0  # if your fish art faces LEFT, change this to direction > 0

	swim_position = swim_position.move_toward(swim_target, swim_speed * delta)

	# Reached the target: swim back home, or (if already home) pick a new spot. Then rest a bit.
	if swim_position.distance_to(swim_target) < 1:
		if is_heading_out:
			swim_target = home_position
			is_heading_out = false
		else:
			_pick_new_swim_target()
		rest_time_left = randf_range(0.3, max_rest)


# How far this fish may wander from home (x = sideways, y = up/down).
func _swim_reach() -> Vector2:
	if aquarium:
		return aquarium.swim_area
	return Vector2(swim_range, 10)


# Picks a random spot near home to swim to (kept inside the fish tank's circle).
func _pick_new_swim_target() -> void:
	var reach := _swim_reach()
	swim_target = home_position + Vector2(randf_range(-reach.x, reach.x), randf_range(-reach.y, reach.y))
	if fish_tank and !aquarium:
		swim_target = fish_tank.clamp_to_circle(swim_target)  # never swim past the border
	is_heading_out = true


# ---------------------------------------------------------------------------
# Dragging with the mouse (signals from the ClickArea node in each fish scene)
# ---------------------------------------------------------------------------

# Glow while the mouse is over the fish.
func _on_click_area_mouse_entered() -> void:
	sprite.modulate = Color(1.3, 1.3, 1.3)


func _on_click_area_mouse_exited() -> void:
	sprite.modulate = Color.WHITE


# Left-click: start dragging the fish. Right-click: open its info popup.
func _on_click_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if not (event is InputEventMouseButton and event.pressed):
		return

	if event.button_index == MOUSE_BUTTON_LEFT:
		is_held = true
		grab_offset = position - get_parent().get_local_mouse_position()

	elif event.button_index == MOUSE_BUTTON_RIGHT:
		var popup := get_tree().get_first_node_in_group("fish_info_popup")
		if popup:
			popup.show_for(self, get_viewport().get_mouse_position())


# Mouse button released anywhere while holding the fish: drop it.
func _input(event: InputEvent) -> void:
	if is_held and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and !event.pressed:
		is_held = false
		_drop()


# Decides where the dropped fish lives now.
# Dropped on another aquarium with room: move in, and its center becomes the new home.
# Anywhere else: swim back to the current home.
func _drop() -> void:
	var new_aquarium := _aquarium_under_fish()
	if new_aquarium and new_aquarium != aquarium and new_aquarium.has_room():
		reparent(new_aquarium)  # becomes the aquarium's child, staying where it is on screen
		aquarium = new_aquarium
		home_position = Vector2.ZERO  # the aquarium's center
	swim_position = position
	swim_target = home_position
	is_heading_out = false
	rest_time_left = 0.0


# Returns the aquarium the fish is over, or null if it's over none.
func _aquarium_under_fish() -> Aquarium:
	for candidate in get_tree().get_nodes_in_group("aquariums"):
		if candidate.contains_point(global_position):
			return candidate as Aquarium
	return null


# ---------------------------------------------------------------------------
# Breeding
# ---------------------------------------------------------------------------

# True if another fish of the same type lives in the same aquarium or tank.
func has_same_type_partner() -> bool:
	var container := get_parent() as FishContainer
	if container == null:
		return false
	for other in container.get_fish_of_type(fish_type):
		if other != self:  # don't count myself
			return true
	return false


# Runs every breed_interval seconds: breed if in an aquarium, with a partner, and lucky.
func _on_breed_timer_timeout() -> void:
	if aquarium and has_same_type_partner() and randf() * 100.0 < breed_chance:
		make_copy()


# Creates a new fish of the same type next to this one, in the same aquarium or tank.
# Returns the new fish, or null if there's no room.
func make_copy() -> Fish:
	var container := get_parent() as FishContainer
	if container == null or !container.has_room():
		return null

	var copy := Fishes.scene_for(fish_type).instantiate() as Fish
		# A random partner of the same type, never this fish itself.
	var partners := container.get_fish_of_type(fish_type).filter(func(other): return other != self)
	var partner = partners.pick_random()
	copy.fish_type = fish_type
	copy.aquarium = aquarium
	copy.min_price = min(price, partner.price)
	copy.max_price = max(price, partner.price)
	container.add_child(copy)

	# The copy's _ready() ran inside add_child and picked a random home,
	# so move it next to this fish now.
	copy.home_position = home_position
	copy.swim_position = position
	copy.position = position
	copy._pick_new_swim_target()

	# Keep the records in sync: one more fish of this type.
	Fishes.add_fish(fish_type)
	return copy
	
func sell() -> void:
	Globals.money += price
	Fishes.remove_fish(fish_type)
	queue_free()
	
# Takes this fish's settings and sprite from the fish table (Data/fish.csv).
func _apply_fish_table_row() -> void:
	var data: Dictionary = Fishes.fish_types.get(fish_type, {})
	if data.is_empty():
		push_warning("Unknown fish type: " + fish_type)
		return

	base_swim_speed = data.swim_speed
	breed_chance = data.breed_chance
	breed_interval = data.breed_interval
	# Breeding and loading a save set the price range BEFORE the fish is added,
	# so only use the table's range if nobody set one yet.
	if max_price == 0:
		min_price = data.min_price
		max_price = data.max_price

	sprite.texture = load(data.sprite)
	_fit_click_area_to_sprite()


# Makes the click area match the sprite's size, so big and small fish are both easy to click.
func _fit_click_area_to_sprite() -> void:
	var shape := RectangleShape2D.new()  # a new shape per fish, so fish don't share one
	shape.size = sprite.texture.get_size() * sprite.scale * 0.8  # a bit smaller than the picture
	$ClickArea/CollisionShape2D.shape = shape
	
