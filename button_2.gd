extends Button

func _pressed() -> void:
	
	for i in Fishes.yourFished.size():
		for j in Fishes.yourFished[Fishes.yourFished.keys()[i]]:
			Globals.money += Fishes.FISHESPOOL[Fishes.yourFished.keys()[i]].price
	
	Fishes.yourFished.clear()
	$"../FishTank"._reloadSprites()
	
	var ok = await Leaderboard.submit_score("grn", Globals.money)

	var top = await Leaderboard.fetch_top_scores()
	for entry in top:
		print("%s: %d" % [entry["player_name"], entry["money"]])
