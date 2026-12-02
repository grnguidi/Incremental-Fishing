extends Label
# The "5 / 5" label under the fish tank: counts the fish still in the tank (not in an aquarium).

func _process(delta: float) -> void:
	
	var count = get_parent().fish_count()
	# Show it as "count / size".
	text = str(count, " / ", get_parent().aquariumMax)
