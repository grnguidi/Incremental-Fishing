class_name Aquarium
extends FishContainer
# One aquarium. Fish dropped inside it live here and can breed, and its Sell button
# sells only the fish inside it. Its fish limit (max_fish) is set in aquarium.tscn.

@export var drop_area := Vector2(60, 45)  # half width/height of the area that counts as "inside"
@export var swim_area := Vector2(35, 20)  # how far from the center its fish wander
@export var show_areas := false           # turn on to see both areas while you tune them


# Register as an aquarium (so fish can find it), hook up its Sell button, and draw the debug areas.
func _ready() -> void:
	add_to_group("aquariums")
	$SellButton.pressed.connect(sell_fish)
	queue_redraw()


# Is this point (in screen coordinates) inside the aquarium?
func contains_point(global_point: Vector2) -> bool:
	var point := to_local(global_point)  # the aquarium's own coordinates: (0, 0) is its center
	return abs(point.x) <= drop_area.x and abs(point.y) <= drop_area.y


# Sells only the fish living in this aquarium.
func sell_fish() -> void:
	for fish in get_fish():
		Globals.money += Fishes.price_of(fish.fish_type)
		Fishes.remove_fish(fish.fish_type)
		fish.queue_free()


# Draws the red and green areas when show_areas is on (for tuning).
func _draw() -> void:
	if show_areas:
		draw_rect(Rect2(-drop_area, drop_area * 2), Color(1, 0, 0, 0.3))  # red = drop area
		draw_rect(Rect2(-swim_area, swim_area * 2), Color(0, 1, 0, 0.3))  # green = swim area
