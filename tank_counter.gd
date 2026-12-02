extends Label
# Shows "fish / limit" for the FishContainer this label is a child of.
# Used by the fish tank and by every aquarium.

@onready var container := get_parent() as FishContainer


func _process(_delta: float) -> void:
	text = "%d / %d" % [container.fish_count(), container.max_fish]
