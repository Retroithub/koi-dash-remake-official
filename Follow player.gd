extends Camera2D

@export_range(0.0, 1.0) var player_screen_x := 0.20
@export_range(0.0, 1.0) var player_screen_y := 0.70
@export var threshold := 150.0
@export var follow_speed := 8.0
@export var camera_zoom := Vector2(1.5, 1.5)

var player: Node2D
var ground_y := 0.0   # the player's starting height, used as the resting level

func _get_offset() -> Vector2:
	var screen = get_viewport_rect().size
	return Vector2(
		screen.x * (0.5 - player_screen_x) / zoom.x,
		screen.y * (0.5 - player_screen_y) / zoom.y
	)

func _ready():
	player = get_parent()
	top_level = true
	zoom = camera_zoom
	ground_y = player.global_position.y
	global_position = player.global_position + _get_offset()

func _process(delta):
	var offset = _get_offset()

	# Horizontal: always locked to the player
	global_position.x = player.global_position.x + offset.x

	# Vertical: rest at the ground level, follow only outside the zone
	var rest_y = ground_y + offset.y
	var player_y = player.global_position.y + offset.y
	var diff = player_y - rest_y
	var target_y = rest_y

	if diff > threshold:
		target_y = player_y - threshold
	elif diff < -threshold:
		target_y = player_y + threshold

	global_position.y = lerp(global_position.y, target_y, follow_speed * delta)
