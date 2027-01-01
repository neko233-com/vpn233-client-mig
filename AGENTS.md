# AGENTS.md

当前分支为 Wang 1.1.0 开发版，运行代码在 `src/`，不引入第三方包、外部内核或平台脚本。先读 README、DESIGN 和 OpenSpec。仅以 Windows x64 和 macOS arm64 为构建、测试和分发目标。使用 `wang task check`、`wang task native`、`openspec validate --all --strict --concurrency 32`。分支未完成功能验收前不要发布、覆盖安装或接管系统代理。

不做任何旧版迁移。Wang 客户端使用独立工作区，不扫描、读取、导入或转换旧客户端的数据目录、订阅索引和设置。用户主动选择的独立 YAML 文件仍可正常载入。旧版截图只作界面参照。

以下技能仅适用于维护历史 v0.9.35 源码：

- `.agents/skills/mygo-maintenance/SKILL.md` —— 元素生命周期、Handle、Tester、vet。
- `.agents/skills/mygo-native-modules/SKILL.md` —— 只有要写原生模块时才需要。
- `DESIGN.md` —— 黑白 token、间距、组件、10 个页面骨架；新增页面先读。

## 验收

原生门禁直接运行当前桌面平台的窗口与回环测试；Kiri 仅可选用于隔离，不执行 Linux 客户端构建或测试。跨编译不能替代 macOS arm64 真机验收。勿提交 build、日志、settings.json 或真实订阅。

## 独立 UI 框架

- 一个风格一个独立框架仓库（WangGUI-Mono、WangGUI-Retro）；基础包 Canvas、Controls、Charts、Window 也单独维护。只发布带版本标签的源码 ZIP，不发布框架 EXE。
- VPN233 不在本仓修改或发版框架，不把 .packages 目录提交到 Git。首次使用执行 `wang task restore`，只通过校验过的 `frameworks.lock.json` 升级消费版本。
- 保持 `examples/WidgetGallery` 可独立运行。调整 UI 依赖后验证两套 Gallery 示例和单一中文客户端原生门禁。客户端不构建 Retro。新增文字后用 scripts/bake-font.ps1 更新字形，检查空态与已载入帧。
