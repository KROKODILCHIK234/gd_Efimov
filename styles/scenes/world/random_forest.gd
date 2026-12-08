extends Node2D

const TELEPORT_SCENE: PackedScene = preload("res://scenes/items/teleport.tscn")
const VICTORY_SCREEN_SCRIPT = preload("res://scenes/ui/victory_screen.gd")

enum RandomType {Random, Perlin, Kruskal}

@export var size: Vector2i = Vector2i(10, 10)
@export var random_type: RandomType = RandomType.Kruskal
@export var creature: PackedScene = null
@export var ncreatures: int = 1

@onready var water: TileMapLayer = $Water
@onready var ground: TileMapLayer = $Ground
@onready var decorations: TileMapLayer = $Decorations

var map: Array[Array]
var victory_screen_open: bool = false
var trees: Array[Vector2i] = [Vector2i(0,0), Vector2i(1,0), Vector2i(3,0)]

var ground_tiles_ids = {
	"ground": Vector2i(1, 1)
}

var water_tiles_ids = {
	"water": Vector2i(0, 0)
}

func _place_character(character: CharacterBody2D):
	var pos: Vector2i = Vector2i(1, 1)
	if random_type != RandomType.Kruskal:
		pos = MapGen._get_random_free_cell(map)
	if pos.x < 0 or pos.y < 0:
		return
	character.global_position = ground.to_global(ground.map_to_local(pos))

func _ready() -> void:
	if random_type == RandomType.Kruskal:
		ground.collision_enabled = false
		map = MapGen._kruskal(size)
	else:
		map = MapGen._random(size)
		MapGen._decorate(map, 0.1)
	_render(map)
	if random_type == RandomType.Kruskal:
		_add_exit()
	
func _render(map: Array[Array]):
	water.clear()
	ground.clear()
	decorations.clear()
	var ground_cells: Array[Vector2i] = []
	for y in size.y:
		for x in size.x:
			var pos = Vector2i(x, y)
			if map[y][x] == 0:
				water.set_cell(pos, 0, Vector2i(0, 0))
			else:
				ground_cells.append(pos)
			if map[y][x] == 2: decorations.set_cell(pos, 0, trees.pick_random())
	ground.set_cells_terrain_connect(ground_cells, 0, 0)

func _add_exit() -> void:
	var columns: int = maxi(0, int((size.x - 1) / 2))
	var rows: int = maxi(0, int((size.y - 1) / 2))
	if columns == 0 or rows == 0:
		return

	var exit_cell := Vector2i((columns - 1) * 2 + 1, size.y - 1)
	var exit_door := TELEPORT_SCENE.instantiate() as Node2D
	exit_door.set("destination", "")
	exit_door.set("completes_level", true)
	exit_door.connect("activated", Callable(self, "_show_victory"))
	exit_door.position = to_local(ground.to_global(ground.map_to_local(exit_cell)))
	add_child(exit_door)

func _show_victory() -> void:
	if victory_screen_open:
		return
	victory_screen_open = true

	if GameWorld.player:
		GameWorld.player.velocity = Vector2.ZERO
		GameWorld.player.set_physics_process(false)
		var animation_tree := GameWorld.player.get_node_or_null("AnimationTree") as AnimationTree
		if animation_tree:
			animation_tree.set("parameters/blend_position", Vector2.ZERO)

	var victory_screen := VICTORY_SCREEN_SCRIPT.new() as CanvasLayer
	GameWorld.world.add_child(victory_screen)
