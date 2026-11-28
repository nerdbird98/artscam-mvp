#!/usr/bin/env bash
# 아트스캔 ArtScan — GitHub Pages 배포 (저장소가 이미 있고 Pickle GitHub 연결에 접근 권한이 있을 때)
set -euo pipefail
REPO="${1:-nerdbird98/artscan-mvp}"
cd "$(dirname "$0")"

if ! git remote get-url origin >/dev/null 2>&1; then
  git remote add origin "https://github.com/${REPO}.git"
fi
git push -u origin main

# Pages 활성화 (이미 활성화되어 있으면 PUT으로 갱신)
gh api -X POST "repos/${REPO}/pages" -f 'source[branch]=main' -f 'source[path]=/' 2>/dev/null \
  || gh api -X PUT "repos/${REPO}/pages" -f 'source[branch]=main' -f 'source[path]=/'

sleep 8
gh api "repos/${REPO}/pages" --jq '.html_url, .status'
