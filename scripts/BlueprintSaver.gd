# ============================================================
# BlueprintSaver.gd
# 蓝图保存工具类
# 
# 功能：
#   - 静态方法保存蓝图数据到 JSON 文件
#   - 自动处理目录创建
#   - 支持从 EditorController 的 grid_data/locked_cells 直接保存
#   - 返回保存结果状态
# 
# 使用方式：
#   # 保存到指定路径
#   var success = BlueprintSaver.save(grid_data, locked_cells, "res://levels/blueprint/my_level.json", "my_level")
#   
#   # 如果是在 EditorController 中，还可以用便捷方法
#   var success = BlueprintSaver.save_from_controller(editor_controller, file_path, level_name)
# ============================================================
class_name BlueprintSaver


# ============================================================
# 保存蓝图数据到文件
# 
# 参数：
#   grid_data: Array - 棋盘数据二维数组，格式 [[color_id, ...], ...]
#   locked_cells: Array - 锁定状态二维数组，格式 [[bool, ...], ...]
#   file_path: String - 完整文件路径（包含 .json 后缀）
#   level_name: String - 关卡名称（显示用）
# 
# 返回：
#   bool - 保存成功返回 true，失败返回 false
# ============================================================
static func save(grid_data: Array, locked_cells: Array, file_path: String, level_name: String) -> bool:
    # 确保目录存在
    var dir_path = file_path.get_base_dir()
    if not DirAccess.dir_exists_absolute(dir_path):
        DirAccess.make_dir_absolute(dir_path)
    
    # 打开文件准备写入
    var file = FileAccess.open(file_path, FileAccess.WRITE)
    if not file:
        print("【BlueprintSaver】保存失败：无法打开文件 ", file_path)
        return false
    
    # 构建保存数据结构
    var width = len(grid_data[0]) if grid_data.size() > 0 else 4
    var height = grid_data.size()
    
    var data = {
        "name": level_name,                      # 关卡名称
        "width": width,                          # 棋盘宽度
        "height": height,                        # 棋盘高度
        "grid_data": grid_data.duplicate(true),  # 棋盘数据（深拷贝）
        "locked_cells": _locked_to_coords(locked_cells),  # 锁定坐标列表
        "saved_at": Time.get_unix_time_from_system()  # 保存时间戳
    }
    
    # 写入 JSON 字符串，带缩进格式
    file.store_string(JSON.stringify(data, "  "))
    file.close()
    
    print("【BlueprintSaver】保存成功：", file_path)
    return true


# ============================================================
# 从 EditorController 直接保存（便捷方法）
# 
# 参数：
#   controller: EditorController - 编辑器控制器实例
#   file_path: String - 完整文件路径
#   level_name: String - 关卡名称
# 
# 返回：
#   bool - 保存成功返回 true，失败返回 false
# ============================================================
static func save_from_controller(controller, file_path: String, level_name: String) -> bool:
    return save(controller.grid_data, controller.locked_cells, file_path, level_name)


# ============================================================
# 将锁定状态二维数组转换为坐标列表
# 
# 原因：直接保存二维数组会占用较多空间，且锁定的格子通常很少
#       转换为坐标列表格式更简洁：[{"x": 0, "y": 0}, ...]
# 
# 参数：
#   locked_grid: Array - 锁定状态二维数组
# 
# 返回：
#   Array - 锁定格子的坐标列表
# ============================================================
static func _locked_to_coords(locked_grid: Array) -> Array:
    var coords = []
    for y in range(locked_grid.size()):
        for x in range(len(locked_grid[y])):
            if locked_grid[y][x]:
                coords.append({"x": x, "y": y})
    return coords


# ============================================================
# 将坐标列表转换回锁定状态二维数组
# 
# 参数：
#   coords: Array - 锁定格子的坐标列表
#   height: int - 棋盘高度
#   width: int - 棋盘宽度
# 
# 返回：
#   Array - 锁定状态二维数组
# ============================================================
static func _coords_to_locked(coords: Array, height: int, width: int) -> Array:
    var locked = []
    for y in range(height):
        locked.append([])
        for x in range(width):
            locked[y].append(false)
    for coord in coords:
        locked[coord["y"]][coord["x"]] = true
    return locked


# ============================================================
# 加载蓝图数据
# 
# 参数：
#   file_path: String - 完整文件路径
# 
# 返回：
#   Dictionary - 包含 name, width, height, grid_data, locked_cells 的字典
#   null - 加载失败返回 null
# ============================================================
static func load(file_path: String):
    # 检查文件是否存在
    if not FileAccess.file_exists(file_path):
        print("【BlueprintSaver】加载失败：文件不存在 ", file_path)
        return null
    
    # 打开文件读取
    var file = FileAccess.open(file_path, FileAccess.READ)
    if not file:
        print("【BlueprintSaver】加载失败：无法打开文件 ", file_path)
        return null
    
    # 读取文件内容
    var json_text = file.get_as_text()
    file.close()
    
    # 解析 JSON
    var json = JSON.new()
    var result = json.parse(json_text)
    if result != OK:
        print("【BlueprintSaver】加载失败：JSON 解析错误 - ", json.error_string)
        return null
    
    # 返回解析后的数据
    return json.data
