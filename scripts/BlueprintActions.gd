# ============================================================
# BlueprintActions.gd
# 蓝图操作工具类
# 
# 功能：
#   - 重命名蓝图文件
#   - 删除蓝图文件
#   - 上传蓝图到创意工坊（预留接口）
# 
# 使用方式：
#   # 重命名
#   var success = BlueprintActions.rename("res://levels/blueprint/old_name.json", "new_name")
#   
#   # 删除
#   var success = BlueprintActions.delete("res://levels/blueprint/my_level.json")
# ============================================================
class_name BlueprintActions


# ============================================================
# 重命名蓝图文件
# 
# 逻辑：
#   1. 检查原文件是否存在
#   2. 检查新文件名是否合法（不为空、不包含非法字符）
#   3. 检查新文件是否已存在
#   4. 读取原文件内容，更新 name 字段
#   5. 写入新文件
#   6. 删除原文件
# 
# 参数：
#   old_file_path: String - 原文件完整路径
#   new_name: String - 新名称（不含 .json 后缀）
# 
# 返回：
#   bool - 成功返回 true，失败返回 false
# ============================================================
static func rename(old_file_path: String, new_name: String) -> bool:
	# 检查原文件是否存在
	if not FileAccess.file_exists(old_file_path):
		print("【BlueprintActions】重命名失败：原文件不存在 ", old_file_path)
		return false
	
	# 检查新名称是否为空
	new_name = new_name.strip_edges()
	if new_name == "":
		print("【BlueprintActions】重命名失败：新名称不能为空")
		return false
	
	# 检查新名称是否包含非法字符（防止路径遍历攻击）
	if new_name.find("/") != -1 or new_name.find("\\") != -1 or new_name.find("..") != -1:
		print("【BlueprintActions】重命名失败：名称包含非法字符")
		return false
	
	# 获取目录路径和新文件路径
	var dir_path = old_file_path.get_base_dir()
	var new_file_path = dir_path + "/" + new_name + ".json"
	
	# 检查新文件是否已存在
	if FileAccess.file_exists(new_file_path):
		print("【BlueprintActions】重命名失败：目标文件已存在 ", new_file_path)
		return false
	
	# 读取原文件内容
	var file = FileAccess.open(old_file_path, FileAccess.READ)
	if not file:
		print("【BlueprintActions】重命名失败：无法读取原文件")
		return false
	var json_text = file.get_as_text()
	file.close()
	
	# 解析 JSON
	var json = JSON.new()
	var result = json.parse(json_text)
	if result != OK:
		print("【BlueprintActions】重命名失败：JSON 解析错误")
		return false
	
	# 更新 name 字段
	var data = json.data
	data["name"] = new_name
	data["saved_at"] = Time.get_unix_time_from_system()
	
	# 写入新文件
	var new_file = FileAccess.open(new_file_path, FileAccess.WRITE)
	if not new_file:
		print("【BlueprintActions】重命名失败：无法创建新文件 ", new_file_path)
		return false
	new_file.store_string(JSON.stringify(data, "  "))
	new_file.close()
	
	# 使用 rename_absolute 直接重命名（更快、更安全，不会出现"删了重建"的状态不一致）
	var err = DirAccess.rename_absolute(old_file_path, new_file_path)
	if err != OK:
		print("【BlueprintActions】重命名失败：", old_file_path, " -> ", new_file_path, " 错误码：", err)
		# 如果 rename 失败，尝试删除已写入的新文件以避免脏数据
		if FileAccess.file_exists(new_file_path):
			DirAccess.remove_absolute(new_file_path)
		return false
	
	print("【BlueprintActions】重命名成功：", old_file_path, " -> ", new_file_path)
	return true


# ============================================================
# 删除蓝图文件
# 
# 参数：
#   file_path: String - 要删除的文件完整路径
# 
# 返回：
#   bool - 成功返回 true，失败返回 false
# ============================================================
static func delete(file_path: String) -> bool:
	# 检查文件是否存在
	if not FileAccess.file_exists(file_path):
		print("【BlueprintActions】删除失败：文件不存在 ", file_path)
		return false
	
	# 删除文件
	var err = DirAccess.remove_absolute(file_path)
	if err == OK:
		print("【BlueprintActions】删除成功：", file_path)
		return true
	else:
		print("【BlueprintActions】删除失败：", file_path, " 错误码：", err)
		return false


# ============================================================
# 上传蓝图到创意工坊（预留接口）
# 
# 当前状态：未实现，预留接口供后续开发
# 
# 参数：
#   file_path: String - 要上传的文件完整路径
# 
# 返回：
#   bool - 当前固定返回 false（未实现）
# ============================================================
static func upload(file_path: String) -> bool:
	# 检查文件是否存在
	if not FileAccess.file_exists(file_path):
		print("【BlueprintActions】上传失败：文件不存在 ", file_path)
		return false
	
	# 预留接口：这里可以实现上传逻辑
	# 例如：复制文件到 res://levels/creative/
	# 或调用 API 上传到服务器
	
	print("【BlueprintActions】上传功能暂未实现：", file_path)
	return false


# ============================================================
# 获取蓝图名称（从路径提取）
# 
# 参数：
#   file_path: String - 文件完整路径
# 
# 返回：
#   String - 蓝图名称（不含 .json 后缀）
# ============================================================
static func get_name_from_path(file_path: String) -> String:
	return file_path.get_file().replace(".json", "")


# ============================================================
# 构建蓝图文件路径
# 
# 参数：
#   dir_path: String - 目录路径
#   name: String - 蓝图名称（不含 .json 后缀）
# 
# 返回：
#   String - 完整文件路径
# ============================================================
static func build_path(dir_path: String, name: String) -> String:
	return dir_path + "/" + name + ".json"
