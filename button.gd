extends Button
# The "Fish" button. A click starts the fishing timer and catches one random fish right away;
# the fish tank shows the new fish when the timer ends (see fish_tank.gd).

@onready var fishing_timer: Timer = $FishingTimer
@onready var progress_bar: ProgressBar = $FishingProgressBar
@onready var fish_tank: FishTank = $"../FishTank"

var is_fishing := false  # true while the fishing timer is running


# Every frame, show how much fishing time is left on the progress bar.
func _process(_delta: float) -> void:
	progress_bar.value = fishing_timer.time_left * 100


# Runs when the button is clicked.
func _pressed() -> void:
	# Only fish if the timer isn't running and the fish tank still has room.
	if is_fishing or !fish_tank.has_room():
		return

	is_fishing = true
	fishing_timer.start()

	Fishes.add_fish(Fishes.random_fish_type())
	Fishes.fish_caught.emit()


# Connected to FishingTimer: fishing is over, so the button can be used again.
func _on_fishing_timer_timeout() -> void:
	is_fishing = false
	fishing_timer.stop()  # the timer repeats by default, so stop it here
