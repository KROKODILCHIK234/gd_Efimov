extends Node


func _empty_map(size: Vector2i) -> Array[Array]:
	var map: Array[Array] = []
	for y in size.y:
		map.append([])
		map[y].resize(size.x)
		for x in size.x:
			map[y][x] = 0
	return map

func _random(size: Vector2i) -> Array[Array]:
	var map: Array[Array] = _empty_map(size)
	for y in size.y:
		for x in size.x:
			if randf() < 0.8:
				map[y][x] = 1
	return map

func _kruskal(size: Vector2i) -> Array[Array]:
	var map: Array[Array] = _empty_map(size)
	var columns: int = maxi(0, int((size.x - 1) / 2))
	var rows: int = maxi(0, int((size.y - 1) / 2))
	var cell_count: int = columns * rows
	if cell_count == 0:
		return map

	var parent: Array[int] = []
	var rank: Array[int] = []
	for index in range(cell_count):
		parent.append(index)
		rank.append(0)

	var edges: Array[Dictionary] = []
	for row in range(rows):
		for column in range(columns):
			var cell_index: int = row * columns + column
			var x: int = column * 2 + 1
			var y: int = row * 2 + 1
			map[y][x] = 1

			if column + 1 < columns:
				edges.append({
					"first": cell_index,
					"second": cell_index + 1,
					"wall": Vector2i(x + 1, y)
				})
			if row + 1 < rows:
				edges.append({
					"first": cell_index,
					"second": cell_index + columns,
					"wall": Vector2i(x, y + 1)
				})

	edges.shuffle()
	var opened_edges: int = 0
	for edge in edges:
		var first: int = edge["first"]
		var second: int = edge["second"]
		if _join_sets(parent, rank, first, second):
			var wall: Vector2i = edge["wall"]
			map[wall.y][wall.x] = 1
			opened_edges += 1
			if opened_edges == cell_count - 1:
				break

	map[0][1] = 1
	var last_room_x: int = (columns - 1) * 2 + 1
	var last_room_y: int = (rows - 1) * 2 + 1
	for y in range(last_room_y + 1, size.y):
		map[y][last_room_x] = 1

	return map

func _find_root(parent: Array[int], node: int) -> int:
	if parent[node] != node:
		parent[node] = _find_root(parent, parent[node])
	return parent[node]

func _join_sets(parent: Array[int], rank: Array[int], first: int, second: int) -> bool:
	var first_root: int = _find_root(parent, first)
	var second_root: int = _find_root(parent, second)
	if first_root == second_root:
		return false

	if rank[first_root] < rank[second_root]:
		parent[first_root] = second_root
	elif rank[first_root] > rank[second_root]:
		parent[second_root] = first_root
	else:
		parent[second_root] = first_root
		rank[first_root] += 1
	return true
	
func _get_random_free_cell(map: Array[Array]) -> Vector2i:
	var free_cells: Array[Vector2i] = []
	for y in map.size():
		for x in map[y].size():
			if map[y][x] == 1: free_cells.append(Vector2i(x, y))
	if free_cells.size(): return free_cells.pick_random()
	else: return Vector2i(-1, -1)


var neighbours: Array[Vector2i] = [
	Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)
]

func _decorate(map: Array[Array], decorate_chance: float) -> Array[Array]:
	for y in range(1, map.size()-1):
		for x in range(1, map[0].size()-1):
			if map[y][x] == 0: continue
			var pos = Vector2i(x, y)
			var count: int = 0
			for nb in neighbours:
				var nb_pos = pos + nb
				if map[nb_pos.y][nb_pos.x] > 0: count += 1
			if count == neighbours.size() and randf() < decorate_chance:
				map[pos.y][pos.x] = 2
	return map
