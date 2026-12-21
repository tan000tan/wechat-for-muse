# Security

- `data/session.json`、`data/owner.json` 是微信登录凭据：权限 0600，不提交 Git、不发聊天、不截图外发。怀疑泄露立即在微信里停用 ClawBot 并重新扫码。
- 只回复白名单 Owner；未知发信人只记录，批准只能在 Muse 主对话由 Owner 本人确认，绝不在微信内批准。
- 发现安全问题请用 GitHub 私密漏洞报告，不要公开开 Issue 带凭据细节。
