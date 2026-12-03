extends Button
# A button that buys one upgrade. Works for any upgrade: drag its .tres file into
# the Upgrade slot in the Inspector. Shows the name and price, or (MAX) when maxed out,
# and is greyed out while you can't afford it.

@export var upgrade: Upgrade  # drag an upgrade .tres here in the Inspector

func _process(_delta: float) -> void:
	# No upgrade assigned yet: say so instead of crashing.
	if upgrade == null:
		text = "(no upgrade set)"
		disabled = true
		return

	tooltip_text = upgrade.description
	if Upgrades.is_maxed(upgrade):
		text = "%s (MAX)" % upgrade.display_name
		disabled = true
	else:
		text = "%s: $%d" % [upgrade.display_name, Upgrades.cost_of(upgrade)]
		disabled = !Upgrades.can_buy(upgrade)


func _pressed() -> void:
	if upgrade:
		Upgrades.buy(upgrade)
