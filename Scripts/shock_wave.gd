extends ColorRect

@onready var mat: ShaderMaterial = material

var radius := 0.0
var speed := 1.5
var active := false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func start_shockwave(center_screen_pos: Vector2):
	active = true
	radius = 0.0

	# convert pixel position to UV (0–1)
	var viewport_size = get_viewport_rect().size
	var uv_center = center_screen_pos / viewport_size

	mat.set_shader_parameter("center", uv_center)

func _process(delta):
	if not active:
		return

	radius += speed * delta
	mat.set_shader_parameter("radius", radius)

	# optional stop condition
	if radius > 2.0:
		active = false
		radius = 0.0
