# 本地规则集

主要来源为 [Valiumlove/MultiClientProxyCore](https://github.com/Valiumlove/MultiClientProxyCore)，
仅拉取本仓库已有且上游提供的规则，不同步整个上游目录。
Quantumult X 与 Loon 的 Meta 规则作为补充，来自 [lizimeng996/quantumult-x-meta-rules](https://github.com/lizimeng996/quantumult-x-meta-rules)。
Clash 的 `ChinaDomain`/`ChinaIp`/`Meta`/`Muse` 另有独立上游，详见下表。

## 目录

| 目录 | 用途 | 格式 |
|---|---|---|
| `clash/` | `clash.yaml` 的 `rule-providers` | Clash `payload` YAML |
| `quantumultx/` | `QuantumultX.conf` 的 `[filter_remote]` | QX `.list` |
| `loon/` | Loon 规则快照 | Loon `.lsr` 规则文本 |

## Clash 规则（17 个）

以下 13 个来自 MultiClientProxyCore：

| 文件 | 对应策略组 |
|---|---|
| `Apple.yaml` | DIRECT |
| `Anthropic.yaml` | 美国手动 |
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

以下 4 个来自独立上游：

| 文件 | 上游 | 说明 |
|---|---|---|
| `ChinaDomain.yaml` | [MetaCubeX/meta-rules-dat](https://github.com/MetaCubeX/meta-rules-dat) `geosite/cn.yaml` | 约 11 万条 |
| `ChinaIp.yaml` | [MetaCubeX/meta-rules-dat](https://github.com/MetaCubeX/meta-rules-dat) `geoip/cn.yaml` | 约 5400 条 |
| `Meta.yaml` | [MetaCubeX/meta-rules-dat](https://github.com/MetaCubeX/meta-rules-dat) `geosite/classical/meta.yaml` | |
| `Muse.yaml` | [jinxinkai/clash-ai-rules](https://github.com/jinxinkai/clash-ai-rules) | |

> `Reject` 与 Clash 版 `Talkatone` 已移除。Loon 的 Talkatone 仍使用
> `configs/loon.lcf` 中的远程地址，与本目录无关。

## QuantumultX 规则

`Anthropic` `AppStore` `Apple` `China` `ChinaIPs` `Gemini` `GitHub` `Google`
`Microsoft` `OpenAI` `PayPal` `Telegram` `Twitter` `WeChat` `YouTube`，
另有 `Meta.list` 补充规则。所有规则文件平铺在各自客户端目录下，不使用 `extras/` 子目录。

上游文件头包含 `# UPDATED:`，可用于判断规则新鲜度。

## 更新规则

在仓库根目录执行：

```bash
bash scripts/fetch-rules.sh
```

脚本更新本仓库全部 Clash 规则（含上述 6 个独立上游文件）、Quantumult X 和 Loon 规则，以及 QX/Loon 的 Meta 补充规则；所有下载都通过格式校验后才会替换本地文件，任一下载失败则整体中止、不替换。
自定义规则和上游没有对应项的文件（例如 AI、ChinaMax、LAN_SPLITTER、REGION_SPLITTER）保持不变。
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
