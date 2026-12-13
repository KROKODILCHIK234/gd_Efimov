extends Node2D

var coins := 0
var counter: Label
var won := false

func sprite(asset: String, parent: Node, pos: Vector2) -> Sprite2D:
	var art := Sprite2D.new()
	art.texture = load("res://assets/" + asset + ".svg")
	art.position = pos
	parent.add_child(art)
	return art

func _ready() -> void:
	for child in $ParallaxBackground/Mountains.get_children():
		child.hide()
	for child in $ParallaxBackground/Bushes.get_children():
		child.hide()
	for i in range(10):
		sprite("hill", $ParallaxBackground/Mountains, Vector2(i * 350, 510))
		sprite("cloud", $ParallaxBackground/Sky, Vector2(i * 370 + 100, 130 + (i % 3) * 45))
	$Ground/Visual.hide()
	$Ground/GroundTop.hide()
	create_ground_tiles()
	for i in range(1, 8):
		var platform := get_node("Platform" + str(i))
		for j in range(3):
			add_coin(platform.position + Vector2(j * 50 - 50, -50))
	for i in range(8):
		add_coin(Vector2(2600 + i * 90, 620))
	$UI/Controls.text = "ЛУГОВЫЕ ОСТРОВА   /   1–1\nA D / ← →  движение    Shift  бег    W / ↑ / Space  прыжок    Esc  пауза"
	$UI/Controls.position = Vector2(28, 22)
	counter = Label.new()
	counter.position = Vector2(1020, 24)
	counter.add_theme_font_size_override("font_size", 24)
	counter.add_theme_color_override("font_color", Color("29334b"))
	$UI.add_child(counter)
	update_counter()
	create_finish_flag()


func create_ground_tiles() -> void:
	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(80, 160)
	var atlas := TileSetAtlasSource.new()
	atlas.texture = load("res://assets/ground.svg")
	atlas.texture_region_size = Vector2i(80, 160)
	atlas.create_tile(Vector2i(0, 0))
	tile_set.add_source(atlas, 0)
	$GroundTiles.tile_set = tile_set
	for x in range(50):
		$GroundTiles.set_cell(Vector2i(x, 4), 0, Vector2i(0, 0))

func add_coin(pos):
	var coin = preload("res://scenes/Coin.tscn").instantiate()
	coin.position = pos
	coin.collected.connect(on_coin_collected)
	add_child(coin)

func on_coin_collected():
	coins += 1
	update_counter()

func update_counter() -> void:
	counter.text = "МОНЕТЫ  %02d / 29" % coins
	if coins == 29:
		counter.text = "ВСЕ МОНЕТЫ!"

func _process(_delta: float) -> void:
	if won:
		return
	var player := $Player
	if player.star_time > 0.0:
		counter.text = "МОНЕТЫ %02d / 29\nЗВЕЗДА: %d с" % [coins, ceili(player.star_time)]
	else:
		update_counter()
		if player.big:
			counter.text += "\nСУПЕР-ГЕРОЙ"

func create_finish_flag() -> void:
	var goal := Area2D.new()
	goal.position = Vector2(3850, 660)
	goal.collision_layer = 0
	goal.collision_mask = 1
	add_child(goal)
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(60, 140)
	shape.shape = rectangle
	goal.add_child(shape)
	var pole := Polygon2D.new()
	pole.polygon = PackedVector2Array([Vector2(-4, -155), Vector2(4, -155), Vector2(4, 20), Vector2(-4, 20)])
	pole.color = Color("fff3d4")
	goal.add_child(pole)
	var flag := Polygon2D.new()
	flag.polygon = PackedVector2Array([Vector2(4, -150), Vector2(65, -135), Vector2(4, -115)])
	flag.color = Color("ed694e")
	goal.add_child(flag)
	goal.body_entered.connect(on_finish_reached)

func on_finish_reached(body: Node2D) -> void:
	if won or body != $Player:
		return
	won = true
	$Player.set_physics_process(false)
	show_win_screen()

func show_win_screen() -> void:
	var layer := CanvasLayer.new()
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	layer.layer = 20
	add_child(layer)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.08, 0.13, 0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 20)
	center.add_child(box)
	var title := Label.new()
	title.text = "УРОВЕНЬ ПРОЙДЕН!"
	title.add_theme_font_size_override("font_size", 44)
	title.add_theme_color_override("font_color", Color("ffdb68"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var button := Button.new()
	button.text = "Играть ещё раз"
	button.custom_minimum_size = Vector2(280, 56)
	button.pressed.connect(restart_level)
	box.add_child(button)
	var menu_button := Button.new()
	menu_button.text = "В главное меню"
	menu_button.custom_minimum_size = Vector2(280, 56)
	menu_button.pressed.connect(go_to_menu)
	box.add_child(menu_button)

func restart_level() -> void:
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func go_to_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/StartMenu.tscn")
