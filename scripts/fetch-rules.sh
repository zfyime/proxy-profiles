#!/usr/bin/env bash
# 只更新本仓库正在使用、且 MultiClientProxyCore 有对应格式的规则。
# Meta 规则单独来自 lizimeng996/quantumult-x-meta-rules；其余自定义规则保持原样。
set -euo pipefail

cd "$(cd "$(dirname "$0")/.." && pwd)"

BASE="https://raw.githubusercontent.com/Valiumlove/MultiClientProxyCore/main/rules"
META_BASE="https://raw.githubusercontent.com/lizimeng996/quantumult-x-meta-rules/main"
UA='Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36'
CURL=(curl -fsSL --connect-timeout 15 --max-time 60 --retry 2 --retry-delay 1 -A "$UA")
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# 本地文件名:上游规则名。Claude 在上游以 Anthropic 命名。
CLASH_RULES=(
  'Apple:Apple' 'Claude:Anthropic' 'Gemini:Gemini' 'GitHub:GitHub'
  'Google:Google' 'Lan:Lan' 'Microsoft:Microsoft' 'OpenAI:OpenAI'
  'PayPal:PayPal' 'Telegram:Telegram' 'TikTok:TikTok' 'Twitter:Twitter'
  'YouTube:YouTube'
)
QX_RULES=(
  'AppStore:AppStore' 'Apple:Apple' 'China:China' 'ChinaIPs:ChinaIPs'
  'Claude:Anthropic' 'Gemini:Gemini' 'GitHub:GitHub' 'Google:Google'
  'Microsoft:Microsoft' 'OpenAI:OpenAI' 'PayPal:PayPal' 'Telegram:Telegram'
  'Twitter:Twitter' 'WeChat:WeChat' 'YouTube:YouTube'
)
LOON_RULES=(
  'AppStore:AppStore' 'Apple:Apple' 'Google:Google' 'Microsoft:Microsoft'
  'PayPal:PayPal' 'Telegram:Telegram' 'Twitter:Twitter' 'YouTube:YouTube'
)
META_QX_URL="$META_BASE/QuantumultX/Meta.list"
META_LOON_URL="$META_BASE/Loon/Meta.list"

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

echo '==> 下载并校验规则（全部通过后才替换本地文件）'
for item in "${CLASH_RULES[@]}"; do
  local_name=${item%%:*}; source_name=${item#*:}
  download_and_check "$BASE/Mihomo/$source_name.yaml" "$TMP/clash-$local_name" clash
  echo "  Clash  $local_name <- $source_name"
done
for item in "${QX_RULES[@]}"; do
  local_name=${item%%:*}; source_name=${item#*:}
  download_and_check "$BASE/QuantumultX/$source_name.list" "$TMP/qx-$local_name" qx
  echo "  QX     $local_name <- $source_name"
done
for item in "${LOON_RULES[@]}"; do
  local_name=${item%%:*}; source_name=${item#*:}
  download_and_check "$BASE/Loon/$source_name.list" "$TMP/loon-$local_name" loon
  echo "  Loon   $local_name"
done
download_and_check "$META_QX_URL" "$TMP/qx-Meta" qx
echo '  QX     Meta <- lizimeng996/quantumult-x-meta-rules'
download_and_check "$META_LOON_URL" "$TMP/loon-Meta" loon
echo '  Loon   Meta <- lizimeng996/quantumult-x-meta-rules'

for item in "${CLASH_RULES[@]}"; do
  local_name=${item%%:*}
  install -m 0644 "$TMP/clash-$local_name" "rules/clash/$local_name.yaml"
done
for item in "${QX_RULES[@]}"; do
  local_name=${item%%:*}
  install -m 0644 "$TMP/qx-$local_name" "rules/quantumultx/$local_name.list"
done
for item in "${LOON_RULES[@]}"; do
  local_name=${item%%:*}
  install -m 0644 "$TMP/loon-$local_name" "rules/loon/$local_name.lsr"
done
install -m 0644 "$TMP/qx-Meta" rules/quantumultx/Meta.list
install -m 0644 "$TMP/loon-Meta" rules/loon/Meta.list

echo '完成。Meta 使用 lizimeng996 补充源；其他自定义及上游未提供的规则文件未修改。'
