# proxy-profiles

个人维护的 Quantumult X、Loon 和 Clash/Mihomo 配置与分流规则。

## 目录

- `configs/`：客户端配置文件。
- `rules/clash/`：Clash/Mihomo 本地规则快照。
- `rules/quantumultx/`：Quantumult X 本地规则快照。
- `rules/loon/`：Loon 本地规则快照。
- `icons/`：配置使用的策略组图标。
- `scripts/`：规则和图标更新脚本。

## 更新规则

```bash
bash scripts/fetch-rules.sh
```

规则主源为 [MultiClientProxyCore](https://github.com/Valiumlove/MultiClientProxyCore)，脚本只抓取本仓库正在使用、且上游提供对应格式的规则，不会下载整个上游仓库。Clash 的 `ChinaDomain`、`ChinaIp`、`Meta`、`Muse` 另有独立上游，详见 [`rules/README.md`](rules/README.md)。

Quantumult X 与 Loon 的 Meta 规则另从 [lizimeng996/quantumult-x-meta-rules](https://github.com/lizimeng996/quantumult-x-meta-rules) 拉取，作为补充源；不会与主源的规则自动合并。ChinaMax、LAN/区域拆分及其他未纳入脚本的自定义规则保持不变。

脚本会先下载并检查所有规则，全部通过后才写入本地文件；下载或校验失败时不会开始替换。规则更新不会改写 `configs/` 中的配置 URL。

## 更新图标

```bash
bash scripts/fetch-icons.sh
```

只更新 `icons/` 下现有图标。其他插件、脚本和 GeoIP 资源不由此脚本管理。

## 注意事项

- 更新后请检查 `git diff`，确认规则变化符合预期，再提交或部署。
- 上游规则可能汇集多个来源；保留文件头的来源与许可信息，并遵守相应许可证。
- 本地快照供配置引用和审阅使用；客户端的远程规则 URL 是否切换为本仓库地址需自行决定，本项目更新脚本不会替你改配置。

更多规则文件说明见 [`rules/README.md`](rules/README.md)。
