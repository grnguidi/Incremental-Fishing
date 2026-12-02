extends Node
# Autoload "Leaderboard": talks to your online leaderboard API.
# Both functions use await, so call them with await too: var ok = await Leaderboard.submit_score(...)

# Address of the API on Render.
const API_URL = "https://fishing-leaderboard.onrender.com"  # change to your live URL after Step 8

# Sends one score. Returns true if the API saved it (status 201).
func submit_score(player_name: String, money: int) -> bool:
	# A new HTTPRequest per call, because one can only make one request at a time.
	var http := HTTPRequest.new()
	add_child(http)
	# Turn the data into JSON text.
	var body := JSON.stringify({"player_name": player_name, "money": money})
	# Send it with POST to /scores.
	http.request(API_URL + "/scores", ["Content-Type: application/json"], HTTPClient.METHOD_POST, body)
	# Wait for the answer without freezing the game.
	var result = await http.request_completed  # [result, response_code, headers, body]
	# Delete the HTTPRequest node; it's no longer needed.
	http.queue_free()
	return result[1] == 201

# Downloads the top scores, highest first. Returns an empty list if the request fails.
func fetch_top_scores(limit: int = 10) -> Array:
	var http := HTTPRequest.new()
	add_child(http)
	http.request(API_URL + "/scores?limit=%d" % limit)
	var result = await http.request_completed
	http.queue_free()
	# result[1] is the status code; 200 means OK.
	if result[1] != 200:
		return []
	# result[3] is the response body: turn its bytes into text, then the JSON into an Array.
	return JSON.parse_string(result[3].get_string_from_utf8())
