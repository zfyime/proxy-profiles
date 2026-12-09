# 本地规则集

本目录保存各客户端配置所用的规则快照。来源分三类：主源 [Valiumlove/MultiClientProxyCore](https://github.com/Valiumlove/MultiClientProxyCore)、若干独立上游，以及少量手工维护的自定义规则。

脚本只拉取本仓库已有、且上游提供对应格式的规则，不同步整个上游目录。

## 目录

| 目录 | 用途 | 格式 | 是否被配置引用 |
|---|---|---|---|
| `clash/` | `clash.yaml` 的 `rule-providers` | Clash `payload` YAML | 是 |
| `quantumultx/` | `quantumultx.conf` 的 `[filter_remote]` | QX `.list` | 是 |
| `loon/` | Loon 规则备份快照 | Loon `.lsr` / `.list` | 否，见下文 |

## Clash 规则（17 个）

`configs/clash.yaml` 的 17 个 `rule-providers` 全部指向本目录文件的 raw 地址：

```
https://raw.githubusercontent.com/zfyime/proxy-profiles/main/rules/clash/<文件名>.yaml
```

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

## QuantumultX 规则（16 个）

`configs/quantumultx.conf` 的 `[filter_remote]` 共 16 条，全部指向本仓库 `rules/quantumultx/`。

`Anthropic` `AppStore` `Apple` `China` `ChinaIPs` `Gemini` `GitHub` `Google`
`Microsoft` `OpenAI` `PayPal` `Telegram` `Twitter` `WeChat` `YouTube`
来自 MultiClientProxyCore；`Meta.list` 来自
[lizimeng996/quantumult-x-meta-rules](https://github.com/lizimeng996/quantumult-x-meta-rules) 作补充。

策略名以 `quantumultx.conf` 中的 `force-policy` 为准，规则文件内的策略名不参与生效。

## Loon 规则（备份）

`configs/loon.lcf` 的 `[Remote Rule]` 直接引用第三方远程规则（主要来自 `kelee.one`），并含一条 `lizimeng996` 的 Meta。kelee 的规则维护频繁，因此 Loon 保持远程引用，不由本仓库接管；kelee 禁止私自抓取，本地也不保留其副本。

`rules/loon/` 是从主源抓取的**备份快照**，内容与 kelee 的规则不是同一套，当前不被 `loon.lcf` 引用，仅在远程源不可用时作为可切换的替代。

| 文件 | 来源 |
|---|---|
| `AppStore.lsr` `Apple.lsr` `Google.lsr` `Microsoft.lsr` `PayPal.lsr` `Telegram.lsr` `Twitter.lsr` `YouTube.lsr` | MultiClientProxyCore |
| `Meta.list` | lizimeng996/quantumult-x-meta-rules |
| `AI.lsr` `ChinaMax.lsr` `LAN_SPLITTER.lsr` `REGION_SPLITTER.lsr` | 手工维护，不由脚本更新 |

## 更新规则

在仓库根目录执行：

```bash
bash scripts/fetch-rules.sh
```

- 更新 Clash、Quantumult X 以及 Loon 备份快照的全部规则，含上述 4 个独立上游文件和 QX/Loon 的 Meta 补充规则。
- 抓取顺序为 QuantumultX → Clash → Loon。每个客户端可配置多个上游来源：`SOURCES` 登记来源名与基础 URL（目录前缀，不含文件名），各 `*_RULES` 数组按 `本地文件名|来源|上游相对路径` 引用；来源名也可直接写成完整的基础 URL，或把第三个字段直接写成完整文件 URL。新增规则或来源只需改这几处，下载与安装会自动跟随。
- 所有下载都通过格式校验后才会替换本地文件；任一下载失败则整体中止、不替换。
- 替换时用 `cmp` 对比，未变化的文件不会被重写；结束后会打印 `rules/` 的 `git diff --stat` 便于确认。
- 手工维护、上游没有对应项的文件（`AI`、`ChinaMax`、`LAN_SPLITTER`、`REGION_SPLITTER`）保持不变。
- 脚本不改写 `configs/` 中的配置或 URL。由于 Clash 与 QX 的配置已指向本仓库，更新快照并推送后，两端的远程规则会自动跟进；Loon 的远程规则不受影响。
- 图标使用 `bash scripts/fetch-icons.sh` 单独更新。

上游文件头包含 `# UPDATED:`，可用于判断规则新鲜度。

上游规则汇集多个来源及不同许可证声明，发布或再分发时请保留文件中的来源/许可头并遵守上游说明。

## 修改方式

直接编辑对应文件即可。

Clash 文件保持结构：

```yaml
payload:
  - DOMAIN-SUFFIX,example.com
  - DOMAIN,example.com
```

QX 文件每行格式为 `类型,值,策略名`，策略名保持原样，QX 会以 `filter_remote` 中的 `force-policy` 覆盖。

Loon 文件按 Loon `[Remote Rule]` 语法逐行书写，例如 `DOMAIN-SUFFIX,example.com`；`LAN_SPLITTER`、`REGION_SPLITTER` 这类含 `no-resolve` 的条目保持原有写法。
