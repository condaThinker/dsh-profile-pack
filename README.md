# dsh-profile-web-pack

把你在本机装好的这一整套 **DeepSeek Harness (DSH) web 插件** 做成一个可移植、可一键部署的“插件整合包”。推送到 GitHub 后，任何一台新电脑克隆下来跑一条命令即可恢复整套插件环境。

## 本整合包包含的插件

| 插件 | 来源 | 作用 |
|---|---|---|
| `dsh-better-sidebar` | npm `0.10.2` | 增强侧边栏 |
| `dsh-left-sidebar-collapse` | **你自研，GitHub** `condaThinker/dsh-left-sidebar-collapse` | 选择会话时自动/全量折叠左侧边栏 |
| `dsh-image-inline` | **你自研，GitHub** `condaThinker/dsh-image-inline` | 把图片内联渲染进聊天流 |
| `dsh-hashline-edit-pro` | GitHub `sleepinginsummer/dsh-hashline-edit-pro` | 哈希锚点读改写文件 |
| `@dingyi222666/dsh-session-notification` | npm `^0.1.1` | 会话通知 |
| `@liustack/modlens` | npm `^3.16.1` | 模型透镜 |
| `@liustack/modsearch` | npm `^5.4.1` | 模型搜索 |
| `@nanmicoder/dsh-auto-mode` | npm `^0.1.1` | 自动模式 |
| `dsh-webui-market-plugin-plus` | **你自研 fork，GitHub** `condaThinker/dsh-webui-market-plugin-plus` | Web UI 市场插件增强版 |

> **MCP 说明**：你原来在 `cordis.patch.yml` 里配的本地 `paper-search` MCP（`@deepseek-ai/dsh-mcp-client`）**不随包分发**——它依赖机器本地的二进制和绝对路径。各机器需自行安装 MCP 并选配（见 `cordis.patch.yml` 顶部的注释模板）。

## 文件结构

```
dsh-profile-pack/
├── package.json          # 插件依赖 + dsh.profile.bundles 层栈
├── pnpm-workspace.yaml    # pnpm 门禁（allowBuilds / minimumReleaseAgeExclude）
├── cordis.yml             # profile 根（空列表，勿改）
├── cordis.patch.yml       # 可移植 patch 层（不含本机 MCP）
├── setup.sh               # 一键部署脚本（核心）
└── README.md
```

> **关于 DSH 框架层**：`dsh-base` 与 `dsh-web-app` 是 DSH 自带的框架层，由 `dsh` 初始化 profile 时自动补上，**不属于要随包分发的插件**，因此未写进本文档的 `package.json`。新机器安装时仍会自动补齐这两层。

## 在新电脑上一键部署

```bash
# 1. 克隆你的整合包仓库
git clone https://github.com/<你>/dsh-profile-pack.git && cd dsh-profile-pack

# 2. 一键安装（默认部署到 web profile；可用 DSH_PROFILE 改名）
./setup.sh

# 3. 启动 DSH web
dsh web
```

`setup.sh` 会自动：检测/安装 pnpm → 把 pack 的三个清单文件放进 `$DSH_HOME/profiles/<名>` → `dsh plugin --profile <名> install` → 对账 `dsh.profile.bundles` → 提示启动命令。已有同名 profile 会被自动备份（`<名>.bak-<时间戳>`）。

## 环境变量

- `DSH_PROFILE` — 目标 profile 名（默认 `web`）。
- `DSH_HOME` — 指向非默认 DSH 根目录（默认 `~/.dsh`）。

## 如何发布 / 更新这个整合包

```bash
git init -b main
git add .
git commit -m "dsh web plugin pack"
git remote add origin https://github.com/<你>/dsh-profile-pack.git
git push -u origin main
```

更新流程：改本机 `~/.dsh/profiles/web/`（新增/升级插件）后，把 `package.json`、`pnpm-workspace.yaml`、`cordis.patch.yml` 同步回本目录并 `git commit && git push`；其它电脑 `git pull` 后重跑 `./setup.sh` 即可。

## 常见问题

- **pnpm 拦下载 Git 插件的构建脚本**：`dsh-hashline-edit-pro` 与 `dsh-image-inline` 都把产物提交进 Git、无 `prepare` 脚本，因此无需额外 `allowBuilds`。若你后续加入带 `prepare` 的 Git 插件，需把对应输出键加到 `pnpm-workspace.yaml` 的 `allowBuilds` 再重试。
- **验证组合生效**：`dsh --profile web --dump-config` 应看到每个插件的 patch 层。
