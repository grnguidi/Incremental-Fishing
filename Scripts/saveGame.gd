extends Node
# Autoload "SaveGame": saves the game to a file and loads it back.
#
# What's saved: money, upgrade levels, each fish tank/aquarium's fish limit, which aquarium
# slots have an aquarium, and every fish (its type, price, price range, where it lives).
# Fishes.owned_fish is NOT saved: it's rebuilt from the saved fish, so the two can never disagree.
# Upgrades are NOT re-applied on load: their results (limits, aquariums) are saved directly.

const SAVE_PATH := "user://savegame.json"  # user:// is a folder Godot keeps for each player
const SAVE_VERSION := 1                     # raise this if you change the save format
const AUTOSAVE_SECONDS := 30.0
const AQUARIUM_SCENE_PATH := "res://Props/aquarium.tscn"


func _ready() -> void:
	# Autosave every AUTOSAVE_SECONDS.
	var timer := Timer.new()
	timer.wait_time = AUTOSAVE_SECONDS
	timer.autostart = true
	timer.timeout.connect(save_game)
	add_child(timer)


# Also save when the player closes the window.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()


# ---------------------------------------------------------------------------
# Saving
# ---------------------------------------------------------------------------

func save_game() -> void:
	var main := get_tree().current_scene
	if main == null:
		return

	var data := {
		"version": SAVE_VERSION,
		"money": Globals.money,
		"upgrade_levels": Upgrades.levels,
		"containers": _save_containers(main),
		"fish": _save_fish(main),
	}

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not save the game: error %d" % FileAccess.get_open_error())
		return
	file.store_string(JSON.stringify(data, "\t"))  # "\t" indents it, so the file is readable


# Every fish tank and aquarium: where it is in the main scene, and its fish limit.
func _save_containers(main: Node) -> Array:
	var result := []
	for container in _all_containers():
		result.append({
			"path": str(main.get_path_to(container)),  # e.g. "FishTank" or "aquarium_slots2/Aquarium"
			"max_fish": container.max_fish,
		})
	return result


# Every fish: its type, its prices, which container it's in and its home spot.
func _save_fish(main: Node) -> Array:
	var result := []
	for fish in get_tree().get_nodes_in_group("fish"):
		if fish.is_queued_for_deletion():
			continue  # just sold
		result.append({
			"type": fish.fish_type,
			"container": str(main.get_path_to(fish.get_parent())),
			"price": fish.price,
			"min_price": fish.min_price,
			"max_price": fish.max_price,
			"home": [fish.home_position.x, fish.home_position.y],  # JSON has no Vector2
		})
	return result


func _all_containers() -> Array:
	var result := get_tree().get_nodes_in_group("fish_tank")
	result.append_array(get_tree().get_nodes_in_group("aquariums"))
	return result


# ---------------------------------------------------------------------------
# Loading (called by the main scene once it's ready, see control.gd)
# ---------------------------------------------------------------------------

func load_game() -> void:
	if !FileAccess.file_exists(SAVE_PATH):
		return  # first time playing: nothing to load

	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(data) != TYPE_DICTIONARY:
		push_error("The save file is damaged, so a new game was started.")
		return

	var main := get_tree().current_scene

	# JSON stores every number as a decimal, so whole numbers go back through int().
	Globals.money = int(data.get("money", 0))

	Upgrades.levels.clear()
	var levels: Dictionary = data.get("upgrade_levels", {})
	for upgrade_path in levels:
		Upgrades.levels[upgrade_path] = int(levels[upgrade_path])

	# Containers first, so the fish have somewhere to go.
	for saved in data.get("containers", []):
		var container := _find_or_create_container(main, saved.path)
		if container:
			container.max_fish = int(saved.max_fish)

	Fishes.owned_fish.clear()
	for saved in data.get("fish", []):
		_load_fish(main, saved)


# Finds a fish tank or aquarium by its saved path. An aquarium that was bought into a slot
# doesn't exist yet when the game starts, so it's created in that slot.
func _find_or_create_container(main: Node, path: String) -> FishContainer:
	var existing := main.get_node_or_null(path)
	if existing:
		return existing as FishContainer

	var slot := main.get_node_or_null(path.get_base_dir())  # "aquarium_slots2/Aquarium" -> "aquarium_slots2"
	if slot and slot.is_in_group("aquarium_slots") and slot.get_child_count() == 0:
		var aquarium := (load(AQUARIUM_SCENE_PATH) as PackedScene).instantiate()
		slot.add_child(aquarium)
		return aquarium as FishContainer
	return null  # the scene changed since this save; skip it


# Recreates one saved fish in its container.
func _load_fish(main: Node, saved: Dictionary) -> void:
	var fish_type: String = saved.type
	if !Fishes.FISH_TYPES.has(fish_type):
		return  # a fish type that was removed from the game
	var container := main.get_node_or_null(saved.container) as FishContainer
	if container == null:
		return

	var fish := Fishes.scene_for(fish_type).instantiate() as Fish
	fish.fish_type = fish_type
	fish.aquarium = container as Aquarium  # null when the container is the fish tank
	fish.min_price = int(saved.min_price)
	fish.max_price = int(saved.max_price)
	container.add_child(fish)

	# The fish's _ready() ran inside add_child and rolled a new price and home,
	# so put the saved ones back.
	fish.price = int(saved.price)
	fish.home_position = Vector2(saved.home[0], saved.home[1])
	fish.swim_position = fish.home_position
	fish.position = fish.home_position
	fish._pick_new_swim_target()

	Fishes.add_fish(fish_type)  # rebuild the records from the fish that actually exist


# ---------------------------------------------------------------------------
# Starting over (handy while testing)
# ---------------------------------------------------------------------------

# Deletes the save and restarts the scene, so the next run is a new game.
func new_game() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	Globals.money = 0
	Upgrades.levels.clear()
	Fishes.owned_fish.clear()
	get_tree().reload_current_scene()
