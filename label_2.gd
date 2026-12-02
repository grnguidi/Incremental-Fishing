extends Label
# Lists how many fish of each type you own, one per line, e.g. "Hungry-fish: 3".

func _process(delta: float) -> void:
	# Build one line per fish type.
	if !Fishes.yourFished.is_empty():
		var output = ""
		for i in Fishes.yourFished:
			# The line break inside the quotes puts each fish type on its own line.
			output += "%s: %s
			" % [i, Fishes.yourFished[i]]
		text = output
	
	else:
		# No fish at all.
		text = "empty tank!"
