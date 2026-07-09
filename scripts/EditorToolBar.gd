extends Control
# ============================================================
# 编辑器工具栏脚本
# 作用：提供按钮界面，让用户选择工具、颜色，以及生成/保存关卡
# 连接方式：按钮的 pressed 信号连接到本脚本的函数，
#           本脚本再调用 EditorController 的对应函数
# ============================================================

# ---------- 引用变量 ----------
# EditorController 的引用（通过编辑器拖拽绑定）
@export var editor_controller : Node

# 当前选中的工具按钮（用来高亮显示）
var current_tool_button : Button = null

# 当前选中的颜色按钮（用来高亮显示）
var current_color_button : Button = null

# ===========================================================
# “我的蓝图”按钮
func _on_blueprint_button_pressed():
	get_tree().change_scene_to_file("res://scenes/Blueprint.tscn")

# ============================================================
# 工具按钮函数（画笔/橡皮/锁定/切割）
# ============================================================

# 画笔按钮被点击时调用
func _on_brush_button_pressed():
	if editor_controller:
		editor_controller.select_tool(0)  # 0 = 画笔
		highlight_tool_button("BrushButton")


# 橡皮按钮被点击时调用
func _on_eraser_button_pressed():
	if editor_controller:
		editor_controller.select_tool(1)  # 1 = 橡皮
		highlight_tool_button("EraserButton")


# 锁定按钮被点击时调用
func _on_lock_button_pressed():
	if editor_controller:
		editor_controller.select_tool(2)  # 2 = 锁定
		highlight_tool_button("LockButton")


# 切割按钮被点击时调用
func _on_cut_button_pressed():
	if editor_controller:
		editor_controller.select_tool(3)  # 3 = 切割
		highlight_tool_button("CutButton")


# ============================================================
# 颜色按钮函数（8种颜色）
# ============================================================

# 颜色1（黄色）
func _on_color1_button_pressed():
	if editor_controller:
		editor_controller.select_color(1)
		highlight_color_button("Color1Button")

# 颜色2（黄绿色）
func _on_color2_button_pressed():
	if editor_controller:
		editor_controller.select_color(2)
		highlight_color_button("Color2Button")

# 颜色3（绿色）
func _on_color3_button_pressed():
	if editor_controller:
		editor_controller.select_color(3)
		highlight_color_button("Color3Button")

# 颜色4（蓝色）
func _on_color4_button_pressed():
	if editor_controller:
		editor_controller.select_color(4)
		highlight_color_button("Color4Button")

# 颜色5（红色）
func _on_color5_button_pressed():
	if editor_controller:
		editor_controller.select_color(5)
		highlight_color_button("Color5Button")

# 颜色6（橙色）
func _on_color6_button_pressed():
	if editor_controller:
		editor_controller.select_color(6)
		highlight_color_button("Color6Button")

# 颜色7（玉米色）
func _on_color7_button_pressed():
	if editor_controller:
		editor_controller.select_color(7)
		highlight_color_button("Color7Button")

# 颜色8（粉色）
func _on_color8_button_pressed():
	if editor_controller:
		editor_controller.select_color(8)
		highlight_color_button("Color8Button")


# ============================================================
# 操作按钮函数（生成关卡/保存/重置）
# ============================================================

# 生成关卡按钮
func _on_generate_button_pressed():
	if editor_controller:
		editor_controller.on_generate_button_pressed()


# 保存关卡按钮
func _on_save_button_pressed():
	if editor_controller:
		editor_controller.on_save_button_pressed()


# 重置棋盘按钮
func _on_reset_button_pressed():
	if editor_controller:
		editor_controller.on_reset_button_pressed()

func _on_preview_button_pressed():
	if editor_controller:
		editor_controller.on_preview_button_pressed()

func _on_exit_preview_button_pressed():
	if editor_controller:
		editor_controller.on_exit_preview_button_pressed()


# ============================================================
# 辅助函数（高亮显示选中的按钮）
# ============================================================

# 高亮当前选中的工具按钮
# 参数：button_name=按钮节点的名字
func highlight_tool_button(button_name: String):
	# 先取消之前的高亮
	if current_tool_button:
		current_tool_button.modulate = Color.WHITE
	
	# 找到新按钮并高亮
	var btn = get_node(button_name)
	if btn:
		btn.modulate = Color(0.8, 1.0, 0.8)  # 淡绿色表示选中
		current_tool_button = btn


# 高亮当前选中的颜色按钮
func highlight_color_button(button_name: String):
	# 先取消之前的高亮
	if current_color_button:
		current_color_button.modulate = Color.WHITE
	
	# 找到新按钮并高亮
	var btn = get_node(button_name)
	if btn:
		btn.modulate = Color(1.0, 1.0, 0.8)  # 淡黄色表示选中
		current_color_button = btn
