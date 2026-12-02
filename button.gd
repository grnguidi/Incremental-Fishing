extends Button
# The "fish" button. Clicking it starts the fishing timer and catches one random fish.
# The new fish's sprite is spawned later by fish_tank.gd, when the timer ends.
# true = ready to fish; false = the timer is still running
var time = true

# Every frame, show how much fishing time is left on the progress bar.
func _process(delta: float) -> void:
	$ProgressBar.value = $Timer.time_left * 100
	
	
# Runs when the button is clicked.
func _pressed() -> void:
	
	# Only fish if the timer isn't running and the fish tank still has room.
	if time && Globals.fishInTank < Globals.fishTankSize:
		# Start the fishing timer and lock the button until it finishes.
		$Timer.start()
		time = false
		# Tell any listeners that a fish was caught.
		Fishes.FishAdded.emit()
		
		# Pick a random fish type and add 1 to how many of that type you own.
		var fishInline = Fishes.FISHESPOOL.keys().pick_random()
		if !Fishes.yourFished.has(fishInline):
			Fishes.yourFished[fishInline] = 1
		else:
			Fishes.yourFished[fishInline] += 1
				
# Runs when the fishing timer ends: unlock the button and stop the timer.
func _on_timer_timeout() -> void:
	if !time:
		time = true
	if time:
		$Timer.stop()
