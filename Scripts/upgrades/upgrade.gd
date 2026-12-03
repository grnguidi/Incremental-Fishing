class_name Upgrade
extends Resource
# One upgrade the player can buy. This is DATA (a Resource), not a node:
# each upgrade is a .tres file made from a script that extends Upgrade,
# and its name, price and limit are edited in the Inspector.
# Buying is handled by the Upgrades autoload (upgradeManager.gd), and the button
# that shows it is upgradeButton.gd.

@export var display_name := "Upgrade"    # shown on the button
@export_multiline var description := ""  # shown as the button's tooltip
@export var base_cost := 10              # price of the first purchase
@export var cost_multiplier := 1.5       # each purchase costs this many times more than the last
@export var max_level := 1               # how many times it can be bought (0 = no limit)


# Price after it has been bought `level` times: base_cost, then x multiplier each time.
func cost_at(level: int) -> int:
	return int(base_cost * pow(cost_multiplier, level))


# What buying it does. Each kind of upgrade overrides this.
# It gets the SceneTree because a Resource can't call get_tree() itself;
# upgrades find the nodes they change through groups.
func apply(_tree: SceneTree) -> void:
	pass
