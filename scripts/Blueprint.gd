extends Control

# 返回键
func _on_back_button_pressed():
	get_tree().change_scene_to_file("res://scenes/main.tscn")

## TODO 显示所有蓝图（循环遍历blueprint文件夹里的文件并输出预览图、蓝图名字）
# 预览图能否在保存时发送快照解决
# 使用统一展示UI
# 改的LevelLists代码
func _ready():
	load_levels()

func load_levels():
	var level_container = $LevelContainer
	for child in level_container.get_children():
		child.queue_free()
	
	load_levels_from_path("res://levels/blueprint/", "蓝图关卡 ")

func load_levels_from_path(path: String, prefix: String) -> bool:
	var level_container = $LevelContainer
	var dir = DirAccess.open(path)
	if not dir:
		return false
	
	var found_any = false
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		if file_name.ends_with(".json"):
			var level_name = file_name.get_basename()
			add_level_item(prefix + level_name, path + file_name)
			found_any = true
		file_name = dir.get_next()
	dir.list_dir_end()
	return found_any

func add_level_item(display_name: String, file_path: String):
	var level_container = $LevelContainer
	var button = Button.new()
	button.text = display_name
	button.custom_minimum_size = Vector2(300, 60)
	button.add_theme_font_size_override("font_size", 24)
	button.pressed.connect(_on_level_button_pressed.bind(file_path))
	level_container.add_child(button)

func _on_level_button_pressed(file_path: String):
	Global.selected_level_path = file_path
	print("选择关卡:", file_path)
	get_tree().change_scene_to_file("res://scenes/main.tscn")


## 蓝图加载
# 读取JSON初始化棋盘
# 加一个 _load_blueprint(path) 函数：
func _load_blueprint(path):
	var content = FileAccess.get_file_as_string(path)
	var data = JSON.parse_string(content)
	#下面的editor_controller尚未声明
	#grid_manager.apply_level_data(data["grid_data"], editor_controller)
