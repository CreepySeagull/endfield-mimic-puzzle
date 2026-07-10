# ============================================================
# BlueprintActionDialog.gd
# 蓝图操作对话框脚本
# 
# 功能：
#   - 显示重命名、删除、上传三个操作按钮
#   - 重命名：切换到输入面板，确认后调用 BlueprintActions.rename()
#   - 删除：直接调用 BlueprintActions.delete()，删除后刷新列表
#   - 上传：预留接口，当前禁用
# 
# 信号：
#   action_confirmed(action_type: String, success: bool)
#     - action_type: "rename", "delete", "upload"
#     - success: 操作是否成功
# 
# 使用方式：
#   var dialog = preload("res://scenes/BlueprintActionDialog.tscn").instantiate()
#   dialog.set_blueprint_path(file_path)
#   add_child(dialog)
#   dialog.visible = true
#   dialog.action_confirmed.connect(_on_action_confirmed)
# ============================================================
class_name BlueprintActionDialog
extends Control

# 信号定义
signal action_confirmed(action_type: String, success: bool)


# 当前操作的蓝图文件路径
var current_file_path: String = ""


# ============================================================
# 设置当前操作的蓝图文件路径
# ============================================================
func set_blueprint_path(file_path: String):
	current_file_path = file_path


# ============================================================
# 显示对话框
# ============================================================
func show_dialog():
	# 重置界面状态
	$DialogPanel/RenameInput.visible = false
	$DialogPanel/RenameButton.visible = true
	$DialogPanel/DeleteButton.visible = true
	$DialogPanel/UploadButton.visible = true
	
	# 清空输入框
	$DialogPanel/RenameInput/NameInput.text = ""
	
	# 创建遮罩层（点击空白处关闭）
	_create_backdrop()
	
	# 显示对话框
	visible = true


# 创建全屏遮罩
func _create_backdrop():
	if has_node("Backdrop"):
		return
	var backdrop = ColorRect.new()
	backdrop.name = "Backdrop"
	backdrop.color = Color(0, 0, 0, 0.3)
	backdrop.set_anchors_preset(15)  # Full Rect
	backdrop.anchor_right = 1.0
	backdrop.anchor_bottom = 1.0
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	backdrop.gui_input.connect(_on_backdrop_input)
	# 放在最底层
	add_child(backdrop)
	move_child(backdrop, 0)

# 遮罩点击事件
func _on_backdrop_input(event: InputEvent):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		hide_dialog()


# ============================================================
# 隐藏对话框
# ============================================================
func hide_dialog():
	visible = false
	# 移除遮罩
	if has_node("Backdrop"):
		$Backdrop.queue_free()


# ============================================================
# 点击重命名按钮
# ============================================================
func _on_rename_button_pressed():
	# 隐藏操作按钮，显示输入面板
	$DialogPanel/RenameButton.visible = false
	$DialogPanel/DeleteButton.visible = false
	$DialogPanel/UploadButton.visible = false
	$DialogPanel/RenameInput.visible = true
	
	# 设置输入框初始值（当前蓝图名称）
	var current_name = BlueprintActions.get_name_from_path(current_file_path)
	$DialogPanel/RenameInput/NameInput.text = current_name
	$DialogPanel/RenameInput/NameInput.grab_focus()


# ============================================================
# 确认重命名
# ============================================================
func _on_confirm_rename_pressed():
	var new_name = $DialogPanel/RenameInput/NameInput.text.strip_edges()
	
	# 检查名称是否为空
	if new_name == "":
		print("【BlueprintActionDialog】重命名失败：名称不能为空")
		return
	
	# 调用重命名工具函数
	var success = BlueprintActions.rename(current_file_path, new_name)
	
	# 发送信号通知操作结果
	emit_signal("action_confirmed", "rename", success)
	
	# 隐藏对话框
	hide_dialog()


# ============================================================
# 取消重命名
# ============================================================
func _on_cancel_rename_pressed():
	# 隐藏输入面板，显示操作按钮
	$DialogPanel/RenameInput.visible = false
	$DialogPanel/RenameButton.visible = true
	$DialogPanel/DeleteButton.visible = true
	$DialogPanel/UploadButton.visible = true


# ============================================================
# 点击删除按钮
# ============================================================
func _on_delete_button_pressed():
	# 调用删除工具函数
	var success = BlueprintActions.delete(current_file_path)
	
	# 发送信号通知操作结果
	emit_signal("action_confirmed", "delete", success)
	
	# 隐藏对话框
	hide_dialog()
