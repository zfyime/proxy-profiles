# proxy-profiles

个人维护的 Quantumult X、Loon 和 Clash/Mihomo 配置与分流规则。

## 目录

| 目录 | 内容 |
|---|---|
| `configs/` | `clash.yaml`、`quantumultx.conf`、`loon.lcf` |
| `rules/` | 各客户端规则快照 |
| `icons/` | 策略组图标 |
| `scripts/` | 规则与图标更新脚本 |

## 规则来源

- **Clash、Quantumult X**：配置引用本仓库 `rules/` 下的快照，由脚本从上游抓取维护。
- **Loon**：配置直接引用第三方远程规则（kelee），本仓库仅保留一份备份快照。

文件清单、上游对应关系与更新细节见 [`rules/README.md`](rules/README.md)。

## 更新

```bash
bash scripts/fetch-rules.sh   # 更新规则快照
bash scripts/fetch-icons.sh   # 更新图标
```

更新后先看 `git diff` 确认变化，再提交。上游规则汇集多个来源，请保留文件头里的来源与许可信息。
