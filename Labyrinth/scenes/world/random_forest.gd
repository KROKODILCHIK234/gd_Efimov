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
	_add_map_boundary()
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

func _add_map_boundary() -> void:
	var tile_size := Vector2(ground.tile_set.tile_size)
	var half_tile := tile_size * 0.5
	var first_center := ground.map_to_local(Vector2i.ZERO)
	var last_cell := Vector2i(size.x - 1, size.y - 1)
	var last_center := ground.map_to_local(last_cell)
	var left := first_center.x - half_tile.x
	var top := first_center.y - half_tile.y
	var right := last_center.x + half_tile.x
	var bottom := last_center.y + half_tile.y
	var center_x := (left + right) * 0.5
	var center_y := (top + bottom) * 0.5
	var thickness := minf(tile_size.x, tile_size.y)
	var boundary := StaticBody2D.new()
	boundary.name = "InvisibleMapBoundary"
	boundary.collision_layer = 1
	boundary.collision_mask = 0
	_add_boundary_rect(boundary, Vector2(center_x, top - thickness * 0.5), Vector2(right - left + thickness * 2.0, thickness))
	_add_boundary_rect(boundary, Vector2(center_x, bottom + thickness * 0.5), Vector2(right - left + thickness * 2.0, thickness))
	_add_boundary_rect(boundary, Vector2(left - thickness * 0.5, center_y), Vector2(thickness, bottom - top + thickness * 2.0))
	_add_boundary_rect(boundary, Vector2(right + thickness * 0.5, center_y), Vector2(thickness, bottom - top + thickness * 2.0))
	ground.add_child(boundary)


func _add_boundary_rect(boundary: StaticBody2D, center: Vector2, dimensions: Vector2) -> void:
	var rectangle := RectangleShape2D.new()
	rectangle.size = dimensions
	var collision := CollisionShape2D.new()
	collision.position = center
	collision.shape = rectangle
	boundary.add_child(collision)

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
