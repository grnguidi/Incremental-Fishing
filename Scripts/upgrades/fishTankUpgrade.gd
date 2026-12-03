class_name TankCapacityUpgrade
extends Upgrade
# Upgrade: the fish tank can hold more fish, so you can fish more before moving fish out.

@export var extra_capacity := 2  # fish added to the tank's limit per purchase


# Finds the fish tank (it joins the "fish_tank" group in fish_tank.gd) and raises its limit.
func apply(tree: SceneTree) -> void:
	var tank := tree.get_first_node_in_group("fish_tank") as FishTank
	tank.max_fish += extra_capacity
