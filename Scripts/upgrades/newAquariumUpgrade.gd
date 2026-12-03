class_name NewAquariumUpgrade
extends Upgrade
# Upgrade: buys a new aquarium. It appears at the next empty slot: a node in the
# "aquarium_slots" group in the main scene. Set max_level to the number of slots.

const AQUARIUM_SCENE := preload("res://Props/aquarium.tscn")


# Puts a new aquarium in the first empty slot (the slot's position becomes the aquarium's center).
func apply(tree: SceneTree) -> void:
	for slot in tree.get_nodes_in_group("aquarium_slots"):
		if slot.get_child_count() == 0:
			slot.add_child(AQUARIUM_SCENE.instantiate())
			return
