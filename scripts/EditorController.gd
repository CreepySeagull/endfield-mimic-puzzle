extends Node
# ============================================================
# 编辑器控制器脚本
# 作用：管理编辑模式、工具操作、生成关卡、保存关卡
# 原则：数据存在这里，显示交给 GridManager 负责
# ============================================================

# ============================================================
# 第一部分：变量定义（编辑器状态 + 数据存储）
# ============================================================

# ---------- 编辑器状态变量 ----------
var is_editing : bool = true
var is_preview_mode : bool = false

# 当前选择的工具（用数字代表不同工具）
# 0 = 画笔（填充格子）
# 1 = 橡皮（清除格子）
# 2 = 锁定（锁定/解锁格子）
# 3 = 切割（标记切割边界，暂未实现） TODO
# 切割设计用途：切割工具原本是用来标记拼图块的切割边界，
# 让编辑器能够识别哪些格子属于同一块拼图。
# 在"重构谜题"这类游戏中，需要定义拼图块的形状，切割工具可以帮助用户标记块与块之间的分界线。
var current_tool : int = 0

# 当前选择的颜色ID（1=黄色，2=黄绿色，3=绿色，4=蓝色，5=红色，6=橙色）
var current_color_id : int = 1

# ---------- 数据存储变量 ----------
# 二维数组：记录每个格子填充的颜色ID（0=空白，1=第一块，2=第二块...）
# 格式：grid_data[y][x] = 颜色ID
var grid_data : Array = []

# 二维数组：记录每个格子是否被锁定
# 格式：locked_cells[y][x] = true/false
var locked_cells : Array = []

# ---------- 引用变量 ----------
# GridManager 节点的引用（通过编辑器拖拽绑定）(Script Variable)
@export var grid_manager : Control

# EditorToolBar 节点的引用（通过编辑器拖拽绑定）
@export var editor_toolbar : Control

# 每个格子的像素大小（要和 GridManager 保持一致）(已采用全局变量)
#var cell_size : int = 80

# 格子之间的间隙（像素）
var gap : int = 2


# ============================================================
# 第二部分：初始化函数（_ready + 数据初始化）
# ============================================================

# Godot 会在节点加入场景树后自动调用 _ready()
func _ready():
	# 等待一帧，确保场景树中所有节点都准备好了
	# （不然可能找不到 GridManager）
	await get_tree().process_frame
	
	# 检查是否绑定了 GridManager
	if grid_manager == null:
		print("【错误】EditorController 没有绑定 GridManager！")
		print("请在编辑器中把 GridManager 节点拖到 EditorController 的 grid_manager 属性上。")
		return
	
	print("【编辑器】初始化成功！GridManager 已绑定。")
	
	if editor_toolbar:
		var generate_btn = editor_toolbar.get_node_or_null("GenerateButton")
		var exit_preview_btn = editor_toolbar.get_node_or_null("ExitPreviewButton")
		if generate_btn: generate_btn.visible = false
		if exit_preview_btn: exit_preview_btn.visible = false
		update_color_panel_visibility()
	
	# 初始化一个 4x4 的空白棋盘（仅在未被外部初始化时执行）
	if grid_data.size() == 0:
		initialize_grid_data(4, 4)
	
	print("【编辑器】数据已初始化，等待 LevelTestRunner 生成棋盘...")
	
	# 如果 Global 里有上次编辑的数据，恢复它【自动保存】
	# 但跳过 grid_data 已存在的情况（说明 LevelParser 已加载蓝图数据）
	if Global.current_edit_grid_data.size() > 0 and grid_data.size() == 0:
		var w = Global.current_level_width
		var h = Global.current_level_height
		initialize_grid_data(w, h)
		grid_manager.generate_grid(w, h)
		
		for y in range(h):
			for x in range(w):
				grid_data[y][x] = Global.current_edit_grid_data[y][x]
				if y < Global.current_edit_locked_data.size() and x < Global.current_edit_locked_data[y].size():
					locked_cells[y][x] = Global.current_edit_locked_data[y][x]
				
				# 恢复方块视觉显示
				var block = grid_manager.get_block_at(x, y)
				if block:
					var color_id = Global.current_edit_grid_data[y][x]
					if color_id != 0:
						var texture = get_texture_by_id(color_id)
						block.set_texture(texture)
					else:
						block.set_texture(null)
					if locked_cells[y][x]:
						block.set_locked(true)
		
		update_demand_bars()
		# 恢复描边
		for y in range(h):
			for x in range(w):
				if grid_data[y][x] != 0:
					add_stroke_if_needed(x, y, grid_data[y][x])
	elif grid_data.size() > 0:
		# LevelParser 已加载数据，只需更新需求条和描边
		update_demand_bars()
		for y in range(grid_data.size()):
			for x in range(grid_data[0].size()):
				if grid_data[y][x] != 0:
					add_stroke_if_needed(x, y, grid_data[y][x])


