extends Control

func _on_start_button_pressed():
	get_tree().change_scene_to_file("res://scenes/LevelList.tscn")

func _on_edit_button_pressed():
	Global.is_editing_existing_blueprint = false
	Global.current_blueprint_path = ""
	Global.current_blueprint_name = ""
	Global.current_edit_grid_data = []
	Global.current_edit_locked_data = []
	Global.selected_level_path = ""
	get_tree().change_scene_to_file("res://scenes/main.tscn")

## 进入正式关卡
func _on_level_list_button_pressed():
	get_tree().change_scene_to_file("res://scenes/LevelList.tscn")

## 下面这种编辑模式标识应该在点击蓝图那里添加
#func _on_blueprint_button_pressed(blueprint_path):
	## 设置编辑模式标识
	#Global.is_editing_existing_blueprint = true
	#Global.current_blueprint_path = blueprint_path
	## 从路径提取名字（去掉路径和.json后缀）
	#Global.current_blueprint_name = blueprint_path.get_file().replace(".json", "")
	#Global.selected_level_path = blueprint_path
	#get_tree().change_scene_to_file("res://scenes/Blueprint.tscn")
func _on_blueprint_button_pressed():
	get_tree().change_scene_to_file("res://scenes/Blueprint.tscn")
