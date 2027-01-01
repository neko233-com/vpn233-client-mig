# WangGUI-Controls

无风格的交互模型，仅使用 Wang 内建 API，不绘制组件、不打开窗口。0.2 起将 0.1 的绘制接口拆入 [WangGUI-Mono](../WangGUI-Mono/README.md)，另提供可替换的 [WangGUI-Retro](../WangGUI-Retro/README.md)。

- 旧项目把绘图导入改为 `import Style as UI;`，画布用 `UI.New(width,height)` 建立。清单中添加 `Style = { path = "libraries/WangGUI-Mono" }`，保留 Controls 指向本包；从 Controls 导入 Pointer 和 Filter。
- `Contains(x,y,w,h,px,py)` 与 `RowAt(x,y,w,h,px,py,height)` 统一逻辑命中区域，右下边缘不含，残行无效。
- `NewPointer()` 产生独立按压状态。按下 `Down(id)`，松开 `Released(id)`；正 ID 相同且未取消才返回 true。换页、失焦、窗口事件溢出时用 `Cancel()`。动态列表还需用稳定实体 ID 校验行内容。
- `NewFilter()` 产生单行过滤状态。由应用调用 `Focus(true)`，把提交文本交给 `Input(text)`，按键交给 `Key(vk)`，使用 `Matches(value)` 做忽略大小写的子串查询。上限 64 个 Unicode 码点，退格按码点删除，Enter 失焦，Esc 清空并失焦。聚焦期间不要执行应用数字快捷键。
- 单独验收：`wang test libraries/WangGUI-Controls --strict`。
