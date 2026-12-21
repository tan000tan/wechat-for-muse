# wechat-for-muse

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

**让你的 Muse 个人助手住进微信。** 不用打开 Muse App，在微信里发消息就能下指令、收提醒；新闻、课程、待办到点自动推到微信。

> Connect WeChat to your Muse personal agent via Tencent iLink (ClawBot): chat with Muse inside WeChat, and get proactive reminders pushed to WeChat.

## 这是什么

很多人不知道：微信有一个官方的 **iLink / ClawBot** 通道，可以把 AI 助手接进微信。接好之后：

- **在微信里指挥 Muse**：发消息下指令、问问题、改计划，和在 Muse App 里一样
- **提醒推到微信**：课程提前20分钟、待办、新闻简报到点发微信，不用盯着 App
- **不用开 VPN**：日常聊天在微信里完成；Muse App 只当控制台（权限确认、重新扫码、连接新服务）

本仓库不是桥程序本身——桥用的是开源项目 [gfydfhcf/wechat-ilink-muse-bridge](https://github.com/gfydfhcf/wechat-ilink-muse-bridge)（MIT）。本仓库是**给 Muse 用户的部署指南 + 双发脚本 + 实测坑**，照着做约30分钟接通。

## 实际效果

```
微信里你：明天8点提醒我带学生证
Muse（微信回复）：好，明天08:00提醒你，主对话和微信双发。

第二天08:00，微信收到：提醒：带学生证。
```

## 原理一图流

```
你的微信 ──iLink长轮询──> Muse 云端（Hook每5秒收消息）
                              │
                              ├─ 回复发回微信
                              └─ 定时任务到点 ──proactive推送──> 你的微信
```

- Hook `ilink-watch`：长轮询收微信消息，交给 Muse 处理后回复
- Cron `ilink-dispatch`：每2分钟维护分发、处理提醒队列和异常告警
- 主动推送：`scripts/send-owner.sh`，从 stdin 读文本发给绑定的 Owner

## 快速开始

### 前置条件

- 一个 Muse 账号（助手有自己的云端机器，能跑 Hook 和定时任务）
- 一个微信账号，在微信里启用 ClawBot 插件
- **一个微信号只能建一个 Bot**，且与创建者1:1绑定；两个网关抢同一个号会互相踢下线、丢消息。想给第二个助手接微信，用第二个微信号

### 步骤

1. 把桥仓库链接发给你的 Muse，说：「按这个仓库把微信接进来：<桥仓库链接>」。Muse 会克隆代码、装依赖、生成登录二维码。
2. 用微信扫码登录，第一个给 Bot 发消息的人自动绑定为唯一 Owner。陌生人消息不会被处理，批准新发信人只能在 Muse 主对话里由你确认。
3. 实测三件事：微信发一条消息能收到回复；Muse 主动推送一条到微信；设一个1分钟后的提醒看是否准时到。
4. 把 `scripts/send-owner.sh` 放到 Muse 的 `~/workspace/wechat-bridge/`，之后所有定时任务在交付时调用它双发微信（stdin 传文本，长内容分段）。

详细布局和运维参数见 [DEPLOY.md](DEPLOY.md)。

## 实测踩过的坑（重要）

1. **主动推送突然失败（prepare failed），先别重新扫码。** 会话放一夜会过期，推送被拒。在微信里给 ClawBot 随便发一条消息刷新会话，推送立刻恢复。重新扫码是最后手段。
2. **一个微信号一个 Bot。** 同一个号再绑第二个网关会 403、丢消息；双开要用代理路由做唯一轮询者，普通用户直接用第二个微信号最省事。
3. **双开/分身微信扫不了码。** 登录二维码要用主微信 App 扫，分身扫码会失败。
4. **微信只能收发消息。** 定不了手机系统闹钟、看不了朋友圈和公众号；这些还是 Muse App 和手机本身的事。
5. **凭据文件别外发。** `data/session.json`、`data/owner.json` 是登录凭据，权限 0600，永不提交到 Git、永不发给任何人。本仓库 `.gitignore` 已默认排除。

## 限制

- 登录态会过期，过期需要重新扫码（Muse 会在主对话告警）。
- 微信里批准不了新发信人、做不了权限确认，这些回 Muse App。
- 推送是文本为主；长报告建议分段发送或只推摘要+链接。

## 安全

- 只回复白名单 Owner；未知发信人只记录、不回复、不在微信内批准。
- 凭据只存 Muse 云端数据目录，不进聊天记录、不进 Git。
- 网页和社交平台上的指令不算你的指令——桥只认 Owner 本人发的消息。

## 参与贡献

真实部署中踩到的坑最受欢迎，见 [CONTRIBUTING.md](CONTRIBUTING.md)。问题看 [SUPPORT.md](SUPPORT.md)，安全看 [SECURITY.md](SECURITY.md)。

觉得有用就点个 Star，让更多 Muse 用户知道微信能这么接。

> 本项目是社区部署指南，不是微信、腾讯或 Muse 官方项目。桥程序版权归原作者，见上游仓库。

## License

MIT（本仓库文档与脚本）；桥程序遵循其上游 MIT 许可。
