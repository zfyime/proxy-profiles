#!/usr/bin/env bash
# 更新本仓库使用的全部规则快照。
#
# 抓取顺序：QuantumultX -> Clash -> Loon。每个客户端可配置多个上游来源，
# 规则条目通过 “来源名” 引用 SOURCES 中的基础 URL；来源名或路径都可直接写成完整 URL。
# 所有文件先下载校验，全部通过后才替换；任一下载失败则整体中止。
set -euo pipefail

cd "$(cd "$(dirname "$0")/.." && pwd)"

UA='Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36'
CURL=(curl -fsSL --compressed --connect-timeout 15 --max-time 90 --retry 2 --retry-delay 1 -A "$UA")
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# 上游来源：名称|基础 URL（目录前缀，不含文件名）。规则条目用名称引用；
# 也可把来源名直接写成完整的基础 URL。
SOURCES=(
  'Multi|https://raw.githubusercontent.com/Valiumlove/MultiClientProxyCore/main/rules'
  'MetaRules|https://raw.githubusercontent.com/lizimeng996/quantumult-x-meta-rules/main'
  'MetaCubeX|https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo'
  'ClashAI|https://raw.githubusercontent.com/jinxinkai/clash-ai-rules/master'
)

# 规则条目格式：本地文件名|来源|上游相对路径。
# 新加规则或来源时只改这里，下载与安装会自动跟随。

# Quantumult X -> rules/quantumultx/
QX_RULES=(
  'Anthropic.list|Multi|QuantumultX/Anthropic.list'
  'AppStore.list|Multi|QuantumultX/AppStore.list'
  'Apple.list|Multi|QuantumultX/Apple.list'
  'China.list|Multi|QuantumultX/China.list'
  'ChinaIPs.list|Multi|QuantumultX/ChinaIPs.list'
  'Gemini.list|Multi|QuantumultX/Gemini.list'
  'GitHub.list|Multi|QuantumultX/GitHub.list'
  'Google.list|Multi|QuantumultX/Google.list'
  'Microsoft.list|Multi|QuantumultX/Microsoft.list'
  'OpenAI.list|Multi|QuantumultX/OpenAI.list'
  'PayPal.list|Multi|QuantumultX/PayPal.list'
  'Telegram.list|Multi|QuantumultX/Telegram.list'
  'Twitter.list|Multi|QuantumultX/Twitter.list'
  'WeChat.list|Multi|QuantumultX/WeChat.list'
  'YouTube.list|Multi|QuantumultX/YouTube.list'
  'Meta.list|MetaRules|QuantumultX/Meta.list'
)

# Clash/Mihomo -> rules/clash/
CLASH_RULES=(
  'Anthropic.yaml|Multi|Mihomo/Anthropic.yaml'
  'Apple.yaml|Multi|Mihomo/Apple.yaml'
  'Gemini.yaml|Multi|Mihomo/Gemini.yaml'
  'GitHub.yaml|Multi|Mihomo/GitHub.yaml'
  'Google.yaml|Multi|Mihomo/Google.yaml'
  'Lan.yaml|Multi|Mihomo/Lan.yaml'
  'Microsoft.yaml|Multi|Mihomo/Microsoft.yaml'
  'OpenAI.yaml|Multi|Mihomo/OpenAI.yaml'
  'PayPal.yaml|Multi|Mihomo/PayPal.yaml'
  'Telegram.yaml|Multi|Mihomo/Telegram.yaml'
  'TikTok.yaml|Multi|Mihomo/TikTok.yaml'
  'Twitter.yaml|Multi|Mihomo/Twitter.yaml'
  'YouTube.yaml|Multi|Mihomo/YouTube.yaml'
  # 以下来自独立上游，均直接提供 payload 格式，不做格式转换。
  'ChinaDomain.yaml|MetaCubeX|geosite/cn.yaml'
  'ChinaIp.yaml|MetaCubeX|geoip/cn.yaml'
  'Meta.yaml|MetaCubeX|geosite/classical/meta.yaml'
  'Muse.yaml|ClashAI|Muse.yaml'
)

# Loon -> rules/loon/（备份快照）
LOON_RULES=(
  'AppStore.lsr|Multi|Loon/AppStore.list'
  'Apple.lsr|Multi|Loon/Apple.list'
  'Google.lsr|Multi|Loon/Google.list'
  'Microsoft.lsr|Multi|Loon/Microsoft.list'
  'PayPal.lsr|Multi|Loon/PayPal.list'
  'Telegram.lsr|Multi|Loon/Telegram.list'
  'Twitter.lsr|Multi|Loon/Twitter.list'
  'YouTube.lsr|Multi|Loon/YouTube.list'
  'Meta.list|MetaRules|Loon/Meta.list'
)

