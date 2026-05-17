extends TileMap

const TILE_SIZE = 16
const WIDTH = 40
const HEIGHT_BUFFER = 60

const EMPTY = -1
const DIRT = 0
const STONE = 1

var noise := FastNoiseLite.new()

var generated_y := 0
var scroll_speed := 30.0

func _ready():
	noise.seed = randi()
	noise.frequency = 0.08

	# Generate starting area
	for y in range(HEIGHT_BUFFER):
		generate_row(y)

	generated_y = HEIGHT_BUFFER

func _process(delta):
	# Move map downward
	position.y += scroll_speed * delta

	# Generate more rows as map scrolls
	var needed_rows = int(position.y / TILE_SIZE) + HEIGHT_BUFFER

	while generated_y < needed_rows:
		generate_row(generated_y)
		generated_y += 1

func generate_row(y):
	for x in range(WIDTH):

		# Create clustered values
		var value = noise.get_noise_2d(x, y)

		if value > 0.25:
			set_cell(0, Vector2i(x, -y), 0, Vector2i(2, 0)) # dirt
		elif value > 0.05:
			set_cell(0, Vector2i(x, -y), 0, Vector2i(2, 1)) # stone
