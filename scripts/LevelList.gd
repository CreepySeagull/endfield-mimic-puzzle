extends Control

var current_mode = "official"

func _ready():
	load_levels()

func load_levels():
	var level_container = $LevelContainer
	for child in level_container.get_children():
		child.queue_free()
	
	if current_mode == "official":
		var found = load_levels_from_path("res://levels/official/", "官方关卡 ")
		if not found:
			# TODO 这个函数改成前端显示函数
			load_levels_from_path("", "暂无关卡 ")
	elif current_mode == "custom":
		# TODO 之后会添加玩家自己设置的关卡
		load_levels_from_path("user://levels/", "")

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

func _on_official_button_pressed():
	current_mode = "official"
	$ModePanel/OfficialButton.modulate = Color(0.8, 1.0, 0.8)
	$ModePanel/CustomButton.modulate = Color.WHITE
	load_levels()

func _on_custom_button_pressed():
	current_mode = "custom"
	$ModePanel/OfficialButton.modulate = Color.WHITE
	$ModePanel/CustomButton.modulate = Color(0.8, 1.0, 0.8)
	load_levels()

func _on_back_button_pressed():
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
