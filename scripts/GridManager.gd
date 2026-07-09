extends Control

@export var block_scene : PackedScene = preload("res://scenes/Block.tscn")
#var cell_size = 80 # 方格大小（px）
@export var demand_bar_scene : PackedScene = preload("res://scenes/DemandBar.tscn")
var margin = 40

func _ready():
	set_background()

# TODO 暂用设置背景，后面改成自制素材
func set_background():
	var bg = ColorRect.new()
	bg.name = "Background"
	bg.color = Color(0.112, 0.261, 0.278, 1.0)
	bg.layout_mode = 3
	bg.anchors_preset = 15
	bg.anchor_right = 1.0
	bg.anchor_bottom = 1.0
	bg.z_index = -1
	add_child(bg)


# 生成网格
func generate_grid(width: int, height: int):
	var to_remove = []
	for child in get_children():
		if child.name != "Background":
			to_remove.append(child)
	for child in to_remove:
		remove_child(child)
		child.queue_free()
	
	# 方块间的间隔
	var gap = Global.gap
	var total_width = width * (Global.cell_size + gap) - gap
	var total_height = height * (Global.cell_size + gap) - gap
	
	var container_size = size
	var offset_x = (container_size.x - total_width) / 2
	var offset_y = (container_size.y - total_height) / 2
	
	for y in range(height):
		for x in range(width):
			var new_block = block_scene.instantiate()
			new_block.init_pos(x, y)
			add_child(new_block)
			var pos_x = offset_x + x * (Global.cell_size + gap)
			var pos_y = offset_y + y * (Global.cell_size + gap)
			new_block.position = Vector2(pos_x, pos_y)
			new_block.custom_minimum_size = Vector2(Global.cell_size, Global.cell_size)
	# 需求条定位参数
	generate_demand_bars(width, height, offset_x, offset_y)
	add_grid_border(offset_x, offset_y, total_width, total_height)

func apply_level_data(data_array, editor_controller = null):
	for y in range(len(data_array)):
		for x in range(len(data_array[y])):
			var block = get_block_at(x, y)
			if block:
				var texture_id = data_array[y][x]
				if texture_id == 1: block.set_texture(Global.block_textures["yellow"])
				if texture_id == 2: block.set_texture(Global.block_textures["chartreuse"])
				if texture_id == 3: block.set_texture(Global.block_textures["green"])
				if texture_id == 4: block.set_texture(Global.block_textures["blue"])
				if texture_id == 5: block.set_texture(Global.block_textures["red"])
				if texture_id == 6: block.set_texture(Global.block_textures["orange"])
				if texture_id == 7: block.set_texture(Global.block_textures["corn"])
				if texture_id == 8: block.set_texture(Global.block_textures["pink"])
		
	if editor_controller:
		var h = len(data_array)
		var w = len(data_array[0]) if h > 0 else 0
		editor_controller.initialize_grid_data(w, h)
		for y in range(h):
			for x in range(len(data_array[y])):
				editor_controller.grid_data[y][x] = data_array[y][x]
		editor_controller.update_demand_bars()

func get_block_at(x, y):
	for child in get_children():
		if "grid_x" in child and child.grid_x == x and child.grid_y == y:
			return child
	return null

# 需求条定位函数
func generate_demand_bars(width, height, offset_x = 0, offset_y = 0):
	var gap = 2
	var total_width = width * (Global.cell_size + gap) - gap
	var total_height = height * (Global.cell_size + gap) - gap
	var bar_margin = 6
	
	var top_bar = demand_bar_scene.instantiate()
	top_bar.name = "DemandBarTop"
	top_bar.position = Vector2(offset_x, offset_y - 40)
	top_bar.z_index = 100
	add_child(top_bar)
	
	var bottom_bar = demand_bar_scene.instantiate()
	bottom_bar.name = "DemandBarBottom"
	bottom_bar.position = Vector2(offset_x, offset_y + total_height + bar_margin)
	bottom_bar.z_index = 100
	add_child(bottom_bar)
	
	var left_bar = demand_bar_scene.instantiate()
	left_bar.name = "DemandBarLeft"
	left_bar.position = Vector2(offset_x - 80, offset_y)
	left_bar.z_index = 100
	add_child(left_bar)
	
	var right_bar = demand_bar_scene.instantiate()
	right_bar.name = "DemandBarRight"
	right_bar.position = Vector2(offset_x + total_width + bar_margin, offset_y)
	right_bar.z_index = 100
	add_child(right_bar)

# 添加棋盘外边框（白色Line2D）
func add_grid_border(offset_x, offset_y, total_width, total_height):
	var old_border = get_node_or_null("GridBorder")
	if old_border:
		old_border.queue_free()
	
	var border = Line2D.new()
	border.name = "GridBorder"
	border.width = 3.0
	border.default_color = Color(1, 1, 1, 0.8)
	border.z_index = 50
	var pad = 3
	border.points = PackedVector2Array([
		Vector2(offset_x - pad, offset_y - pad),
		Vector2(offset_x + total_width + pad, offset_y - pad),
		Vector2(offset_x + total_width + pad, offset_y + total_height + pad),
		Vector2(offset_x - pad, offset_y + total_height + pad),
		Vector2(offset_x - pad, offset_y - pad)
	])
	add_child(border)
