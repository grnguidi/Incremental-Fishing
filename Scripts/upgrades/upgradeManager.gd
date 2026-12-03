extends Node
# Autoload "Upgrades": the one place that buys upgrades.
# It checks money and limits, charges the price, counts how many times each upgrade
# was bought, and then applies the upgrade's effect.

# Emitted after an upgrade is bought (useful later for sounds, effects or saving).
signal upgrade_bought(upgrade: Upgrade)

# How many times each upgrade was bought, keyed by its .tres file path
# (a path, so this dictionary can be saved and loaded later).
var levels: Dictionary = {}


func level_of(upgrade: Upgrade) -> int:
	return levels.get(upgrade.resource_path, 0)


# The price of the NEXT purchase of this upgrade.
func cost_of(upgrade: Upgrade) -> int:
	return upgrade.cost_at(level_of(upgrade))


# True when it has been bought max_level times (max_level 0 means no limit).
func is_maxed(upgrade: Upgrade) -> bool:
	return upgrade.max_level > 0 and level_of(upgrade) >= upgrade.max_level


func can_buy(upgrade: Upgrade) -> bool:
	return !is_maxed(upgrade) and Globals.money >= cost_of(upgrade)


# Buys the upgrade if possible. Returns true if it was bought.
func buy(upgrade: Upgrade) -> bool:
	if !can_buy(upgrade):
		return false
	Globals.money -= cost_of(upgrade)  # charge first, at the current price...
	levels[upgrade.resource_path] = level_of(upgrade) + 1  # ...then raise the level (and the next price)
	upgrade.apply(get_tree())
	upgrade_bought.emit(upgrade)
	return true
