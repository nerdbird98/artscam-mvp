#!/usr/bin/env bash
# 아트스캔 ArtScan — GitHub Pages 배포
# 저장소가 이미 있고, Pickle GitHub 연결에 해당 저장소 접근 권한이 있을 때 사용.
#   사용: ./deploy.sh [owner/repo]
set -uo pipefail
cd "$(dirname "$0")"

OWNER="nerdbird98"
REPO_ARG="${1:-}"

# 1) 원격 저장소 결정: 인자 > 기존 origin > artscan-mvp
if [ -n "$REPO_ARG" ]; then
  SLUG="$REPO_ARG"
elif git remote get-url origin >/dev/null 2>&1; then
  SLUG=$(git remote get-url origin | sed -E 's#.*github\.com[:/]##; s#\.git$##')
else
  SLUG="${OWNER}/artscan-mvp"
fi

if ! git remote get-url origin >/dev/null 2>&1; then
  git remote add origin "https://github.com/${SLUG}.git"
fi
echo "== 대상 저장소: ${SLUG}"

# 2) push
git push -u origin main || { echo "!! push 실패 — 저장소 이름/권한 확인"; exit 1; }

# 3) Pages 활성화 (GitHub API, 프록시 경유)
#    gh CLI는 이 환경에서 토큰이 유효하지 않아 쓸 수 없어 curl로 직접 호출한다.
P="-s --proxy ${PICKLE_FORWARD_PROXY:-} --cacert ${PICKLE_FORWARD_CA_FILE:-/etc/pickle/forward-proxy-ca.pem}"
API="https://api.github.com/repos/${SLUG}/pages"
BODY='{"source":{"branch":"main","path":"/"}}'

code=$(curl $P -X POST -H 'Accept: application/vnd.github+json' -H 'Content-Type: application/json' \
        -d "$BODY" -o /tmp/pages-create.json -w '%{http_code}' "$API")
if [ "$code" = "201" ] || [ "$code" = "200" ]; then
  echo "== Pages 활성화 완료"
elif [ "$code" = "409" ]; then
  echo "== Pages 이미 활성화됨 (409) — 소스만 갱신"
  curl $P -X PUT -H 'Accept: application/vnd.github+json' -H 'Content-Type: application/json' \
       -d "$BODY" -o /tmp/pages-create.json -w '  PUT HTTP %{http_code}\n' "$API"
elif [ "$code" = "403" ]; then
  cat <<'MSG'
== Pages 활성화 실패: 403 Resource not accessible by integration
   Pickle GitHub 앱 권한에 pages/administration 이 없습니다. 사용자가 GitHub에서 직접:
     Settings → Pages → Build and deployment → Source: Deploy from a branch
     Branch: main / 폴더: /(root) → Save
MSG
else
  echo "== Pages 활성화 응답 HTTP $code"; head -c 300 /tmp/pages-create.json; echo
fi

# 4) 상태 확인
curl $P -o /tmp/pages-state.json -w "== Pages 상태 HTTP %{http_code}\n" "$API"
grep -E '"(html_url|status|url)"' /tmp/pages-state.json 2>/dev/null | head -5
echo "== 라이브 확인: ./verify-live.sh ${SLUG#*/}"
