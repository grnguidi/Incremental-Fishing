extends PopupPanel
# Small window shown when you right-click a fish: its name, its price and a Sell button.
# Clicking anywhere outside it closes it (PopupPanel does that by itself).

@onready var name_label: Label = $VBoxContainer/NameLabel
@onready var price_label: Label = $VBoxContainer/PriceLabel
@onready var sell_button: Button = $VBoxContainer/SellButton

var fish: Fish = null  # the fish this popup is showing


func _ready() -> void:
	add_to_group("fish_info_popup")  # so any fish can find this popup
	sell_button.pressed.connect(_on_sell_pressed)
	popup_hide.connect(_release_fish)  # however the popup closes, let the fish swim again


# Opens the popup at screen_position with this fish's info.
func show_for(new_fish: Fish, screen_position: Vector2) -> void:
	_release_fish()  # if another fish was being shown, let it go first

	fish = new_fish
	fish.is_paused = true
	fish.tree_exiting.connect(hide)  # if this fish is sold some other way, close the popup

	name_label.text = fish.fish_type.replace("-", " ")
	price_label.text = "Price: $%d" % fish.price

	position = Vector2i(screen_position)  # open where the mouse is
	reset_size()                          # shrink to fit the text
	popup()


func _on_sell_pressed() -> void:
	if is_instance_valid(fish):
		fish.sell()
	hide()
	
# Un-pauses the fish being shown and stops watching it.
func _release_fish() -> void:
	if is_instance_valid(fish):
		fish.is_paused = false
		if fish.tree_exiting.is_connected(hide):
			fish.tree_exiting.disconnect(hide)
	fish = null
