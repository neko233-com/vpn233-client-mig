# WangGUI-Canvas

纯 Wang 1.1.0 索引色画布。不打开窗口，不读写文件，不访问网络。将下方路径按消费项目位置调整：

```toml
[dependencies]
Canvas = { path = "../WangGUI-Canvas" }
```

```wang
import Canvas;

fn main() {
    const c = Canvas.New(320, 180);
    c.colors[6] = 0x2563eb;
    c.Card(8, 8, 304, 164);
    c.Rect(24, 24, 8, 24, 6, 4);
    c.Label(48, 28, "Ready", 2, 2);
    Io.Println(c.pixels.Len());
}
```

- 画布各边取 1–8192，最多 16,777,216 像素。无效尺寸返回宽高为零的空画布。
- `pixels[y * width + x]` 为 `colors` 下标；调色板为 0xRRGGBB。默认 0–8 依次为背景、表面、正文、次要文字、边框、悬停、焦点、成功、危险。只修改调色板的颜色值，不替换缓冲区或几何信息。
- 矩形自动裁切，圆角最大为短边的一半。越界色号、非正尺寸不绘制。标签为 5×7 点阵，字符步进为 6×字号，超长时截断。非 ASCII 文字以 Unicode 码位显示，不修改原文。
- 在包目录运行 `wang test . --strict`，可另加 `--wbc` 或 `--native`。
