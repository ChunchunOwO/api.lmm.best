# MatchPlane 挑战 #11 — pashippercode:main → light:main

## 目标 PR

```
head: pashippercode/matchplane:main
base: LIghtJUNction/matchplane:main
```

现有 feature 分支 PR（#36）应在 main 合并后关闭或被本流程 supersede。

## 阻塞

Cloud Agent（`cursor[bot]`）对 `pashippercode/matchplane` **无 push 权限**。
请在环境 Secrets 填入 `PASHIPPERCODE_GITHUB_TOKEN`（pashippercode 账号、repo 写权限），或本机 `gh auth login` 为 pashippercode 后跑脚本。

## 一键推送并开 PR

```sh
export PASHIPPERCODE_GITHUB_TOKEN=ghp_xxx   # 可选；否则用 gh 登录态

git clone -b cursor/matchplane-challenge-11-897f \
  https://github.com/ChunchunOwO/api.lmm.best.git /tmp/challenge-11

chmod +x /tmp/challenge-11/challenge-11/push-to-fork.sh
/tmp/challenge-11/challenge-11/push-to-fork.sh
```

脚本会：拉最新 bundle → push feature 分支 → **merge 进 fork 的 main** → push main →
对上游创建/更新 `pashippercode:main → LIghtJUNction:main` PR。

## 本目录

| 路径 | 说明 |
| --- | --- |
| `matchplane-challenge-11.bundle` | 挑战分支全部提交 |
| `patches/` | format-patch 备用 |
| `screenshots/` | 验收截图 |
| `pr-body.md` | PR 正文 |
| `push-to-fork.sh` | 上述一键流程 |

## 对比链接

https://github.com/LIghtJUNction/matchplane/compare/main...pashippercode:matchplane:main
