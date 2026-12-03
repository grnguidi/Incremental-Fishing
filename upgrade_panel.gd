extends PanelContainer
# The side panel with the upgrade buttons. It starts hidden off the left edge,
# and the toggle button slides it in and out.

@export var toggle_button: Button  # drag the "Upgrades" button here in the Inspector
@export var slide_time := 0.25     # seconds the slide takes

var is_open := false
var tween: Tween
var butPos: bool
var originalButX : int

func _ready() -> void:
	toggle_button.pressed.connect(toggle)
	# Wait one frame so the panel knows its real width, then hide it off the left edge.
	await get_tree().process_frame
	position.x = -size.x
	butPos = true

func toggle() -> void:
	is_open = !is_open
	var target_x := 0.0 if is_open else -size.x  # 0 = touching the left edge, -width = hidden

	if tween:
		tween.kill()  # stop a slide that's still running, so two slides don't fight
	tween = create_tween()
	tween.tween_property(self, "position:x", target_x, slide_time).set_trans(Tween.TRANS_QUAD)
	
	if butPos:
		butPos = false
		originalButX = toggle_button.position.x 
		toggle_button.position.x = size.x + 10
	else:
		butPos = true	
		toggle_button.position.x = originalButX
