extends Control

var level_parser = null
var editor_controller = null

func _ready():
	await get_tree().process_frame
	
	level_parser = get_node_or_null("LevelParser")
	if not level_parser:
		var parser_script = preload("res://scripts/LevelParser.gd")
		level_parser = Node.new()
		level_parser.name = "LevelParser"
		level_parser.script = parser_script
		add_child(level_parser)
	
	editor_controller = get_node_or_null("EditorController")
	
	if Global.selected_level_path != "":
		print("【主场景】加载关卡:", Global.selected_level_path)
		level_parser.load_level_from_file(Global.selected_level_path, editor_controller)
		Global.selected_level_path = ""

func _on_back_button_pressed():
	if Global.is_editing_existing_blueprint:
		get_tree().change_scene_to_file("res://scenes/Blueprint.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