# 初始化数据数组的函数
# 参数：width=棋盘宽度（列数），height=棋盘高度（行数）
# 作用：创建两个空的二维数组，用来存格子数据和锁定状态
func initialize_grid_data(width: int, height: int):
	# 先清空旧数据
	grid_data = []
	locked_cells = []
	
	# 用循环创建二维数组
	# 外层循环：每一行
	for y in range(height):
		# 给 grid_data 添加一行（空数组）
		grid_data.append([])
		# 给 locked_cells 添加一行（空数组）
		locked_cells.append([])
		
		# 内层循环：每一列
		for x in range(width):
			# 这个格子的颜色ID = 0（表示空白）
			grid_data[y].append(0)
			# 这个格子未锁定
			locked_cells[y].append(false)


# ============================================================
# 第三部分：鼠标交互（_input + 坐标转换）
# ============================================================

# Godot 会在有输入事件（鼠标、键盘等）时调用 _input()
func _input(event):
	# 如果不在编辑模式，就不处理鼠标事件
	if not is_editing:
		return
		
	# 保存弹窗打开时不处理棋盘点击
	var save_dialog = get_node_or_null("../SaveDialog")
	if save_dialog and save_dialog.visible:
		return
	
	# 如果没有 GridManager，也不处理
	if grid_manager == null:
		return
	
	# 检查是不是鼠标按钮事件
	if event is InputEventMouseButton:
		# 只处理"按下"的瞬间（松开时不处理）
		if event.pressed:
			# 获取鼠标在 GridManager 内的本地坐标
			# （GridManager 的左上角是 0,0）
			var local_pos = grid_manager.get_local_mouse_position()
			
			# 把像素坐标转换成网格坐标（第几行第几列）
			var grid_pos = pixel_to_grid(local_pos)
			
			# 检查这个网格坐标是不是在棋盘范围内
			if is_valid_position(grid_pos.x, grid_pos.y):
				# 根据当前选择的工具，执行对应操作
				handle_tool_action(grid_pos.x, grid_pos.y)


# 像素坐标 → 网格坐标 的转换函数
# 参数：pixel_pos=像素坐标（Vector2类型，比如 Vector2(130, 66)）
# 返回：网格坐标（Vector2类型，x和y都是整数）
# 原理：每个格子占 (Global.cell_size + gap) 像素，所以用除法算出第几格
func pixel_to_grid(pixel_pos: Vector2) -> Vector2:
	var gap = 2
	var cell_total = Global.cell_size + gap
	
	var width = len(grid_data[0]) if grid_data.size() > 0 else 0
	var height = grid_data.size()
	var total_width = width * cell_total - gap
	var total_height = height * cell_total - gap
	
	var container_size = grid_manager.size
	var offset_x = (container_size.x - total_width) / 2
	var offset_y = (container_size.y - total_height) / 2
	
	var adjusted_x = pixel_pos.x - offset_x
	var adjusted_y = pixel_pos.y - offset_y
	
	var x = int(adjusted_x / cell_total)
	var y = int(adjusted_y / cell_total)
	
	return Vector2(x, y)


# 检查网格坐标是否有效（在棋盘范围内）
# 参数：x=列号，y=行号
# 返回：true=有效，false=无效（超出范围）
func is_valid_position(x: int, y: int) -> bool:
	# 获取棋盘的宽度和高度
	var width = len(grid_data[0]) if grid_data.size() > 0 else 0
	var height = grid_data.size()
	
	# x 必须 >= 0 且 < 宽度
	# y 必须 >= 0 且 < 高度
	return x >= 0 and x < width and y >= 0 and y < height


# ============================================================
# 第四部分：工具操作函数（画笔/橡皮/锁定/切割）
# ============================================================

