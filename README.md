# 아트스캔 ArtScan — 온라인 미술 감별소 MVP (프로토타입)

사진 한 장으로 **참고 시세**를 확인하고, 전문가 검토 소견과 2차 검증을 거쳐 **정가 위탁·온라인 경매**로 판매하는 흐름을 클릭으로 체험하는 정적 웹앱(PWA)입니다.

> ※ 본 프로토타입의 AI 추정가 및 경매 시세는 **시연용 샘플 데이터**입니다.

## 실행

```bash
python3 -m http.server 8765      # 외부 의존성 없음
# → http://localhost:8765/index.html
```

## 휴대폰에서 앱처럼 쓰기 (PWA)

1. 위 주소(또는 배포된 HTTPS 주소)를 **iPhone Safari**로 연다.
2. 공유 버튼 → **홈 화면에 추가**.
3. 홈 화면 아이콘으로 열면 주소창 없이 전체 화면(standalone)으로 실행된다.
   - `manifest.webmanifest`, `apple-mobile-web-app-capable`, `theme-color`, 180px apple-touch-icon, 최소 서비스워커(`sw.js`) 포함.
   - 업로드 슬롯은 `input[type=file][accept=image/*][capture=environment]`라서 누르면 **카메라 촬영 / 앨범 선택**이 뜬다.

## 파일 구조

| 파일 | 역할 |
|---|---|
| `index.html` | 화면 골격 · PWA 메타 태그 |
| `styles.css` | 반응형 스타일 (모바일/데스크톱) |
| `data.js` | 샘플 데이터 (작가 10명·방송 감정 레퍼런스 7건·매물 8건·전문가 5명) |
| `app.js` | 탭 라우팅, 스캔, QR 인코더, 공유 카드 캔버스, 갤러리·입찰, DB·백테스트, 전문가 어드민 |
| `manifest.webmanifest` | 홈 화면 추가(PWA) 설정 |
| `sw.js` | 최소 오프라인 캐시 |
| `icons/` | 앱 아이콘 512/192/apple-touch 180 · SVG |

## 구현된 기능

1. **감별 스캔** — 장르(그림/도자기)에 따라 필수 촬영 컷이 바뀌고, 샘플 2종(근현대 회화·고려청자 매병)으로 즉시 체험. 작가 자동완성(한글·영문·아호·생몰연도), 작가 미상(C등급 보류), 전문가 검토 의견(+10,000원)·출처 확인 동의, 참고 추정가·유사 낙찰 3건·상태 체크포인트·면책 고지.
2. **QR 디지털 인장 카드** — Canvas로 정사각 PNG 생성. 작품 사진·참고 추정가·분석일·검증 ID·**실제 QR**(순수 JS QR 인코더, 외부 라이브러리 없음)·붉은 인장 스탬프, 채택 소견 시 '전문가 소견 포함' 배지. QR은 현재 접속 주소의 `#r/검증ID`로 연결된다.
3. **갤러리·온라인 경매** — 추천순에서 채택 소견 매물 상단 우대(1페이지 40% 상한), 가격/마감 정렬 시 우대 해제 고지. 입찰 모달에서 구간별 호가 단위 입찰, 내정가 도달 표시, 마감 3분 전 입찰 시 +3분 자동 연장(최대 10회).
4. **작가·진품명품 DB** — 작가 마스터 검색(이형표기·아호), **AI 정확도 검증(백테스트) 보드**(방송 감정가 vs AI 추정가 범위·오차·판정), KBS <TV쇼 진품명품> 레퍼런스(실거래와 분리 배지).
5. **전문가·어드민** — 4단계 등급(일반/실버/골드/마스터), 150자 소견 작성·채택 → 갤러리 상단 즉시 노출, 채택 1,000원 정산 기록.

## 배포 (GitHub Pages) — 현재 상태

2026-11-28 이 실행 환경의 GitHub 연결 토큰은 **저장소 생성 권한이 없습니다**(REST/GraphQL 모두 `403 Resource not accessible by integration`). 그래서 저장소 생성·Pages 활성화는 사용자가 한 번만 해주면 됩니다.

1. GitHub에서 **빈 public 저장소 `artscan-mvp`** 생성 (README/라이선스 없이).
2. Pickle의 GitHub 연결에 이 저장소 접근을 추가 (GitHub → Settings → Applications → Pickle → Repository access에 `artscan-mvp` 추가, 또는 All repositories).
3. 그다음 아래를 실행하면 배포까지 완료됩니다.

```bash
cd work/art-appraisal-mvp
git remote add origin https://github.com/nerdbird98/artscan-mvp.git
git push -u origin main
gh api -X POST repos/nerdbird98/artscan-mvp/pages \
  -f 'source[branch]=main' -f 'source[path]=/'
gh api repos/nerdbird98/artscan-mvp/pages --jq .html_url
# 또는: ./deploy.sh
```

배포 주소 예: `https://nerdbird98.github.io/artscan-mvp/` (반영까지 1~2분).

## 검증 기록 (2026-11-28)

- 로컬 Chromium(Playwright) 데스크톱 1440×1000 · 모바일 390×844에서 클릭 테스트 **55개 항목 전부 통과**, 콘솔 에러 0건.
- QR 코드는 3개 버전·여러 페이로드에서 참조 구현(Python `qrcode`)과 **모듈 단위 완전 일치**, 생성된 카드 PNG의 QR을 OpenCV로 **실제 디코드**해 URL 복원 확인.
- 스크린샷: `browser/artscan-desktop-*.png`, `browser/artscan-mobile-*.png`, 공유 카드 `browser/artscan-share-card.png`.

## 주의

- 모든 작품·작가·낙찰·정산 수치는 시연용 샘플이며 실제 감정 결과가 아닙니다.
- 산출물 표기는 **"참고 추정가"**로 고정했고, 감정서·감정평가액이 아님을 화면마다 고지합니다.
