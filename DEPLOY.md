# 部署布局与运维

基于上游桥 [gfydfhcf/wechat-ilink-muse-bridge](https://github.com/gfydfhcf/wechat-ilink-muse-bridge) 的实测部署记录。

## 布局

```
~/workspace/wechat-bridge/
├── repo/            # 上游桥代码（ilink.py 等）
├── data/            # session.json / owner.json（凭据，0600，勿外发、勿提交）
├── venv/            # Python 虚拟环境
└── send-owner.sh    # 主动推送脚本（本仓库 scripts/）
~/hooks/scripts/     # ilink-watch / ilink-dispatch 等 Hook 脚本
~/hooks/state/       # Hook 状态
```

环境变量：

```bash
export ILINK_DATA_DIR="$HOME/workspace/wechat-bridge/data"
export ILINK_HOOK_STATE_DIR="$HOME/hooks/state"
export ILINK_CLIENT="$HOME/workspace/wechat-bridge/repo/ilink.py"
export ILINK_BRIDGE_DIR="$HOME/workspace/wechat-bridge"
```

## 组件

| 组件 | 周期 | 职责 |
|---|---|---|
| Hook `ilink-watch` | 每5秒长轮询 | 收微信消息，交给 Muse 处理并回复 |
| Cron `ilink-dispatch` | 每2分钟 | 维护分发、提醒队列、异常告警到主对话 |
| `send-owner.sh` | 按需 | 定时任务交付时把文本主动推到 Owner 微信 |

## 运维要点

- **推送失败 prepare failed**：先让 Owner 在微信给 ClawBot 发一条消息刷新会话，再重试；仍失败才考虑重新扫码。
- **登录态过期**：分发器在主对话告警；重新扫码登录，已有 Owner 绑定一般不用重绑。
- **更新上游**：不要盲目自动更新；先看上游变更、备份 data 目录，再手动拉取并同步 Hook 脚本。
- **静默原则**：正常轮次不汇报；只有异常、需要重扫码时才在主对话提醒。