# 根据当前工具执行对应操作的"总调度"函数
# 参数：x=列号，y=行号
func handle_tool_action(x: int, y: int):
	# match 就像"多选一"的开关
	# 根据 current_tool 的值，选择执行哪一行
	match current_tool:
		0:  # 工具0 = 画笔
			paint_cell(x, y)
		1:  # 工具1 = 橡皮
			erase_cell(x, y)
		2:  # 工具2 = 锁定
			toggle_lock(x, y)
		3:  # 工具3 = 切割（暂未实现）
			print("【提示】切割工具尚未实现")


# 【画笔工具】填充格子
# 作用：把指定坐标的格子填上当前颜色
func paint_cell(x: int, y: int):
	# 第一步：更新数据数组（记录这个格子填了什么颜色）
	grid_data[y][x] = current_color_id

	# 第二步：更新视觉显示
	var block = grid_manager.get_block_at(x, y)
	if block:
		var texture = get_texture_by_id(current_color_id)
		block.set_texture(texture)

	# 第三步：更新描边（只在该格子和邻居之间）
	update_strokes_around(x, y)

	update_demand_bars()
	print("【画笔】在 (", x, ",", y, ") 填充颜色ID:", current_color_id)
	
	# 自动保存操作
	_auto_save_to_global()
	print("【已自动保存当前数据】")


func erase_cell(x: int, y: int):
	grid_data[y][x] = 0
	locked_cells[y][x] = false

	var block = grid_manager.get_block_at(x, y)
	if block:
		block.set_texture(null)
		block.set_locked(false)
		clear_block_strokes(block)

	# 更新邻居的描边（因为邻居原本可能因为当前格子的同色不描边）
	update_strokes_around(x, y)

	update_demand_bars()
	print("【橡皮】清除 (", x, ",", y, ") 的格子")
	
	# 自动保存操作
	_auto_save_to_global()
	print("【已自动保存当前数据】")


# 【锁定工具】切换锁定状态（只能锁定已上色的格子）
# 作用：点一下锁定，再点一下解锁（切换效果）
func toggle_lock(x: int, y: int):
	var block = grid_manager.get_block_at(x, y)
	if not block:
		return
	
	if not block.texture_rect.texture and grid_data[y][x] == 0:
		print("【锁定】无法锁定空白格子!")
		return
	
	if locked_cells[y][x]:
		locked_cells[y][x] = false
		block.set_locked(false)
		print("【锁定】(", x, ",", y, ") 已解锁")
	else:
		locked_cells[y][x] = true
		block.set_locked(true)
		print("【锁定】(", x, ",", y, ") 已锁定")
	
	update_strokes_around(x, y)
	
	# 自动保存操作
	_auto_save_to_global()
	print("【已自动保存当前数据】")


# 根据颜色ID获取纹理图片的辅助函数
# 参数：color_id=颜色编号
# 返回：对应的 Texture2D 图片，或 null
func get_texture_by_id(color_id: int) -> Texture2D:
	# 从 Global 单例的字典里拿图片
	match color_id:
		1: return Global.block_textures["yellow"]      # 黄色
		2: return Global.block_textures["chartreuse"]   # 黄绿色
		3: return Global.block_textures["green"]        # 绿色
		4: return Global.block_textures["blue"]         # 蓝色
		5: return Global.block_textures["red"]          # 红色
		6: return Global.block_textures["orange"]       # 橙色
		7: return Global.block_textures["corn"]         # 玉米色
		8: return Global.block_textures["pink"]         # 粉色
		_: return null  # 其他ID返回空


# ============================================================
# 第五部分：自动分析与生成关卡
# 预览模式操作通过后才可以生成关卡到蓝图里或选择发布到creative里
# ============================================================

