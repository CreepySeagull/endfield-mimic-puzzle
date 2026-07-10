# ============================================================
# Blueprint.gd
# 蓝图列表界面脚本
# 
# 功能：
#   - 加载并显示 res://levels/blueprint/ 目录下的所有蓝图
#   - 每个蓝图显示名称和操作按钮（❀）
#   - 点击蓝图名称进入编辑模式
#   - 点击操作按钮弹出对话框（重命名/删除/上传）
#   - 重命名或删除后自动刷新列表
# 
# 场景结构依赖：
#   Blueprint (Control)
#   ├── LevelContainer (VBoxContainer)  - 蓝图列表容器
#   └── ActionDialog (BlueprintActionDialog)  - 操作对话框
# ============================================================
extends Control


# 操作对话框实例
var action_dialog: BlueprintActionDialog = null


# ============================================================
# 返回主菜单
# ============================================================
func _on_back_button_pressed():
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")


# ============================================================
# 初始化场景
# ============================================================
func _ready():
	# 初始化操作对话框
	_init_action_dialog()
	
	# 加载蓝图列表
	load_levels()


# ============================================================
# 初始化操作对话框
# ============================================================
func _init_action_dialog():
	var dialog_scene = preload("res://scenes/BlueprintActionDialog.tscn")
	action_dialog = dialog_scene.instantiate()
	add_child(action_dialog)
	
	# 连接对话框信号
	action_dialog.action_confirmed.connect(_on_action_confirmed)


# ============================================================
# 加载蓝图列表
# ============================================================
func load_levels():
	var level_container = $LevelContainer
	
	# 清空旧列表
	for child in level_container.get_children():
		child.queue_free()
	
	# 从蓝图目录加载
	load_levels_from_path("res://levels/blueprint/", "")


# ============================================================
# 从指定目录加载蓝图
# 
# 参数：
#   path: String - 目录路径
#   prefix: String - 显示名称前缀
# 
# 返回：
#   bool - 是否加载到了文件
# ============================================================
func load_levels_from_path(path: String, prefix: String) -> bool:
	var level_container = $LevelContainer
	var dir = DirAccess.open(path)
	if not dir:
		return false
	
	# 收集所有文件名并排序，保证列表顺序稳定
	var file_names = []
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		if file_name.ends_with(".json"):
			file_names.append(file_name)
		file_name = dir.get_next()
	dir.list_dir_end()
	
	# 排序文件名（按字母顺序）
	file_names.sort()
	
	# 按排序后的顺序添加
	for fn in file_names:
		var level_name = fn.get_basename()
		add_level_item(prefix + level_name, path + fn)
	
	return file_names.size() > 0


# ============================================================
# 添加单个蓝图条目到列表
# 
# 创建的节点结构：
#   LevelItem (HBoxContainer)
#   ├── LevelButton (Button)          - 蓝图名称按钮
#   └── ActionButton (Button)         - 操作按钮（❀）
# 
# 参数：
#   display_name: String - 显示名称
#   file_path: String - 文件完整路径
# ============================================================
func add_level_item(display_name: String, file_path: String):
	var level_container = $LevelContainer
	
	# 创建水平容器，放名称按钮和操作按钮
	var item_container = HBoxContainer.new()
	item_container.custom_minimum_size = Vector2(300, 60)
	item_container.name = "LevelItem_" + display_name
	
	# 创建蓝图名称按钮
	var level_button = Button.new()
	level_button.text = display_name
	level_button.custom_minimum_size = Vector2(250, 60)
	level_button.add_theme_font_size_override("font_size", 24)
	level_button.pressed.connect(_on_level_button_pressed.bind(file_path))
	item_container.add_child(level_button)
	
	# 创建操作按钮（❀）
	var action_button = Button.new()
	action_button.text = "❀"
	action_button.custom_minimum_size = Vector2(40, 60)
	action_button.add_theme_font_size_override("font_size", 24)
	action_button.pressed.connect(_on_action_button_pressed.bind(file_path))
	item_container.add_child(action_button)
	
	# 添加到容器
	level_container.add_child(item_container)


# ============================================================
# 点击蓝图名称按钮 - 进入编辑模式
# 
# 参数：
#   file_path: String - 蓝图文件路径
# ============================================================
func _on_level_button_pressed(file_path: String):
	# 使用 BlueprintSaver 加载蓝图数据
	var data = BlueprintSaver.load(file_path)
	if data:
		# 将数据存入 Global，供 EditorController 恢复
		Global.current_edit_grid_data = data["grid_data"]
		Global.current_level_width = data["width"]
		Global.current_level_height = data["height"]
		Global.current_edit_locked_data = BlueprintSaver._coords_to_locked(
			data["locked_cells"], data["height"], data["width"])
	
	# 设置编辑模式标识
	Global.is_editing_existing_blueprint = true
	Global.current_blueprint_path = file_path
	Global.current_blueprint_name = BlueprintActions.get_name_from_path(file_path)
	Global.selected_level_path = file_path
	
	# 跳转到编辑场景
	get_tree().change_scene_to_file("res://scenes/main.tscn")


# ============================================================
# 点击操作按钮（❀）- 弹出操作对话框
# 
# 参数：
#   file_path: String - 蓝图文件路径
# ============================================================
func _on_action_button_pressed(file_path: String):
	# 设置当前操作的蓝图路径
	action_dialog.set_blueprint_path(file_path)
	
	# 显示对话框
	action_dialog.show_dialog()


# ============================================================
# 操作对话框确认后的回调
# 
# 参数：
#   action_type: String - 操作类型（"rename", "delete", "upload"）
#   success: bool - 操作是否成功
# ============================================================
func _on_action_confirmed(action_type: String, success: bool):
	if success:
		print("【Blueprint】操作成功：", action_type)
		
		# 重命名或删除后刷新列表
		if action_type == "rename" or action_type == "delete":
			load_levels()
	else:
		print("【Blueprint】操作失败：", action_type)
