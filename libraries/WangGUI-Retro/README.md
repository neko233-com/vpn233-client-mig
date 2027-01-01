# WangGUI-Retro

面向 Wang 1.1.0 的复古桌面风格控件。独立包，只依赖同级 WangGUI-Canvas 与 WangGUI-Controls，不需要图标文件、系统字体、外部组件库或网络。它不启动窗口，不管理应用状态。

浮雕的亮边在左上，暗边在右下。导航选中态、输入框和仪表读数反转两道边线，形成凹槽；深蓝标题栏、青绿主按钮和浅绿仪表屏各有独立绘制逻辑。按钮、导航、状态灯、选择标签、表格和弹窗均为方角。

## 在本地使用

把 WangGUI-Canvas、WangGUI-Controls、WangGUI-Retro 三个包放在相邻目录，在应用的 wang.toml 中按实际位置填写路径：

```toml
[dependencies]
Canvas = { path = "libraries/WangGUI-Canvas" }
Controls = { path = "libraries/WangGUI-Controls" }
Style = { path = "libraries/WangGUI-Retro" }
```

```wang
import Style as UI;

fn main() {
    const c = UI.New(420, 280);
    UI.Bounds(16, 16, 388, 34).Field(c, "", "Filter", true);
    UI.Bounds(16, 62, 388, 124).Metric(c, "Completed", "12");
    const next = UI.Bounds(16, 204, 388, 52);
    next.Button(c, "Continue", true);
    Assert(next.Contains(86, 228));
    Assert(!next.Contains(404, 228));
}
```

从 **UI.New** 创建画布，确保安装完整调色板；单独调用 Canvas.New 不会自动加载复古风格。索引 0–8 为背景、表面、正文、次要文字、描边、选中底色、强调色、成功和危险；9–12 为上传线、下载线、上传填充和下载填充；13–17 为亮边、暗边、青绿、纸面和显示屏。

## 交互契约

- 用 `Bounds(x, y, width, height)` 的同一对象绘制并调用 `Contains` 判断命中，左上包含、右下不含。样式不存储按压、输入和焦点状态，应用可以自行处理或使用通用交互包。
- `Card`、`Button`、`Badge`、`Nav`、`Metric`、`Status`、`Link` 与 `Item` 在自身范围内绘制。用 `Field(canvas, text, placeholder, focused)` 绘制单行输入框，键盘编辑由宿主管理。
- `Row(index, height)` 和 `RowAt(x, y, height)` 仅处理完整行，行号从 0 开始；未命中返回 -1。宿主另行检查数据行数。
- `Confirmation(panel)` 的最小面板为 200×144，使用 `Draw(canvas, question, negative, positive)` 绘制。弹窗存在时只处理 `cancel` 和 `confirm` 区域的事件，避免点击穿透。
- 文字采用画布的点阵字体，非 ASCII 字符显示为码位。窄区域会按可用字符数截断。

从仓库根目录执行 `wang test libraries/WangGUI-Retro --strict`，追加 `--wbc` 或 `--native` 可验证其他后端。
