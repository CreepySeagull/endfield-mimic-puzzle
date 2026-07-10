extends Control

signal save_confirmed(level_name)
signal save_canceled()

func _on_save_button_pressed():
	var level_name = $DialogPanel/NameInput.text.strip_edges()
	
	# 编辑已有蓝图：直接覆盖原文件
	if Global.is_editing_existing_blueprint:
		_save_blueprint(Global.current_blueprint_path, Global.current_blueprint_name)
		return

	# 新建蓝图：需要用户输入名字
	if level_name == "":
		$DialogPanel/ErrorLabel.visible = true
		return
	
	var dir_path = "res://levels/blueprint/"
	if not DirAccess.dir_exists_absolute(dir_path):
		DirAccess.make_dir_absolute(dir_path)
	
	var file_path = dir_path + level_name + ".json"
	_save_blueprint(file_path, level_name)

func _save_blueprint(file_path: String, level_name: String):
	var file = FileAccess.open(file_path, FileAccess.WRITE)
	if not file:
		$DialogPanel/ErrorLabel.text = "保存失败：无法写入文件"
		$DialogPanel/ErrorLabel.visible = true
		return
	
	var data = {
		"name": level_name,
		"width": Global.current_level_width,
		"height": Global.current_level_height,
		"grid_data": Global.current_edit_grid_data.duplicate(true),
		"locked_cells": _locked_to_coords(Global.current_edit_locked_data),
		"saved_at": Time.get_unix_time_from_system()
	}
	file.store_string(JSON.stringify(data, "  "))
	file.close()
	
	# 保存成功后，确保编辑模式是已有蓝图模式
	Global.is_editing_existing_blueprint = true
	Global.current_blueprint_path = file_path
	Global.current_blueprint_name = level_name
	
	emit_signal("save_confirmed", level_name)
	visible = false

func _on_cancel_button_pressed():
	emit_signal("save_canceled")
	visible = false

func _on_name_input_text_changed():
	$DialogPanel/ErrorLabel.visible = false

func _locked_to_coords(locked_grid: Array) -> Array:
	var coords = []
	for y in range(locked_grid.size()):
		for x in range(len(locked_grid[y])):
			if locked_grid[y][x]:
				coords.append({"x": x, "y": y})
	return coords
