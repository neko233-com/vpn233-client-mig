# WangGUI-Mono

自研的简洁桌面风格框架，采用中性背景、白色圆角表面、浅边框、黑色主按钮与蓝色焦点。独立实现导航、卡片、表格、输入框和对话框；不依赖其他风格。

在另一个 Wang 项目中把三个库放到同级目录，调整以下本地路径：

```toml
[dependencies]
Canvas = { path = "libraries/WangGUI-Canvas" }
Controls = { path = "libraries/WangGUI-Controls" }
Style = { path = "libraries/WangGUI-Mono" }
```

```wang
import Style as UI;

fn main() {
    const c = UI.New(360, 220);
    const button = UI.Bounds(24, 148, 312, 48);
    UI.Bounds(24, 16, 312, 116).Metric(c, "Completed", "12");
    button.Button(c, "Add one", true);
    Assert(button.Contains(32, 170));
    Assert(!button.Contains(336, 170));
}
```

`Bounds(x, y, width, height)` 使用逻辑像素。左上边界包含，右下边界不含；宽高无效时不响应。用同一几何对象绘制和命中，避免布局调整后点击位置错位。

| 接口 | 用法 |
| --- | --- |
| `box.Field(c, text, placeholder, focused)` | 单行过滤框，配合 Controls.NewFilter() |
| `UI.Sidebar(c, width, title, mark)`、`UI.Heading(c, x, y, width, title)` | 应用外壳及页头 |
| `box.Card(c)`、`box.Metric(c, title, value)` | 容器、统计卡 |
| `box.Button(c, title, primary)`、`box.Badge(c, title)` | 主次按钮、状态标签 |
| `box.Status(c, title, tone)` | 文字配状态点，例如 `UI.Success` 或 `UI.Danger` |
| `box.Nav(c, shortcut, title, selected)`、`box.Link(c, title, value)` | 选中导航项、跳转卡片 |
| `box.Row(index, height).Item(c, number, title, marker, divider)` | 列表行；空 marker 不显示标签 |
| `box.RowAt(x, y, height)` | 从 0 开始的完整行索引，空白或越界返回 -1；业务层再校验数据条数 |
| `UI.Confirmation(box)` | 调用 `Draw(c, question, negative, positive)` 绘制。弹窗打开时只检测 `cancel` / `confirm` 两个区域 |
| `Controls.NewPointer()` | 按下时 `Down(id)`，松开时 `Released(id)`，只有相同正 ID 返回 true；失焦、换页或丢失事件时调用 `Cancel()` |

参见[独立计数器](../../examples/WidgetGallery/src/Gallery.wang)以及[原生窗口接入](../../examples/WidgetGallery/src/Window.wang)。无头检查：`wang test libraries/WangGUI-Mono --strict`。
