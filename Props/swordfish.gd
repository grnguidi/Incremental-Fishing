extends Fish
# Swordfish: uses the shared Fish behavior (Scripts/fish.gd).
# It's faster and more restless than the hungry fish; those settings are in swordfish.tscn.
#
# To give it its own behavior, override a Fish function and call super() to keep
# the shared part, for example:
#
# func _pick_new_swim_target() -> void:
#     super()  # pick a target the normal way
#     rest_time_left = 0.0  # ...then never stop to rest