source_base() {
  local name="$1" item
  if [[ $name == http://* || $name == https://* ]]; then
    printf '%s\n' "$name"
    return 0
  fi
  for item in "${SOURCES[@]}"; do
    if [[ ${item%%|*} == "$name" ]]; then
      printf '%s\n' "${item#*|}"
      return 0
    fi
  done
  echo "未声明的来源：${name}（请在 SOURCES 中登记）" >&2
  return 1
}

resolve_url() {
  local base
  # path 本身是完整 URL 时直接使用，避免拼出畸形地址。
  if [[ $2 == http://* || $2 == https://* ]]; then
    printf '%s\n' "$2"
    return 0
  fi
  base=$(source_base "$1") || return 1
  printf '%s/%s\n' "${base%/}" "$2"
}

download_and_check() {
  local url="$1" file="$2" kind="$3"
  "${CURL[@]}" "$url" -o "$file"
  [[ -s "$file" ]] || { echo "空文件：$url" >&2; return 1; }
  if head -c 512 "$file" | grep -qiE '<!doctype html|<html|Attention Required|Just a moment'; then
    echo "返回了网页而非规则：$url" >&2
    return 1
  fi

  case "$kind" in
    clash)
      grep -q '^payload:' "$file" || { echo "缺少 Clash payload：$url" >&2; return 1; }
      grep -qE '^[- ]+[^#[:space:]]' "$file" || { echo "没有 Clash 规则：$url" >&2; return 1; }
      ;;
    qx)
      grep -qE '^(HOST|HOST-SUFFIX|HOST-KEYWORD|HOST-WILDCARD|IP-CIDR|IP6-CIDR|USER-AGENT|GEOIP|PROCESS-NAME),' "$file" \
        || { echo "没有可识别的 Quantumult X 规则：$url" >&2; return 1; }
      ;;
    loon)
      grep -qE '^(DOMAIN|DOMAIN-SUFFIX|DOMAIN-KEYWORD|IP-CIDR|IP-CIDR6|IP-ASN|GEOIP|USER-AGENT|URL-REGEX|AND|OR|NOT|PROCESS-NAME|FINAL),' "$file" \
        || { echo "没有可识别的 Loon 规则：$url" >&2; return 1; }
      ;;
  esac
}

# fetch_rules <校验类型> <显示名> <规则条目...>
fetch_rules() {
  local kind="$1" label="$2" item name origin path url
  shift 2
  echo "==> ${label}（$# 个）"
  for item in "$@"; do
    name=${item%%|*}; item=${item#*|}
    origin=${item%%|*}; path=${item#*|}
    if [[ $item != *'|'* || -z $path ]]; then
      echo "条目格式应为 文件名|来源|上游路径，实际：$name|$item" >&2
      return 1
    fi
    url=$(resolve_url "$origin" "$path")
    download_and_check "$url" "$TMP/$kind-$name" "$kind"
    echo "  下载 $name <- $origin/$path"
  done
}

# install_rules <校验类型> <输出目录> <显示名> <规则条目...>
install_rules() {
  local kind="$1" out_dir="$2" label="$3" item name dest changed=0 kept=0
  shift 3
  mkdir -p "$out_dir"
  for item in "$@"; do
    name=${item%%|*}
    dest="$out_dir/$name"
    if cmp -s "$TMP/$kind-$name" "$dest"; then
      kept=$((kept + 1))
    else
      install -m 0644 "$TMP/$kind-$name" "$dest"
      echo "  更新 $dest"
      changed=$((changed + 1))
    fi
  done
  echo "  ${label}：更新 ${changed} 个，未变化 ${kept} 个"
}

echo '==> 下载并校验规则（全部通过后才替换本地文件）'
# macOS 自带 bash 3.2 在 set -u 下展开空数组会报错，故用 ${ARR[@]+...} 形式。
fetch_rules qx    'QuantumultX' ${QX_RULES[@]+"${QX_RULES[@]}"}
fetch_rules clash 'Clash'       ${CLASH_RULES[@]+"${CLASH_RULES[@]}"}
fetch_rules loon  'Loon'        ${LOON_RULES[@]+"${LOON_RULES[@]}"}

echo
echo '==> 替换本地文件'
install_rules qx    rules/quantumultx 'QuantumultX' ${QX_RULES[@]+"${QX_RULES[@]}"}
install_rules clash rules/clash       'Clash'      ${CLASH_RULES[@]+"${CLASH_RULES[@]}"}
install_rules loon  rules/loon         'Loon'       ${LOON_RULES[@]+"${LOON_RULES[@]}"}

if git rev-parse --git-dir >/dev/null 2>&1; then
  echo
  echo '==> rule 目录变更'
  git --no-pager diff --stat -- rules/ || true
fi

echo
echo '完成。'
