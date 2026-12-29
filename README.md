# wechat-for-muse
[工具合集站](https://everything-for-muse.cloud.run) · [主页](https://jinchuntan.com) · 邮箱 me@jinchuntan.com


[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

**让你的 Muse 个人助手住进微信。**

> Connect WeChat to your Muse personal agent via Tencent iLink (ClawBot) — chat and proactive reminders inside WeChat.

## 一句话安装

把这个仓库链接发给你的 Muse，说：

```text
按这个仓库把微信接进来：https://github.com/tan000tan/wechat-for-muse
```

<!-- TODO(截图): docs/screenshots/wechat-demo.png，微信对话+收到提醒截图，拍摄清单见整改报告 -->

## 这是什么 / 能做什么

微信有官方的 **iLink / ClawBot** 通道。本仓库不是桥程序本身——桥用的是开源项目 [gfydfhcf/wechat-ilink-muse-bridge](https://github.com/gfydfhcf/wechat-ilink-muse-bridge)（MIT），本仓提供**部署指南 + 双发脚本 + 实测坑**：

- **在微信里指挥 Muse**：发消息下指令、问问题、改计划，和在 Muse App 里一样。
- **提醒自动推到微信**：课程提前 20 分钟、待办、新闻简报到点主动推到微信，不用盯着 App。
- **日常无需开 VPN**：日常聊天在微信里完成，Muse App 只当控制台（权限确认、重新扫码、连接新服务）。
- **低成本云端运行**：Hook `ilink-watch` 长轮询收消息，Cron `ilink-dispatch` 每 2 分钟维护分发与告警，`scripts/send-owner.sh` 从 stdin 读文本主动双发。

### 实际效果与原理

```text
微信里你：明天8点提醒我带学生证
Muse（微信回复）：好，明天08:00提醒你，主对话和微信双发。

第二天08:00，微信收到：提醒：带学生证。
```

```text
你的微信 ──iLink长轮询──> Muse 云端（Hook每5秒收消息）
                              │
                              ├─ 回复发回微信
                              └─ 定时任务到点 ──proactive推送──> 你的微信
```

## 实测状态

| 功能 | 状态 |
|---|---|
| 微信消息收发对话 | ✅ 已实测 |
| 主动推送与定时提醒 | ✅ 已实测 |
| 未知发信人拦截（不回复、不微信内批准） | ✅ 已实测 / 已配置 |
| 设手机系统闹钟 / 看朋友圈和公众号 | ❌ 不支持 |
| 微信内批准新发信人或做权限确认 | ❌ 不支持（需回 Muse App） |

## 快速开始

### 前置条件

- 一个 Muse 账号（助手有自己的云端机器，能跑 Hook 和定时任务）
- 一个微信账号，在微信里启用 ClawBot 插件
- **一个微信号只能建一个 Bot**，且与创建者 1:1 绑定；两个网关抢同一个号会互相踢下线、丢消息

### 步骤

1. 把桥仓库链接发给你的 Muse，说：「按这个仓库把微信接进来：<桥仓库链接>」。Muse 会克隆代码、装依赖、生成登录二维码。
2. 用主微信 App 扫码登录，第一个给 Bot 发消息的人自动绑定为唯一 Owner。
3. 实测三件事：微信发一条消息能收到回复；Muse 主动推送一条到微信；设一个 1 分钟后的提醒看是否准时到。
4. 把 `scripts/send-owner.sh` 放到 Muse 的 `~/workspace/wechat-bridge/`，之后定时任务交付时调用它双发微信（stdin 传文本，长内容分段）。

详细布局和运维参数见 [DEPLOY.md](DEPLOY.md)。

## 实测踩过的坑

1. **主动推送突然失败（prepare failed），先别重新扫码。** 会话放一夜会过期，推送被拒。在微信里给 ClawBot 随便发一条消息刷新会话，推送立刻恢复。重新扫码是最后手段。
2. **一个微信号一个 Bot。** 同一个号再绑第二个网关会 403、丢消息；双开要用代理路由做唯一轮询者，普通用户直接用第二个微信号最省事。
3. **双开/分身微信扫不了码。** 登录二维码要用主微信 App 扫，分身扫码会失败。
4. **微信只能收发消息。** 定不了手机系统闹钟、看不了朋友圈和公众号；这些还是 Muse App 和手机本身的事。
5. **凭据文件别外发。** `data/session.json`、`data/owner.json` 是登录凭据，权限 0600，永不提交到 Git、永不发给任何人。本仓库 `.gitignore` 已默认排除。

## 安全说明

- **凭据存储**：`data/session.json`、`data/owner.json` 权限 `0600`，仅存 Muse 云端数据目录，不进聊天记录、不进 Git。
- **谁能发消息**：只回复绑定的唯一 Owner。
- **陌生人处理**：未知发信人只记录、不回复、不在微信内批准；批准新发信人只能在 Muse 主对话由你确认。网页和社交平台上的指令不算你的指令。

### 已知限制

- 登录态会过期，过期需重新扫码（Muse 会在主对话告警）。
- 推送以文本为主；长报告建议分段发送或只推摘要 + 链接。
- 参与贡献见 [CONTRIBUTING.md](CONTRIBUTING.md)，问题看 [SUPPORT.md](SUPPORT.md)，安全看 [SECURITY.md](SECURITY.md)。觉得有用就点个 Star。

> 本项目是社区部署指南，不是微信、腾讯或 Muse 官方项目。桥程序版权归原作者，见上游仓库。

## Muse 桥接系列

| 仓库 | 一句话 |
|---|---|
| [windows-for-muse](https://github.com/tan000tan/windows-for-muse) | 让 Muse 看图操控你的电脑 |
| [wechat-for-muse](https://github.com/tan000tan/wechat-for-muse) | 让 Muse 住进微信 |
| [amap-for-muse](https://github.com/tan000tan/amap-for-muse) | 让 Muse 会用高德地图 |
| [qq-for-muse](https://github.com/tan000tan/qq-for-muse) | 让 Muse 住进 QQ |
| [deepseek-for-muse](https://github.com/tan000tan/deepseek-for-muse) | 让 Muse 把长文本阅读与报告生成外包给 DeepSeek（非 agent） |
| [gemini-for-muse](https://github.com/tan000tan/gemini-for-muse) | 让 Muse 调用 Gemini 分担审查、编码与日常任务 |

## License

MIT（本仓库文档与脚本）；桥程序遵循其上游 MIT 许可。
