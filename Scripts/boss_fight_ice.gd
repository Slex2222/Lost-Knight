extends Node2D

var PossibleIcicleTiles: Array


var IcicleAmount: int
var IciclePos: float

enum StadiumStates {
	Idle,
	IciclesSpawning,
}

var StadiumState = StadiumStates.IciclesSpawning

var RNG = RandomNumberGenerator.new()

var IcicleScene = preload("res://Scenes/Special Blocks/icicle.tscn")

func _ready() -> void:
	PossibleIcicleTiles = FindIciclePlacements($Tilemap)



func _process(_delta: float) -> void:
	match StadiumState:
		StadiumStates.IciclesSpawning:
			SpawnIcicle()
			StadiumState = StadiumStates.Idle


func FindIciclePlacements(TileMapGround: TileMap) -> Array:
	var result = []

	for cell in TileMapGround.get_used_cells(0):
		var below = cell + Vector2i(0, 1)

		if TileMapGround.get_cell_source_id(0, below) == -1 and cell.y != 16:
			var world_pos = TileMapGround.map_to_local(cell)
			result.append(world_pos)

	return result

func SpawnIcicle():
	var IcicleInstance = IcicleScene.instantiate()
	
	if len(PossibleIcicleTiles) != 0 :
		PossibleIcicleTiles.shuffle()
		var SpawnPos = PossibleIcicleTiles[0]
		PossibleIcicleTiles.pop_front()
		
		IcicleInstance.Init(SpawnPos, self)
		
		$"Special Blocks/Icicles".add_child(IcicleInstance)
		
		TimerIcicleSpawner()

func TimerIcicleSpawner():
	await get_tree().create_timer(RNG.randf_range(0.5, 2.0)).timeout
	
	StadiumState = StadiumStates.IciclesSpawning


	
