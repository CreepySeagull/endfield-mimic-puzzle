extends Node
# 只写extends Node，为“自动加载单例”，已在在项目设置 -> 自动加载（AutoLoad）中添加，命名为 Global。
# 未来所有关卡数据、当前使用的拼图图库都在这里统一管理（游戏里任何场景、任何时候都能用它存数据和拿数据）。
# 使用方法
# 在其他任何脚本里，直接写 Global.block_textures["red/else"]就能拿到那个图片；
# 写 Global.current_edit_grid_data 就能拿到当前编辑的数据

# 1. 所有拼图基础方块的外观图片（用字典管理，Key是名字，Value是图片路径或Texture）
var block_textures = {
	"red":preload("res://assets/blocks/red.png"),
	"orange": preload("res://assets/blocks/orange.png"),
	"yellow":preload("res://assets/blocks/yellow.png"),
	"corn":preload("res://assets/blocks/corn.png"),
	"chartreuse":preload("res://assets/blocks/chartreuse.png"),
	"green": preload("res://assets/blocks/green.png"),
	"blue":preload("res://assets/blocks/blue.png"),
	"pink":preload("res://assets/blocks/pink.png")
}

# 基础方块的大小（px）和相互之间的间隔（px）
var cell_size = 80
var gap = 2

# 2. 储存当前正在编辑/游玩的数据
var current_edit_grid_data = []    # 记录哪些格子被填了、填的是什么数字
var current_edit_locked_data = []  # 记录哪些格子被锁了
# TODO 后需要修改为用户输入的格式
var current_level_width = 4
var current_level_height = 4

# 编辑模式标识
var is_editing_existing_blueprint = false   # true=编辑已有蓝图，false=新建蓝图
var current_blueprint_path = ""              # 当前正在编辑的蓝图文件路径（如 "res://levels/blueprint/my_level.json"）
var current_blueprint_name = ""              # 当前蓝图的名字（如 "my_level"）

# 3. 储存已经设计好并保存的正式关卡列表
var saved_levels = []              # 这个数组里存放的是一个个字典

# 5. 跨场景传递数据：选中的关卡路径
var selected_level_path = ""

# 4. 方便调试用的打印函数（可选）
func log_msg(msg):
	print("[Global] " + str(msg))

# 字典定义数据结构 假设案例如下：
# 用LevelParser.gd脚本读取字典。
# 假设您设计了一个 4x4 的关卡，结构如下：
var my_level = {
	"width": 4,
	"height": 4,
	"grid_data": [
		[1, 1, 2, 2],
		[1, 0, 2, 2],
		[3, 3, 0, 0],
		[3, 3, 0, 0]
	],
	"locked_cells": [
		{"x": 1, "y": 1},
		{"x": 1, "y": 2}
	]
}
