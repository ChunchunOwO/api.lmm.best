# Path-to-Hope 前端重构交付

参考 https://www.anthropic.com/path-to-hope 的 paper+ink 编辑式设计，重构 MatchPlane 买家面。

## 分支

- `cursor/path-to-hope-frontend-897f`（基于 challenge-11 功能 tip）

## 拉取

```sh
git clone https://github.com/LIghtJUNction/matchplane.git
cd matchplane
git fetch ../challenge-11/path-to-hope/matchplane-path-to-hope.bundle cursor/path-to-hope-frontend-897f:cursor/path-to-hope-frontend-897f
git checkout cursor/path-to-hope-frontend-897f
```

或在有 `PASHIPPERCODE_GITHUB_TOKEN` 后：

```sh
export PASHIPPERCODE_GITHUB_TOKEN=...
# 用既有 push-to-fork.sh 思路推到 pashippercode，再 PR 到 light main
```

## 验证

- `cd web && bun run test` → 388 pass
- 截图见 `screenshots/`

## 说明

上游 `LIghtJUNction/matchplane` 对 cursor[bot] 为 403，需个人 token（文件形式）推送到 `pashippercode/matchplane`。
