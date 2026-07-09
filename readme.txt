assets/ -> 存放所有图片、音频、字体素材（分文件夹：blocks基础块, ui, audio，fonts）。

scenes/ -> 存放游戏场景（main.tscn, editor.tscn, level.tscn）。

scripts/ -> 存放所有 GDScript 代码（global.gd, grid_manager.gd 等）。

levels/ -> 存放生成的关卡数据（使用 JSON 或 Godot 的 Resource 文件）。

---
全局单例设置：
创建一个空脚本 global.gd（只写 extends Node）。
在项目设置 -> 自动加载（AutoLoad）中，添加 global.gd，命名为 Global。未来所有关卡数据、当前使用的拼图图库都在这里统一管理。。
---
