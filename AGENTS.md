# AGENTS.md

当前分支为 Wang 1.1.0 开发版，运行代码在 `src/`，不引入第三方包、外部内核或平台脚本。先读 README、DESIGN 和 OpenSpec。使用 `wang task check`、`wang task kiri`、`openspec validate --all --strict --concurrency 32`。分支未完成正式版功能迁移前不要发布、覆盖安装或接管系统代理。

以下技能仅适用于维护历史 v0.9.35 源码：

- `.agents/skills/mygo-maintenance/SKILL.md` —— 元素生命周期、Handle、Tester、vet。
- `.agents/skills/mygo-native-modules/SKILL.md` —— 只有要写原生模块时才需要。
- `DESIGN.md` —— 黑白 token、间距、组件、10 个页面骨架；新增页面先读。

## 验收

Windows 窗口冒烟单独执行 README 中的 wang task windows-smoke；容器交叉编译不能替代该检查。勿提交 build、日志、settings.json 或真实订阅。

## 复用 UI

- 经实际页面验证、能脱离业务使用的 UI 按职责抽到 `libraries/WangGUI-<库名>/`，一种视觉风格一个框架（如 WangGUI-Mono、WangGUI-Retro），独立清单与渲染实现，不能仅换色。风格无关的能力优先扩展 Canvas、Controls、Charts、Window，避免每个控件建一个包。
- 库只依赖 Wang 内建 API 和仓库内的同级库。每个包带 wang.toml、用例及接口说明。禁止反向引用客户端、代理逻辑或用户数据。
- 保持 `examples/WidgetGallery` 独立可运行；改控件时同时验证该示例、VPN233 页面和 Kiri 门禁。
