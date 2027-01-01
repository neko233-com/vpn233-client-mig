# WangGUI-Charts

双序列计数器速率图。纯 Wang 1.1.0，仅依赖相邻的 WangGUI-Canvas，不读取设备、网络或系统时间。配色由应用创建的画布决定，可与不同风格框架一起使用。

将本包和 WangGUI-Canvas 作为同级目录放入应用的 libraries，在应用清单中声明：

```toml
[dependencies]
Canvas = { path = "libraries/WangGUI-Canvas" }
Charts = { path = "libraries/WangGUI-Charts" }
```

```wang
import Charts;
import Canvas;

fn main() {
    const series = Charts.New();
    series.Sample(0, 0, 0);
    series.Sample(1000, 100, 200);
    series.Sample(2500, 400, 800);
    AssertEq(series.downRate, 400);
    const c = Canvas.New(320, 160);
    series.Draw(c, 12, 12, 296, 136);
}
```

- `Sample(nowMs, upTotal, downTotal)` 接受非负 int64 时间（毫秒）和两个累计值。首次仅记基线；距上次采样至少 1 秒时，按真实经过的时间计算每秒速率，整数向下取整。不会用补零伪造丢失的样本。
- 计数器或时间相对基线回退、间隔超过 120 秒、收到负值时清空历史。切换数据源时主动调用 `Reset()`。最多保留 120 秒内的 120 个样本。
- `Count()` 为有效样本数，`SpanMs()` 为采样覆盖的时长（含第一个区间，上限两分钟）。`upRate`、`downRate` 和 `peak` 分别是最新的两个速率和当前窗口内两者的最大速率，均为 int64。无样本时数值为零，应用应使用 `Count()` 区别空态。
- 每次重绘前由宿主清理背景。仅一个样本时画在右边缘；多个样本按时间跨度铺满指定区域。曲线及渐变填充覆盖图表区域，图例、标签与单位由宿主绘制。
- 画布索引 4 是网格；9/10 分别为上传/下载，11/12 为对应面积底色。使用 7–12 色的画布时，退化为 2/6 两条实线，无填充；少于 7 色或尺寸不合法则不绘制。

独立测试：`wang test libraries/WangGUI-Charts --strict`，可加 `--wbc` 或 `--native`。
