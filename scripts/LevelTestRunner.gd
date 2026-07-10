extends Node

var grid_manager = null
var editor_controller = null

func _ready():
	await get_tree().process_frame
	
	grid_manager = get_node("../GridManager")
	editor_controller = get_node("../EditorController")
	
	## LevelTestRunner.gd 无条件生成测试数据会覆盖蓝图数据，导致无法打开蓝图关卡
	# 增加判定，有蓝图数据时跳过测试数据生成
	if Global.selected_level_path != "" or Global.current_edit_grid_data.size() > 0:
		return
	
	if grid_manager:
		print("成功找到 GridManager 节点！开始生成测试关卡...")
		
		grid_manager.generate_grid(4, 4)
		
		var test_data = [
			[1, 1, 2, 2],
			[1, 0, 2, 2],
			[3, 3, 0, 0],
			[3, 3, 0, 0]
		]
		grid_manager.apply_level_data(test_data, editor_controller)

		for y in range(4):
			for x in range(4):
				if editor_controller and y < len(editor_controller.grid_data) and x < len(editor_controller.grid_data[y]):
					var color_id = editor_controller.grid_data[y][x]
					if color_id != 0:
						editor_controller.add_stroke_if_needed(x, y, color_id)

		var lock_block = grid_manager.get_block_at(1, 1)
		if lock_block:
			lock_block.set_locked(true)
			if editor_controller and 1 < len(editor_controller.locked_cells) and 1 < len(editor_controller.locked_cells[1]):
				editor_controller.locked_cells[1][1] = true
			print("成功锁定坐标 (1,1) 的格子！")
		
	else:
		print("【错误】找不到 '../GridManager' 节点！")
