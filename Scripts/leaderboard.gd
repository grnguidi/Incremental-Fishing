extends Node

const API_URL = "https://fishing-leaderboard.onrender.com"  # change to your live URL after Step 8

func submit_score(player_name: String, money: int) -> bool:
	var http := HTTPRequest.new()
	add_child(http)
	var body := JSON.stringify({"player_name": player_name, "money": money})
	http.request(API_URL + "/scores", ["Content-Type: application/json"], HTTPClient.METHOD_POST, body)
	var result = await http.request_completed  # [result, response_code, headers, body]
	http.queue_free()
	return result[1] == 201

func fetch_top_scores(limit: int = 10) -> Array:
	var http := HTTPRequest.new()
	add_child(http)
	http.request(API_URL + "/scores?limit=%d" % limit)
	var result = await http.request_completed
	http.queue_free()
	if result[1] != 200:
		return []
	return JSON.parse_string(result[3].get_string_from_utf8())