# 【分析棋盘】统计每行每列的填充数和锁定数
# 返回：一个包含统计信息的字典
func analyze_grid() -> Dictionary:
	# 获取棋盘尺寸
	var width = len(grid_data[0]) if grid_data.size() > 0 else 0
	var height = grid_data.size()
	
	# 创建四个数组来存统计结果
	var row_filled = []   # 每行填充了几个格子
	var col_filled = []   # 每列填充了几个格子
	var row_locked = []   # 每行锁定了几个格子
	var col_locked = []   # 每列锁定了几个格子
	
	# 初始化数组，全部填0
	for i in range(height):
		row_filled.append(0)
		row_locked.append(0)
	for i in range(width):
		col_filled.append(0)
		col_locked.append(0)
	
	# 遍历每个格子，统计数量
	for y in range(height):
		for x in range(width):
			# 如果格子有颜色（不是0），填充数+1
			if grid_data[y][x] != 0:
				row_filled[y] += 1   # 该行填充数+1
				col_filled[x] += 1   # 该列填充数+1
			
			# 如果格子被锁定，锁定数+1
			if locked_cells[y][x]:
				row_locked[y] += 1   # 该行锁定数+1
				col_locked[x] += 1   # 该列锁定数+1
	
	# 把统计结果打包成字典返回
	return {
		"width": width,
		"height": height,
		"row_filled": row_filled,
		"col_filled": col_filled,
		"row_locked": row_locked,
		"col_locked": col_locked
	}


# 【按颜色分组】把相同颜色ID的格子分到一组
# 返回：字典，key=颜色ID，value=该颜色所有格子的坐标数组
func group_cells_by_color() -> Dictionary:
	var groups = {}
	for y in range(grid_data.size()):
		for x in range(len(grid_data[y])):
			var color_id = grid_data[y][x]
			if color_id == 0:
				continue
			if not groups.has(color_id):
				groups[color_id] = []
			groups[color_id].append({"x": x, "y": y})
	return groups


# 【实时更新需求条】每次编辑后自动更新四周的需求条显示
# 作用：统计每行每列的颜色数量，并显示在需求条上
func update_demand_bars():
	if not grid_manager:
		print("【需求条】grid_manager 为空")
		return
	
	var demand_bars = []
	for child in grid_manager.get_children():
		if child.name.begins_with("DemandBar"):
			demand_bars.append(child)
	
	print("【需求条】找到 ", demand_bars.size(), " 个需求条")
	
	if demand_bars.size() < 4:
		return
	
	var top_bar = grid_manager.get_node("DemandBarTop")
	var bottom_bar = grid_manager.get_node("DemandBarBottom")
	var left_bar = grid_manager.get_node("DemandBarLeft")
	var right_bar = grid_manager.get_node("DemandBarRight")
	
	if not top_bar or not bottom_bar or not left_bar or not right_bar:
		print("【需求条】找不到某个需求条")
		return
	
	var width = len(grid_data[0]) if grid_data.size() > 0 else 0
	var height = grid_data.size()
	
	var col_color_counts = []
	for x in range(width):
		var counts = {}
		for y in range(height):
			var color_id = grid_data[y][x]
			if color_id != 0:
				if not counts.has(color_id):
					counts[color_id] = 0
				counts[color_id] += 1
		col_color_counts.append(counts)
	
	var row_color_counts = []
	for y in range(height):
		var counts = {}
		for x in range(width):
			var color_id = grid_data[y][x]
			if color_id != 0:
				if not counts.has(color_id):
					counts[color_id] = 0
				counts[color_id] += 1
		row_color_counts.append(counts)
	
	print("【需求条】列统计: ", col_color_counts)
	print("【需求条】行统计: ", row_color_counts)
	
	top_bar.update_demand_bars(col_color_counts, false)
	bottom_bar.update_demand_bars(col_color_counts, false)
	left_bar.update_demand_bars(row_color_counts, true)
	right_bar.update_demand_bars(row_color_counts, true)


# 【生成完整关卡】一键分析 + 分组 + 描边
# 作用：把当前编辑的棋盘变成"正式关卡"的样子
func generate_level():
	print("【生成关卡】开始生成...")

	# 第一步：分析统计
	var analysis = analyze_grid()
	print("【生成关卡】分析完成，共", analysis["width"], "列", analysis["height"], "行")

	# 第二步：按颜色分组（找出所有拼图块）
	var groups = group_cells_by_color()
	print("【生成关卡】共找到", groups.size(), "块拼图")

	# 第三步：给每个拼图块描边（先全表清一遍，再统一描边，避免重复）
	var height = grid_data.size()
	var width = len(grid_data[0]) if height > 0 else 0
	for y in range(height):
		for x in range(width):
			var block = grid_manager.get_block_at(x, y)
			if block:
				clear_block_strokes(block)

	for color_id in groups.keys():
		var cells = groups[color_id]
		for cell in cells:
			add_stroke_if_needed(cell["x"], cell["y"], color_id)

	print("【生成关卡】生成完成！")
	return analysis


