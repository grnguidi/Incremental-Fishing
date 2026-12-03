extends Button
# The main "Sell" button: sells every fish the player owns (in the tank and in every aquarium),
# then sends the new money total to the online leaderboard.

@onready var fish_tank: FishTank = $"../FishTank"


func _pressed() -> void:
	# Add the price of every fish owned.
	for fish in get_tree().get_nodes_in_group("fish"):
		fish.sell()

	# Send the score, then print the top 10 in the Output panel.
	# (await waits for the server without freezing the game.)
	await Leaderboard.submit_score(Globals.player_name, Globals.money)
	var top_scores: Array = await Leaderboard.fetch_top_scores()
	for entry in top_scores:
		print("%s: %d" % [entry["player_name"], entry["money"]])
