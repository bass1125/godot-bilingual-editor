# Godot 双语编辑器 / Bilingual Editor for Godot

让 **Godot 编辑器界面**显示为「英文 (中文)」——菜单、面板、检查器属性名、枚举值、F1 文档全部双语，中文取自官方简体中文翻译。适合想边用边熟悉 Godot 英文术语、又不想丢中文提示的人。

A Godot editor plugin that shows the editor UI as `English (中文)`, using the official Simplified Chinese translations. Built and tested on **Godot 4.7.1**.

![截图](screenshot.png)

## 安装

1. 把 `addons/bilingual_editor` 整个文件夹拷进你的项目；
2. 项目设置 → 插件 → 勾选启用 **Bilingual Editor (双语编辑器)**；
3. 重启编辑器（或等它提示重启）。编辑器语言保持默认即可，不需要改语言设置。

**卸载**：项目设置里取消勾选插件并重启编辑器，删除 `addons/bilingual_editor` 文件夹即完全恢复。

## 覆盖范围

- ✅ 菜单栏、停靠面板、底部面板、工具条等全部编辑器界面
- ✅ 对话框、右键菜单、确认弹窗（含标题和 OK/Cancel 按钮）
- ✅ **检查器属性名**（`Albedo (反照率)`、`Metallic (金属度)`……）、分组标题、常用枚举值
- ✅ F1 类参考文档：官方有中文翻译的段落显示为「英文段落 (中文段落)」
- ⛔ 官方本身没翻译的词条保持纯英文（没有中文可括）；属性名覆盖约 4300 条常用项
- ⛔ 引擎启动进度条、项目管理器窗口不受影响

## 原理

Godot 没有双语模式，一次只能显示一种语言。本插件六层配合：

1. **翻译注入**——把双语词表（英文原文 → 官方中文）包装成 `英文 (中文)` 注入引擎内建编辑器翻译域 `godot.editor` 并重排序到最前，未覆盖的词条自动回退内建中文；
2. **静态改写**——启动早期已创建、文字已固定的界面（菜单栏/面板 Tab 等），用反向映射二次改写；
3. **翻译广播**——广播 `NOTIFICATION_TRANSLATION_CHANGED`，让存英文原文的控件重新查询双语表；
4. **新节点兜底**——监听 `node_added`，惰性创建的对话框（如 F1 搜索）进树后延迟改写；
5. **检查器属性名**——4.7 还没有属性名翻译系统，用 Godot 官方 l10n 仓库的属性翻译（4300 条）在检查器子树内改写 `EditorProperty.label`，只改显示文字，不影响属性路径与过滤搜索；
6. **分组标题覆盖层**——分组大标题是引擎内部绘制的，挂自绘覆盖层显示双语；右下角开关与改动计数不受影响。

## 兼容性

- **Godot 4.7.1** 实测通过（C#/.NET 版与标准版均可，插件是纯 GDScript）
- 依赖 `godot.editor` 内建翻译域与 `EditorProperty.label` 等 API，其它 4.x 版本未测试，欢迎反馈
- 界面文字变长，个别窄按钮可能截断；无运行时开销（插件不随游戏导出生效）

## 升级 Godot 后更新词表

词表与引擎版本对应，大版本升级后建议重新生成：

1. **UI 词表**：在临时项目里启用 `tools/bilingual_dump` 插件，然后
   ```powershell
   $env:BI_DUMP = "1"
   godot --headless --editor --path <临时项目>
   ```
   把生成的 `dump_editor.json` 覆盖 `addons/bilingual_editor/data/en_zh.json`。
2. **属性词表**：下载 [godot-editor-l10n](https://github.com/godotengine/godot-editor-l10n) 仓库对应分支的 `properties/zh_Hans.po`，用 `tools/po2json.ps1` 转换：
   ```powershell
   pwsh -File tools/po2json.ps1 zh_Hans.po prop_zh_hans.json
   ```
   覆盖 `addons/bilingual_editor/data/prop_zh_hans.json`。
3. 若新版引擎改了内建域名，插件会打印「找不到 godot.editor 翻译域」，届时查一下新版源码里的域名即可。

## 致谢与许可

- 中文翻译内容来自 [Godot Engine](https://godotengine.org) 官方翻译（编辑器翻译与 [godot-editor-l10n](https://github.com/godotengine/godot-editor-l10n) 属性翻译），版权归 Godot Engine 贡献者所有，同样以 MIT 许可分发。
- 插件代码以 [MIT](LICENSE) 许可发布。
