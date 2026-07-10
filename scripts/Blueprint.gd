extends Control

func _on_back_button_pressed():
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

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
	var data = _load_blueprint(file_path)
	if data:
		Global.current_edit_grid_data = data["grid_data"]
		Global.current_level_width = data["width"]
		Global.current_level_height = data["height"]
		Global.current_edit_locked_data = _coords_to_locked(data["locked_cells"], data["height"], data["width"])
	
	Global.is_editing_existing_blueprint = true
	Global.current_blueprint_path = file_path
	Global.current_blueprint_name = file_path.get_file().replace(".json", "")
	Global.selected_level_path = file_path
	
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _load_blueprint(path: String):
	var file = FileAccess.open(path, FileAccess.READ)
	if not file:
		print("【加载失败】无法打开文件:", path)
		return null
	
	var json_text = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var result = json.parse(json_text)
	if result != OK:
		print("【加载失败】JSON解析错误:", json.error_string)
		return null
	
	return json.data

func _coords_to_locked(coords: Array, height: int, width: int) -> Array:
	var locked = []
	for y in range(height):
		locked.append([])
		for x in range(width):
			locked[y].append(false)
	for coord in coords:
		locked[coord["y"]][coord["x"]] = true
	return locked
