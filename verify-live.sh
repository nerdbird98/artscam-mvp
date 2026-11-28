#!/usr/bin/env bash
# 아트스캔 ArtScan — GitHub Pages 라이브 확인 (배포 후 상태 점검용)
# 사용: ./verify-live.sh [저장소이름]   예) ./verify-live.sh artscan-mvp
set -uo pipefail
USER_NAME="nerdbird98"
REPO="${1:-artscan-mvp}"
BASE="https://${USER_NAME}.github.io/${REPO}/"
P="-s --proxy ${PICKLE_FORWARD_PROXY:-} --cacert ${PICKLE_FORWARD_CA_FILE:-/etc/pickle/forward-proxy-ca.pem}"

echo "== Pages API 상태"
curl $P -o /dev/null -w "  /repos/${USER_NAME}/${REPO}/pages → HTTP %{http_code}\n" \
  "https://api.github.com/repos/${USER_NAME}/${REPO}/pages"

echo "== 라이브 자산 (200이어야 정상)"
for path in "" "index.html" "styles.css" "app.js" "data.js" "manifest.webmanifest" "sw.js" "icons/seal.svg"; do
  code=$(curl -s -o /dev/null -w '%{http_code}' "${BASE}${path}")
  printf '  %-24s HTTP %s\n' "/${path:-（root）}" "$code"
done

echo "== 탭 라벨 확인(원격 index.html)"
curl -s "${BASE}index.html" | grep -o '<span class="t-full">[^<]*</span>' | sed 's/<[^>]*>//g' | sed 's/^/  /'

echo "== 결과"
root=$(curl -s -o /dev/null -w '%{http_code}' "$BASE")
if [ "$root" = "200" ]; then
  echo "  라이브 OK → $BASE"
else
  echo "  아직 서빙되지 않음 (HTTP $root). Settings → Pages 에서 Source: Deploy from a branch / main / (root) 활성화 여부 확인."
fi
