extends Fish
# Swordfish: uses the shared Fish behavior (Scripts/fish.gd).
# It's faster and more restless than the hungry fish; those values are set in swordfish.tscn.
#
# To give it its own behavior, override a Fish function and call super() to keep
# the shared part, for example:
#
# func _pick_new_target() -> void:
# 	super()  # pick a target the normal way
# 	rest = 0.0  # ...then never stop to rest
