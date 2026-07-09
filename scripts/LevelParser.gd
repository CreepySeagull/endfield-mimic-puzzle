extends Node
class_name LevelParser

func parse_level(level_dict, editor_controller = null):
	var w = level_dict["width"]
	var h = level_dict["height"]
	var data = level_dict["grid_data"]
	var locked = level_dict["locked_cells"]
	
	var grid_manager = get_tree().get_first_node_in_group("grid_manager")
	
	if grid_manager:
		grid_manager.generate_grid(w, h)
		grid_manager.apply_level_data(data, editor_controller)
		
		for lock_pos in locked:
			var bx = lock_pos["x"]
			var by = lock_pos["y"]
			var block = grid_manager.get_block_at(bx, by)
			if block:
				block.set_locked(true)
				if editor_controller and by < len(editor_controller.locked_cells) and bx < len(editor_controller.locked_cells[by]):
					editor_controller.locked_cells[by][bx] = true

func load_level_from_file(file_path: String, editor_controller = null):
	var file = FileAccess.open(file_path, FileAccess.READ)
	if not file:
		print("【加载关卡】无法打开文件:", file_path)
		return null
	
	var json_text = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var result = json.parse(json_text)
	if result != OK:
		print("【加载关卡】JSON解析失败:", json.error_string)
		return null
	
	var level_dict = json.data
	parse_level(level_dict, editor_controller)
	return level_dict