# 【检查并添加描边】给指定格子的边缘添加线条
# 参数：x=列，y=行，my_color_id=该格子的颜色ID
func add_stroke_if_needed(x: int, y: int, my_color_id: int):
	var block = grid_manager.get_block_at(x, y)
	if block == null:
		return

	# 先清除这个格子已有的描边（避免重复叠加）
	clear_block_strokes(block)

	if grid_data[y][x] == 0:
		return

	var stroke_color = get_dark_stroke_color(my_color_id)

	var directions = [
		{"dx": 0, "dy": -1, "edge": "top"},
		{"dx": 0, "dy": 1, "edge": "bottom"},
		{"dx": -1, "dy": 0, "edge": "left"},
		{"dx": 1, "dy": 0, "edge": "right"}
	]

	for dir in directions:
		var nx = x + dir["dx"]
		var ny = y + dir["dy"]

		var is_boundary = false

		if not is_valid_position(nx, ny):
			is_boundary = true
		elif grid_data[ny][nx] == 0:
			is_boundary = true
		elif grid_data[ny][nx] != my_color_id:
			is_boundary = true

		if is_boundary:
			add_edge_line(block, dir["edge"], stroke_color)


# 【清除格子的所有描边线条】
func clear_block_strokes(block):
	if block == null:
		return
	for child in block.get_children():
		if child is Line2D and child.name.begins_with("Stroke_"):
			child.queue_free()


# 【更新指定格子及其周围四个邻居的描边】
# 编辑某个格子时只需要刷新它自己和邻居，避免全表遍历
func update_strokes_around(x: int, y: int):
	if not is_valid_position(x, y):
		return

	# 刷新自己
	if grid_data[y][x] != 0:
		add_stroke_if_needed(x, y, grid_data[y][x])

	# 刷新四个邻居
	var neighbors = [[x, y-1], [x, y+1], [x-1, y], [x+1, y]]
	for n in neighbors:
		var nx = n[0]
		var ny = n[1]
		if is_valid_position(nx, ny) and grid_data[ny][nx] != 0:
			add_stroke_if_needed(nx, ny, grid_data[ny][nx])


# 【添加边缘线条】在 Block 的指定边上画一条同色系深色线条
# 参数：block=格子节点，edge_name=边缘名，stroke_color=描边颜色
func add_edge_line(block, edge_name: String, stroke_color: Color):
	var line = Line2D.new()
	line.width = 4.0
	line.default_color = stroke_color
	line.name = "Stroke_" + edge_name
	
	match edge_name:
		"top":
			line.points = [Vector2(0, 0), Vector2(Global.cell_size, 0)]
		"bottom":
			line.points = [Vector2(0, Global.cell_size), Vector2(Global.cell_size, Global.cell_size)]
		"left":
			line.points = [Vector2(0, 0), Vector2(0, Global.cell_size)]
		"right":
			line.points = [Vector2(Global.cell_size, 0), Vector2(Global.cell_size, Global.cell_size)]
	
	block.add_child(line)


# 【获取深色描边颜色】根据颜色ID返回同色系的深色版本
func get_dark_stroke_color(color_id: int):
	match color_id:
		1:
			return Color(0.8, 0.5, 0.0, 0.9)
		2:
			return Color(0.3, 0.6, 0.2, 0.9)
		3:
			return Color(0.1, 0.4, 0.2, 0.9)
		4:
			return Color(0.1, 0.2, 0.6, 0.9)
		5:
			return Color(0.6, 0.1, 0.1, 0.9)
		6:
			return Color(0.7, 0.3, 0.0, 0.9)
		_:
			return Color(0.2, 0.2, 0.2, 0.9)


# ============================================================
# 第六部分：保存关卡（JSON 文件）
# TODO 保存关卡到蓝图
# ============================================================

