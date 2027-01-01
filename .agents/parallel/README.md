# 32 并发开发

`vpn233-client` 用文件所有权 lane 做并行开发。lane 不是 32 个 agent 随便改同一棵树；每条 lane 只写自己的文件，`L00` 负责合并和最终门禁。

## 启动一条 lane

```powershell
# 从主仓库根目录
.\scripts\new-lane.ps1 -Lane L07 -Slug rules
cd ..\vpn233-lanes\L07-rules
```

然后在 lane 的 worktree 里只改 `lanes.md` 表中属于该 lane 的路径。完成后：

```powershell
.\scripts\parallel-check.ps1 -Lane L07
```

脚本会先检查是否越界修改，再跑 `wang task check`、`openspec validate --all --strict --concurrency 32`。

## 集成 lane

```powershell
# 在 L00 的 worktree 中按 lanes.md 的合并顺序 merge
git merge --no-ff lane/L07-rules
.\scripts\parallel-check.ps1 -Lane L00
```

## 约束

- 一个 lane 一个 worktree + 分支，不共享工作目录。
- 不跨 lane 修改文件；共享文件找 owner。
- 每个 lane 合并前必须自己先过门禁。
- 32 是上限，不是目标；页面少于 8 个时不要硬凑 lane。
- OpenSpec 批量校验：`$env:OPENSPEC_CONCURRENCY=32` 或 `--concurrency 32`。
