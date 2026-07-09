extends Node

var grid_manager = null
var editor_controller = null

func _ready():
	await get_tree().process_frame
	
	grid_manager = get_node("../GridManager")
	editor_controller = get_node("../EditorController")
	
	if grid_manager:
		print("成功找到 GridManager 节点！开始生成测试关卡...")
		
		# TODO 用户通过点击按键输入参数改变棋盘大小
		# TODO 用户改变的大小参数还要保留不然重置棋盘会出bug
		grid_manager.generate_grid(4, 4)
		
		var test_data = [
			[1, 1, 2, 2],
			[1, 0, 2, 2],
			[3, 3, 0, 0],
			[3, 3, 0, 0]
		]
		grid_manager.apply_level_data(test_data, editor_controller)

		# 触发一次描边，让相邻同色块不画边、不同色或边界画边
		# TODO 检查擦除描边代码→GridManager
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