func save_level(level_name: String, save_path: String = "blueprint") -> bool:
	var level_data = {
		"width": len(grid_data[0]) if grid_data.size() > 0 else 0,
		"height": grid_data.size(),
		"grid_data": grid_data,
		"locked_cells": locked_coords_to_list()
	}
	
	var dir_path = ""
	match save_path:
		"blueprint":
			dir_path = "res://levels/blueprint/"
		"official":
			dir_path = "res://levels/official/"
		"custom":
			dir_path = "user://levels/"
		_:
			dir_path = "res://levels/blueprint/"
	
	var dir = DirAccess.open(dir_path)
	if dir == null:
		DirAccess.make_dir_absolute(dir_path)
		print("【保存】创建目录:", dir_path)
	
	var file_path = dir_path + level_name + ".json"
	var file = FileAccess.open(file_path, FileAccess.WRITE)
	
	if file:
		var json_text = JSON.stringify(level_data)
		file.store_string(json_text)
		file.close()
		print("【保存】关卡已保存到:", file_path)
		return true
	else:
		print("【保存】失败！无法创建文件:", file_path)
		return false


# 【辅助函数】把锁定状态的二维数组转换成坐标列表
# 因为 JSON 里用坐标列表比二维数组更直观
# 例子：[[false,true],[false,false]] → [{"x":1, "y":0}]
func locked_coords_to_list() -> Array:
	var coords = []
	
	# 遍历所有格子
	for y in range(locked_cells.size()):
		for x in range(len(locked_cells[y])):
			# 如果被锁定，就把坐标加进去
			if locked_cells[y][x]:
				coords.append({"x": x, "y": y})
	
	return coords

# ============================================================
# 第七部分：外部调用接口（给工具栏按钮用的）
# ============================================================

# 切换工具（工具栏按钮调用这个）
# 参数：tool_id=工具编号（0=画笔，1=橡皮，2=锁定，3=切割）
func select_tool(tool_id: int):
	current_tool = tool_id
	update_color_panel_visibility()

func update_color_panel_visibility():
	if not editor_toolbar:
		return
	
	var color_nodes = [
		"ColorLabel",
		"Color1Button", "Color2Button", "Color3Button", "Color4Button",
		"Color5Button", "Color6Button", "Color7Button", "Color8Button"
	]
	
	var visible = current_tool != 1
	
	for node_name in color_nodes:
		var node = editor_toolbar.get_node_or_null(node_name)
		if node:
			node.visible = visible
	print("【工具栏】切换到工具:", current_tool, 
			["(画笔)", "(橡皮)", "(锁定)", "(切割)"][current_tool])


# 切换颜色（颜色选择按钮调用这个）
# 参数：color_id=颜色编号
func select_color(color_id: int):
	current_color_id = color_id
	print("【工具栏】切换到颜色ID:", color_id)


# 一键生成关卡按钮调用这个
func on_generate_button_pressed():
	generate_level()

## TODO 预览模式按钮
# 应该连接到其它场景里（preview.tscn），进入预览模式就开始拆分拼图→生成场景和初始棋盘→拖拽拼接
# 目前只有一个显示按钮的作用
func on_preview_button_pressed():
	is_preview_mode = true
	is_editing = false
	if editor_toolbar:
		var generate_btn = editor_toolbar.get_node_or_null("GenerateButton")
		var preview_btn = editor_toolbar.get_node_or_null("PreviewButton")
		var exit_preview_btn = editor_toolbar.get_node_or_null("ExitPreviewButton")
		if generate_btn: generate_btn.visible = true
		if preview_btn: preview_btn.visible = false
		if exit_preview_btn: exit_preview_btn.visible = true
	print("【预览模式】已进入预览模式")

func on_exit_preview_button_pressed():
	is_preview_mode = false
	is_editing = true
	if editor_toolbar:
		var generate_btn = editor_toolbar.get_node_or_null("GenerateButton")
		var preview_btn = editor_toolbar.get_node_or_null("PreviewButton")
		var exit_preview_btn = editor_toolbar.get_node_or_null("ExitPreviewButton")
		if generate_btn: generate_btn.visible = false
		if preview_btn: preview_btn.visible = true
		if exit_preview_btn: exit_preview_btn.visible = false
	print("【预览模式】已退出预览模式")


