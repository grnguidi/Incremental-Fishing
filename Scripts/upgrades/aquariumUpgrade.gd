class_name AquariumCapacityUpgrade
extends Upgrade
# Upgrade: every aquarium can hold more fish.

@export var extra_capacity := 2  # fish added to each aquarium's limit per purchase


# Raises the limit of every aquarium that exists right now (they're in the "aquariums" group).
# Note: aquariums bought AFTER this upgrade still start with the normal limit from aquarium.tscn.
func apply(tree: SceneTree) -> void:
	for aquarium in tree.get_nodes_in_group("aquariums"):
		aquarium.max_fish += extra_capacity
