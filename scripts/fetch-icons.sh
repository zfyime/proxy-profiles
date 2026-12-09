#!/usr/bin/env bash
# 仅更新仓库当前保留的图标；其他资源不在本脚本范围内。
set -euo pipefail

cd "$(cd "$(dirname "$0")/.." && pwd)"

UA='Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36'
CURL=(curl -fsSL --connect-timeout 15 --max-time 60 --retry 2 --retry-delay 1 -A "$UA")
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

declare -a RESOURCES=(
  'https://raw.githubusercontent.com/Semporia/Hand-Painted-icon/master/Universal/Final.png|icons/semporia/Final.png'
  'https://raw.githubusercontent.com/Semporia/Hand-Painted-icon/master/Universal/Available.png|icons/semporia/Available.png'
  'https://raw.githubusercontent.com/Semporia/Hand-Painted-icon/master/Rounded_Rectangle/Singapore.png|icons/semporia/Singapore.png'
  'https://raw.githubusercontent.com/Semporia/Hand-Painted-icon/master/Rounded_Rectangle/United_States.png|icons/semporia/United_States.png'
  'https://raw.githubusercontent.com/Semporia/Hand-Painted-icon/master/Rounded_Rectangle/Hong_Kong.png|icons/semporia/Hong_Kong.png'
  'https://raw.githubusercontent.com/Semporia/Hand-Painted-icon/master/Rounded_Rectangle/Japan.png|icons/semporia/Japan.png'
  'https://raw.githubusercontent.com/Semporia/Hand-Painted-icon/master/Rounded_Rectangle/South_Korea.png|icons/semporia/South_Korea.png'
  'https://raw.githubusercontent.com/Semporia/Hand-Painted-icon/master/Rounded_Rectangle/Taiwan.png|icons/semporia/Taiwan.png'
  'https://raw.githubusercontent.com/Semporia/Hand-Painted-icon/master/Google_Suite/Google.png|icons/semporia/Google.png'
  'https://raw.githubusercontent.com/Semporia/Hand-Painted-icon/master/Social_Media/Meta.png|icons/semporia/Meta.png'
  'https://raw.githubusercontent.com/Semporia/Hand-Painted-icon/master/Social_Media/Twitter.png|icons/semporia/Twitter.png'
  'https://raw.githubusercontent.com/Semporia/Hand-Painted-icon/master/Social_Media/Paypal.png|icons/semporia/Paypal.png'
  'https://raw.githubusercontent.com/Orz-3/mini/master/Color/Personal.png|icons/orz3/Personal.png'
  'https://raw.githubusercontent.com/Orz-3/mini/master/Color/Static.png|icons/orz3/Static.png'
  'https://raw.githubusercontent.com/Orz-3/mini/master/Color/Urltest.png|icons/orz3/Urltest.png'
  'https://raw.githubusercontent.com/Orz-3/mini/master/Color/SG.png|icons/orz3/SG.png'
  'https://raw.githubusercontent.com/Orz-3/mini/master/Color/US.png|icons/orz3/US.png'
  'https://raw.githubusercontent.com/Orz-3/mini/master/Color/HK.png|icons/orz3/HK.png'
  'https://raw.githubusercontent.com/Orz-3/mini/master/Color/JP.png|icons/orz3/JP.png'
  'https://raw.githubusercontent.com/Orz-3/mini/master/Color/KR.png|icons/orz3/KR.png'
  'https://raw.githubusercontent.com/Orz-3/mini/master/Color/TW.png|icons/orz3/TW.png'
  'https://raw.githubusercontent.com/Orz-3/mini/master/Color/Global.png|icons/orz3/Global.png'
  'https://raw.githubusercontent.com/Orz-3/mini/master/Color/Urltest.png|icons/orz3/Urltest.png'
)

echo '==> 下载并校验图标（全部通过后才替换本地文件）'
index=0
for entry in "${RESOURCES[@]}"; do
  url=${entry%%|*}
  destination=${entry#*|}
  staged="$TMP/$index.png"
  "${CURL[@]}" "$url" -o "$staged"
  magic=$(head -c 8 "$staged" | od -An -tx1 | tr -d ' \n')
  [[ "$magic" == 89504e47* ]] || { echo "不是有效 PNG：$url" >&2; exit 1; }
  [[ $(wc -c < "$staged" | tr -d ' ') -ge 256 ]] || { echo "图标文件过小：$url" >&2; exit 1; }
  printf '  ok  %s\n' "$destination"
  ((index += 1))
done

index=0
for entry in "${RESOURCES[@]}"; do
  destination=${entry#*|}
  mkdir -p "$(dirname "$destination")"
  install -m 0644 "$TMP/$index.png" "$destination"
  ((index += 1))
done

echo "完成，共更新 ${#RESOURCES[@]} 个图标。"
