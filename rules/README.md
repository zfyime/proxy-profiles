# 本地规则集

主源为 [Valiumlove/MultiClientProxyCore](https://github.com/Valiumlove/MultiClientProxyCore)，
仅拉取本仓库已有且上游提供的规则，不同步整个上游目录。Claude 在该源中以 Anthropic 命名。
Quantumult X 与 Loon 的 Meta 规则作为补充，来自 [lizimeng996/quantumult-x-meta-rules](https://github.com/lizimeng996/quantumult-x-meta-rules)。

## 目录

| 目录 | 用途 | 格式 |
|---|---|---|
| `clash/` | `clash.yaml` 的 `rule-providers` | Clash `payload` YAML |
| `quantumultx/` | `QuantumultX.conf` 的 `[filter_remote]` | QX `.list` |
| `loon/` | Loon 规则快照 | Loon `.lsr` 规则文本 |

## Clash 规则（13 个）

| 文件 | 对应策略组 |
|---|---|
| `Apple.yaml` | DIRECT |
| `Claude.yaml` | 美国手动 |
| `Gemini.yaml` | 美国手动 |
| `GitHub.yaml` | 新国自动 |
| `Google.yaml` | Google |
| `Lan.yaml` | DIRECT |
| `Microsoft.yaml` | DIRECT |
| `OpenAI.yaml` | 美国手动 |
| `PayPal.yaml` | PayPal |
| `Telegram.yaml` | 新国手动 |
| `TikTok.yaml` | 新国手动 |
| `Twitter.yaml` | Twitter |
| `YouTube.yaml` | 美国自动 |

## QuantumultX 规则

`AppStore` `Apple` `China` `ChinaIPs` `Claude` `Gemini` `GitHub` `Google`
`Microsoft` `OpenAI` `PayPal` `Telegram` `Twitter` `WeChat` `YouTube`，
另有 `Meta.list` 补充规则。所有规则文件平铺在各自客户端目录下，不使用 `extras/` 子目录。

上游文件头包含 `# UPDATED:`，可用于判断规则新鲜度。

## 更新规则

在仓库根目录执行：

```bash
bash scripts/fetch-rules.sh
```

脚本只更新本仓库已有的 Clash、Quantumult X 和 Loon 规则文件，以及 QX/Loon 的 Meta 补充规则；所有下载都通过格式校验后才会替换本地文件。
自定义规则和上游没有对应项的文件（例如 AI、Talkatone、ChinaMax、LAN_SPLITTER、REGION_SPLITTER）保持不变。
更新不会修改 `configs/` 中的配置文件或 URL。图标使用 `bash scripts/fetch-icons.sh` 单独更新。
上游规则包含多个来源及不同许可证声明，发布或再分发时请保留文件中的来源/许可头并遵守上游说明。

## 修改方式

直接编辑对应文件即可。Clash 文件保持结构：

```yaml
payload:
  - DOMAIN-SUFFIX,example.com
  - DOMAIN,example.com
```

QX 文件每行格式为 `类型,值,策略名`，策略名保持原样即可，QX 会以
`filter_remote` 中的 `force-policy` 覆盖。
