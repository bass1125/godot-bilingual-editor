@tool
extends EditorPlugin

# 提取当前 Godot 编辑器内建中文翻译（godot.editor 翻译域），生成双语插件的数据词表。
#
# 用法：
#   1. 在一个临时项目里启用本插件（tools/bilingual_dump）；
#   2. 设环境变量 BI_DUMP=1，headless 启动编辑器：
#        BI_DUMP=1 godot --headless --editor --path <临时项目>
#   3. 项目根目录会生成 dump_editor.json，复制为
#      addons/bilingual_editor/data/en_zh.json 即可。
#
# 注意：提取的是"当前编辑器版本"的内建翻译，与引擎版本逐条对应；
#       升级 Godot 后重新跑一次即可。属性名词表（prop_*.json）来自
#       godot-editor-l10n 仓库 properties/zh_Hans.po，与本工具无关。

func _enter_tree() -> void:
	if OS.get_environment("BI_DUMP") != "1":
		return
	_run.call_deferred()


func _run() -> void:
	await get_tree().process_frame
	var alpha := RegEx.new()
	alpha.compile("[A-Za-z]")
	var out := {}
	var zh_locale := ""

	var dom := TranslationServer.get_or_add_domain("godot.editor")
	for t in dom.get_translations():
		var loc := String(t.get_locale())
		if not loc.begins_with("zh"):
			continue
		if zh_locale == "":
			zh_locale = loc
		for msgid in t.get_message_list():
			var key := String(msgid)
			if out.has(key) or alpha.search(key) == null:
				continue
			var zh := String(t.get_message(msgid))
			if zh != "" and zh != key:
				out[key] = zh

	var path := ProjectSettings.globalize_path("res://").path_join("dump_editor.json")
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(out, "\t"))
		f.close()
		print("[BilingualDump] %d entries (%s) -> %s" % [out.size(), zh_locale, path])
	else:
		print("[BilingualDump] FAILED to write ", path)
	get_tree().quit()
