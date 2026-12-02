extends Button
# The main "Sell" button: sells every fish you own, then sends your money to the online leaderboard.

func _pressed() -> void:
	
	# For each fish type you own...
	for i in Fishes.yourFished.size():
		# ...add its price once for every fish of that type.
		for j in Fishes.yourFished[Fishes.yourFished.keys()[i]]:
			Globals.money += Fishes.FISHESPOOL[Fishes.yourFished.keys()[i]].price
	
	# Everything is sold: empty the records and remove every fish sprite.
	Fishes.yourFished.clear()
	$"../FishTank"._reloadSprites()
	
	# Send your money total to the leaderboard API (await waits without freezing the game).
	var ok = await Leaderboard.submit_score("grn", Globals.money)

	# Download the top 10 scores and print them in the Output panel.
	var top = await Leaderboard.fetch_top_scores()
	for entry in top:
		print("%s: %d" % [entry["player_name"], entry["money"]])
