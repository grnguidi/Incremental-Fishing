extends FishContainer
# One aquarium. Fish dropped inside it live here, and its Sell button sells only its fish.

@export var drop_area := Vector2(60, 45)  # half width/height of the area that counts as "inside"
@export var swim_area := Vector2(35, 20)  # how far from the center its fish wander
@export var show_areas := false           # turn on to see both areas while you tune them
@export var aquariumMax := 4			  # Maximum fish in the aquarium
# Register as an aquarium (so fish can find it), hook up its Sell button, and draw the debug areas.
func _ready() -> void:
	add_to_group("aquariums")
	$SellButton.pressed.connect(sell_fish)
	queue_redraw()
	max_fish = aquariumMax

# is this point (in screen coordinates) inside the aquarium?
func contains_point(global_point: Vector2) -> bool:
	# Convert to the aquarium's own coordinates, where (0, 0) is its center.
	var p := to_local(global_point)
	return abs(p.x) <= drop_area.x and abs(p.y) <= drop_area.y

# sell only the fish living in this aquarium
func sell_fish() -> void:
	for fish in get_children():
		if !fish.is_in_group("fish"):
			continue  # skip the glass, water and button
		var fish_name: String = fish.fish_name
		# Add the fish's price, take it off the records, and remove the fish.
		Globals.money += Fishes.FISHESPOOL[fish_name].price
		Fishes.yourFished[fish_name] -= 1
		if Fishes.yourFished[fish_name] <= 0:
			Fishes.yourFished.erase(fish_name)
		fish.queue_free()

# Draws the red and green areas when show_areas is on (for tuning).
func _draw() -> void:
	if show_areas:
		draw_rect(Rect2(-drop_area, drop_area * 2), Color(1, 0, 0, 0.3))  # red = drop area
		draw_rect(Rect2(-swim_area, swim_area * 2), Color(0, 1, 0, 0.3))  # green = swim area
