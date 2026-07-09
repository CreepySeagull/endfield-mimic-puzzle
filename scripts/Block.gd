extends Control

var grid_x : int
var grid_y : int
var is_locked : bool = false
var belongs_to_puzzle_id : int = -1 # 告诉系统它属于第几块拼图（同一个ID的会一起移动）

@onready var texture_rect = $TextureRect   # Block场景下有TextureRect
@onready var lock_icon = $LockIcon         # 假设你放了一个锁定图标在Block里，默认隐藏
# TODO 还没把锁定图标放进来

# 初始化位置，由GridManager调用
func init_pos(x, y):
	grid_x = x
	grid_y = y
	set_default_background()

# 专门用来改变这个格子的锁定状态
func set_locked(locked: bool):
	is_locked = locked
	if lock_icon:
		lock_icon.visible = locked
	if locked:
		modulate = Color(0.7, 0.7, 0.7) 
	else:
		modulate = Color.WHITE

# 专门用来更换图片（编辑器里画图时用到）
func set_texture(new_texture):
	texture_rect.texture = new_texture

# 设置默认背景（让空白格子也能看见）
func set_default_background():
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.3, 0.3, 0.3)
	style.border_width_left = 1
	style.border_width_right = 1
	style.border_width_top = 1
	style.border_width_bottom = 1
	style.border_color = Color(0.5, 0.5, 0.5)
	add_theme_stylebox_override("normal", style)
