extends Node2D

@onready var tilemap: TileMap = $Tilemap

var SpawnablesTilesWorldPos = []


func _ready() -> void:
	CalcSpawnTiles()
	
	print(SpawnablesTilesWorldPos)



func CalcSpawnTiles():
	SpawnablesTilesWorldPos.clear()

	var tile_types = [
		Vector2i(9, 1),
		Vector2i(10, 1),
		Vector2i(10, 0)
	]

	for atlas_coords in tile_types:
		var spawnable_tiles = tilemap.get_used_cells_by_id(0, 0, atlas_coords)

		print("Checking:", atlas_coords)
		print("Found:", spawnable_tiles)

		for tile in spawnable_tiles:
			var world_pos = tilemap.map_to_local(tile)
			SpawnablesTilesWorldPos.append(world_pos)
