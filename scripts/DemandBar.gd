extends Control

#var cell_size = 80

# is_vertical: false = 顶/底需求条(横向排列，每列竖向堆叠数字)
#             true  = 左/右需求条(纵向排列，每行横向堆叠数字)
func update_demand_bars(counts_array: Array, is_vertical: bool = false):
	for child in get_children():
		child.queue_free()
	
	var gap = 2
	var cell_total = Global.cell_size + gap
	var font_size = 14
	var line_height = 18
	var color_col_width = 20
	
	for i in range(len(counts_array)):
		var counts = counts_array[i]
		var color_ids = counts.keys()
		color_ids.sort()
		
		var active_colors = []
		for color_id in color_ids:
			if counts[color_id] > 0:
				active_colors.append(color_id)
		
		if active_colors.size() == 0:
			var label = Label.new()
			label.text = "0"
			label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
			label.horizontal_alignment = 1
			label.add_theme_font_size_override("font_size", font_size)
			
			if is_vertical:
				label.position = Vector2(0, i * cell_total)
				label.custom_minimum_size = Vector2(color_col_width, Global.cell_size)
				label.vertical_alignment = 1
			else:
				label.position = Vector2(i * cell_total, 0)
				label.custom_minimum_size = Vector2(Global.cell_size, line_height)
			
			add_child(label)
		else:
			for j in range(active_colors.size()):
				var color_id = active_colors[j]
				var label = Label.new()
				label.text = str(counts[color_id])
				label.add_theme_color_override("font_color", get_color_by_id(color_id))
				label.horizontal_alignment = 1
				label.add_theme_font_size_override("font_size", font_size)
				
				if is_vertical:
					# 左/右需求条：每行的数字横向排列
					label.position = Vector2(j * color_col_width, i * cell_total)
					label.custom_minimum_size = Vector2(color_col_width, Global.cell_size)
					label.vertical_alignment = 1
				else:
					# 顶/底需求条：每列的数字竖向堆叠
					label.position = Vector2(i * cell_total, j * line_height)
					label.custom_minimum_size = Vector2(Global.cell_size, line_height)
				
				add_child(label)

func get_color_by_id(color_id: int):
	match color_id:
		1: return Color(1.0, 0.8, 0.0)
		2: return Color(0.5, 0.8, 0.2)
		3: return Color(0.2, 0.7, 0.3)
		4: return Color(0.2, 0.5, 1.0)
		5: return Color(0.9, 0.2, 0.2)
		6: return Color(1.0, 0.5, 0.1)
		7: return Color(0.9, 0.7, 0.3)
		8: return Color(1.0, 0.5, 0.8)
		_: return Color(0.5, 0.5, 0.5)