## TODO 保存关卡按钮调用这个函数，跳转到SaveDialog.gd进行操作
# 应当在SaveDialog.gd实现
# 1.“保存初始化棋盘内容的参数（即二维数组）”的功能，参数保存到levels/blueprint文件夹里，
# tscn读取（levels/...）时直接读取参数然后初始化棋盘；
# 2.自动保存功能
func on_save_button_pressed():
	# 编辑已有蓝图：直接保存，不弹窗
	if Global.is_editing_existing_blueprint and Global.current_blueprint_path != "":
		_save_to_blueprint()
		return
	
	# 新建蓝图：打开 SaveDialog 让用户输入名字
	var save_dialog = get_node_or_null("../SaveDialog")
	if save_dialog:
		save_dialog.visible = true
		save_dialog.get_node("DialogPanel/NameInput").text = ""
		save_dialog.get_node("DialogPanel/NameInput").editable = true
		save_dialog.get_node("DialogPanel/ErrorLabel").visible = false
	else:
		save_level("custom_level_" + str(Time.get_unix_time_from_system()))

func _save_to_blueprint():
	var success = BlueprintSaver.save_from_controller(self, Global.current_blueprint_path, Global.current_blueprint_name)
	if success:
		_auto_save_to_global()
		_show_toast("已保存")
	else:
		_show_toast("保存失败")

func _show_toast(message: String):
	var toast = Label.new()
	toast.text = message
	toast.horizontal_alignment = 1
	toast.vertical_alignment = 1
	toast.add_theme_color_override("font_color", Color.WHITE)
	toast.add_theme_font_size_override("font_size", 24)
	
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.7)
	bg.size = Vector2(200, 50)
	
	bg.add_child(toast)
	toast.anchors_preset = 15
	toast.offset_left = 0
	toast.offset_top = 0
	toast.offset_right = 0
	toast.offset_bottom = 0
	
	if grid_manager:
		bg.position = Vector2(
			(grid_manager.size.x - bg.size.x) / 2,
			grid_manager.size.y * 0.8
		)
	else:
		bg.position = Vector2(400, 500)
	bg.z_index = 999
	
	get_parent().add_child(bg)
	
	var timer = get_tree().create_timer(1.5)
	timer.timeout.connect(func():
		if is_instance_valid(bg):
			bg.queue_free()
	)

func _on_save_confirmed(level_name: String):
	var save_dialog = get_node_or_null("../SaveDialog")
	if save_dialog:
		save_dialog.visible = false
	_auto_save_to_global()
	print("【保存】关卡已保存:", level_name)

func _on_save_canceled():
	var save_dialog = get_node_or_null("../SaveDialog")
	if save_dialog:
		save_dialog.visible = false


# 重置棋盘按钮调用这个
func on_reset_button_pressed():
	# TODO 这里的参数需要改成用户输入的内容（改变格子大小）
	var w = len(grid_data[0]) if grid_data.size() > 0 else 4
	var h = grid_data.size() if grid_data.size() > 0 else 4
	initialize_grid_data(w, h)
	grid_manager.generate_grid(w, h)
	update_demand_bars()
	print("【工具栏】棋盘已重置")
	
	# 自动保存操作
	_auto_save_to_global()
	print("【已自动保存当前数据】")
	

## 工具函数-自动保存
# 自动保存功能，保存当前的操作数据到Global单例，重复进入时仍能就上次的结果继续操作
# TODO 添加保存描边
func _auto_save_to_global():
	Global.current_edit_grid_data = grid_data.duplicate(true)
	Global.current_edit_locked_data = locked_cells.duplicate(true)
	Global.current_level_width = len(grid_data[0]) if grid_data.size() > 0 else 4
	Global.current_level_height = grid_data.size()
	
	# 如果是编辑已有蓝图，实时覆盖 JSON 文件
	if Global.is_editing_existing_blueprint and Global.current_blueprint_path != "":
		var file = FileAccess.open(Global.current_blueprint_path, FileAccess.WRITE)
		if file:
			var data = {
				"name": Global.current_blueprint_name,
				"width": Global.current_level_width,
				"height": Global.current_level_height,
				"grid_data": Global.current_edit_grid_data,
				"locked_cells": _locked_to_coords(Global.current_edit_locked_data),
				"saved_at": Time.get_unix_time_from_system()
			}
			file.store_string(JSON.stringify(data, "  "))
			file.close()

# 需要添加这个辅助函数（如果没有的话）
func _locked_to_coords(locked_grid: Array) -> Array:
	var coords = []
	for y in range(locked_grid.size()):
		for x in range(len(locked_grid[y])):
			if locked_grid[y][x]:
				coords.append({"x": x, "y": y})
	return coords
