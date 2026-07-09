extends Control

signal save_confirmed(level_name)
signal save_canceled()

## 确认保存
# TODO
# 1.“保存初始化棋盘内容的参数（即二维数组）”的功能，
#	参数保存到levels/blueprint文件夹里，
#	之后重新写个tscn读取（levels/...）时直接读取参数的gd文件，然后初始化棋盘的代码就能通用了；
# 2.自动保存功能（_self_save_running()）
# #“res://levels/blueprint/ 是只读项目内目录，能写。运行时若要写 user:// 改路径即可”
@export var editor_controller_path : NodePath

#func _on_save_button_pressed():
	## strip_edges：去掉字符串首尾空白字符
	#var level_name = $DialogPanel/NameInput.text.strip_edges()
	#if level_name == "":
		#$DialogPanel/ErrorLabel.visible = true
		#return
#
	## 1) 落盘到 res://levels/blueprint/<name>.json
	#var dir_path = "res://levels/blueprint/"
	#if not DirAccess.dir_exists_absolute(dir_path):
		#DirAccess.make_dir_absolute(dir_path)
#
	#var editor = get_node_or_null(editor_controller_path)
	#var data = {
		#"name": level_name,
		#"width": Global.current_level_width,
		#"height": Global.current_level_height,
		#"grid_data": Global.current_edit_grid_data,
		#"locked_cells": _locked_to_coords(Global.current_edit_locked_data),
		#"saved_at": Time.get_unix_time_from_system()
	#}
	#var file = FileAccess.open(dir_path + level_name + ".json", FileAccess.WRITE)
	#if file:
		#file.store_string(JSON.stringify(data, "  "))
		#file.close()
	#else:
		#$DialogPanel/ErrorLabel.text = "保存失败：无法写入文件"
		#$DialogPanel/ErrorLabel.visible = true
		#return
#
	#emit_signal("save_confirmed", level_name)
	#get_tree().change_scene_to_file("res://scenes/main.tscn")
func _on_save_button_pressed():
	var level_name = $DialogPanel/NameInput.text.strip_edges()
	
	# 编辑已有蓝图：直接覆盖原文件，不需要用户输入名字
	if Global.is_editing_existing_blueprint:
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
			emit_signal("save_confirmed", Global.current_blueprint_name)
			get_tree().change_scene_to_file("res://scenes/main.tscn")
		else:
			$DialogPanel/ErrorLabel.text = "保存失败：无法写入文件"
			$DialogPanel/ErrorLabel.visible = true
		return

	# 新建蓝图：需要用户输入名字
	if level_name == "":
		$DialogPanel/ErrorLabel.visible = true
		return
	
	# 创建新 JSON 文件
	var dir_path = "res://levels/blueprint/"
	if not DirAccess.dir_exists_absolute(dir_path):
		DirAccess.make_dir_absolute(dir_path)
	
	var file = FileAccess.open(dir_path + level_name + ".json", FileAccess.WRITE)
	if file:
		var data = {
			"name": level_name,
			"width": Global.current_level_width,
			"height": Global.current_level_height,
			"grid_data": Global.current_edit_grid_data,
			"locked_cells": _locked_to_coords(Global.current_edit_locked_data),
			"saved_at": Time.get_unix_time_from_system()
		}
		file.store_string(JSON.stringify(data, "  "))
		file.close()

		# 保存成功后，设置编辑模式标识（下次保存就变成覆盖模式）
		Global.is_editing_existing_blueprint = true
		Global.current_blueprint_path = dir_path + level_name + ".json"
		Global.current_blueprint_name = level_name

		emit_signal("save_confirmed", level_name)
		get_tree().change_scene_to_file("res://scenes/main.tscn")
	else:
		$DialogPanel/ErrorLabel.text = "保存失败：无法写入文件"
		$DialogPanel/ErrorLabel.visible = true

## 转化二维数组的辅助工具函数
func _locked_to_coords(locked_grid: Array) -> Array:
	var coords = []
	for y in range(locked_grid.size()):
		for x in range(len(locked_grid[y])):
			if locked_grid[y][x]:
				coords.append({"x": x, "y": y})
	return coords

func _on_cancel_button_pressed():
	# 取消不做写盘，但 _auto_save_to_global 已经在编辑过程中持续写 Global 了
	emit_signal("save_canceled")
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_name_input_text_changed():
	$DialogPanel/ErrorLabel.visible = false
