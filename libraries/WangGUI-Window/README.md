# WangGUI-Window

Wang 1.1.0 原生 CPU 窗口适配器。只依赖相邻的 WangGUI-Canvas，窗口、轮询和提交都在同一线程执行。目标为 Windows x64、macOS arm64（已交叉构建，待真机验证）；无头环境可测试数据包、清单和分块缩放，不等于验证系统窗口。

在应用的 `wang.toml` 中声明本地包（按目录调整路径）：

```toml
[dependencies]
Canvas = { path = "libraries/WangGUI-Canvas" }
NativeWindow = { path = "libraries/WangGUI-Window" }
```

- `NativeWindow.Open(width, height, title, interactive)` 返回句柄；0 表示未能打开。`false` 用于不激活窗口的冒烟测试，不代表不可见。
- 以 `cursor = 0` 开始，循环调用 `NativeWindow.Poll(handle, cursor)`。若 `!frame.ok`，停止循环并关闭；否则更新 `cursor = frame.cursor`。若 `frame.reset`，清空按下、拖动等跨帧输入，等待下一次状态同步。
- 使用 `frame.Count()` 和 `frame.EventAt(index, logicalWidth, logicalHeight)` 读取事件。传入绘制时使用的逻辑画布宽高。`Down` / `Up` 事件提供 `primary` 和逻辑坐标 `x`、`y`；`KeyDown` 提供 `key`，`TextInput` 提供经过 UTF-8 校验的已提交文本 `text`，`Scroll` 提供 `scrollY`，`CloseRequest` 由应用决定是否确认。
- `frame.packet` 是已检查长度和序列的 WGIE v1 输入包；48 字节头后是 64 字节的事件记录，最后是文本区。应用拥有交互状态和退出策略。
- 仅在 `frame.visible` 且需要重绘时调用一次 `frame.Present(canvas)`。画布按最近邻缩放到 `frame.width` × `frame.height`，以不透明 RGBA 分块提交。失败返回 false；不要重复提交同一快照。
- 退出后调用 `NativeWindow.Close(handle)`，不要继续使用旧句柄。

独立检查：`wang test libraries/WangGUI-Window --strict`。
