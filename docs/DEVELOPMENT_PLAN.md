# 개발 계획

## 1.0 제작 흐름과 출시 검증 (2026-12-28)

[전체 명세 대비 구현표와 R01~07 절차](RELEASE_1_0.md)를 기존 M6.2~M8,
EP0~6 및 PAR/ML에 연결한다. 기존 첫 미완료 항목과 지원 범위를 유지한다.

- [x] A · R03 활성/비활성 단일과 32개 경계 MPQ 왕복, A/B 내보내기 및 CHK 비교 도구
- [x] B · VER 63/206의 유닛·업그레이드·기술 기본값 복귀와 오류 구조 30건
- [x] B · [카탈로그 미리보기와 클릭 일치](CATALOG_PLACEMENT_PREFLIGHT.md) 및 문서·자료·스냅·소유자 변경 회귀
- [x] B · P8 유닛·업그레이드·기술 상속 변경·복귀와 플레이어 섹션 오류 30건
- [x] B · 터렛/관계 필수 객체의 UNIT·THG2 단독 배치 거절 4건과 CRGB VER 205→206 설정 보존 3건
- [x] C · [문제 목록 이동](SELECTION_NAVIGATION.md) 시작 위치 경고→플레이어 탭, 소유자 오류→객체 픽셀, 설정 초안 보존
- [x] C · [R01·R02](RELEASE_1_0.md) 신규/기존 2인 제작과 SCM·SCX 단일 설정 변경, Undo/Redo·실제 MPQ 재열기
- [x] C · R04 트리거·위치·PCM 전송 취소, 대상 변경·경로 충돌 거절, 재시도와 단일 Undo·재열기
- [x] C · R05 외부 변경·교체 실패 원복과 재시도, 저장 취소·중복 요청의 과거 성공 반환 방지
- [x] D · FR-107 테스트 메뉴에서 일반 저장과 준비된 EUD 빌드 분리, 결과 지문 확인·수동 실행 안내
- [x] D · 결과 폴더 열기 직전 문서와 출력 지문 재확인
- [x] D · [FR-107 관찰 기록](RELEASE_1_0.md) 로컬 JSON 저장, 저장 실패 재시도 및 MPQ 지문 불변 검사
- [x] D · 결과 안내·폴더 열기·기록 직전 EUD 소스 목록과 베이스·진입 파일 지문 재검사
- [x] D · 후보 61개 초기/실행·싱글/멀티 관찰 집계 도구, 실드 사례 분리 및 미관찰 조합 회귀
- [x] E · Flutter 3.44.8 엔진의 Dart 3.12.2 포맷 차이 6건 분리 및 전체 재검사
- [x] M8 · Windows Release의 Flutter·루트 격리 오류 분류 기록, 경로·예외 원문 제외 회귀
- [x] M8 · [Windows Release 소형·대형·4문서 반복 측정](performance/WINDOWS_RELEASE_MAPS.md), 동일 대체 타일 연속 구간 그리기와 재측정
- [x] M8 · 캔버스 포커스·키보드 화면 이동/배율, 고대비 Material 테마와 시작 화면 100/150/200% 모의 검사
- [x] M8 · Windows 패키지 참고 고지 추가, 필수 고지·Flutter 패키지 표본·EUD 동봉 목록 자동 검사
- [x] M8 · [설치 자산과 4,096개 유닛 측정](performance/WINDOWS_RELEASE_MAPS.md) 및 지형 묶음 렌더링 회귀
- [x] M8 · [로컬 Windows 프리뷰](WINDOWS_PREVIEW.md) ZIP 생성, 허용 목록과 해시 검증, 한글 경로 실행
- [x] M8 · 프리뷰 버전·변경 이력과 프로젝트 이관 정책 문서화
- [x] M8 · [Windows 고대비 실제 전환·복원](WINDOWS_ACCEPTANCE.md)과 두 화면의 96 DPI 일치, 모의 배율 왕복 검사
- [x] M8 · Release 작업공간에서 자체 제작 맵 7건의 활성 캔버스·Save As·재열기·원본 지문 대조
- [x] M8 · 로컬 프리뷰 한글 경로 재설치·실행·시험본 제거와 별도 사용자 파일 보존
- [x] M8 · [Windows Release 키보드 제작](WINDOWS_ACCEPTANCE.md) 새 맵·타일 선택/칠하기·Undo/Redo·한글 SCX 저장·닫기·재열기와 CHK 대조
- [x] M8 · [고대비 패널 6곳 전환·복원 및 Windows 파일 선택창](WINDOWS_ACCEPTANCE.md) 한글 SCX 열기·사본 저장, 새 맵 제목 IME 조합 중 생성 차단 회귀
- [x] M8 · [물리 키보드와 Microsoft IME](WINDOWS_ACCEPTANCE.md) 열기·저장 창 취소, 새 맵 생성과 조합 해제 순서 관찰
- [x] M8 · 카탈로그 선택, 트리거 개수, EUD 상태·단계 고대비 개선 및 [읽기 전용 파일 115개 프리뷰 검사](WINDOWS_PREVIEW.md)
- [x] M8 · [탐색 막대 순서와 포커스 표시](WINDOWS_ACCEPTANCE.md), Windows 고대비 전환 중 출력 탭 포커스 유지, Release 오류 보고서 비식별 검사
- [x] M8 · [별도 PC용 프리뷰 검사](WINDOWS_PREVIEW.md) 파일별 해시 대조와 경로를 제외한 인수 기록
- [x] M8 · Windows 고대비에서 실제 사용자 Tab 이동·포커스·글자 구분 확인
- [x] M8 · [추가 대형 맵 측정](performance/WINDOWS_RELEASE_MAPS.md) 분산·중앙 밀집·지형 128종 각 6회, 총 드래그 1,080회
- [x] M8 · [로컬 프리뷰 고지 대조](RELEASE_1_0.md) 네이티브·참고 문서 13건, 런타임 의존성 15개, 동봉 EUD 파일 86개
- [x] M8 · [대표 맵 수동 회귀](WINDOWS_ACCEPTANCE.md) R01 제목 적용·실행 취소·다시 실행·사본 재열기, R02 SCM 탭 전환과 원본 보존

실행 순서는 M6.2 외부 왕복 → M6.3 설정·배치 → 일반 제작·복구 → FR-107
결과물 확인과 EUD → M8이다. 현재 PC는 두 화면 모두 96 DPI다.
사용자 요청에 따라 기존 배율을 유지하고 서로 다른 실제 DPI 간 이동과
별도 Windows 환경의 설치·고지 검증은 보류한다. 실제 게임의 실드 4종,
공유 무기 대조군과 두 클라이언트 관찰은 D 단계 인수로 남긴다.
R01~R05 자동 회귀와 게임·외부 에디터 인수는 구분한다.

## 사용 방법

- 별도 우선순위 지시가 없으면 위에서 아래로 첫 번째 미완료 체크박스를 진행한다.
- 개별 체크박스는 코드, 자동 테스트, 문서가 끝나면 닫는다. 단계(마일스톤)
  전체의 "완료"는 여기에 실제 실행 검증까지 더해져야 한다. 실행 검증이 남은
  체크박스에는 무엇이 남았는지를 검증 메모에 적는다.
- 구현이 계획과 다른 형태로 끝났으면 체크박스 문구를 실제 구현에 맞춰 고친 뒤
  닫는다. 문구를 그대로 두고 다른 것을 완료로 표시하지 않는다.
- 완료된 항목에는 관련 커밋 또는 검증 메모를 덧붙인다.
- 예상과 실제 포맷 동작이 다르면 구현을 억지로 맞추지 말고 문서와 계획을 수정한다.

## 현재 상태

2026-10-04 기존 에디터 대비 추가 개발 범위는 이 문서 끝의 **EP0~EP6**를 따른다.
[비교 분석](EDITOR_PARITY_AUDIT_2026-10-04.md)·[보완 설계](EDITOR_PARITY_DESIGN.md)에
FR/우선순위/인수 시나리오를 연결했다. 기존 구현·게임 검증 상태는 아래 표를
유지하며 이번 계획 요청으로 첫 미완료 항목의 실행 순서를 바꾸지 않는다.

2026-09-30 문서 정합성 점검(구현 기준 `cbd7225`): 아래 표는 구현·게임 검증·배포 인수를 구분한다.
분야별 중복을 제거한 [남은 작업 요약](REMAINING_WORK.md)을 함께 확인한다.
날짜가 있는 과거 메모의 “다음 작업/미구현”은 당시 상태이며 이 표와 각 단계의
현행 체크리스트가 우선한다. [전체 점검 기록](DOCUMENTATION_REVIEW.md).

### 작업 재개 지점

M6.4 **New Map → 메모리 문서 → 새 아카이브 Save As → 재열기**를 구현했다.
File → New Map/Ctrl+N, 로컬 카탈로그 초기 타일, 미저장 교체 확인과 helper 0.5.0의
신규 MPQ 경로가 연결되었다. [새 맵 정책·검증](NEW_MAP.md)을 따른다.
New Map 완료 당시 helper로 CTest 5개와 실제 MPQ 저장·재열기 테스트 5개를 통과했다.
M6.4 raw·ISOM·두다드 맵 크기 변경의 영향 미리보기·원자적 적용·Undo/Redo를 구현했다.
[크기 변경 지원 범위](MAP_RESIZE.md)를 따른다. 2026-09-30 등각 지형의 첫 단계로
[TILE/ISOM 읽기 전용 구조 검사](ISOMETRIC_TERRAIN.md)와 한영 정보 패널을 구현했다.
주입형 카탈로그와 비적층 ISOM 변환 코어·미리보기/적용/Undo·합성 MPQ 검증을 구현했다.
로컬 CV5 연결 스냅샷·자료별 SHA-256·8개 타일셋 실제 설치 검증을 추가했다.
Dart 스냅샷 포트·엄격한 응답 검증·취소/출력 제한·자료 revision 연결을 구현했다.
2026-10-01 평지 형태 연결표·로컬 변환 카탈로그·snapshot/알고리즘 revision 결합과
File → 등각 지형 채우기의 변경 수 미리보기·원자적 ISOM/TILE/MTXM 갱신·Undo/Redo를 구현했다.
8개 타일셋 평지 86종 생성/렌더와 실제 MPQ 저장/재열기를 검증했다.
전환 형태 연결표·수직 적층 변환과 기존 ISOM 재계산 UI를 구현했다([계약](ISOM_TRANSITIONS.md)).
[경계·높이/경사로 브러시](ISOM_BRUSHES.md)와 선택 영역·시각 미리보기를 구현했다. ISOM·두다드 resize도 구현했으며 게임 인수는 별도다.
새 맵의 실제 SC:R/외부 에디터 인수도 별도로 남아 있다.
2026-10-01 사용자 우선순위로 [기본 편집 도구](BASIC_EDITING_TOOLS.md)를 연결했다.
안개·시작 위치·상태/valid flags·관계·Sprite/Doodad 상태·로케이션·문서 내 clipboard·미니맵을 제공한다.
[선택·탐색](SELECTION_NAVIGATION.md)의 객체 검색/필터·전체/반전/같은 종류/소유자 선택,
좌표 이동·선택/맵 화면 맞춤·겹침 메뉴와 단축키를 구현했다. 검색/탐색은 문서와 기록을 바꾸지 않는다.
등각 브러시·ISOM resize 구현과 별도로 실제 게임 인수는 완료로 표시하지 않는다.

M6.2/M6.3 등의 게임·외부 에디터 검증 대기는 유지한다. 사용자 우선순위가 없는
새 작업은 첫 미완료 항목을 따르되, 게임 환경·관찰이 필요한 항목과 바로 진행할
코드 작업을 구분하여 명시한다. X3 Python entry·X4 Lua는 아직 미구현이다.


| 단계 | 상태 | 결과 |
| --- | --- | --- |
| M0. 제품·기술 기준선 | 완료 | 문서, MIT, Flutter 3.44.8, Windows CI |
| M1. 데스크톱 기반 | 완료 | 계층 구조, 에디터 셸, 최근 맵, 작업 진행 |
| M2. CHK 무손실 코어 | 완료 | raw 왕복, 메타데이터·문자열 typed view, 구조 진단 |
| M3. 맵 아카이브 입출력 | 완료 | Open Map·검증형 Save As·fingerprint·복구 백업·자체 제작 SCX |
| M4. EUD 수직 기능 | 완료 | 실제 euddraft 빌드·검증·안전한 출력 승격 |
| M5. 맵 캔버스와 지형 | 완료 | 지형 typed view·탐색·실제 타일 렌더·편집·성능 계측 |
| M6. 객체와 로케이션 | 완료 | 객체·로케이션 편집·의미 참조 진단·Save As 왕복 |
| M6.1. 실제 객체 그래픽 | 완료 | CascLib 객체 자산·스프라이트 렌더·fallback·성능 기준 |
| M6.2. 시각적 배치 선택 탭 | 진행 | 카탈로그 썸네일 상한·사용자 성능 확인, 검증형 단일 Doodad 복합 삭제 구현. 삭제의 실제 게임/외부 에디터 검증 남음 |
| M6.3. 맵·플레이어·게임 설정 | 진행 | 맵·플레이어·세력·유닛·생산 허용·업그레이드·테크 설정 구현, 검색·ID 범위 복사 구현, 통합 설정 탭 구현, 게임 검증 대기 |
| M6.3.1. 유닛·무기 EUD 확장 | 진행 | 결정적 생성·안전 테스트 빌드 구현, 실드/공격 간격 등 일부 사용자 확인; 전체 게임 검증 남음 |
| M6.3.2. 설정별 EUD 확장 | 진행 | 8개 분류·61개 후보 필드 편집·저장·테스트 빌드, 로컬 DAT 기본값·공유 그래픽/예정 참조·정적 충돌 구현, 게임 검증 대기 |
| M6.4. 기본 제작·편집 도구 | 진행 중 | 문서 Undo/Redo·New Map·raw resize·평지 채우기·전환/수직 적층 재계산·기본 도구·미니맵 구현; 새 경계/높이·경사로 브러시·ISOM/두다드 resize 구현; 게임 인수 남음 |
| M6.5. 문자열·사운드 리소스 | 구현 완료 | Resources 탭·참조 보호·PCM WAV·Undo/Redo·MPQ Save As 왕복 |
| M7. 일반 트리거·미션 브리핑 | 진행 | 일반 조건 22종·액션 57종, 소유자/활성/순서·스위치·UPRP·저장 전 참조 검사 구현. MBRF 액션 9종·별도 탭·리소스 참조·Save As 왕복 구현, 실제 게임 검증 남음 |
| M7.1. EUD 실행 규칙 | 게임 인수 검증 대기 | 변수/식·개체/플레이어/위치/표시 규칙·편집/빌드 구현, 후속 조사 결정 기록 |
| M8. 안정화와 배포 | 대기 | 검증된 Windows 릴리스 |

2026-09-07 [기본 에디터 기능 대조](BASIC_EDITOR_COVERAGE.md)에서 빠진 설정과
제작 도구를 M6.3~M6.5 및 M7에 연결했다. M0~M6.1의 완료는 각 단계의 당시
범위를 뜻한다. 배치된 유닛의 Inspector나 M6.2 factory가 맵 전체 Unit Settings의
완료를 뜻하지 않는다.

2026-09-07 M6.2의 카탈로그 탭·배치·진단·테스트 항목과 M6.3의 첫 조사 항목을
닫았다. M6.2에 남은 세 항목(기존 Doodad 복합 삭제, 성능 기준선, 실제 설치
스모크)은 실제 Windows 환경이나 상호 운용 확인이 필요해 M6.3과 병행한다.
2026-09-14 사용자 우선순위에 따라 M6.3.1 EUD 확장 개발로 이동했다. M6.3의 무기·업그레이드·클로킹 게임 확인과 나머지 사례 검증은 대기 상태로 유지한다. EUD 프로젝트 저장·Undo 기반을 구현했다. 프로젝트 탭·현재 맵 fingerprint 연결을 구현했다. 2026-09-15 외부 변경 검사·복구 백업을 포함한 기존 프로젝트 Save를 완료했다. 후보 5개 필드 편집·공유 영향 분석·CHK 비교를 완료했다. 2026-09-16 확장 계획을 정리했으며 다음 EUD 개발은 X1 도구 동봉 기반부터 시작한다. 실제 지원 활성화 전 도구·게임 검증을 별도로 완료해야 한다.

---

## M0. 제품·기술 기준선

당시 범위 완료. 체크리스트와 검증 근거는 [구현 이력](IMPLEMENTATION_HISTORY.md#m0)을 참조한다.

## M1. 데스크톱 기반

당시 범위 완료. 체크리스트와 검증 근거는 [구현 이력](IMPLEMENTATION_HISTORY.md#m1)을 참조한다.

## M2. CHK 무손실 코어

당시 범위 완료. 체크리스트와 검증 근거는 [구현 이력](IMPLEMENTATION_HISTORY.md#m2)을 참조한다.

## M3. 맵 아카이브 입출력

당시 범위 완료. 체크리스트와 검증 근거는 [구현 이력](IMPLEMENTATION_HISTORY.md#m3)을 참조한다.

## M4. EUD 수직 기능

당시 범위 완료. 체크리스트와 검증 근거는 [구현 이력](IMPLEMENTATION_HISTORY.md#m4)을 참조한다.

## M5. 맵 캔버스와 지형

당시 범위 완료. 체크리스트와 검증 근거는 [구현 이력](IMPLEMENTATION_HISTORY.md#m5)을 참조한다.

## M6. 객체와 로케이션

당시 범위 완료. 체크리스트와 검증 근거는 [구현 이력](IMPLEMENTATION_HISTORY.md#m6)을 참조한다.

## M6.1. 실제 객체 그래픽 렌더링

당시 범위 완료. 체크리스트와 검증 근거는 [구현 이력](IMPLEMENTATION_HISTORY.md#m61)을 참조한다.

## M6.2. 시각적 배치 선택 탭

목표: 다른 StarCraft 맵 에디터처럼 로컬 게임 데이터의 Tile, Doodad, Unit,
Sprite를 실제 이미지 목록에서 찾고 선택한 뒤 캔버스에 배치할 수 있게 한다.
기본 순서는 이 단계와 M6.3~M6.5 이후 M7이다. 2026-09-27 사용자 지시에 따라 M7 첫 구현을 먼저 진행하며 선행 단계의 미확인 항목은 그대로 유지한다.

- [x] 기존 에디터의 Tile·Doodad·Unit·Sprite 선택 흐름과 CHK 생성 규칙 조사
- [x] 로컬 SC:R 배치 카탈로그 포트·모델과 안전한 이름/ID fallback 정의
- [x] 타일셋별 Tile 카탈로그와 실제 32×32 썸네일 공급
- [x] Unit·Sprite 전체 카탈로그와 실제 객체 썸네일 공급
- [x] Doodad 정의, 크기, 중심점, 지형·overlay 구성 관계 해석
- [x] 현재 맵에 없는 Unit·Sprite를 위한 검증된 기본 레코드 factory 구현
- [x] Doodad의 `DD2 `·`MTXM`·필요한 `THG2` 원자적 배치와 검증형 단일 삭제/Undo 구현
      (2026-09-25: 유일한 TILE·일치한 recipe·명시적 overlay 귀속 확인에 한정. 겹침 가능성·disabled·다중 선택·복원 정보 부재는 전체 거부. [ADR-0010](decisions/0010-reviewed-doodad-deletion.md))
- [ ] Doodad 복합 삭제의 실제 게임/외부 에디터 왕복 검증과 미지원 사례 확대
- [x] 검증된 비활성 Doodad 단일 삭제·상태별 overlay 확인·한영 UI·MPQ/Undo 회귀
- [x] 최대 32개 Doodad의 원본 인덱스·전체 footprint/명시 overlay 검증·한 Undo 일괄 삭제
- [x] 다종류 삭제 recipe 단일 metadata 순회·페이지 출처/순서 검증·조회 취소
- [x] 최대 256개 선택 Sprite와 두다드의 원본 THG2 합집합·한 Undo 혼합 삭제
- [x] Unit 혼합 삭제·양방향 관계 검증·남는 peer 집합 명시 확인·한 Undo
- [x] 정적 미참조 Location 혼합 삭제·MRGN 고정 ID·명시 확인·공유 트리거 검증
- [x] 단일 후보 동일 종류의 미선택 이웃 검증·전체 비겹침·원시 DD2/지형/미선택 THG2 보존
- [x] 다른 종류 이웃의 bounded 조회·단일 후보/전체 비겹침·한 번 metadata 조회와 보존 삭제
- [x] 복수 이웃 후보 전체 영역 검증·불일치 대안 보존·후보/셀 예산·원자적 삭제

2026-10-19: 첫 미완료 항목의 미지원 사례 중 비활성 단일 삭제를 확대했다.
[현재 계약/실행 기록](DOODAD_DELETION.md)과 [ADR-0026](decisions/0026-disabled-doodad-deletion.md)을 따른다.
DD2 0/1과 일관된 THG2 flags만 허용하고 기존 TILE/geometry/귀속/잠금·context
검사를 유지한다. 실제 게임/외부 인수, 다중/겹침/복원 정보 부재는 여전히 미완료다.
검증: analyze 무이슈·전체 2586 통과/83 조건부 skip·별도 실제 MPQ/도메인 16개
통과·Windows Debug 빌드·native CTest 7/7. SDK 차이와 기존 미수정 테스트 3개의
포맷 차이, 실패 재현/수정 결과는 위 실행 기록을 따른다.

2026-10-19 후속: [ADR-0027](decisions/0027-atomic-batch-doodad-deletion.md)의
다중 삭제를 구현했다. 원래 문서에서 모든 요청을 검증하고 최종 섹션을 한 번
생성한다. 선택 recipe가 확인된 이웃끼리 실제 footprint가 겹치지 않으면 인접
선택도 허용한다. 혼합 선택/실제 겹침/미확인 이웃/복원 정보 부족과 게임·외부
인수는 계속 남는다. 범위/상한·시나리오/실행 결과는 [삭제 계약](DOODAD_DELETION.md)을 따른다.
analyze 무이슈·전체 2600 통과/86 조건부 skip·집중 155 통과(실제 MPQ 6개 포함),
Windows Debug 빌드·native CTest 7/7을 확인했다. 기존 포맷 3개와 SDK 차이는 유지된다.

2026-10-19 조회 후속: 최대 32종의 recipe를 전체 metadata 한 번 순회로 조회한다.
요청/페이지 출처·개수·순서를 검증하고 설치·맵·편집 이력 변경/종료에서 취소한다.
다종류 확인 창도 같은 API를 사용하며 누락/실패는 무변경 거부한다.
계획·요구사항·실행 결과와 측정 한계는 [삭제 계약](DOODAD_DELETION.md)에 남긴다.
analyze 무이슈·전체 2628 통과/86 조건부 skip·집중 515 통과/10 조건부 skip,
실제 MPQ 6/6·Windows Debug 빌드·native CTest 7/7. 기존 포맷 3개·SDK 차이와
실제 CASC 조회/게임·외부 에디터 인수는 미검증으로 유지한다.

2026-10-19 혼합 후속: [ADR-0028](decisions/0028-doodad-sprite-mixed-deletion.md)에
따라 선택 Sprite 최대 256개를 두다드와 함께 삭제한다. overlay는 별도 명시 확인하고
원본 THG2 인덱스 합집합을 한 번 제거한다. Unit/Location 혼합·실제 footprint
겹침·복원 정보 부족과 실제 게임/외부 에디터 인수는 계속 남는다.
계획·요구사항·자동 검증/미실행 범위는 [삭제 계약](DOODAD_DELETION.md)을 따른다.
analyze 무이슈·전체 2649 통과/89 조건부 skip·집중 181 통과(실제 MPQ 9개 포함),
Windows Debug 빌드·native CTest 7/7. 기존 포맷 3개와 SDK 차이는 유지된다.

2026-10-19 Unit 후속: [ADR-0029](decisions/0029-unit-mixed-doodad-deletion.md)의
유닛 최대 256개 혼합 삭제를 추가했다. 들어오는/나가는 관계를 검증하고 남는
peer은 정확한 원본 인덱스 집합을 확인한 뒤 관계 필드만 해제한다. 모든 삭제는
한 Undo다. Location 혼합·모호한 관계·지형 복원 부족·게임/외부 인수는 남는다.
시나리오·실행/실패 수정·최적화 판단은 [삭제 계약](DOODAD_DELETION.md)에 기록한다.
analyze 무이슈·전체 2673 통과/95 조건부 skip·집중 211 통과(실제 MPQ 15개 포함),
Windows Debug 빌드·native CTest 7/7. 기존 미수정 포맷 3개·SDK 차이는 유지된다.

2026-10-20 Location 후속: [ADR-0030](decisions/0030-reviewed-location-mixed-deletion.md)의
저장된 일반 TRIG/MBRF 미참조 Location을 최대 254개 혼합 삭제한다. Anywhere/
참조/미확인 트리거는 거부하고 명시 확인한 MRGN 슬롯만 비워 ID와 문자열을
보존한다. 외부 동적 참조·실제 게임/외부 에디터 인수는 별도다.
계획·요구사항·실행 결과/최적화 판단은 [삭제 계약](DOODAD_DELETION.md)을 따른다.
analyze 무이슈·전체 2703 통과/101 조건부 skip·최종 집중 259 통과(실제 MPQ 21개
포함), Windows Debug 빌드·native CTest 7/7. 기존 포맷 3개·SDK 차이는 유지된다.

2026-10-20 이웃 후속: [ADR-0031](decisions/0031-retained-doodad-neighbor-validation.md)의
완전한 단일 후보·동일 종류 이웃 검증을 단일/다중 삭제 창에 연결했다. 최대 256개
미선택 이웃은 상태/경계/현재 타일과 전체 비겹침 검증 후 보존하며 추가 삭제하지 않는다.
다른 종류/복수·누락 후보/실제 겹침·TILE 부족과 게임/외부 에디터 인수는 남는다.
요구사항·실행 결과·최적화 상한은 [삭제 계약](DOODAD_DELETION.md)을 따른다.
analyze 무이슈·전체 2725 통과/107 조건부 skip·집중 601 통과/10 조건부 skip
(실제 MPQ 27종 포함), Windows Debug 빌드·native CTest 7/7. 기존 미수정 포맷
3개와 SDK 기준 차이는 유지한다. 실제 카탈로그/게임 인수와 자동 검증을 구분한다.

2026-10-20 다른 종류 후속: [ADR-0032](decisions/0032-other-type-doodad-neighbors.md)에
따라 선택/가능한 이웃 최대 32종·256개 범위를 읽기 전용으로 수집하여 기존 metadata
한 번 조회에 포함한다. 상한 초과 시 선택 종류 전체로 복귀하며 실제 검증은 완화하지
않는다. 단일 후보인 다른 종류 이웃도 현재 지형/상태/전체 비겹침 검증 후 보존한다.
복수/누락 후보·실제 겹침·복원 부족과 게임/외부 인수는 남는다. 요구사항·명령·
실패 수정·결과/성능 한계는 [삭제 계약](DOODAD_DELETION.md)에 기록한다.
analyze 무이슈·전체 2749 통과/113 조건부 skip·집중 631 통과/10 조건부 skip,
최종 MPQ 33/33·Windows Debug 빌드·native CTest 7/7을 확인했다. 기존 미수정 포맷
3개·SDK 기준 차이와 실제 카탈로그/게임/외부 에디터 인수 대기는 유지한다.

2026-10-20 복수 후보 후속: [ADR-0033](decisions/0033-all-doodad-neighbor-candidates.md)의
최대 32종/256개 후보·256개 이웃·262,144셀 예산으로 전체 후보 geometry와 비겹침을
검증한다. 최소 한 후보는 현재 지형과 일치해야 하며 불일치 대안의 영역도 검사한다.
이웃의 실제 정의를 추측하거나 추가 삭제하지 않는다. 계획·요구사항·실행 결과와
최적화 상한은 [삭제 계약](DOODAD_DELETION.md)에 남긴다. 누락/불명확한 geometry,
실제 겹침·복원 부족 및 게임/외부 에디터 인수는 계속 남는다.
analyze 무이슈·전체 2778 통과/119 조건부 skip·집중 666 통과/10 조건부 skip,
최종 MPQ 39/39·Windows Debug 빌드·native CTest 7/7. 기존 미수정 포맷 3개·
SDK 기준 차이와 실제 카탈로그/게임/외부 에디터 인수 대기는 유지한다.

2026-10-20 준비 비용 후속: 두다드 삭제 계획 내부에서 원본 metadata/terrain/object
view와 TILE 사본을 한 번만 읽도록 변경했다. 장기 cache 없이 각 대상의 tileset,
geometry/전체 후보/overlay/복원 검사를 유지한다. 256x256 자체 제작 맵 32개 삭제의
로컬 JIT 중앙값은 31.165ms에서 4.045ms로 측정됐다. 앱 지연/RSS 보장은 아니며
측정 조건·요구사항·회귀·최종 게이트는 [삭제 계약](DOODAD_DELETION.md)에 기록한다.
analyze 무이슈·전체 2787 통과/119 조건부 skip·최종 MPQ 39/39·Windows Debug
빌드·native CTest 7/7. 최초 언어 설정 테스트 로딩 연결 종료는 단독 5/5와 전체
재실행 통과로 구분 기록했다. 기존 미수정 포맷 3개·SDK 기준 차이와 실제 게임/
외부 에디터 인수는 여전히 미완료다.

- [x] Tile·Doodad·Unit·Sprite 탭이 있는 카탈로그 선택 탭 구현
- [x] 분류·이름·숫자 ID 검색, 타일셋 필터, 최근 선택과 상세 미리보기 구현
- [x] 선택 결과의 커서 ghost, 스냅, 단일/연속 배치와 `Escape` 취소 구현
- [x] 레이어 잠금·맵 경계·미지원 자산·잘못된 카탈로그 항목 진단 연결
- [x] 합성 카탈로그 단위 테스트, 카탈로그 탭 위젯 테스트와 Save As 왕복 테스트
- [x] 대형 카탈로그 가상 스크롤·검색·썸네일 cache 계측·상한 및 사용자 실제 성능 확인
      (2026-09-23 사용자 직접 성능 확인 완료. 2026-09-25 Tile 보유 RGBA 16MiB 제한·최근 사용 우선 해제·화면 재진입 재요청 구현. Unit/Sprite는 고정 개수×16KiB 상한. metadata·일시 atlas·외부의 이전 상태 참조·GPU는 payload 예산 제외. 자동 반복/GPU 원시 수치는 미제공.)
      2026-09-18: 상세 선택 변경 시 이전 썸네일 잔류 수정. 탭/대화상자 공통 디코더, 빠른 전환·종료 자원 해제 회귀 추가.
      컨트롤러 종료 시 보유 썸네일·선택·스냅샷 참조 해제 및 늦은 콜백/응답 차단 검증 완료.
      2026-09-20: 무효화된 객체 카탈로그의 후속 atlas 요청·썸네일 복사/축소 차단과 설치 변경·종료 회귀 추가.
      Tile 카탈로그에도 후속 atlas 요청·썸네일 추출 차단 적용. 설치·맵·종료 회귀와 실제 타일 배치 확인.
      2026-09-22: 같은 Profile 빌드의 실행별 출력과 최소/중앙/최대 집계 도구 추가. 실패·환경 불일치 거부 테스트 완료. Windows 앱 제어 정책 차단으로 반복 실측은 대기.
      2026-09-23: 항목 검색 문자열·불변 상태별 필터 결과 재사용으로 화면 재빌드 시 중복 검색/할당 제거. 2,000개 목록·검색 변경·페이지 추가 회귀 완료. Profile 실측·전체 cache/GPU 상한은 남음.
      Tile 썸네일 추출의 중간 픽셀 복사 2회 제거. 최종 4KiB 독립·불변 버퍼 및 입력 변경 격리 회귀 완료.
      카탈로그 페이지 간 중복/역순·전체 개수 변경·조기 종료의 누적 차단과 재로딩 복구 구현. 네 종류 12개 회귀 완료. 정상 전체 cache 상한은 별도 남음.
- [x] 로컬 SC:R 설치에서 선택적 Tile·Doodad·Unit·Sprite 배치 스모크 검증
      2026-09-18: 네 종류의 실제 카탈로그→배치→바이트 정확 Undo/Redo 자동 검증 완료. Doodad는 MTXM·DD2·THG2 원자적 배치/거부 확인. 화면 조작·게임 실행은 미검증. [검증 기록](PLACEMENT_INSTALLATION_SMOKE.md)

구현 순서:

1. **카탈로그 계약과 포맷 조사**
   - Tile은 현재 tileset의 유효한 `MTXM` raw 값과 32×32 미리보기를 기본 키로
     사용한다. CV5 group/member, 지형 분류와 이름을 확인할 수 있으면 함께
     제공하되 구조가 불명확한 값을 임의로 이름 붙이지 않는다.
   - Unit은 `units.dat`, Sprite는 `sprites.dat` 기준 ID를 사용하고 검증된 로컬
     TBL 이름이 있을 때만 표시한다. 이름이 없거나 손상되면 `Unit #37`,
     `Sprite #130`처럼 종류와 숫자 ID를 항상 노출한다.
   - Doodad는 단순 `DD2 ` 레코드가 아니라 여러 `MTXM` 타일과 선택적인 overlay
     sprite가 함께 구성될 수 있다. 타일셋별 정의·폭·높이·중심점·소유자·enabled
     규칙을 확인해 하나의 배치 recipe로 모델링한다. recipe가 완전하지 않은
     항목은 배치 버튼을 비활성화하고 이유를 보여주며 바이트를 추측하지 않는다.
   - 조사 결과와 기본 레코드 값은
     [시각적 배치와 CHK 생성 규칙 조사](research/VISUAL_PLACEMENT_AND_CHK_RULES.md)와
     [ADR-0008](decisions/0008-validated-visual-placement-catalog.md)에 고정했다.
     기존 맵의 첫 레코드를 복제하는 현재 `ObjectPaletteController` 경로는
     호환 fallback으로 유지하되,
     전체 카탈로그의 기본값을 대신하는 근거로 사용하지 않는다.

2. **Application 경계와 로컬 자산 공급**
   - Domain/Application 모델은 `kind`, stable ID, tileset, 분류, 검증된 표시 이름,
     배치 가능 여부와 진단만 갖고 Flutter, 파일 시스템, CascLib에 의존하지 않는다.
   - Infrastructure는 기존 설치 검사 snapshot과 helper 프로세스 경계 뒤에서만
     카탈로그·썸네일을 읽는다. 요청은 종류·타일셋·페이지 범위를 제한하고 버전,
     원시 로그와 구조화된 실패를 기록한다.
   - Tile 썸네일은 기존 terrain atlas, Unit·Sprite 썸네일은 object atlas와 LRU를
     재사용한다. 화면에 보이는 항목과 주변 prefetch 범위만 비동기로 준비하며
     세대가 바뀐 이미지와 탭을 떠난 뒤 GPU 자원을 명시적으로 해제한다.
   - SC:R 원시 자산과 추출 이미지는 저장소 fixture나 배포물에 포함하지 않는다.
     자동 테스트는 자체 제작 DAT/TBL/GRP/CV5 계열 바이트와 가짜 gateway만 쓴다.

3. **선택 탭 UX**
   - 공용 `Place` 명령과 레이어별 명령으로 맵·EUD 탭 옆의 `Catalog` 작업 영역
     탭을 열고 `Tiles`, `Doodads`, `Units`, `Sprites` 종류를 제공한다. 탭은 왼쪽
     분류/필터, 가운데 가상화 썸네일 grid, 오른쪽 큰 미리보기·ID·크기·지원 상태로
     구성한다.
   - 검색은 표시 이름, 종류, `#숫자 ID`를 지원하고 현재 tileset과 호환되지 않는
     항목은 숨기지 않고 비활성 상태와 이유를 구분한다. 최근 선택은 로컬 UI 설정에
     저장하되 맵 문서, dirty 상태와 Undo 기록에는 포함하지 않는다.
   - 클릭은 상세 미리보기만 바꾸고 더블 클릭 또는 명시적 `Place` 버튼이 선택을
     확정한다. 탭을 떠나도 문서는 바뀌지 않으며, 확정 후에만 해당 레이어와
     배치 도구가 활성화된다. 키보드 탐색, Enter 확정, Escape 취소와 Windows
     100%/125%/150% 배율에서의 레이아웃을 지원한다.

4. **캔버스 배치와 무손실 편집**
   - 선택한 Tile은 기존 Brush/Rectangle 도구의 입력이 되고, Doodad·Unit·Sprite는
     실제 anchor와 footprint를 반영한 반투명 cursor ghost를 표시한다. 좌클릭은
     배치, 우클릭 또는 `Escape`는 취소하며 연속 배치와 1회 배치를 명확히 전환한다.
   - Unit·Sprite factory는 조사로 확정한 필드만 초기화한다. 좌표·owner·flags와
     예약 바이트를 각 CHK 폭으로 검증하고 현재 맵에 해당 섹션이 없을 때의 새 섹션
     삽입 위치도 무손실 정책에 맞춰 결정적으로 처리한다.
   - Doodad 한 번의 배치는 `DD2 ` metadata, footprint의 `MTXM`, 필요한 `THG2`
     overlay를 하나의 명령으로 적용한다. 경계 밖 footprint, 손상 recipe, 잠긴
     레이어나 중복/모호한 대상 섹션이면 전체를 거부한다. Undo/Redo도 세 섹션을
     함께 복원하며 중간 상태를 사용자 문서에 노출하지 않는다.
   - 다시 연 기존 Doodad의 `DD2 `에는 아래 지형이 없으므로, 유일하고 유효한
     `TILE`을 이용한 복원과 overlay 귀속 규칙을 상호 운용 테스트로 확정하기
     전에는 기존 Doodad의 복합 삭제에서 `MTXM`이나 같은 위치의 `THG2`를 추측해
     지우지 않는다. 같은 세션에서 새로 배치한 Doodad는 command의 before snapshot과
     record identity로 정확히 Undo/Redo한다.
   - 저장은 기존 검증형 Save As만 사용한다. 알 수 없는 섹션, 중복 섹션, 기존
     객체 순서·예약 바이트와 원시 문자열은 이 기능과 무관한 경우 그대로 보존한다.

테스트와 성능 기준:

- 자체 제작 카탈로그에서 정렬·분류·검색·숫자 fallback·타일셋 제한과 손상 항목
  격리를 단위 테스트한다.
- 카탈로그 탭 위젯 테스트는 빈/로딩/부분 실패/대량 목록, 종류 전환, 검색, 키보드,
  확대 배율, Place/Cancel과 stale 썸네일 폐기를 검증한다.
- 배치 통합 테스트는 각 종류를 현재 맵에 없던 ID로 추가하고 Undo/Redo, Save As,
  재열기까지 연결한다. Doodad는 footprint의 모든 `MTXM`과 overlay가 원자적으로
  왕복하고 관련 없는 CHK 바이트가 바뀌지 않는지 비교한다.
- 최소 2,000개 항목의 가상 grid에서 탭 첫 표시, 빠른 검색, 연속 스크롤과
  썸네일 cache 메모리를 debug/profile로 계측하고 측정 환경·상한을 별도 성능
  문서에 기록한다. 자동 상한은 첫 기준 측정 뒤 CI 변동 폭을 반영해 확정한다.
- 로컬 설치 스모크는 각 tileset에서 Tile/Doodad 하나와 Unit/Sprite 대표 항목을
  실제 이미지로 선택·배치하되 게임 자산이나 결과 맵을 저장소에 추가하지 않는다.

검증 메모:

- 2026-08-22 protocol 3/helper 0.5.0에 `listPlacementCatalog`의 Tile page를
  추가했다. helper는 현재 tileset의 `CV5` group/member 범위를 최대 256개씩
  열거하고 같은 `CV5`·`VX4EX`·`VR4`·`WPE` decoder로 해당 페이지를 실제
  렌더 가능한지 먼저 검증한다. Dart process adapter는 operation ID 취소,
  설치·버전·타일셋·offset/limit·연속 u16 ID·자산 크기를 교차 검증한다.
- `TilePlacementCatalogLoader`는 검증된 page만 기존 `renderTileAtlas`에 넘기고
  storage product/build와 helper/CascLib identity 및 전체 ID coverage가 같을 때만
  항목별 32×32 RGBA thumbnail을 공급한다. 자체 작성 native 자산, 가짜 process와
  application gateway 테스트가 페이지 끝·빈 페이지·손상 응답·timeout·취소·
  unsupported/mismatched atlas를 검증하며 게임 자산은 저장소에 포함하지 않는다.
- 로컬 SC:R build 13515에서 번들 helper로 8개 tileset 각각 Tile ID 0~3의
  카탈로그와 32×32 RGBA thumbnail을 실제 생성하는 선택적 스모크가 통과했다.
- `flutter analyze`, 단일 동시성 전체 `flutter test` 362개(환경 의존 7개 skip),
  native CTest와 `flutter build windows --debug`가 통과했다.
- 2026-08-22 protocol 3/helper 0.6.0은 `listPlacementCatalog`에 classic
  `units.dat` 228개와 `sprites.dat` 517개의 전체 ID page를 추가했다. 각 항목은
  기존 DAT/TBL/GRP frame 0 renderer를 먼저 통과하며, 실패 코드는 항목별
  `previewIssueCode`로 격리된다. Dart adapter는 종류별 고정 total, 연속 ID,
  object asset read count와 preview code를 검증한다.
- `ObjectPlacementCatalogLoader`는 preview 가능한 항목만 기존
  `renderObjectAtlas`에 다시 요청하고 storage/helper/CascLib identity와 전체
  coverage가 같을 때 가변 width/height·anchor·RGBA thumbnail을 채택한다.
  Unit·Sprite 기본 CHK factory는 다음 항목이므로 현재 항목은 실제 이미지가 있어도
  `SC_CATALOG_ITEM_PLACEMENT_FACTORY_PENDING`으로 배치 비활성 상태를 유지한다.
- 로컬 SC:R build 13515에서 Unit 228개와 pure Sprite 517개 전체 catalog page의
  DAT/TBL/GRP preview 검증이 통과했고, 대표 Unit 8개·Sprite 16개의 실제 RGBA
  thumbnail을 bundled gateway/loader 왕복으로 확인했다.
- `flutter analyze`, 단일 동시성 전체 `flutter test` 372개(환경 의존 8개 skip),
  native CTest, 로컬 bundled helper 스모크 5개와
  `flutter build windows --debug`가 통과했다.
- 2026-08-22 protocol 3/helper 0.7.0은 tileset별 CV5와
  `tileset\\<name>\\dddata.bin`을 strict-read해 Doodad를 `(tileset, DDData ID,
  CV5 start group)` 안정 키로 페이지화한다. 각 recipe는 1~16 타일 폭·높이,
  row-major sparse `MTXM`, DDData placibility group, footprint 시작점 기준
  `(width*16, height*16)` 중심 오프셋, enabled `DD2 ` 값과 optional pure
  Sprite/sprite-unit `THG2` 의미를 함께 가진다. 구조가 불완전한 항목은
  `SC_CASC_DOODAD_*` code로 개별 격리한다.
- 로컬 SC:R `s1` build 13515의 8개 tileset 전체 Doodad page를 검사했다.
  tileset별 194~1,217개, 총 6,730개 중 6,668개 recipe가 검증됐고 62개
  비표시/잘린 정의는 항목별로 격리됐다. 최대 256개 JSON page는 162,711 bytes로
  256 KiB process 상한 안이었다. 배치 command는 다음 항목이므로 정상 recipe도
  `SC_CATALOG_ITEM_DOODAD_COMMAND_PENDING`으로 아직 문서를 변경하지 않는다.
- `flutter analyze`, 단일 동시성 전체 `flutter test` 378개(환경 의존 9개 skip),
  native CTest 5/5, 로컬 bundled helper 스모크 6/6과
  `flutter build windows --debug`가 통과했다.
- 2026-09-07 Unit·Sprite 기본 레코드 factory의 도메인 계층을 구현했다.
  `UnitPlacementCapability`는 `units.dat`에서 파생한 boolean만 갖는 스냅샷이고,
  `UnitPlacementFactory`와 `SpritePlacementFactory`는 고정 commit의 Chkdraft
  선택 기본값대로 36-byte `UNIT`과 10-byte `THG2` 바이트를 합성한다. flag 비트
  정의는 `ChkUnitPlacement`의 상수로 고정했고 근거는
  [조사 문서](research/VISUAL_PLACEMENT_AND_CHK_RULES.md) 3.2·3.3의 구현 확인
  항목에 기록했다. relation이 필요한 Unit과 sprite-unit은 바이트를 만들지 않고
  안정적인 거절 코드를 돌려준다.
- 위 factory는 아직 사용되지 않는다. capability를 공급할 helper protocol과,
  합성 레코드를 문서에 삽입하는 배치 명령이 남아 있어 체크박스는 열어 둔다.
  남은 작업은 (1) helper의 unit capability 페이지와 항목별 격리 코드,
  (2) `UNIT`/`THG2` 섹션이 없거나 중복일 때의 결정적 삽입·거부 규칙과
  class ID 할당, (3) 단일 Undo entry로 적용하는 배치 command다.
- 검증은 Linux 컨테이너에서 Flutter 3.44.8로 실행한 도메인 범위
  `dart format`·`flutter analyze`·`flutter test` 88개까지다. Windows 전체
  `flutter test`, native CTest, `flutter build windows --debug`와 실제 설치
  스모크는 실행하지 못했다.
- 2026-09-07 배치 명령 경로를 구현했다. `RawChkDocument.appendSection`과
  `removeTrailingSections`, `ChkObjectSectionEditor`의 합성 레코드 append와
  빈 섹션 생성, `DoodadPlacementFactory`의 `DD2 `·`MTXM`·optional `THG2`
  계획, `ObjectEditingController.placeCatalogUnit`/`placeCatalogPureSprite`/
  `placeCatalogDoodad`가 들어갔다. Doodad 배치는 세 섹션을 하나의
  `_ObjectEditCommand`로 적용해 Undo/Redo 한 항목으로 되돌리고, 어느 조건이든
  실패하면 아무 섹션도 바꾸지 않는다.
- 섹션 규칙을 확정했다. 같은 이름의 섹션이 둘 이상이거나 하나인데 typed view로
  해석되지 않으면 거부하고, 없으면 문서 맨 끝에 새 섹션을 추가한다. class ID는
  모든 `UNIT` 섹션의 최대값 + 1이다. 근거와 규칙은
  [파일 포맷과 무손실 정책](FILE_FORMATS.md)의 "섹션 추가 규칙"과
  [조사 문서](research/VISUAL_PLACEMENT_AND_CHK_RULES.md) 3.4·4절에 있다.
- 진단 연결은 배치 경로까지 마쳤다. 레이어 잠금, 맵 경계, `DIM `/`ERA`/`MTXM`
  부재·중복, tileset 불일치, DDData placibility 불일치, class ID 고갈을 각각
  `OBJECT_PLACEMENT_*` 코드로 거부하고 도메인 거절 코드(`CHK_PLACEMENT_*`)는
  그대로 통과시킨다. 카탈로그 항목의 `availability`를 placeable로 바꾸는 것은
  helper capability가 도착한 뒤의 작업이다.
- 검증: Linux 컨테이너 Flutter 3.44.8에서 `dart format`,
  `flutter analyze`(무이슈), `flutter test` 141개 통과. 새 테스트는 도메인
  factory·append 규칙, `ObjectEditingController` 배치 14개, Save As 왕복
  통합 1개다. 왕복 테스트는 `UNIT`·`THG2`가 없는 맵에 Unit·Sprite·Doodad를
  배치하고 저장한 뒤, 알 수 없는 `XTRA` 섹션과 기존 `DD2 ` 바이트가 그대로인
  것과 새 섹션이 맨 끝에 붙는 것을 확인한다.
- 남은 M6.2 작업: (1) helper protocol의 unit capability 페이지, (2) 카탈로그
  항목 availability 전환, (3) Tile·Doodad·Unit·Sprite 탭 선택 팝업과 검색·필터·
  최근 선택·상세 미리보기, (4) 커서 ghost·스냅·연속 배치·`Escape` 취소,
  (5) 팝업 위젯 테스트, (6) 대형 카탈로그 가상 스크롤·썸네일 cache 성능 계측,
  (7) 실제 SC:R 설치 스모크. 체크박스는 Windows 게이트와 위 UI 작업이 끝난 뒤
  닫는다.
- 2026-09-07 카탈로그 배치 팝업을 붙였다. `PlacementCatalogController`가 설치
  경로와 열린 맵의 `ERA` 타일셋으로 종류별 페이지를 불러오고, 검색·최근 선택·
  owner·연속 배치와 확정된 선택을 갖는다. `PlacementCatalogDialog`는
  `Tiles`/`Doodads`/`Units`/`Sprites` 탭, 가상화 grid, 상세 미리보기와
  `Place`/`Cancel`을 제공한다. Object Palette 헤더의 `+` 버튼이 팝업을 연다.
- 확정된 Tile은 `TerrainEditingController.selectCatalogTile`로 브러시 값이
  되고, Doodad·Sprite는 캔버스 클릭에서 배치 명령으로 이어진다. Doodad는 클릭한
  타일을 footprint 중심으로 삼는다. `Escape`는 팔레트 배치와 카탈로그 선택을
  함께 취소한다.
- 카탈로그 항목 availability를 실제 구현 상태에 맞췄다. Tile은 항상, Doodad는
  검증된 recipe가 있을 때, pure Sprite는 미리보기가 있을 때 배치 가능하다.
  Unit은 `SC_CATALOG_ITEM_UNIT_CAPABILITY_PENDING` 사유로 계속 비활성이며,
  helper가 `units.dat` capability를 제공해야 열린다.
- bootstrap이 `ProcessStarCraftPlacementCatalogGateway.bundled()`와 기존 tile·
  object atlas gateway를 공유해 배치 카탈로그를 연결한다. 설치 경로는
  StarCraft 데이터 설정 컨트롤러의 상태를 구독해 갱신한다.
- 검증: Linux 컨테이너 Flutter 3.44.8에서 `dart format`, `flutter analyze`
  (무이슈), `flutter test` 190개 통과. 새 테스트는 `PlacementCatalogController`
  10개와 팝업 위젯 6개다.
- 여전히 남은 것: helper의 unit capability protocol, 커서 ghost와 스냅 표시,
  사용자가 끌어서 조절하는 팝업 크기, 분류 트리 필터, 대형 카탈로그 성능 계측,
  실제 SC:R 설치 스모크, Windows 게이트 실행.
- 2026-09-07 helper 0.8.0이 `units.dat` capability를 공급한다. 기존 객체 자산
  경로가 이미 읽는 `arr\units.dat`에서 `shieldEnable`(offset 2472)과
  `flags`(offset 7032)를 읽어 파생 boolean만 JSON으로 내보내고, Dart adapter가
  이를 `UnitPlacementCapability`로 검증한다. 근거 오프셋과 flag 비트는
  [조사 문서](research/VISUAL_PLACEMENT_AND_CHK_RULES.md) 3.2에 기록했다.
- Unit 카탈로그 항목의 availability가 capability에 따라 결정된다. capability를
  읽지 못하면 `SC_CATALOG_ITEM_UNIT_CAPABILITY_UNAVAILABLE`, addon과 Nydus
  Canal처럼 관계가 필요하면 `SC_CATALOG_ITEM_UNIT_RELATION_REQUIRED`로
  비활성이고, 그 밖의 Unit은 팝업에서 배치할 수 있다.
- 팝업에 오른쪽 아래 크기 조절 손잡이와 분류 필터를 추가했다. 분류는 로컬
  데이터가 검증된 `categoryPath`를 줄 때만 나타난다.
- 캔버스가 확정된 선택의 footprint ghost를 타일에 스냅해 그린다. Doodad는
  recipe 크기, Unit과 Sprite는 한 타일이며 맵 밖이면 색이 바뀐다.
- `test/performance/placement_catalog_performance_test.dart`가 2,000개 카탈로그
  페이지에서 첫 표시·검색·연속 스크롤·페이지 추가를 계측하고 가상화와 페이징을
  구조적으로 검증한다. 이 테스트가 grid build 중 `setState`가 호출되던 실제
  결함을 찾아냈고, 다음 페이지 요청을 프레임 뒤로 미뤄 고쳤다. 측정 기록은
  [배치 카탈로그 팝업 성능](performance/PLACEMENT_CATALOG_POPUP.md)에 있다.
- 검증: Linux 컨테이너 Flutter 3.44.8에서 `dart format`, `flutter analyze`
  (무이슈), `flutter test` 192개 통과. C++ capability 로직과 native 테스트가
  쓰는 단언은 g++ `-Wall -Wextra`로 따로 컴파일해 실행 확인했지만, helper 전체
  빌드와 CTest는 Windows에서만 가능하다.
- 남은 것: Windows 게이트(`flutter test`, native CTest,
  `flutter build windows --debug`), 실제 SC:R 설치에서의 배치 스모크와 성능
  기준선 기록, sprite-unit 배치, 기존 Doodad의 복합 삭제.
- 2026-09-07 사용자 요청으로 카탈로그를 모달 팝업에서 작업 영역 탭으로 바꿨다.
  `_WorkspaceView`에 `catalog`를 더해 맵·EUD 탭 옆에 `Catalog` 탭을 놓고,
  `PlacementCatalogDialog`를 `PlacementCatalogPane`으로 대체했다. 확정과
  `Back to map`은 맵 탭으로 돌아가며, 탭을 다시 열면 이미 불러온 페이지를
  재사용한다. 모달이 아니므로 크기 조절 손잡이는 없앴다.
- 탭 전환 시 pane의 첫 로딩이 build 중 `setState`를 부르던 문제를 프레임 뒤로
  미뤄 고쳤다. 팝업의 페이지 추가 로딩에서 고친 것과 같은 종류다.
- 검증: `dart format`, `flutter analyze`(무이슈), `flutter test` 193개 통과.
  새 셸 위젯 테스트가 탭 존재, 탭 전환, `Back to map` 복귀를 확인한다.
- 2026-09-07 위 작업이 끝난 항목의 체크박스를 닫았다. 닫은 항목은 코드, 자동
  테스트, 문서가 모두 있고 Linux 컨테이너에서 `dart format`·`flutter analyze`·
  `flutter test`를 통과한 것들이다. **Windows 게이트(전체 `flutter test`, native
  CTest, `flutter build windows --debug`)와 실제 SC:R 설치 스모크는 아직
  실행하지 못했으므로, 그 두 가지가 남았다는 사실은 아래 열린 항목과 이
  메모로 남긴다.**
- 열어 둔 세 항목의 이유:
  - Doodad 원자적 배치/삭제/Undo — 배치와 Undo/Redo는 하나의 명령으로 동작
    하지만, 다시 연 기존 Doodad의 아래 지형·overlay 귀속 규칙을 상호 운용
    테스트로 확정하기 전에는 복합 삭제를 구현하지 않는다.
  - 성능 계측 — 하네스와 가상화·페이징 구조 판정은 있으나 Windows profile
    기준선과 썸네일 cache 메모리·GPU 해제 측정이 없다.
  - 실제 설치 스모크 — Windows에서만 실행 가능하다.
- 문서 표기를 구현에 맞췄다. 모달 팝업이 작업 영역 탭이 되면서 "크기 조절
  가능한 팝업"은 "카탈로그 선택 탭"이 됐고, 사용자가 끌어 조절하던 손잡이는
  탭에서는 의미가 없어 사라졌다. 단계 제목과 UX 절의 표현도 함께 고쳤다.

- 2026-09-08 Windows 통합 검토: helper의 함수 범위 `sc` 별칭을 공통 범위에
  선언해 C2653 빌드 오류를 수정했다. Windows 가짜 helper와 기대값을 0.8.0
  capability 계약 및 Doodad 배치 가능 상태에 맞췄다. 맵 재열기·설치 경로 변경은
  카탈로그와 배치 선택을 초기화하며, 이전 요청 및 종료 뒤 응답을 무시한다.
  동일 경로 재열기·설치 변경·종료 중 응답 회귀 테스트를 추가했다.
  Windows Flutter 3.47.2 / Dart 3.13.2에서 analyze, 전체 테스트 456개
  (환경 의존 9개 skip), Debug 빌드, native CTest 5/5 통과. 기준 SDK 3.44.8,
  실제 SC:R 배치·게임 실행과 Windows profile 성능은 이번에 검증하지 않았다.
  포맷 검사는 기존 infrastructure 테스트 4개에서 차이가 남았다.
  기존 Doodad 복합 삭제와 실제 설치·성능 검증이 남아 M6.2 전체 완료는 아니다.

완료 조건:

- 사용자가 숫자 ID를 직접 입력하지 않고 실제 이미지 카탈로그 탭에서 네 종류를
  찾고 선택해 캔버스에 배치할 수 있다.
- 현재 맵에 없던 Unit·Sprite도 검증된 기본 레코드로 생성되고 다시 열 수 있다.
- Doodad의 지형과 overlay가 올바른 위치에 함께 표시되며 Undo/Redo와 Save As에서
  부분 적용이 발생하지 않는다.
- 자산 누락·손상·미지원 항목은 탭 전체를 막지 않고 해당 항목만 비활성화한다.
- 탭을 열거나 항목을 둘러보는 행위만으로 문서가 dirty 상태가 되지 않는다.
- 가상화·검색·cache가 문서화된 성능 상한을 통과하고 실제 설치 스모크 증거가 있다.

## M6.3. 맵·플레이어·게임 설정

목표: 배치된 객체의 속성과 구분되는 맵 전체 설정을 편집한다. FR-206~FR-210을
담당하며, 설정별 데이터 모델 → Application 명령 → UI → 저장 왕복 순으로 진행한다.

- [ ] 버전별 설정 섹션 선택·기본값/사용자 값·누락/중복 처리 규칙과 합성 픽스처 확정
- [x] 맵 제목·설명 편집과 공유 문자열을 보존하는 이름 변경 구현
- [x] 플레이어 슬롯 종류·종족·색상과 시작 위치 참조 진단 구현
- [x] 세력 배정·이름·동맹·공동 승리·시작 위치 관련 옵션 편집 구현
- [x] 유닛 종류별 이름·최대 체력/실드·방어력·생산 비용/시간·무기 기본/추가 피해량과 기본값 복원 구현
- [x] 검증된 로컬 유닛–무기 연결을 제공하고 공유 무기 변경의 영향받는 유닛 목록 표시
- [x] 플레이어별 유닛 생산 허용과 기본값 상속 편집 구현
- [x] 업그레이드 비용/시간 및 증가량, 플레이어별 시작/최대 레벨과 기본값 편집 구현
- [x] 테크 비용/연구 시간/에너지, 플레이어별 허용·연구 완료와 기본값 편집 구현
- [x] 유닛·무기·생산 허용·업그레이드·테크 검색 및 ID 범위 초안 복사·취소·검증·Undo/Redo 구현
- [x] Map Settings 통합 탭, Players/Forces 공통 선택·플레이어 범위 및 Inspector 안내 구현
- [x] 설정별 golden bytes·미편집 값 보존 증거 정리와 실제 MPQ Save As/재열기 검증
- [x] 첫 공중 유닛 수치 비교 맵 생성·바이트/MPQ 검증과 수동 확인 안내 준비
- [x] 첫 공중 수치 비교 맵 실제 게임 확인 — 사용자 테스트 완료 보고
- [x] 무기·시작 업그레이드·클로킹 비교 맵 생성과 자동 검증·확인 안내 준비
- [ ] 무기·업그레이드·클로킹 실제 게임 확인과 생산·연구·플레이어/세력 나머지 사례 검증

검증 메모:

- 2026-09-09 [유닛 생산 허용](UNIT_AVAILABILITY.md)을 구현했다. 단일 PUNI의
  유닛 228개에 대해 맵 기본값·플레이어 1~8의 허용/상속을 편집하고 9~12는
  읽기 전용으로 보존한다. 상속 전환은 저장된 개별 값을 지우지 않는다.
  초안·Apply/Cancel·Undo/Redo, 잘못된 구조/값 거부, golden bytes와
  Save As/재열기 왕복을 검증했다. analyze와 Windows debug 빌드·시작은 통과했다.
  전체 테스트는 재실행에서 494개 통과·9개 선택 스모크 건너뜀이다.
  첫 실행은 기존 타일 테스트 로딩 중 Dart VM 내부 UTF8 오류로 종료됐다.
  저장소 전체 format 게이트는 기존 infrastructure 테스트 4개 때문에 실패하며
  이번 변경 파일의 포맷은 통과했다. 검증 SDK는 Flutter 3.47.2/Dart 3.13.2로,
  기준 3.44.8/3.12 및 실제 SC:R 생산 동작은 미검증이다.

완료 조건:

- 특정 유닛 하나의 체력 비율 변경과 같은 종류 전체의 최대 체력 변경이 별도 UI로 제공된다.
- 기본값 사용 여부와 사용자 설정을 구분하며 비활성 사용자 값도 임의 삭제하지 않는다.
- 공유 무기/문자열 변경의 영향 범위를 표시하고 잘못된 참조·레벨·비율 입력을 거부한다.
- legacy/확장 섹션이 함께 있을 때 어느 쪽을 편집하는지 검증하며 추측해 동기화하지 않는다.
- 설정만 바꾼 맵을 다시 열어 값과 다른 섹션 바이트가 보존됨을 확인한다.

### 맵 제목·설명 구현 확인 (2026-09-08)

- File → Map Information에서 제목·설명을 입력하고 Apply/Cancel한다. 적용은
  기존 객체·로케이션 편집 명령 기록을 공유하므로 공유 문자열 변경을 순서대로
  Undo/Redo하며, 창에서 실제 명령 이름을 표시한다. 지형까지 포함하는 문서 공통
  기록 통합도 M6.4에서 완료했다(2026-09-29).
- SPRP 참조 변경과 새 문자열 추가를 한 명령으로 적용한다. 변경 없는 값은 기존
  ID를 유지하고 빈 값은 0 참조로 바꾼다. 기존 공유 문자열과 미참조 tail 및
  다른 섹션은 보존한다. 오래된 문서 스냅샷의 적용은 거부한다.
- 지원 범위는 단일 정상 SPRP와 안전한 STR 또는 STRx 하나다. 중복·손상·잘못된
  참조·기존 UTF-8 해석 실패는 편집을 차단한다. NUL과 새 ID의 u16 상한 초과도
  문서를 바꾸기 전에 거부한다. 레거시 비 UTF-8 편집과 게임 표시 한계의 실측은
  후속 인코딩·실제 게임 검증에 남긴다.
- Windows Flutter 3.47.2 / Dart 3.13.2에서 analyze, 전체 테스트 461개
  (환경 의존 9개 skip), Windows Debug 빌드를 통과했다. 이후 추가한 u16 상한을
  포함한 도메인 테스트 5개도 통과했다. 실제 게임 적용과 기준 SDK 3.44.8은
  이번에 실행하지 않았으며, 전체 포맷 검사에는 기존 infrastructure 테스트
  4개의 차이가 남는다.
- Save As 통합 테스트는 실제 아카이브 gateway 대신 가짜 gateway를 사용한다.
  원본 바이트 보존과 출력 CHK 재열기를 검증했으며 실제 게임 표시는 검증하지 않았다.

### 플레이어 설정 구현 확인 (2026-09-09)

- File → Player Settings에서 플레이어 1~8의 슬롯·종족·기본 색상을 여러 슬롯에
  걸쳐 입력하고 한 명령으로 Apply한다. Cancel, 공유 Undo/Redo, Save As와
  오래된 문서 스냅샷 거부를 지원한다. [상세 지원 범위](PLAYER_SETTINGS.md).
- OWNR/SIDE/COLR의 변경한 바이트만 수정한다. 누락·중복·크기 오류는 해당 그룹을
  차단하고 비표준 기존 값과 예약 플레이어 9~12를 보존한다. CRGB가 있는 맵은
  색상 편집을 차단한다. 캔버스 색상 미리보기는 아직 소유자별 기본 색상을 쓴다.
- 시작 위치의 누락·중복·비활성 슬롯·잘못된 소유자를 비차단 경고로 표시한다.
  열기·편집·Undo/Redo·저장 재검증 시 갱신하며 자동 배치나 삭제는 하지 않는다.
- Flutter 3.47.2 / Dart 3.13.2에서 analyze, 전체 테스트 467개(환경 의존 9개
  skip), Windows Debug 빌드와 시작 스모크를 통과했다. 필수 포맷 검사는 기존
  infrastructure 테스트 4개 차이로 실패하며 이번 변경 파일은 포맷을 맞췄다.
  기준 SDK 3.44.8과 실제 SC:R 실행은 미검증이다. 저장 왕복은 합성 CHK와
  가짜 아카이브 gateway로 검증했으므로 게임 상호 운용 검증을 대신하지 않는다.

### 세력 설정 구현 확인 (2026-09-09)

- File → Force Settings에서 플레이어 1~8의 세력 배정과 세력 1~4의 이름,
  동맹·공동 승리·시야 공유·시작 위치 무작위화를 한 명령에 적용한다.
  Cancel, 공유 Undo/Redo, 오래된 스냅샷 거부와 Save As를 지원한다.
- 단일 20바이트 FORC에서 선택 필드만 수정하고 예약 비트·비표준 기존 배정을
  보존한다. 이름은 새 문자열 참조로 분리하여 공유 원문과 tail을 보존한다.
  이름 오류는 배정·옵션을 막지 않는다. [상세 범위](FORCE_SETTINGS.md).
- Flutter 3.47.2 / Dart 3.13.2에서 analyze, 전체 테스트 473개(환경 의존 9개
  skip), Windows Debug 빌드와 시작 스모크를 통과했다. 필수 포맷 게이트는
  기존 infrastructure 테스트 4개의 차이로 실패한다. 이번 변경은 포맷을 맞췄다.
- 기준 SDK 3.44.8과 실제 SC:R 로비·게임 실행은 이번에 검증하지 않았다.
  합성 CHK 및 가짜 gateway의 저장 왕복이므로 실제 게임의 동맹·시야·공동 승리와
  레거시 인코딩 검증은 남는다. 짧은 FORC의 확장·정규화는 지원하지 않는다.

### 유닛 기본 설정 구현 확인 (2026-09-09)

- File → Unit Settings에서 유닛 종류 0~227의 이름·최대 체력/실드·방어력·
  생산 비용/시간과 무기 ID별 기본/추가 피해량을 편집한다. 선택 간 입력 유지,
  일괄 Apply, Cancel, 공유 Undo/Redo, 기본값 복원과 Save As를 지원한다.
- 체력은 1/256 HP 정밀도를 보존하며 표현할 수 없는 소수를 거부한다. 기본값
  복원은 저장된 사용자 수치를 지우지 않는다. 버전별 UNIS/UNIx를 선택하고
  반대쪽 섹션·공유 이름 원문·원시 tail·미편집 값을 보존한다.
- 유닛–무기 연결이 현재 helper 계약에 없어 영향받는 유닛 목록은 제공하지
  못한다. 화면에 제한을 명시하고 별도 후속 체크박스를 추가했다. 게임 기본
  수치 표시와 실제 적용 검증도 남는다. [상세 지원 범위](UNIT_SETTINGS.md).
- Flutter 3.47.2 / Dart 3.13.2에서 analyze, 전체 테스트 483개(환경 의존 9개
  skip), Windows Debug 빌드와 시작 스모크를 통과했다. 기존 infrastructure
  테스트 4개 포맷 차이로 전체 포맷 게이트는 실패하며 이번 파일은 포맷을 맞췄다.
  기준 SDK 3.44.8과 실제 SC:R 실행은 미검증이다. 저장 왕복은 합성 CHK와 가짜
  아카이브 gateway로 검증했으므로 게임 상호 운용 검증을 대신하지 않는다.

### 로컬 유닛–무기 참조 목록 확인 (2026-09-09)

- Unit Settings에서 선택 무기의 직접 지상·공중 참조와 서브유닛 경로의 유닛 ID를
  구분해 표시한다. 중복·순환 참조를 처리하고, 불완전한 목록은 빈 목록으로
  표시하지 않는다. 설치·맵 변경과 종료 뒤 응답을 취소·폐기한다.
- 기존 catalog port에 unitMetadataOnly 요청과 응답 확인을 추가했다. helper는
  units.dat 하나만 읽고 검증된 ID를 반환하며 일반 배치 동작은 유지한다.
  [계약·범위·검증](UNIT_WEAPON_REFERENCES.md). 앞선 기본 설정 메모의 연결 목록
  미지원 제한은 이번에 해소했다. 주문·별도 생성 유닛·EUD 런타임 관계는 제외한다.
- Flutter 3.47.2 / Dart 3.13.2에서 analyze, 전체 테스트 489개(환경 의존 9개
  skip), Windows Debug 빌드·앱 시작, native CTest 5/5를 통과했다.
- 실제 SC:R s1 build 13515에서 한 파일 19876바이트, 228/228개 유닛 참조를
  확인했다. 실제 전투·EUD 동작 및 기준 SDK 3.44.8은 이번에 검증하지 않았다.
  포맷 게이트에는 기존 infrastructure 테스트 4개의 차이가 남아 있다.

### 업그레이드 설정 구현 확인 (2026-09-09)

- [업그레이드 설정](UPGRADE_SETTINGS.md)의 비용·시간·증가량 및 맵/플레이어별
  시작·최대 레벨·상속을 구현했다. UPGS/UPGx와 UPGR/PUPx를 버전별로 선택하고
  비용/레벨 그룹의 누락·중복·크기를 독립 검증한다. UPGx 예약 바이트 위치는
  오프셋 61이며 기존 조사 초안의 “끝 바이트” 설명을 바로잡았다.
- 기본값 전환 시 사용자 값을 보존한다. 초안·Apply/Cancel·공유 Undo/Redo,
  시작/최대 관계, 원시 값·반대 섹션 보존, golden bytes와 Save As/재열기를 검증했다.
- flutter analyze, 변경 파일 format, Windows debug 빌드·시작을 통과했다.
  전체 테스트는 501개 통과·9개 선택 스모크 건너뜀이다.
  전체 format 게이트는 기존 infrastructure 테스트 4개의 포맷 때문에 실패한다.
- 검증 SDK는 Flutter 3.47.2/Dart 3.13.2이며 기준 3.44.8/3.12는 미검증이다.
  실제 SC:R 적용과 업그레이드별 게임 레벨 상한은 후속 게임 검증에 남아 있다.
  다음 구현은 테크 비용·연구 시간·에너지와 플레이어별 허용·연구 완료·기본값이다.

### 테크 설정 구현 확인 (2026-09-09)

- [테크 설정](TECH_SETTINGS.md)의 비용·연구 시간·에너지, 맵/플레이어별
  허용·연구 완료·기본값 상속을 구현했다. TECS/TECx와 PTEC/PTEx를 버전별로
  선택하며 비용/상태 그룹의 누락·중복·크기를 독립 검증한다.
- 허용과 연구 완료를 독립 플래그로 다루고 기본값 전환 시 사용자 값을 보존한다.
  초안·Apply/Cancel·공유 Undo/Redo, 원시 값·반대 섹션 보존,
  원본/확장 golden bytes와 Save As/재열기 왕복을 검증했다.
- flutter analyze, 변경 파일 format, Windows debug 빌드·시작을 통과했다.
  전체 테스트는 508개 통과·9개 선택 스모크 건너뜀이다.
  전체 format 게이트는 기존 infrastructure 테스트 4개의 포맷 때문에 실패한다.
- 검증 SDK는 Flutter 3.47.2/Dart 3.13.2이며 기준 3.44.8/3.12는 미검증이다.
  실제 SC:R 연구·사용 동작과 개별 테크의 유효 수치 상한은 후속 검증에 남긴다.
  다음 구현은 설정 탭의 검색·선택 범위 적용과 공통 편집 UX·Inspector 구분이다.

### 설정 검색·ID 범위 적용 확인 (2026-09-10)

- [공통 설정 검색·ID 범위 복사](SETTINGS_EDITING_UX.md)를 유닛·무기·생산 허용·
  업그레이드·테크에 연결했다. 검색은 현재 선택·쓰기 범위를 자동 변경하지 않는다.
  유닛 사용자 이름/초안 검색을 지원하며 #ID는 정확한 ID를 찾는다.
- 현재 ID에서 수정한 필드만 명시한 대상 ID의 초안에 복사한다. 비용과 현재
  플레이어/맵 범위를 안내하고 다른 플레이어의 초안은 복사하지 않는다.
  실제 Apply는 기존 도메인 검증과 단일 Undo/Redo 명령을 사용한다.
- 범위 오류·중복 제거·검색의 선택 보존, 다섯 선택 영역의 섹션 바이트 보존,
  취소·Undo/Redo, 플레이어 범위 격리, 대상 레벨 오류의 원자적 거부를 검증했다.
  전체 테스트 518개 통과·9개 선택 스모크 건너뜀, analyze와 Windows debug
  빌드·시작을 통과했다. 기존 infrastructure 테스트 4개의 전체 format 차이는 남아 있다.
- 검증 SDK는 Flutter 3.47.2/Dart 3.13.2이며 기준 3.44.8/3.12와 실제 SC:R 적용은
  미검증이다. 기존 공통 UX 항목을 이번 ID 범위 구현과 후속 통합 작업으로 나눴다.
  다음은 Map Settings 통합 탭, Players/Forces 공통 선택·플레이어 범위 및 Inspector 안내다.

### 통합 설정 탭·플레이어 범위 확인 (2026-09-10)

- [Map Settings](MAP_SETTINGS_UI.md)에 7개 설정 탭을 통합했다. 탭 전환은 초안을
  유지하고 현재 탭만 Apply한다. 다른 탭의 적용/Undo로 오래된 초안은 재읽기 전
  적용을 차단하며, 미적용 초안이 남은 창을 닫을 때 폐기 여부를 확인한다.
- Players/Forces와 생산 허용·업그레이드·테크의 플레이어 선택에 검색과 1부터
  시작하는 범위 복사를 연결했다. 현재 선택에서 수정한 필드만 복사하고 예약
  플레이어와 맵 기본값을 복사 대상으로 허용하지 않는다. Inspector에 배치 객체와
  맵 전체 설정의 차이를 안내한다.
- 7개 신규 위젯 테스트로 범위별 바이트 보존·Undo/Redo, 탭 초안·충돌·닫기와
  900×700 레이아웃을 확인했다. analyze, Windows debug 빌드와 시작 스모크 통과.
  전체 테스트 525개 통과·9개 선택 스모크 건너뜀이다.
- 전체 format 게이트는 기존 infrastructure 테스트 4개의 포맷 차이로 실패하며
  이번 변경 파일의 포맷은 통과했다. Flutter 3.47.2/Dart 3.13.2로 검증했고
  기준 3.44.8/3.12 및 실제 SC:R 적용은 미검증이다.
- 다음 작업은 설정별 golden bytes·미편집 값 보존·Save As/재열기 증거를 정리하고
  실제 SC:R 적용을 검증하는 항목이다. M6.3의 게임 검증은 완료로 표시하지 않는다.

### 실제 아카이브 설정 왕복 확인 (2026-09-10)

- [설정 검증 기록](SETTINGS_VERIFICATION.md)에 설정별 golden bytes와 보존 테스트,
  실제 MPQ 저장 실행 방법 및 게임 검증 대조 항목을 정리했다.
- 기존 통합 편집 시나리오를 실제 MPQ helper·로컬 fingerprint·검증형 Save As에도
  실행한다. 한글/공백 경로, 원본 MPQ 전체 바이트, 재열린 CHK 전체 바이트 및
  설정별 예상 payload·미편집 데이터 보존을 확인했다. 집중 통합 테스트 3개 통과.
- 정적 분석과 변경 파일 포맷 통과. 전체 테스트 527개 통과·8개 선택 스모크 건너뜀.
  전체 포맷은 기존 infrastructure 테스트 4개의 차이가 남는다.
  Flutter 3.47.2/Dart 3.13.2 사용, 기준 SDK 3.44.8/3.12는 미검증이다.
- 실제 게임 화면 관찰 도구가 없어 SC:R 동작 확인은 미실행이다. 합성 저장 fixture는
  플레이 가능한 게임 검증 맵이 아니다. 다음 작업은 자체 제작 게임 시나리오 준비와
  실제 SC:R 설정 적용 검증이며, M6.3 전체 완료로 표시하지 않는다.

### 설정 작업 탭과 유닛명 표시 (2026-09-13)

- 사용자 요청으로 맵·Catalog 옆에 Map Settings 작업 탭을 추가했다. File 메뉴의
  통합 설정도 같은 탭을 선택한다. 설정에서는 좌우 객체 패널을 숨겨 공간을 확보한다.
- 작업 탭 전환 시 초안·선택·검색을 유지하며 Apply/Undo/Redo 후에도 설정 화면을
  유지한다. Close는 초안 폐기 확인 후 설정 상태를 초기화하고 맵으로 돌아간다.
- Units 목록은 사용자 이름 초안·맵 사용자 이름을 우선하고 없으면 기본 영문명과
  ID를 표시한다. 228개 ID를 BWAPI 공식 목록과 대조했으며 이름 검색을 검증했다.
  게임 언어별 번역을 불러오거나 기본 이름을 CHK에 쓰는 변경은 아니다.
- 후속 사용자 요청으로 생산 허용·무기·업그레이드·테크 선택과 무기 영향 유닛에도
  기본 이름을 표시한다. 이름 없는 슬롯은 ID를 유지하며 이름/#ID 검색을 검증한다.
- 전체 테스트 527개 통과·10개 선택 스모크 건너뜀, analyze와 Windows debug 빌드·시작 통과.
  변경 파일 포맷은 통과하며 전체 포맷은 기존 테스트 4개의 차이로 실패한다.
  검증 SDK는 Flutter 3.47.2/Dart 3.13.2다.
  기준 Flutter 3.44.8/Dart 3.12와 실제 SC:R 적용 검증은 남는다.
- 기존 사용자 변경은 별도로 보존한다. 다음 개발 계획은 자체 제작 게임 시나리오
  준비와 실제 SC:R 설정 적용 검증을 유지한다.

### 첫 게임 검증 맵 준비 (2026-09-13)

- [공중 유닛 설정 비교](SETTINGS_GAME_SMOKE.md)의 기준/변경 맵 생성기를 추가했다.
  레이스·스카웃의 체력·실드·방어력과 사이언스 베슬/오버로드 대조군을 배치했다.
  첫 단계는 선택 화면의 수치 관찰이며 생산·연구·전투 동작 검증용은 아니다.
- 표준 VCOD를 대조하고 두 맵의 예상 UNIx 변경 및 나머지 섹션 동일성, 시작 위치,
  대조군 기본값·실제 MPQ 생성/재열기를 확인했다. 기존 EUD fixture도 그대로다.
- 집중 테스트 5개 통과. 전체 테스트 529개 통과·11개 선택 스모크 건너뜀.
  analyze 통과, 변경 파일 포맷 통과. 전체 포맷은 기존 테스트 4개의 차이가 남는다.
  Flutter 3.47.2/Dart 3.13.2 사용, 기준 3.44.8/3.12는 미검증이다.
- 파일은 build/manual-settings-air-stats에 생성했고 해시·실행 방법·예상값을 안내서에
  기록했다. 앱/네이티브 코드 변경이 없어 UI 빌드를 반복하지 않았다.
- 실제 SC:R 시작·수치 관찰은 사용자의 확인이 필요하다. 아직 게임 실행 성공이나
  M6.3 완료를 주장하지 않는다. 이후 생산·연구·전투 및 플레이어/세력 사례를 추가한다.

### 사용자 게임 확인과 전투·테크 비교 사례 (2026-09-14)

- 사용자가 첫 공중 유닛 기준/변경 맵의 테스트 완료를 보고했다. 해당 사례만 완료로
  기록하며 상세 수치·게임 build·스크린샷 미제공 사실과 전체 M6.3 검증 범위를 구분한다.
- [무기·업그레이드·클로킹 비교](SETTINGS_COMBAT_SMOKE.md)를 추가했다. --combat
  생성 경로에서 앱의 도메인 편집기로 무기 피해량·함선 무기 시작 레벨·클로킹 연구
  완료/에너지와 Player 1 맵 상속을 설정한다. Player 2의 개별 값은 보존한다.
- 집중 테스트 7개 통과: 두 종류 비교 맵의 golden bytes, 나머지 섹션·Player 2 보존,
  실제 MPQ 생성/재열기와 기존 EUD fixture 확인. 전체 테스트 531개 통과·11개 선택 스모크 건너뜀.
  analyze와 변경 파일 포맷은 통과. 전체 포맷은 기존 테스트 4개의 차이가 남는다.
  Flutter 3.47.2/Dart 3.13.2로 검증했고 기준 3.44.8/3.12는 미검증이다.
- build/manual-settings-combat에 두 맵과 안내서를 생성했고 해시·예상값을 기록했다.
  앱/네이티브 코드 변경은 없어 Windows 빌드를 반복하지 않았다.
- 실제 게임의 무기·업그레이드·클로킹 결과는 확인 대기이며 생산 허용·연구 비용/시간,
  플레이어·세력의 나머지 게임 사례도 후속 범위다. M6.3 전체는 진행 상태를 유지한다.

## EUD 도구 동봉·다중 언어 확장 계획 (2026-09-15)

사용자 요청에 따라 [상세 확장 계획](EUD_TOOLCHAIN_LANGUAGE_PLAN.md)을 추가했다.
아래 날짜별 메모는 최초 계획·구현 이력이다. 현재 X1 동봉·선택·무결성과 X2
생성 테스트 빌드는 구현했다. X1 배포 인수, X2 전체 게임 검증, X3/X4 언어와
X5 배포 안정화가 남아 있으며 최신 세부 상태는 상세 확장 계획을 따른다.

- [ ] X1 검증된 euddraft 동봉, 기본/외부 도구 선택, 고지·무결성·깨끗한 PC 검증
  - [x] 2026-09-25 관리형 0.10.2.5-editor.1 실제 동봉·앱 기본 선택·86개 파일 신뢰 목록 연결. updater 대체 소스와 고지 보완, 재현/변조 차단 및 PATH 없는 실제 빌드·취소·시간 제한·설치 불변성 검증. [동봉 기록](EUD_BUNDLED_TOOL.md).
  - [ ] 남은 배포 인수: 깨끗한 Windows·읽기 전용 ACL·네트워크 차단 환경 검증. 현재 개발 PC 결과로 이를 완료 처리하지 않는다.
  - 2026-09-16 부분 구현: [manifest v1과 동봉 무결성 검사](EUD_TOOL_MANIFEST.md). 실제 패키지 동봉·UI·고지 검토·깨끗한 PC 검증은 미완료.
  - 2026-09-16 공식 ZIP 해시 대조·77개 파일 목록·고지 위치 조사 및 재현 도구 완료 ([조사 기록](research/euddraft-0.10.2.5/README.md)). 전체 재배포 조건 검토와 실제 동봉은 대기.
  - 2026-09-16 네이티브 39개 파일 버전 조사·재현 테스트 완료 ([조사 결과](research/euddraft-0.10.2.5/NATIVE_COMPONENTS.md)). 5개 파일 버전 정보 없음, freezeMpq의 태그/배포본 해시 차이는 추가 확인 필요.
  - 2026-09-16 Python 공식 ZIP·eudplib wheel과 23개 네이티브 파일 해시 일치 확인 및 재현 도구 완료 ([대조 기록](research/euddraft-0.10.2.5/UPSTREAM_COMPARISON.md)). freezeMpq·VC 런타임·전이 의존성 검토는 남음.
  - 2026-09-16 freezeMpq 필수 검사 누락 수정, 외부/동봉 공식 설치 검사 추가 ([검토 기록](research/euddraft-0.10.2.5/REDISTRIBUTION_REVIEW.md)). 재배포 검토와 병행할 다음 구현은 도구 선택·진단 흐름.
  - 2026-09-16 [EUD Tools 화면](EUD_TOOL_SETTINGS_UI.md) 구현: 외부 경로 저장·검사·재검사·기본 복원. 다음은 선택한 도구를 새 빌드 준비 계획으로 연결하는 흐름.
  - 2026-09-16 [Prepare EUD Build 화면](EUD_BUILD_PREPARATION_UI.md) 구현: 저장 파일·선택 도구 검사 후 기존 Build 연결, 새 출력 전용·취소/변경 방어. 선언적 설정 생성과 도구 동봉은 별도 인수.
  - 2026-09-16 빌드 실행 전/승격 전 도구 버전·경로 재검사 및 설치 불변성 스모크 추가. 이전 실행 복사본의 자동 업데이트 발견으로 고정 버전 검증 기록 정정; 업데이트 차단·읽기 전용 인수는 미완료 ([조사 기록](research/euddraft-0.10.2.5/AUTO_UPDATE_REVIEW.md)).
  - 2026-09-16 핵심 도구 파일 SHA-256을 준비/실행 전/승격 전에 비교해 동일 버전 교체를 차단. 634개 회귀 및 통제 조건의 실제 빌드 통과. 외부 설치 전체 인증·자동 업데이트 차단은 미완료.
  - 2026-09-16 EUD Tools 설치 폴더 Browse 추가: 선택 초안/저장 분리, 취소·실패·창 닫기 회귀. 전체 639개 통과, 정적 분석/C++ 컴파일 통과. Windows 전체 build/run은 SDK 업데이트 오류로 재검증 대기.
- [ ] X2 선언적 설정의 결정적 생성, 실드 초기화·게임 검증, 안전 빌드 연결 (M6.3.1 공통)
  - [x] 후보 5개 필드의 정렬된 비실행 JSON 생성 명세와 EUD Project 미리보기 (2026-09-25, [범위](EUD_GENERATION_PREVIEW.md)). 최초 구현 당시 비실행 JSON만 제공했으며 아래 2026-09-26 후속으로 실제 소스·hook·컴파일을 연결했다. 게임 인수는 남음.
- [ ] X3 epScript/Python entry·진단·프로젝트 마이그레이션 지원
- [ ] X4 Lua EUD 제한 문법·변환기·원본 위치 진단·비교 검증
- [ ] X5 동봉 도구 업데이트/복구·오프라인 배포·지원표 검증 (M8 공통)

### 2026-09-17 사용자 요청: Settings/EUD 시각 정보·연관 선택

- [x] 설정 탭 구분 아이콘, 로컬 유닛 이미지·이름/ID·무기/서브유닛 카드 추가.
- [x] 유닛 선택 시 직접 지상→공중→서브유닛 무기를 Settings/EUD 편집 대상으로 자동 선택. 데이터/초안 자동 변경 없음.
- [x] 빠른 선택·설치 변경의 늦은 결과 폐기, 무기 없음/조회 실패 안내, 실제 로컬 이미지·참조 읽기 검증.
- [x] Units/Availability 선택을 양방향 공유. 최초 탭 진입·서브유닛 선택 연동, 유닛별 초안/플레이어/맵 바이트 보존과 닫기 초기화 회귀 추가.
- [x] Settings/EUD에서 원래 유닛을 유지하며 모든 연결 서브유닛의 지상·공중 무기를 선택. 출처 이름/ID, 순환·중복 경로 회귀 검증 추가.
- 업그레이드·테크 자동 선택 및 게임 명령 버튼 아이콘 전체 지원은 별도 데이터 연결이 필요하다.
- 자세한 사용 범위와 검증은 [Map Settings](MAP_SETTINGS_UI.md) 및 [EUD 확장](EUD_EXTENSIONS.md)에 기록한다.

## M6.3.1. 유닛·무기 EUD 확장 설정

목표: M6.3의 Unit Settings에 EUD 확장 탭을 추가해 코드를 직접 작성하지 않고
검증된 유닛·무기 설정을 빌드한다. M4와 M6.3 이후 진행하며 FR-307~FR-311과
[EUD 확장 설계](EUD_INTEGRATION.md#14-계획된-유닛무기-eud-확장-설정)를 따른다.

- [x] 실드 활성·최대량, 무기 최소·최대 사거리·피해 유형 후보 매니페스트와 ID/자료형/저장 범위/enum 구조 검증 구현 (소스 확인, 런타임 미검증)
- [ ] euddraft/eudplib·SC:R 실제 호환성, 사거리 단위 변환·게임 허용 범위·필드 조합 검증 확정
- [x] 선언적 v1 스키마·맵 경로/해시 참조·프로젝트 파일 Save As/다시 읽기·버전 거부·dirty/Undo 기반 구현 (ADR-0009)
- [x] EUD Project 탭·Windows 파일 선택·현재 맵 fingerprint 대조·명시적 재연결·미저장 종료 확인 구현 (최초 탭 구현은 읽기 전용, 후속 필드 편집 연결 완료)
- [x] 외부 바이트 revision 검사·복구 백업·기존 프로젝트 Save UI 연결 (568개 테스트 통과, 향후 스키마 변경 시 migration 구현)
- [x] EUD 프로젝트의 유닛/공유 무기 정적 영향 분석과 이름·ID 목록 — 직접/서브유닛 참조 구분, 미조회와 참조 없음 구분, 설치·맵 변경 시 출처 무효화 (2026-09-15)
- [x] 현재 후보 5개 필드의 CHK 기준값·EUD 적용 예정 값/출처 표시 및 프로젝트 충돌 시 미확정 처리 — 최대 실드 UNIS/UNIx 비교, 게임 기본값 미확인 구분, 맵 검증 연결 (2026-09-15; DAT 기본 수치 조회와 실제 게임 적용은 후속 범위)
- [x] 무기 ID·기본 이름 선택, 최소·최대 사거리(원시 정수)와 피해 유형 선언적 편집 UI — 일괄 검증·적용·제거·취소·Undo·프로젝트 저장 연결 (2026-09-15 최초 편집; 2026-09-26 생성 테스트 빌드 연결, 게임 검증 별도)
- [x] 유닛의 지상/공중 무기 참조에서 해당 EUD 무기 편집으로 이동 — 빈 프로젝트 조회, None 구분, 공유 ID 편집, 출처 변경 시 적용 차단 (2026-09-15)
- [x] 유닛별 실드 활성/비활성·최대량 선언적 편집 UI — CHK override 명시, 필드별 제거·검증·Undo·저장, 배치 UNIT 바이트 보존 (2026-09-15)
- [ ] 타입-only 실드 생성 빌드의 배치/신규 생성·변신/회복·멀티플레이 추가 관찰 (일부 사용자 확인; CUnit 보충/클램프·반복 쓰기는 자동 도입하지 않음)
  - 최초 작업 준비 이력: [실드 초기화·생성 빌드 준비](EUD_SHIELD_BUILD_PREPARATION.md) — 도구 확인, 비교 맵 관찰표, 생성기/파이프라인 연결 순서 (2026-09-15)
- [x] 무기 참조·공격 대상·쿨다운·스플래시 후보 필드의 편집/범위 검사·실제 API 컴파일
- [ ] 무기 필드 조합의 실제 게임 효과·공유 영향 검증
- [x] 시야·탐색 거리·크기/속성·Flingy 이동/가속/회전 후보 편집과 API 컴파일
- [ ] 해당 필드의 공유 데이터 영향 및 실제 게임 적용 제약 검증
- [x] EUD 필드 검색·이름/ID·지원 상태, 유닛/공유 무기 영향과 생성 코드 미리보기
- [x] 로컬 DAT 58개 필드 기본 수치 조회, CHK 우선순위와 Flingy/Sprite/Image 원본·예정 공유 영향 목록 확대 ([EUD 보완](EUD_COMPLETION.md), 2026-10-01)
- [x] 현재 맵/설정 스냅샷에서 결정적 테스트 소스·manifest 생성, 사용자 entry 보존과 hook 실행 순서 소스/컴파일 검증 (2026-09-26; 게임 관찰 별도)
- [x] 명시적 테스트 빌드를 SafeEudBuildPipeline에 연결, 별도 출력·원본 기준 반복 빌드·stale 프로젝트/맵 결과 거부 구현 (2026-09-26)
- [x] 선언적 설정·생성 소스·UI 테스트와 실제 euddraft 컴파일
- [ ] 사거리/실드/피해 유형 전체 조합의 SC:R 게임 인수 검증

완료 조건:

- 일반 설정과 EUD 설정을 구분하고 Save As만으로 EUD 효과가 적용됐다고 표시하지 않는다.
- 같은 무기 등을 공유하는 다른 유닛에 미치는 영향을 확인할 수 있다.
- 첫 버전은 종류별 전역 초기 설정이며 소유자별/개별 유닛/실시간 조건부 변경을 가장하지 않는다.
- 지원 여부가 확인되지 않은 필드는 이유와 함께 비활성화하고 원본 맵·사용자 코드를 보존한다.
- 핵심 3종 설정이 실제 게임에서 적용되고 새 유닛·공유 무기·업그레이드/변신·멀티플레이 검증을 통과한다.

### 2026-09-26 설정별 EUD 후보 필드 확대

- [x] 8개 분류·61개 후보 필드 registry: Unit/Weapon/Flingy/Upgrade/Tech/Player/Sprite/Image, 참조 ID·부분 음성 테이블·자료형·enum·예약 비트 검증.
- [x] 공통 분류 편집·이름/ID 검색·다중 초안·일괄 적용/제거·취소·Undo/Redo·프로젝트 저장. 기존 실드/무기 편집과 동일한 선언 데이터 사용.
- [x] 사거리/스플래시/음성 범위 관계 및 명시적 CHK override 검증. 업그레이드/테크 비용 CHK 기준값·기본값/미확인 구분.
- [x] 새 테이블의 잘못된 무기 영향 조회 방지, 전역/플레이어 범위 및 공유 영향 미확인 표시.
- [x] 동봉 euddraft 0.10.2.5-editor.1에서 모든 필드·enum과 경계 대상의 실제 API 컴파일 검사 통과.
- [x] 실행 소스 생성기·hook 순서·안전 테스트 빌드 연결 (아래 후속 구현)
- [x] 공유 그래픽 정적 영향 조회 구현 (2026-10-01)
- [ ] 실제 SC:R/멀티플레이 검증; M6.3.1/M6.3.2 게임 인수 전체 완료 아님.
- 세부 필드·사용법·근거·제약: [설정별 EUD 필드 확대](EUD_EXPANDED_FIELDS.md). 필드 확대 시점에는 Build 차단; 아래 후속 작업에서 명시적 테스트 빌드를 연결함.

### 2026-09-26 선언적 EUD 생성·테스트 빌드 연결

- [x] 61개 registry 필드의 결정적 Python 시작 플러그인과 프로젝트/맵/소스 해시 manifest 생성, UI 소스 미리보기 및 빌드 로그 기록.
- [x] 설정 전용(소스 파일 불필요) 및 사용자 epScript 결합 빌드. 생성 설정 → 사용자 시작 hook → 일반 트리거 순서의 공식 소스 확인·실제 컴파일 로그 검증.
- [x] 명시적 미검증 테스트 빌드 선택, 맵 binding 검사, 준비 후 프로젝트/맵 변경 거부, 기존 SafeEudBuildPipeline의 임시 출력·MPQ/CHK 검증·승격 연결.
- [x] 반복 빌드 원본 보존, 잘못된 맵 해시 거부, 설정 전용 실제 빌드 및 자체 제작 비교 맵 5종 생성.
- [ ] SC:R 실드/사거리/피해·이동·연구·그래픽 수치 관찰, 변신/생성 유닛과 멀티플레이 검증. 타입-only 실드 정책은 현재량 보충/클램프를 하지 않으며 검증 완료 정책이 아님.
- 사용법·비교 맵·관찰표: [EUD 생성 빌드 검증](EUD_GENERATED_BUILD_VALIDATION.md), 결정: [ADR-0012](decisions/0012-generated-eud-test-builds.md). X2/M6.3.1 전체 완료는 게임 검증 이후다.

## M6.3.2. 설정별 EUD 확장 탭

목표: M6.3.1의 공통 기반을 유닛 외 설정으로 확장한다. FR-312~FR-315와
[EUD 연동 15절](EUD_INTEGRATION.md#15-계획된-설정별-eud-확장-탭)의 범위를 따른다.
초기 설정은 이 단계에서, 조건부/주기적 실행은 M7.1에서 처리한다.

- [x] 8개 category·61개 후보 필드 registry, 대상/범위·지원 상태·공통 초안 편집 구현
- [x] Upgrades/Technologies metadata와 CHK override, 전역 타입 설정·플레이어 상태 구분 구현
- [x] Players의 종족별 인구수 최대 필드와 명시적 Player 1~8 대상 구현 (자원은 M7.1 규칙)
- [x] Graphics의 Sprite/Image 후보 참조·표시·그리기 필드 및 범위 검증 구현
- [x] 유닛 초상화·응답 음성의 지원 ID 범위와 시작/끝 관계 검증 구현
- [x] 기존 유닛/무기/Flingy 편집을 동일한 프로젝트 override에 연결
- [x] 프로젝트 초안·저장·Undo/Redo, CHK override 확인과 생성 코드·실제 도구 테스트 빌드 구현
- [x] Flingy/Sprite/Image 역참조, 서브유닛·건설 Image와 참조 override 반영 그래프·공유 영향 목록
- [ ] classic/HD 실제 결과 검증
- [x] 일반 TRIG·현재 소스 정적 충돌 분석 지원 범위 확정·구현: 고정 메모리·마스크·자원/위치/유닛 수치 쓰기, 리터럴 SCData/Memory 소스와 미확인 코드 구분
  - 2026-10-01 [EUD 보완](EUD_COMPLETION.md). helper 0.11.0/readEudDat, 실제 설치 DAT·동봉 API 컴파일 및 전체/native/UI 검증. 동적 코드 의미 증명·게임 인증과 구분한다.
- [ ] category별 실제 게임·멀티플레이 인수 검증과 지원 상태 승격

현행 범위는 [확대 필드](EUD_EXPANDED_FIELDS.md)와
[테스트 빌드/사용자 관찰](EUD_GENERATED_BUILD_VALIDATION.md)을 따른다.
컴파일 성공·ID 범위 검증을 게임 동작·공유 영향 검증 완료로 해석하지 않는다.

완료 조건:

- 동일 설정을 여러 탭에서 바꿔도 한 번 저장/생성하며 영향 범위를 일관되게 표시한다.
- 기본 기능으로 충분한 항목은 기본 경로를 사용하고 EUD 전용 기능으로 오인하게 하지 않는다.
- 그래픽/업그레이드/인구수의 엔진 제한을 검증하며 멤버 존재만으로 지원 완료로 표시하지 않는다.
- 미지원 속성·잘못된 참조는 이유와 함께 비활성화하고 기존 프로젝트 값은 보존한다.

## M6.4. 기본 제작·편집 도구

목표: 기존 맵 복제 없이 새 UMS 맵을 만들고 기본 지형·객체·안개 작업을 완결한다.
FR-106, FR-211~FR-215를 담당한다. 아래 항목은 각각 작은 구현 단위로 나눈다.

- [x] 지형·객체·설정 편집을 시간순으로 기록하는 문서 공통 Undo/Redo와 오래된 명령 거부 구현
  - 2026-09-29: `OpenMapController.editHistory`에 모든 맵 편집 기록 통합.
    레이어 전환 후에도 시간순 Undo/Redo하며 브리핑·보류 WAV·추가 CHK 섹션도
    원자적으로 복원한다. 전체 섹션·원본·리소스 snapshot 불일치는 기록을
    소비하지 않고 거부한다. 브러시 중 교차 편집 차단, 취소 시 Redo 보존.
    Save As/새 맵의 새 원본 snapshot 채택 시 기록 초기화, EUD 프로젝트 기록은 별도.
    교차 컨트롤러·브러시 취소·오래된 명령·레이어 단축키·설정/지형 저장 왕복을
    회귀 테스트로 검증했다. 전체 764개 통과(선택 환경 27개 skip), 실제 MPQ 포함
    저장 왕복 3개 통과, analyze·Windows debug 빌드/시작 통과. Flutter 3.47.2 /
    Dart 3.13.2에서 실행했으며 기준 SDK 재검증은 별도다. 전체 format 검사는 기존
    무관한 infrastructure 테스트 4개의 차이로 실패하고, 변경 파일은 통과했다.
    저장 후 Undo 유지/clean 기준점 확장은 아직 미포함.
- [x] 새 맵의 버전·크기·타일셋·초기 지형·플레이어·기본 트리거 정책과 필수 섹션 생성 규칙 확정
  - 2026-09-29: [새 맵 생성 정책](NEW_MAP.md) 및 순수 도메인 `NewMapFactory`
    구현. 32~256/32 배수, 8개 타일셋, Human 1~8명과 시작 위치, 빈 UMS 트리거,
    표준 설정·리소스·Anywhere를 생성한다. 초기 raw 타일은 명시 입력이며 ISOM은
    합성하지 않는다. CHK 왕복·기본 설정·잘못된 입력 테스트 10개 통과.
    전체 774개 통과(선택 환경 27개 skip), analyze 통과. Flutter 3.47.2 /
    Dart 3.13.2에서 검증했다. 변경 파일 format 통과, 전체 format은 기존
    무관한 infrastructure 테스트 4개의 차이로 실패했다. 도메인 생성기만
    변경하여 Windows UI/신규 MPQ/게임 실행 검증은 아직 수행하지 않았다.
    당시 도메인 생성기만 완료. New Map UI·원본 없는 세션·신규 MPQ Save As는 다음 항목에서 통합했다.
- [x] New Map → 메모리 문서 → 새 아카이브 Save As → 재열기 구현 및 최종 native 검증
  - 2026-09-29: 검증된 로컬 타일 선택·미저장 교체 확인, 원본 없는 세션과
    `createScenario`/helper 0.5.0 연결. 첫 저장은 `.scx`만 허용하고 성공 후
    경로·fingerprint·최근 파일을 채택한다. 취소/오류는 미저장 문서를 유지한다.
    8개 타일셋·한글 경로의 실제 신규 MPQ/PCM WAV 저장·재열기·기존 출력 보호를
    최종 helper에서 검증했다. 사용자 설정 변경 후 정책 차단(4551)이 해소되어
    CTest 5개와 실제 MPQ 통합 테스트 5개를 통과했다.
    Dart 784개/28 skip, analyze·Windows 빌드/앱 시작 통과.
    전체 게이트와 제한은 [검증 기록](NEW_MAP.md#검증)을 따른다.
    SC:R/외부 에디터 인수와 ISOM/보행 가능성은 완료로 표시하지 않는다.
- [x] raw 맵 크기 변경의 anchor·잘릴 객체/로케이션/지형/안개 영향 미리보기와 원자적 적용 구현
  - 2026-09-29: [Resize Map](MAP_RESIZE.md), 9개 anchor·32~256 크기·기존 타일
    확장 채움·MASK 숨김·객체 이동·로케이션 경계 조정과 공통 Undo/Redo를 연결했다.
    객체가 경계를 벗어나거나 ISOM/두다드가 있으면 적용을 막고 원본을 보존한다.
    ISOM/두다드 resize 지원은 다음 등각 지형·복합 소유권 작업의 후속 범위다.
    전체 791개/29 skip, 추가 UI 포함 관련 8개·실제 MPQ 1개 통과.
    analyze·Windows 빌드/시작 통과. SDK 차이·기존 포맷 4개 차이와 게임 인수
    미실행은 [검증 기록](MAP_RESIZE.md#검증과-남은-범위)에 남겼다.
- [x] 기본 등각 지형 전환·경사로 브러시와 TILE/ISOM/MTXM 상호 운용 규칙 조사·구현
  - [x] TILE/ISOM 구조 투영·중복/손상/보호 마커 구분·MTXM 차이 검사와 한영 읽기 전용 패널
  - [x] 주입형 연결 카탈로그 포트·비적층 결정적 ISOM → TILE/MTXM 코어·적용/Undo·합성 MPQ 검증
  - [x] 로컬 CV5 연결 스냅샷 helper·자료 SHA-256·8개 타일셋 실제 설치 검증
  - [x] Dart 스냅샷 포트·process adapter·엄격한 검증·취소/출력 제한·snapshot revision
  - [x] 평지 형태 연결표·로컬 변환 카탈로그·snapshot/알고리즘 revision 결합
  - [x] 맵 전체 평지 채우기 한영 UI·변경 수 미리보기·ISOM/TILE/MTXM 원자적 갱신·Undo/Redo
  - [x] 전환 종류별 14개 형태 연결표·사분면 투영과 로컬 자료 revision 결합
  - [x] 수직 적층의 열 전체 연결/member 경로·기존 ISOM 재계산 한영 UI·Undo/Redo
  - [x] 다이아몬드 인접성·평지 사이 새 경계 자동 계산과 경사로 생성 확대
  - 2026-10-01 [전환/적층 재계산](ISOM_TRANSITIONS.md): 8개 타일셋 연결·적층 생성/렌더, 실제 MPQ 왕복과 전체 Flutter 895개/40 skip·analyze·Windows 빌드/시작 확인. 새 경계 브러시·게임 인수와 구분한다.
  - [x] 선택 영역 평지/높이 전환·경사로 브러시·시각 미리보기·Undo와 원자적 섹션 갱신
  - 2026-10-01 [등각 브러시 완성](ISOM_BRUSHES.md): 모든 지형 쌍·모서리·선택/꺾인 획과 8개 타일셋 VF4 경사로 배치·렌더, 실제 MPQ 저장/재열기·원본 불변성을 검증했다. helper 0.12.0/protocol 3의 6개 두다드 자산·보행 연결성 판별을 사용한다. 전체 Flutter 904개/43 skip 및 최종 관련 15개 통과. analyze 무이슈·Windows Debug 빌드/시작·native 7/7 통과. SDK JIT/포맷 게이트의 기존 문제와 실행 변형은 브러시 문서에 기록했다. 게임 통행·외부 에디터 인수와 resize는 별도다.
  - 2026-10-01: 평지 채우기는 짝수 너비, 일치하는 TILE/MTXM, 두다드/보호/손상 없는 맵만
    허용한다. 기존 미지원 ISOM 형태는 교체하지 않는다. 상세 계약과 검증은
    [평지 채우기 기록](ISOMETRIC_TERRAIN.md#로컬-평지-채우기-2026-10-01)을 따른다.
  - 2026-09-30: [조사와 지원 계약](ISOMETRIC_TERRAIN.md). 길이 일치는 의미 유효성으로
    간주하지 않고, raw MTXM 편집은 TILE/ISOM을 보존한다. 당시에는 상위 항목이 미완료였으며 최신 브러시 완료 기록은 위를 따른다.
    관련 8개·전체 808개/30 skip·실제 MPQ 1개 통과, analyze·Windows 빌드/시작 통과.
    Flutter 3.47.5/Dart 3.13.4 사용 및 기존 포맷 4개 차이는 검증 문서에 기록했다.
- [x] ISOM·두다드 맵의 크기 변경: 등각 데이터 재계산·footprint/overlay 소유권 검증과 영향 미리보기 확장
  - 2026-10-01 [크기 변경 확대](MAP_RESIZE.md): 기존 내부 다이아몬드 유지·새 영역/기존 끝 경계 연결·CV5 타일 쌍 및 전체 수직 적층 재계산, 활성/비활성 DD2·전체 THG2 동시 이동·투명 셀 포함 footprint 바닥 보존과 부분 잘림 거부를 구현했다. 한영 영향 미리보기·취소/늦은 자료/설정 변경 거부·단일 Undo/Redo·MPQ Save As 왕복을 검증했다. 전체 Flutter 914개/44 skip, 실제 지형/경사로/MPQ 3개·analyze·Windows Debug 빌드/시작 통과. SDK 차이·기존 포맷 3개 차이는 지원 문서에 기록했다. 게임·외부 에디터 인수는 별도다.
- [x] 플레이어별 초기 Fog of War 표시·브러시/사각형 편집·Undo/Redo 구현
- [x] 시작 위치의 명시적 선택·소유자별 배치/이동과 누락·중복 진단 구현
- [x] 유닛 상태(무적·버로우·클로킹·공중 상태·환상)와 valid flags의 검증된 편집 구현
- [x] Sprite-unit 비활성 지원 flag와 검증된 단일 Doodad enabled/overlay 동기화 구현
- [x] Addon/Nydus의 연결·해제·복제/삭제 시 관계 및 class ID 무결성 구현
- [x] 다중 객체 공통 속성 적용과 로케이션 목록·고도 조건·이름/ID 탐색 구현
- [x] 같은 문서의 Raw 지형/객체 clipboard와 검증된 단일 Doodad 복합 자르기·복사·붙여넣기 구현
- [x] 미니맵 탐색·겹친 객체 선택과 편집 도구 단축키 연결 구현
- [x] 객체 이름/ID·레이어/소유자 검색, 전체/반전/같은 종류/소유자 선택과 원자적 선택 검증
- [x] 픽셀/타일 좌표 이동·선택 중심/범위 맞춤·우클릭 겹침 목록과 텍스트 입력 단축키 보호
  - 2026-10-01 [선택·탐색](SELECTION_NAVIGATION.md): 전체 871개 통과/37개 환경 skip, analyze 무이슈.
- [x] 기본 도구의 비트/바이트 보존·실패/취소·교차 Undo/Redo·한영 UI·자체 제작 MPQ Save As 왕복 검증
- [ ] 기본 제작/편집 도구의 실제 SC:R·외부 에디터 인수 검증
  - 2026-10-01: [기본 편집 도구](BASIC_EDITING_TOOLS.md) 7개 탭과 공통 기록에 연결했다.
    Raw clipboard는 MTXM만 편집하며 등각 경계를 계산하지 않는다. 복합 Doodad는
    로컬 recipe·TILE·명시적 overlay를 검증하는 단일 객체 경로다. 불명확한 데이터,
    다수 Doodad 혼합 선택·Sprite 의미 변환·문서 간 clipboard는 지원하지 않는다.
    DD2 활성값 1의 기존 불일치를 0으로 정정하고 helper 0.10.1로 기록했다.
    최신 실행 결과와 SDK/포맷 제한은 해당 검증 문서를 따른다.

완료 조건:

- 자체 제작 새 맵으로 설정·지형·객체·안개 편집 후 실제 SC:R에서 시작할 수 있다.
- 일반 등각 지형과 raw 타일 도구의 차이를 표시하며 기존 손상 ISOM을 자동 복구하지 않는다.
- 맵 크기 변경은 영향을 보여주고 사용자가 명시적으로 적용하기 전 문서를 바꾸지 않는다.
- 기존 Doodad의 아래 지형/overlay 귀속이 불명확하면 자르기·이동·삭제도 추측하지 않는다.
- 기존 맵 타일셋 변환, 고급 대칭/사용자 브러시와 문서 간 붙여넣기는 별도 후속 범위다.

## M6.5. 문자열·사운드 리소스

목표: 트리거와 브리핑에서 사용할 텍스트와 소리를 안전하게 관리한다. FR-216을 담당한다.

- [x] 문자열 전체 목록·검색·사용처와 디코딩 실패/용량 진단 구현
- [x] 공유 참조를 고려한 문자열 편집·선택 참조 분리·참조 중 삭제 차단 구현
- [x] WAV 참조와 MPQ 사운드 항목 목록·가져오기·추출·미리듣기·삭제 구현
- [x] 사운드 경로/크기/지원 포맷 검증, 같은 경로 충돌과 참조 중 삭제 정책 구현
- [x] 아카이브 리소스 변경을 임시 출력·재검증·Save As 및 문서 Undo/Redo에 연결
- [x] 자체 제작 소리/문자열로 원본·다른 MPQ 항목 보존과 저장 왕복 검증

2026-09-27 [문자열·사운드 관리](RESOURCE_MANAGEMENT.md)를 구현했다. 상단 Resources
탭에서 공유 문자열 편집/참조 분리, 사용처·디코딩/용량 진단, PCM WAV 가져오기·추출·
미리듣기·삭제를 제공한다. TRIG/MBRF 참조도 연결했으며 불완전한 추적은 삭제를 막는다.
변경은 문서 Undo/Redo와 Save As의 임시 MPQ 쓰기·음원 바이트 재검증으로 이어진다.
자체 제작 PCM으로 원본/다른 MPQ 항목 보존, 충돌 거부와 추가·삭제 왕복을 검증했다.
`flutter analyze` 무이슈, 전체 테스트 746개 통과/환경 선택 테스트 23개 건너뜀,
Windows debug 빌드와 CTest 5개 통과. 실제 오디오 출력과 게임 내 재생은 별도 확인이다.
검증 SDK는 Flutter 3.47.2/Dart 3.13.2이며 기준 버전은 미검증이다. 전체 포맷 비교는
기존 infrastructure 테스트 4개의 차이로 실패했고, 이번 변경 파일의 포맷은 통과했다.

완료 조건:

- 사용자가 추가한 소리를 새 출력 맵에서 다시 읽을 수 있고 원본은 변하지 않는다.
- 전체 사용처가 검증되지 않은 문자열/사운드를 미사용으로 단정해 정리하지 않는다.
- TRIG/MBRF 참조 공급자를 사용처 모델에 연결했다. 일반/브리핑 사용 중인 리소스 삭제를 차단한다.
- 기존 문자열 bytes를 자동 재인코딩하거나 번호를 압축하지 않는다.

## M7. 일반 트리거·미션 브리핑

목표: 일반 트리거를 구조적으로 편집하면서 원시 표현을 확인할 수 있게 한다.

2026-09-27 [일반 트리거 첫 구현](TRIGGER_EDITOR.md): TRIG 탭, 레코드 추가·복제·삭제·순서 변경, P1~P8 실행 소유자, 조건 8종·액션 12종, 초안·Undo/Redo와 native MPQ Save As 재열기를 구현했다. 당시에는 전체 조건·액션과 브리핑이 남아 있었으며 아래 후속 구현에서 완료했다. 실제 게임 실행 검증은 남아 있다.

- [x] 단일 TRIG 레코드 모델·8개 조건/12개 액션 UI·편집 슬롯 참조 검증·Undo/Redo·실제 MPQ 왕복

- [x] 일반 `TRIG`와 문자열/로케이션/속성 슬롯 인자 참조 모델 구현 (전체 리소스 사용처는 M6.5 연계 항목)
- [x] 플레이어/조건 22종/액션 57종 구조 편집 UI
- [x] 레코드·슬롯 복사/이동, 활성/비활성, 일괄 소유자 변경
- [x] 원시 트리거 바이트 검사 뷰 (읽기 전용 16진수)
- [x] 지원하지 않는 조건/액션의 무손실 보존 (opcode/EUDX 읽기 전용, 레코드 전체 삭제는 명시적 확인)
- [x] 알려진 일반 슬롯의 수치·enum·문자열/로케이션/속성 참조 검증 및 편집 TRIG 저장 전 차단 (MPQ 사운드 존재 검사는 M6.5)
- [x] 일반 트리거와 EUD 확장 경계: EUDX·범위 밖 Deaths/Set Deaths·미지원 opcode 읽기 전용, 원시 레코드 보존
- [x] 일반 조건 22종·액션 57종 지원 표, 플레이어/유닛/로케이션/자원/점수/AI 4문자 ID 인자 편집 및 독립 바이트 기준 비교
- [x] SWNM 이름의 문자열 분리 추가, Create Unit with Properties의 UPRP/UPUS 64개 슬롯·공유 참조 수·예약 비트 보존·Undo 관리
- [x] M6.5 문자열·사운드 사용처에 TRIG/MBRF 참조 연결 및 참조 중 변경/삭제 검증
- [x] 미션 브리핑의 플레이어별 액션 순서·시간·텍스트·초상화·사운드 편집 구현
- [x] 트리거·브리핑의 추가/복제/삭제/순서 변경·Undo/Redo와 자체 제작 MPQ Save As 왕복 검증
- [ ] 실제 SC:R에서 플레이어별 브리핑 텍스트·초상화·소리·시간·순서 및 일반 트리거 실행 확인

완료 조건:

- 일반 트리거를 추가·수정·삭제하고 다시 열 수 있다.
- 지원하지 않는 트리거 레코드가 손실되지 않는다.
- 잘못된 참조가 저장 전에 진단된다.
- 지원 표가 기본 조건·액션을 빠짐없이 다루고 미지원/EUD 확장은 원시 바이트로 보존한다.
- 브리핑 텍스트·초상화·소리·순서가 실제 게임에서 검증되며 일반 TRIG와 혼동하지 않는다.

2026-09-27 일반 트리거 구조 편집 확장 완료: [지원표·사용법·검증](TRIGGER_EDITOR.md). 735개 테스트 통과·23개 환경 조건부 skip, native MPQ 속성/스위치/원시 레코드 왕복, Windows 빌드·시작 확인. 실제 게임 실행은 미확인이며 M7 전체 완료로 처리하지 않는다.

2026-09-28 [미션 브리핑 편집기](BRIEFING_EDITOR.md) 구현: 별도 Briefing 탭,
MBRF 액션 9종, 플레이어/세력·초안·복제/삭제/이동·활성·Undo/Redo를 지원한다.
MBRF가 없으면 명시적 추가로 생성하며 중복·잘린 섹션과 원시 슬롯은 자동 복구하지 않는다.
TRIG와 모드/저장 대상을 분리하고 편집한 MBRF의 잘못된 참조를 Save As 전에 차단한다.
독립 액션 바이트 기준, 초안 취소·탭 전환, 원시 보존과 실제 MPQ 재열기 검증 통과.
전체 테스트 751개 통과/23개 환경 조건부 skip, analyze 무이슈, Windows debug 빌드·시작 확인.
변경 파일 포맷은 통과했고 전체 비교는 기존 infrastructure 테스트 4개의 차이로 실패했다.
검증 SDK는 Flutter 3.47.2/Dart 3.13.2로 기준 3.44.8/3.12와 다르다.
실제 SC:R 브리핑 재생은 미검증이므로 M7 전체 완료로 처리하지 않는다.

## M7.1. EUD 실행 규칙과 동적 표현

목표: M7의 일반 트리거와 M6.3.1~M6.3.2의 선언적 설정을 연결한다. FR-316~FR-318을
담당하며 기존 폼/목록 UI를 확장한다. 시각적 블록 언어는 이 단계 범위가 아니다.

- [x] 타입 있는 변수·조건·값 식·대상·시점·1회/주기 규칙과 범위/비용 상한 모델 구현
- [x] Triggers의 EUD 확장 탭 및 각 설정 탭의 실행 규칙 연결과 기본 액션 우선 생성 구현
- [x] 런타임 유닛의 생성/생존/소멸/변신/슬롯 재사용 식별 및 지원 인스턴스 속성 편집 구현
- [x] 플레이어별 조건부 자원·업그레이드/연구 상태의 검증된 규칙 구현
- [x] 로케이션 변수 좌표/크기·계산 영역·검증된 대상 추적 규칙 구현
- [x] 동적 텍스트와 표시 대상/갱신 주기, 기본 소리 액션 및 리소스 참조 연결 구현
- [x] 동기화 게임 상태와 로컬 표시의 분리, 순환/중복 쓰기·과도한 반복 진단 구현
- [x] 버튼셋/요구 조건/Order/IScript 연결의 별도 지원 가능성 조사와 필드별 보류/지원 결정 기록
- [x] 지형/안개/두다드의 런타임 변경 가능성과 표시·충돌·경로 탐색·동기화 제약 조사 및 보류/지원 결정 기록
- [x] 규칙 저장/Undo·생성 순서·실제 컴파일·출력 재열기 회귀 검증
- [ ] 게임 실행·성능·객체 재사용·멀티플레이 회귀 검증


완료 조건:

- 코드 입력 없이 검증된 규칙을 구성할 수 있고 사용자 코드와 생성 코드의 실행 순서를 확인할 수 있다.
- 한 개체 변경이 종류 전체 DAT 변경으로 변하지 않으며 유효하지 않은 객체 쓰기를 거부한다.
- 로컬 표시 조건이 동기화 게임 상태를 변경하는 규칙으로 연결되지 않는다.
- 후속 조사 항목은 편집 가능 항목과 구분하며 검증 전 임의 주소/포인터 쓰기를 제공하지 않는다.


### 2026-09-28: 실행 규칙 첫 수직 기능 — 플레이어 자원

- [x] 플레이어 1~8, 미네랄/가스 조건·정수 상수, 1회/주기 실행 모델
- [x] EUD Project 폼, schema v2 저장/재열기, Undo/Redo와 초안 충돌 거부
- [x] 기본 액션 생성, 중복 자원 쓰기·개수·주기 상한 검증
- [x] 규칙 전용 빌드, 생성 순서 미리보기와 실제 동봉 컴파일 스모크

상세 계약은 [EUD 실행 규칙](EUD_EXECUTION_RULES.md)을 따른다. M7.1은 진행 중이다.
이 첫 구현 당시 남았던 변수/값 식·진입점·개체 추적·계산 로케이션·동적 표시는
아래 확장 구현에서 연결했다. 현재 미완료는 게임/성능/멀티플레이 인수다.


검증: 전체 Flutter 테스트 754개 통과/27개 환경 조건부 skip, analyze 무이슈,
Windows debug 빌드·앱 시작 및 동봉 컴파일 스모크 통과. 변경 파일 포맷은 통과했고
전체 포맷 비교는 기존 infrastructure 테스트 4개의 차이로 실패했다.
검증 SDK는 Flutter 3.47.2/Dart 3.13.2로 기준 3.44.8/3.12와 다르다.


### 2026-09-28: 확장 실행 규칙 구현 및 지원 결정

- [x] 16개 uint16 동기화 변수, 상수/변수/자원/업그레이드/연구 읽기와 제한된 계산 식
- [x] before/after 훅, 조건, 1회/주기, 순서 편집, schema v3 저장/Undo/초안 충돌 검사
- [x] Triggers의 EUD extensions 탭과 Settings 공통 실행 규칙 진입점
- [x] 플레이어 업그레이드/연구, 계산 사각형·개체 중심 로케이션, 동적 텍스트·등록 소리
- [x] 최초 개체 바인딩·매 훅 슬롯/세대/생존/종류/소유 확인, 무효화 후 재바인딩 거부
- [x] 개체 HP/실드/에너지 범위 제한, 로컬 표시 분리, 중복·순환·스캔 비용 제한
- [x] 버튼셋/요구 조건/Order/IScript와 지형/안개/두다드 지원·보류 결정 기록
- [ ] 실제 SC:R 실행에서 수치·생명주기·주기·성능·두 클라이언트 동기화 인수 검증

[실행 규칙 계약](EUD_EXECUTION_RULES.md)과 [런타임 지원 결정](research/EUD_RUNTIME_SUPPORT.md)이
정확한 범위다. 개체 상태는 선택 훅에서 관찰하며 모든 엔진 이벤트 이력이나 무한 수명
ID를 보장하지 않는다. 기본 1700 슬롯 프로필만 대상으로 하고 Unlimiter 조합은 미검증이다.
규칙 64개/개체 규칙 4개/주기 최소 12회이며 개체 감시는 각 훅에서 최대 1700개를 검사한다.
일반 트리거·사용자 코드의 쓰기 충돌 분석과 실제 게임 성능 인증을 완료로 표시하지 않는다.

전체 테스트 761개 통과/27개 환경 조건부 skip. 확장 모든 액션을 자체 제작 PCM WAV가
포함된 맵으로 실제 동봉 euddraft 컴파일·재열기·입력 보존 검증했다.
게임·멀티플레이 인수 게이트가 남으므로 M7.1 전체 완료 상태로 올리지 않는다.


추가 게이트: analyze 무이슈, 최종 모델/폼 테스트 9개 통과, Windows debug 빌드와
앱 시작 확인. 전체 포맷 비교는 기존 infrastructure 테스트 4개의 차이로 실패했고
변경 파일은 통과했다. Flutter 3.47.2/Dart 3.13.2로 검증해 기준 SDK와 차이가 있다.

## UX v2와 다국어 UI (2026-09-28)

목표: 처음 사용하는 사람도 메인 화면에서 현재 위치·다음 행동·저장 상태를 이해하고,
시스템 언어(한국어/영어)로 에디터를 사용한다. 결정은
[ADR-0013](decisions/0013-localized-editor-ui.md), 화면 규칙은
[에디터 UX 2.1절](EDITOR_UX.md#21-메인-화면-v2와-표시-언어)을 따른다.

- [x] gen-l10n·ARB(en/ko) 기반, 시스템 언어 추종과 영어 대체
- [x] `Edit → Language`·도구 모음 언어 선택, 즉시 적용과 `uiLanguage` 저장
- [x] 메인 셸 문자열 번역(메뉴, 도구 모음, 레일, 레이어·팔레트, Inspector, 출력 패널, 상태 표시줄, 시작 화면)
- [x] 작업 공간 레일, 문서 저장 상태 문장, 행동 안내 강조, Problems 심각도·요약, 원시 필드 접기
- [x] 설정 대화상자(Map/Unit/Player/Force/Tech/Upgrade/Availability, StarCraft 데이터, EUD 도구) 번역(2026-10-03, [한영 번역](LOCALIZATION.md))
- [x] 새 맵 마법사·배치 카탈로그·EUD 빌드 단계·트리거·EUD 확장 프로젝트 화면 v2와 번역(2026-09-30, [에디터 UX 2.2절](EDITOR_UX.md#22-작업-화면-v2-2026-09-30))
- [x] Resources·Briefing 세부 대화상자·epScript 편집기 내부 문구 번역(2026-10-03)
- [ ] EUD 확장 목업의 유닛 중심 필드 편집(유닛 목록·생존력/공격 묶음·범위 막대) 검토
- [x] 애플리케이션/도메인 진단 메시지의 메시지 ID화와 번역(코드는 유지, 2026-10-03)
- [x] 한국어 글꼴 렌더링·긴 문자열 줄바꿈을 Windows 실제 화면에서 확인(2026-10-03, 11개 화면 × 2개 폭, 렌더링 오류 0)
- [ ] 명령 검색(Ctrl+K), 캔버스 위 떠 있는 도구 막대 등 목업 v2의 나머지 요소 검토

완료 확인(2026-09-28): 클라우드 Linux에서 Flutter 3.44.8로 `flutter analyze` 무이슈,
새 테스트와 위젯 테스트 전부 통과. 전체 `flutter test`의 실패 12건은 변경 전과
동일한 Windows 전용 infrastructure 테스트(Windows 경로·helper 실행)다. 포맷 검사는
변경 전부터 Linux에서 차이가 나던 infrastructure 테스트 5개를 제외하고 통과했다.
Windows 실제 실행과 빌드는 사용자 PC에서 확인해야 한다.

작업 화면 v2 확인(2026-09-30): `flutter analyze` 무이슈, 트리거·EUD·카탈로그·새 맵
위젯 테스트 전부 통과(한국어 트리거·EUD 프로젝트 테스트 추가). 전체 `flutter test`
실패 17건은 위 12건과 새로 들어온 Windows 경로 전용
`process_terrain_connection_snapshot_gateway_test` 5건이다.

남은 번역 확인(2026-10-03): Windows Flutter 3.47.5/Dart 3.13.4에서 analyze 무이슈,
전체 테스트 943개 통과/환경 조건부 45개 skip, 새 번역 회귀 테스트 17개 통과.
언어 전환 중 설정 초안·Undo/Redo, 원문 데이터 보존과 긴 소스 경로를 검사했다.
Windows 실제 글꼴 렌더링 22개 화면과 debug 빌드를 확인했다. 전체 포맷 게이트는
기존 infrastructure 테스트 3개의 SDK 포맷 차이로 실패하며 관련 없는 파일은 수정하지 않았다.
기준 SDK 3.44.8 재검증과 접근성/배포 인수는 별도다. 상세 기록은 [한영 번역](LOCALIZATION.md).

## M8. 안정화와 배포

목표: 실제 제작에 시험 사용할 수 있는 Windows 프리뷰를 배포한다.

- [x] 자동 저장과 충돌 복구
  - 2026-10-03 [자동 저장·복구](AUTOSAVE_RECOVERY.md): 별도 복구 폴더·기본 30초/5세대·설정,
    CHK/리소스/EUD/epScript 체크포인트·재실행 복구 선택·체크섬/임시 파일 검증·외부 변경 거부를 구현했다.
    원본 맵을 자동 덮어쓰지 않으며 변경/삭제된 기존 맵의 복구·외부 내용 병합과 미적용 폼/Undo 이력은 범위 밖이다.
- [x] [Windows Release Flutter 오류 로그와 개인정보 제거](WINDOWS_ACCEPTANCE.md) · framework/dispatcher 경로별 최근 1건, 네이티브 덤프 제외
- [x] [Release 대표 대형 맵 추가 프로파일링](performance/WINDOWS_RELEASE_MAPS.md) · 실제 설치 자산과 자체 제작 256×256 SCX
- [x] [Windows 키보드 접근성 및 고대비 확인](WINDOWS_ACCEPTANCE.md) · 실제 사용자 입력과 Release 검사, 혼합 DPI 별도 보류
- [ ] 정식 배포 후보 전체의 외부 도구/라이브러리 고지 재검사 · 현재 프리뷰 ZIP과 Release는 원문 대조 통과
- [ ] Windows 패키징과 깨끗한 PC 설치 테스트
- [x] [로컬 프리뷰 버전, 변경 기록, 마이그레이션 정책](WINDOWS_PREVIEW.md)
- [x] [대표 맵 수동 회귀 테스트](WINDOWS_ACCEPTANCE.md) · 현재 PC의 R01 SCX 편집·R02 SCM 탭 전환
- [ ] StarCraft: Remastered 실제 실행 스모크 테스트
- [ ] 기본 기능 대조표의 모든 기본 항목과 새 맵 → 설정 → 편집 → 트리거/브리핑 → 저장 → 게임 실행 시나리오 검증
- [ ] EUD 확장 지원표의 category별 초기 설정·실행 규칙·공유 영향·멀티플레이 시나리오 검증

완료 조건:

- 새 Windows 환경에서 설치·실행·제거가 가능하다.
- MVP 흐름이 릴리스 패키지에서 재현된다.
- 기본 에디터 완료를 표방하는 릴리스는 M6.2~M7과 기본 기능 대조표의 인수 조건을 모두 통과한다.
- EUD 확장을 지원한다고 표시하는 category는 M6.3.1~M6.3.2/M7.1의 해당 검증을 통과한다. 조사 중 항목은 지원 완료로 표시하지 않는다.
- 알려진 데이터 손실 결함이 없다.
- 외부 구성요소 버전과 라이선스가 배포물에 기록된다.

## 장기 후보

- 시각적 EUD 블록/템플릿
- epScript 언어 서버와 심볼 탐색
- StarCraft 테스트 흐름·지형 대칭/사용자 브러시·보조 표시·다중 문서/붙여넣기는 EP 트랙으로 편입
- 기존 맵 타일셋 변환과 문서 diff/merge는 별도 조사 후보
- 플러그인 API
- StarCraft 1.16.1 호환 프로필
- macOS/Linux 읽기 전용 도구

## 2026-10-03 공학 검증 기록

[요구사항·소스·실행 검증](ENGINEERING_VERIFICATION_2026-10-03.md)에 실행 계획,
55개 FR/NFR 체크리스트, 15개 시나리오와 결과·분석·잔여 위험을 기록했다.
Save As의 승격/최근 파일 기록 중 최신 편집 손실과 활성 브러시 저장을 방지했고,
원시 CHK 파서의 중복 복사를 줄이며 바이트/입력 불변성을 유지했다.
전체 테스트 951 통과/환경 조건부 45 skip, 실제 도구 통합 36 통과,
패키징 3 통과, native CTest 7 통과. Windows 22화면 렌더링·일반 앱 기동 확인.
정적 분석 오류는 없지만 전체 포맷 검사는 기존 3개 테스트의 SDK 차이로 실패한다.
기준 SDK, 전체 typed parse 비차단, profile FPS와 게임/배포/개인정보 인수는 남아 있다.
이 기록은 M8 및 게임 인수 항목을 완료 처리하지 않는다.

## 2026-10-03 사용자 제작 흐름 수정

사용자 테스트 피드백에 따라 객체/로케이션 입력 충돌, DAT 본체·터렛 합성,
ISOM 기반 새 맵과 지형/단일 타일 진입점, 유닛/무기 그래픽 격자,
켜기/끄기 체크박스, epScript 구문 색상·정적 완성·용도/예제를 보완했다.
새 맵은 원본 없는 세션이며 단일 타일 모드와 기존 raw 보존 정책을 유지한다.
실행 계획·시나리오·실패 수정·검증과 잔여 범위는
[사용자 제작 흐름 수정·검증](EDITOR_WORKFLOW_REPAIR.md)에 기록한다.
이 작업은 실제 게임/멀티플레이/외부 에디터·릴리스 인수 완료를 의미하지 않는다.

## 2026-10-04 배치 오류 실제 앱 재검증

기본 Windows 앱에서 카탈로그 유닛 #0, pure sprite #0, 두다드 #0의 클릭 배치와
Undo를 검사했다. 두다드 요구 지형 불일치가 화면 안내 없이 거절되는 결함을
확인해 맵 상단 실패 이유/진단 코드 및 활성 배치 종류를 표시한다.
새 빌드에서 거절 -> 일치 지형 재시도 -> 정상 배치 -> Undo를 확인했다.
전체 테스트 978 통과/48 skip, 분석 오류 없음, debug 빌드 성공.
전체 포맷 게이트의 기존 3개 SDK 차이는 남으며 이번 변경 6파일 포맷은 통과했다.
[실제 실행 시나리오와 결과](EDITOR_WORKFLOW_REPAIR.md)에 원본 보존, 실행 중 실패,
미검증 범위를 기록했다. 유닛/스프라이트 사용자 오류의 모든 조건을 재현하거나
전체 배치/게임 인수를 완료했다고 표시하지 않는다.

## 2026-10-04 일반/EUD 다중 언어 개발 계획

사용자 요청으로 [언어 확장 계획 §7](EUD_TOOLCHAIN_LANGUAGE_PLAN.md#7-일반eud-공통-다중-언어-편집-및-전환-계획)에
일반 TRIG와 EUD의 모드를 분리한 epScript/Python/Lua 공통 작성·전환 계획을 추가했다.
검증된 제한 문법 -> 모델 -> 선택 언어 생성이며 임의 코드 번역은 지원하지 않는다.
L0 명세/파서 실험 -> L1 무손실 모델 -> L2 일반 epScript -> L3 Python -> L4 Lua ->
L5 공통 EUD/정식 Python entry -> L6 인수 순서다. 기존 X3/X4/X5와 연계한다.
계획 수립만 완료했고 각 언어 구현/게임 호환 체크박스는 닫지 않았다.
다음 언어 개발 건은 L0의 모델·문법·지원표와 파서 feasibility/라이선스 조사다.
이 요청은 계획 작성이며 기존 첫 미완료 개발 항목의 실행 우선순위를 바꾸지 않는다.

## EP. 기존 에디터 대비 제작 효율 보완 (2026-10-04)

계획 작성만 완료했다. 아래 구현/인수 체크박스는 모두 미완료다.
P0 기본 작업/안전/출시, P1 반복 작업, P2 효율 확대, P3 선택/조사로 구분한다.
기존 M6/M7/M8 및 X/L 트랙의 같은 작업을 두 번 구현하거나 일정을 중복 합산하지 않는다.
모든 단계는 요구사항 ID -> 설계 -> PAR 시나리오 -> 구현 커밋/실행 기록으로 추적한다.

| 단계 | 의존성 / 우선순위 | 예상 개발 노력 | 완료 조건 |
| --- | --- | --- | --- |
| EP0 기준선·실패 재현 | 기존 M6/M7/M8, P0 | 3~5일 | 대표 제작 과제·미지원표·실패 로그·인수 환경과 미실행 구분 |
| EP1 배치·스냅 | EP0, P0/P1 | 8~15일 | FR-217/218, PAR-01~03. 지원 유형 preview/Apply/Undo·실제 앱 회귀 |
| EP2 설정·트리거 작성 | EP0, P1 | 15~25일 | FR-223/224/225/405, PAR-04~07. 기본 수치·CRGB·token·검색의 무손실 왕복 |
| EP3a 혼합 clipboard | EP1, P1 | 8~15일 | FR-221, PAR-08. 다수 두다드/ISOM 지원표·원자적 Apply |
| EP3b 문서·참조 재매핑 | EP3a, P2 | 10~20일 | FR-005/222, PAR-09/10. 세션 분리·원본 불변·충돌/실패 무변경 |
| EP4 브러시·보조 표시 | EP1/3a, P2 | 15~25일 | FR-219/220, PAR-11/12. 검증된 대칭/경계·읽기 전용 overlay·profile |
| EP5 일반/EUD 언어·소스 | L0 -> L1 -> L2 -> L3/L4 -> L5 -> L6, P1/P2 | 기존 L0~L6 34~61일; 소스 workspace는 L0에서 재산정 | FR-406/319/320, PAR-13와 ML-01~12. native/portable 분리·일반 TRIG 경로 |
| EP6 결과·릴리스 인수 | 각 기능 구현 후, P0/P1/P2/P3 | 10~20일; 선택 codec/이미지 조사 후 재산정 | FR-107/226/227와 NFR/M8, PAR-14/15. 게임/외부 도구·깨끗한 Windows |

1명 기준의 초기 **작업일 추정**이지 납기 약속이 아니다. 외부 게임 관찰 대기,
자료/포맷 실험 실패, 선택 codec·이미지·소스 workspace 추가는 별도이며 날짜를
확정하지 않는다. EP0에서 최소 출시 범위를 EP1+EP2+필수 게임/배포 게이트로
재산정하고 P2/P3 없이 기본 제작 릴리스를 먼저 할 수 있다. EP5는 기존 언어
계획을 재사용하며 FR-406 일반 epScript는 L2에서 먼저 제공한다.

### EP0. 기준선과 지원표

- [ ] 현재 기본 제작 회귀를 새 맵/실제 저장/배치 실패/로케이션/트리거/복구별로 재현하고 버전·로그·미실행 상태 기록
- [ ] PAR-01~15의 합성/자체 작성 입력, 게임/외부 에디터 버전, profile 하드웨어와 최소 출시 범위 확정
- [ ] 사용자 배치 실패의 재현 가능한 입력/종류/좌표/진단 코드 수집과 신규 회귀 추가

### EP1. 배치·스냅

2026-10-13 사용자 요청으로 EP 개발을 시작했다. EP0의 현재 회귀를 확인하고
FR-217/PAR-02의 두다드 사전 검증을 첫 코드 단위로 구현했다.
[계획·실행·실패 수정·검증](PLACEMENT_PREVIEW.md)을 따른다. 기존 Doodad 게임/
외부 에디터 관찰 대기와 EP0 전체 인수는 유지하며 전체 EP1을 완료 표시하지 않는다.

- [x] standalone THG2 unit-sprite factory/flags/활성 기본값·카탈로그/그림 선택·지원/미지원 사전 표시·배치/Undo/저장 왕복
- [ ] unit-sprite 관계/터렛 예외 지원표 확대와 실제 게임/외부 에디터 인수
- [x] 두다드 footprint 타일/종류별 overlay 합성 썸네일·누락/상한/자료 불일치 표시·읽기 전용 조회 회귀
- [x] 두다드 footprint 공통 preview/Apply 검사·읽기 전용 사유/색상·공통 배치 코드10종 한영 안내와 자동 회귀
- [x] 카탈로그 Unit/pure Sprite/unit-sprite/두다드 공통 preview/Apply 사전 검증·알려진 진단25종 한영 안내와 자동 회귀
- [x] 격자 표시/간격과 카탈로그 객체 중심 좌표 스냅 분리·8/16/32/64/128px와 사용자1~128px·preview/Apply/Undo·기존 데이터 비정규화
- [x] versioned 로컬 StarEdit 건물 크기·타일 정렬·전체 박스 경계·preview/Apply/Undo·누락 사유와 기존 데이터 보존
- [ ] 정상/자유 배치 정책·충돌/지형/전력/크립·EUD 변경 자료의 검증 지원표
- [x] EP1 자료 계약: version1 로컬 collision offset/Flyer 조회·순수 bounds/겹침·정상/자유 지원표·지형 snapshot 설계 (정책 연결/게임 검사는 제외)
- [x] EP1 UNIT 겹침 정책: 로컬 전체 metadata·지상/공중·최종 정렬 좌표·검증 불가·허용 체크박스·공통 preview/Apply/Undo/저장 회귀 (지형/전체 정상 모드 제외)
- [x] EP1 지형 자료: CV5/VF4 전용 version1 read-only snapshot·출처/상한·순수 footprint 판정·기존 ISOM/로컬8타일셋 회귀 (배치/UI 연결 제외)
- [x] EP1 UNIT 정책 UI: 검사/자유 프리셋·실제 checkbox 조합의 custom 상태·지상/공중/건물별 정책/자료 지원표·자동 회귀 (실제 Windows 클릭/게임 인수 제외)
- [x] EP1 자원 거리 기반: optional version1 DAT 기지/자원 역할·엄격한 decode·순수3tile pair·unknown/경계·native/실제 로컬 회귀 (배치 정책 연결 제외)
- [x] EP1 자원 거리 aggregate: source 일치·현재 UNIT 역할/geometry·flight 지원 상태·최종 좌표 read-only 검사·문서/Undo 무변경 회귀 (배치 차단/UI 연결 제외)
- [x] EP1 자원 거리 정책: 기본 꺼짐 checkbox·검사/자유/custom·지원표·한영 진단·최종 preview/Apply 거절·Undo/Save As 회귀 (게임/외부 인수 제외)
- [x] EP1 전력/크립 요구 자료: optional version1 DAT bit17/19·strict decode·생성/공급과 요구 구분·후속 판정 계약 (coverage/배치 차단 제외)
- [x] EP1 순수 전력 판정:10x16 psi mask·명시적 공급 상태·classic Pylon/소유자/후보 자료·unknown/경계 검증 (앱 상태 공급/배치 차단 제외)
- [x] EP1 앱 전력 조회: 명시적 상태 포트·문서/출처/record/revision 결합·최종 좌표·취소/Undo 무효화 (실제 상태 adapter/UI 정책 제외)
- [x] EP1 전력 설계 모델: 실제 초기 상태 한계 조사·명시적 preplacedLayout adapter·모델별 cache/출처 분리 (실제 collector/UI 정책 제외)
- [x] EP1 사전 배치 전력 정책: 기본 꺼짐 checkbox·순수 projection 공유·현재 UNIT/최종 좌표 preview/Apply·한영 지원표·Undo/Save As 회귀 (실제 전력/게임 인수 제외)
- [x] EP1 초기 크립 자료 계약: 3상태 tile coverage·양의 요구 footprint·문서/출처/revision 수집 포트 계약 (실제 collector/앱 조회/UI 정책 제외)
- [x] EP1 앱 크립 조회: 문서/자료/revision 수명·명시적 snapshot 검증·최종 좌표 read-only inspection (collector/UI 정책 별도)
- [x] EP1 초기 크립 수집 feasibility: 자료/시점/권한·미확인 영역과 실제 adapter/설계 모델 지원 범위 확정 (실제 collector 완료 아님)
- [x] EP1 CV5 크립 후보 플래그 자료: optional 숫자 profile·독립 bit6/12/14·출처/strict decode·합성/native/8타일셋 회귀 (실제 coverage 제외)
- [x] EP1 초기 크립 관찰 증거: phase/frame·게임/수집기/세션/setup 기록·권한/mask·미관찰 unknown·legacy 거절 (실제 collector/지원 build 승인 제외)
- [x] EP1 크립 수집 입력 결합: 현재 CHK/base/resource/setup 지문·명시적 typed capture 포트·버전/응답/취소 adapter (실제 collector/IPC/게임 실행 제외)
- [x] EP1 크립 수집용 임시 맵 준비: 원본 지문/baseline 재검증·소유 임시 MPQ·CHK/WAV exact 검증·취소/정리/재검증 (실제 collector/게임 실행 제외)
- [x] EP1 에디터 전력·크립 검사: 좌표별 명시적 조회·모델/출처/로딩·실제 수집 미지원 표시·현재 초기 크립의 opt-in 양의 요구 preview/Apply/Undo (실제 collector/게임 인수 제외)
- [ ] 실제 initialMap/live 크립 collector·관찰 시점/권한·SC:R 비교 인수 검증
- [ ] 실제 initialMap/live 전력 상태 collector·관찰 근거·게임/EUD 지원 범위 검증
- [ ] PAR-01~03 자동/실제 앱·Save As/Undo 회귀와 게임/외부 확인 범위 기록

EP1 인계(2026-10-13): [unit-sprite 계약·실행 기록](UNIT_SPRITE_PLACEMENT.md)을 추가했다.
helper의 검증된 Unit metadata/graphics를 재사용하며 일반 UNIT나 두다드 overlay로
바꾸지 않는다. 실제 CASC/MPQ 확인은 게임 동작 확인이 아니므로 해당 인수는 유지한다.
이어서 [두다드 합성 썸네일](DOODAD_CATALOG_THUMBNAILS.md)을 구현했다. 실제 로컬
8개 타일셋 표본/Windows 그림 조회와 자동 회귀를 확인했으며 게임 인수는 유지한다.
이어서 [카탈로그 공통 사전 검증](CATALOG_PLACEMENT_PREFLIGHT.md)을 구현했다.
전체 자동1093통과/50skip, 로컬 도구56통과와 Windows Unit 잠금/배치/Undo를 확인했다.
템플릿 복제·로케이션·게임 배치 규칙 검증은 이번 범위가 아니다.
이어서 [격자와 중심 좌표 스냅](PLACEMENT_GRID_SNAP.md)을 분리했다. 기본 스냅은
꺼짐이며 새 카탈로그 배치에만 적용한다. 기존 객체 이동/템플릿/로케이션은 제외한다.
이어서 [건물 크기와 타일 정렬](BUILDING_TILE_ALIGNMENT.md)을 구현했다. 선택적으로
UNIT 건물의 StarEdit 박스 전체를 맵 경계에서 검사하며 Sprite/Doodad는 유지한다.
2026-10-14 [배치 검증 자료와 정책 계약](PLACEMENT_VALIDATION_CONTRACTS.md)을 추가했다.
로컬 classic collision offset/Flyer·순수 geometry만 구현했고 정상/자유/지형 지원표와
후속 지형 snapshot 계약을 분리했다. 실제 배치 거절/허용과 기존 CHK는 바꾸지 않았다.
이어서 [UNIT 겹침 정책](UNIT_OVERLAP_POLICY.md)을 연결했다. 기본 겹침 허용을 유지하고
해제하면 로컬 metadata와 현재 UNIT의 지상/공중 겹침·미확인 자료를 공통 경로로 검사한다.
점 스냅/건물 정렬의 최종 좌표·Undo/저장·source/epoch·조회 실패 재시도를 검증한다.
이어서 [CV5/VF4 지형 자료와 순수 footprint](TERRAIN_PLACEMENT_SNAPSHOT.md)를 구현했다.
기존 ISOM v2는 유지하고 두 자산만 읽는 새 version1 연산/포트와 출처 revision,
닫힌 footprint의 건설/이동·unknown/경계/검사 예산을 추가했다. 앱 배치 동작은 유지한다.
이어서 [UNIT 지형 검사 연결](UNIT_TERRAIN_PLACEMENT_POLICY.md)을 구현했다.
기본 꺼짐 체크박스·로딩/재조회·source/tileset/epoch 수명과 최종 좌표 preview/Apply를
연결하고 current MTXM/Undo 재판정·미확인 거절을 검증했다. 실제 앱 새 맵의 UNIT
배치/메뉴 Undo와 로컬 자료 허용/거절을 확인했으며 게임/외부 인수는 유지한다.
이어서 [UNIT 정책 프리셋과 지원표](UNIT_PLACEMENT_POLICY_UI.md)를 구현했다.
검사/자유 선택으로 기존 지형/겹침 설정을 원자 변경하고 실제 혼합 설정을 표시한다.
자료 로딩/확인 불가·정책 생략·대상 아님·미구현/인수 대기를 구분하며 검사 사용을
좌표 통과로 표시하지 않는다. 사용자 요청으로 이번 Windows 클릭은 실행하지 않았다.
이어서 [자원·기지 거리 자료와 순수 판정](UNIT_RESOURCE_DISTANCE.md)을 구현했다.
DAT bit12/13 역할과 collision 영역의3tile 사각형 pair 검사를 추가했으며,
기존 UNIT bytes·배치/UI는 유지한다. 실제 설치/native와 전체 자동 회귀를 확인했다.
2026-10-15 [현재 UNIT 자원 거리 aggregate](UNIT_RESOURCE_DISTANCE_AGGREGATE.md)를 구현했다.
선택/source와 현재 UNIT 역할/geometry·flight 지원 상태를 읽기 전용으로 검사하고
기존 metadata 조회/취소/수명을 재사용한다. 실제 배치/UI와 기존 CHK는 유지한다.
전체 자동1508통과/56skip, 로컬 process62통과, Windows Debug/native7종을 확인했다.
전체 format 기존3파일·기준 SDK 재검증 및 실제 앱/게임/외부 인수는 남는다.
이어서 [자원 거리 배치 정책](UNIT_RESOURCE_DISTANCE_POLICY.md)을 기본 꺼짐 checkbox와
최종 preview/Apply에 연결했다. 검사 프리셋은 지형/겹침/자원 세 설정을 원자 변경하고
지원표·한영 진단·거절 시 문서/Undo 보존·Save As 재판정을 검증한다.
최종 전체1525통과/57skip, 로컬 application/integration150통과, Windows Debug/native7종을 확인했다.
테스트 suite 연결 종료1건은 코드 변경 없이 단독/전체 재실행으로 통과했으며 원인은 미확정이다.
전체 format 기존3파일·기준 SDK와 실제 앱/게임/외부 인수는 별도다.
이어서 [전력/크립 요구 자료](UNIT_ENVIRONMENT_REQUIREMENTS.md)를 구현했다. DAT bit17/19의
optional version1 profile과 strict decoder를 추가하고 실제 공급·생성·동적 상태와 분리했다.
전체1554통과/58skip, 로컬 process84통과, analyze·Windows Debug/native7종을 확인했다.
기존 format3파일·기준 SDK 재검증과 실제 공급 판정/앱/게임/외부 인수는 별도다.
이어서 [순수 전력 판정](UNIT_POWER_VALIDATION.md)을 구현했다. 정확한 mask와 명시적
공급 상태·자료 일치·소유자/지원 상태를 검사하며 CHK에서 완공/활성을 추측하지 않는다.
집중66·전체1620통과/58skip, 로컬 process84·analyze·Windows Debug/native7종을 확인했다.
Flutter3.47.5/Dart3.13.4로 실행했으며 기준 SDK·기존 format3파일·앱/게임/외부 인수는 남는다.
이어서 [앱 계층 전력 조회](UNIT_POWER_INSPECTION.md)의 상태 포트와 문서/출처/record/revision
검증·최종 좌표·변경/Undo/재열기/취소 무효화를 구현했다. 실제 상태를 추측하는 adapter나
전력 checkbox/배치 차단은 추가하지 않았다.
새 전력43개 포함 집중180통과/9skip·전체1663통과/58skip·로컬 controller189통과와
analyze·Windows Debug/native7종을 확인했다. 기준 SDK·기존 format3파일·앱/게임 인수는 별도다.
이어서 [사전 배치 전력 모델](UNIT_POWER_LAYOUT.md)과 [ADR-0015](decisions/0015-power-state-models.md)를
추가했다. 정적 CHK만으로 실제 초기 상태는 확정할 수 없어 collector를 완료 처리하지 않고,
제작용 preplacedLayout을 명시적으로 요청한 경우만 지원하는 adapter를 별도로 구현했다.
실제 상태 요청으로 fallback하지 않으며 결과 모델/출처·cache를 분리한다.
새28개 포함 집중208통과/9skip·전체 재실행1691통과/58skip·로컬 controller217통과와
analyze·Windows Debug/native7종을 확인했다. 초기 test loader 오류는 단독4개/전체
재실행으로 통과했지만 원인은 미확정이며 기준 SDK·기존 format3파일·게임 인수는 남는다.
이어서 [사전 배치 전력 정책](UNIT_PREPLACED_POWER_POLICY.md)을 기본 꺼짐 checkbox와
공통 preview/Apply에 연결했다. 실제 상태와 별도 지원표를 제공하고 프리셋이 설계 가정을
자동으로 켜지 않게 했다. 현재 UNIT을 동기 재판정하며 비동기 packet/hover 허가를 재사용하지 않는다.
검증은 전체1,722통과/59skip·로컬 DAT/graphics/native MPQ 연동245통과·analyze 무이슈·
Windows Debug 빌드·native7종 통과다. 옵션 증가로 캔버스/도구 접근에 생긴 Shell 회귀2건은
128px 스크롤 영역으로 수정했고, 기존 정렬 클릭6건은 스크롤 후 조작하도록 보완해 전체를 재실행했다.
실행 SDK3.47.5/3.13.4는 기준3.44.8/3.12와 다르며 전체 포맷은 기존3파일 차이로 exit1이다.
이번 Dart18개 포맷은 통과했다. 사용자 지시에 따라 실제 앱·게임·외부 에디터는 조작하지 않았다.
이어서 [초기 크립 자료와 읽기 전용 요구 판정](UNIT_CREEP_VALIDATION.md)을 구현했다.
present/absent/unknown 타일과 최종 StarEdit footprint를 검사하고 no-creep 요구를
배치 허가로 바꾸지 않는다. 명시적 수집 포트의 request/session/revision·설치/자료·
provider/model 규칙을 검증하며 실제 collector·controller/UI·배치 차단은 추가하지 않았다.
새80개·전체1,802통과/59skip·analyze 무이슈·Windows Debug/native7종을 확인했다.
이번 Dart5파일 포맷은 통과했고 전체 포맷은 기존3파일 차이로 exit1이다. SDK3.47.5/3.13.4로
실행했으며 기준 SDK·실제 앱/게임/외부 인수는 별도다. 합성 크립 계약 검증이지 실제 수집 검증이 아니다.
이어서 [앱 계층 크립 조회](UNIT_CREEP_INSPECTION.md)를 연결했다. 기존 full metadata와
session/history 구독을 공유하고 request/source/revision 검증·최종 좌표·취소/Undo/재열기
무효화를 구현했다. 크립과 전력의 packet/cancel은 분리하며 실제 collector/UI/배치는 추가하지 않았다.
새52개·최종 전체1,854통과/59skip·로컬 DAT/graphics/native MPQ 연동297통과·analyze 무이슈·
Windows Debug/native7종을 확인했다. 초기 analyze의 테스트 중괄호3건은 수정 후 재검증했다.
이번 Dart3파일 포맷은 통과했고 전체 포맷은 기존3파일 차이로 exit1이다. SDK3.47.5/3.13.4와
기준3.44.8/3.12의 차이·실제 초기 크립 collector·앱/게임/외부 인수는 별도다.
이어서 [초기 크립 출처 조사](research/INITIAL_CREEP_SOURCE_FEASIBILITY.md)와 [ADR-0016](decisions/0016-creep-source-boundaries.md)으로
정적 후보 자료·생성/확장·실제 관찰의 경계를 확정했다. 참고 MTXM has_creep 식의 모순을
전수 대조해 고위 raw bit 재해석을 채택하지 않았고 실제 collector는 미지원으로 유지했다.
새 추론 방지15개·전체1,869통과/59skip·analyze 무이슈·Windows Debug/native7종을 확인했다.
이번 Dart3파일 포맷은 통과, 전체 포맷은 기존3파일 차이로 exit1이다. SDK3.47.5/3.13.4로
검증했으며 기준 SDK·실제 collector·로컬 CV5 플래그 분포와 게임/외부 인수는 별도다.
이어서 [CV5 크립 후보 플래그 자료](CV5_CREEP_CANDIDATE_PROFILE.md)를 구현했다.
동일 CV5 읽기의 optional version1 profile로 bit6/12/14를 독립 숫자로 유지하고
부모 출처/revision에 결합한다. 이전 helper missing/null은 미확인이며 잘못된 profile은 거절한다.
실제 로컬8타일셋14,886그룹을 기존 CV5 flags/SHA와 대조했고 actual coverage로 승격하지 않는다.
새50개·전체1,919통과/59skip·로컬 연동316통과·analyze 무이슈·Windows Debug/native7종을 확인했다.
변경 Dart8파일 포맷은 통과, 전체 포맷은 기존3파일 차이로 exit1이다. SDK3.47.5/3.13.4와
기준3.44.8/3.12의 차이·실제 앱/게임/외부 인수는 별도다. 다음 단위는 실제 초기/live
collector의 관찰 시점/권한/지원 버전과 unknown 입력 검증이며 게임 인수는 별도다.
이어서 [초기 크립 관찰 증거](UNIT_CREEP_OBSERVATION.md)와 [ADR-0017](decisions/0017-creep-observation-evidence.md)을 구현했다.
게임/수집기 버전과 세션/setup·phase·원시/정규화 frame·권한/관찰자를 기록하고
미관찰 present/absent를 unknown으로 정규화한다. legacy/부적격 증거는 초기 상태로 사용하지 않는다.
이는 metadata 형식/일관성 검증이며 실제 engine 관찰·권한·지원 build를 증명하지 않는다.
새74개·전체1,993통과/59skip·로컬 연결410통과·analyze 무이슈·Windows Debug/native7종을 확인했다.
변경 Dart6파일 포맷은 통과했으며 전체 포맷은 기존3파일 차이로 exit1이다. 실행 SDK3.47.5/3.13.4와
기준3.44.8/3.12의 차이·실제 앱/게임/외부 인수는 남는다.
다음은 현재 실행 입력/리소스/setup fingerprint와 검증된 collector transport/지원 버전의 결합,
명시적 수집·SC:R 비교 인수다. 실제 collector/live·UI/배치 정책은 계속 미완료다.
2026-10-16 [크립 수집 입력·검증 adapter](UNIT_CREEP_CAPTURE_INTAKE.md)와 [ADR-0018](decisions/0018-creep-capture-input-binding.md)을 구현했다.
현재 raw CHK·source archive 지문·pending resource 삭제/bytes·setup schema/bytes·DAT 출처를
결합하며 선택 provider/collector/game version·게임 세션·setup·captured input 일치를 검사한다.
같은 ID의 취소/timeout/늦은 응답은 request 객체로 분리하고 기본 collector는 등록하지 않는다.
지문은 의도한 base+overlay이며 실제 prepared MPQ/engine 실행의 증명은 아니다.
새70개·최종 전체2,063통과/59skip·로컬 연결395통과·analyze 무이슈·Windows Debug/native7종을 확인했다.
버퍼 변경 중 import 위치 오류로 format/테스트 로딩이 실패한 뒤 수정·최종 게이트를 재실행했다.
변경 Dart7파일 포맷은 통과, 전체 포맷은 기존3파일 차이로 exit1이다. SDK3.47.5/3.13.4와
기준3.44.8/3.12의 차이·실제 앱/게임/외부 인수는 남는다.
다음은 실제 수집 경로·신뢰/실행 승인·원본 재검증/temporary materialization·SC:R 비교 인수다.
이어서 [수집용 임시 맵 준비](UNIT_CREEP_MAP_PREPARATION.md)와 [ADR-0019](decisions/0019-owned-creep-capture-map-preparation.md)을 구현했다.
원본 지문·baseline을 확인하고 현재 raw CHK와 WAV overlay를 소유 임시 MPQ에 쓰고 재열기 검증한다.
검증 불가능한 extra asset/locale·이름 모호성은 거절하며 사용자 원본·session/Undo를 변경하지 않는다.
취소는 helper 완료 뒤 정리하고 cleanup 실패는 명시적 retry용 소유권을 유지한다.
새64개+native선택2개·전체2,127통과/61skip·실제 MPQ집중66통과·analyze 무이슈·Windows Debug/native7종을 확인했다.
실제 MPQ 검증에서 기존 writer의 WAV 경로 교체 거절을 확인해 지원표와 회귀를 보완했다.
초기 PowerShell exit0이 Flutter 실패를 가린 것을 정정하고 종료 코드 보존·원시 진단·최종 통과를 기록했다.
변경 Dart6파일 포맷은 통과, 전체는 기존3파일 차이로 exit1이다. SDK3.47.5/3.13.4와
기준3.44.8/3.12 차이·실제 collector/IPC·setup 실행·앱/게임/외부 인수는 남는다.
다음은 실제 수집 경로·지원 build·신뢰/실행 승인과 transport의 설계/검증·SC:R 비교 인수다.
2026-10-16 사용자가 **에디터 기능 우선, 실제 수집은 미지원 표시**를 선택했다.
[에디터 전력·크립 검사](PLACEMENT_ENVIRONMENT_EDITOR.md)와 [ADR-0020](decisions/0020-observed-creep-placement-policy.md)으로
기존 inspection을 좌표별 UI·독립 조회/로딩/출처에 연결했다. 전력 설계 모델만 기본 지원하고 실제
게임 수집은 미지원 표시한다. 크립 요구 옵션은 기본 off이며 현재 검증된 초기 coverage만 최종
공통 prepare에 사용한다. unknown/부재를 구분하고 편집/Undo 뒤 관찰을 자동으로 되살리지 않는다.
새42개·집중456통과/10skip·전체2,169통과/61skip·로컬 DAT/graphics/MPQ473통과와
analyze 무이슈·Windows Debug/native7종을 확인했다. 알림의 snapshot 복제·좁은 toolbar 접근
회귀와 optional interface 타입 오류를 수정하고 최종 게이트를 재실행했다.
변경 Dart14파일 포맷은 통과, 전체는 기존3파일 차이로 exit1이다. SDK3.47.5/3.13.4와
기준3.44.8/3.12 차이·실제 앱/게임/외부 인수는 남는다. 이 단위의 에디터 연결은 완료했으며
실제 collector/live·EUD runtime·관계 예외 확대·EP1 게임 인수는 전체 완료로 표시하지 않는다.
이후 EP2 에디터 보완은 아래에서 완료했다. 다음 코드 후보는 EP3a 혼합 clipboard다. 실제 수집 지원은
사용자 선택에 따라 별도 collector/지원 build·관찰 자료가 마련된 뒤 다시 진행한다.
대규모 profile·전력/크립·EUD 변경·PAR-01~03 게임/외부 인수는 별도다.

### EP2. 설정·트리거 작성

- [x] 일반 DAT 기본 수치 출처/단위·상속/override·예상값 조회
- [x] CRGB modes/COLR 에디터 우선순위 ADR·순수 편집·캔버스 소유자 색상 표식
- [x] 문자열 제어 token/색상 미리보기와 원시/공유 참조 보존
- [x] 트리거 검색/참조 탐색/지원 범위 일괄 변경·미리보기·Undo
- [ ] CRGB 게임 왕복·sprite 팔레트 재색상/확장 ID의 별도 지원 검증
- [ ] PAR-04~07과 기본 설정 M6.3/트리거 M7의 게임 인수 기록

2026-10-16 [설정·트리거 보완](SETTINGS_TRIGGER_EDITING.md),
[ADR-0021](decisions/0021-settings-trigger-editing.md). DAT revision v2/68열,
출처/단위·상속/초안 예상값, CRGB 4모드·변경 바이트·명시 VER 전환/Undo,
가역 token·색상 preview, TRIG/MBRF 검색·참조 치환 preview/원자 Apply를 연결했다.
캔버스는 소유자 색상 표식만 표시한다. runtime EUD·게임 렌더·실제 앱/외부
에디터 인수는 완료로 세지 않는다. 자동 검증 결과는 연결 문서에 기록한다.

### EP3. 복사·여러 맵

- [x] EP3a: 다수 두다드+객체+raw/ISOM 혼합 clipboard의 지원표·참조/경계 검증
- [x] EP3a: 부분 footprint/overlay 거절·원자 적용/Undo·PAR-08 자동 회귀 범위
- [x] EP3b: workspace/중복 열기/저장·복구 경로 ADR와 문서별 상태·요청 수명 분리
- [x] EP3b: 참조 closure·ID/리소스 재매핑 preview와 target revision 재검증·PAR-09/10 자동 회귀 (일반 객체/트리거 지원 프로필)
- [x] EP3b: DD2/raw·ISOM 영역 문서 간 전송 프로필·참조 이름·대상 session/자산 수명·원자 Undo 자동 회귀
- [ ] EP3b: PAR-09/10 실제 앱/게임/외부 인수·다중 문서 성능/RSS

2026-10-16 EP3a는 [혼합 영역 복사](MIXED_REGION_CLIPBOARD.md)로 구현했다.
raw MTXM/TILE 독립 복사와 ISOM 내부의 완전한 diamond+경계 재계산을 구분한다.
두다드 연결 그래픽은 명시 확인하며 UNIT pair 새 ID·MRGN 빈 슬롯/이름 참조를
검증한다. Copy/Preview는 무변경, Apply는 한 Undo다. 실제 앱·외부 에디터 왕복·
SC:R PAR-08 인수는 미실행이며 자동 테스트 통과와 구분한다. EP3b는 남는다.

2026-10-16 FR-005의 [여러 맵 편집](MULTI_MAP_WORKSPACE.md)과 ADR-0022를
구현했다. 최대 8문서의 controller/Undo/초안/화면/소스/프로젝트/복구/빌드를
분리하고 실제 파일 중복 열기·입출력 path lease·새 문서 복구·닫기/종료 revision을
검사한다. 자동 검증과 수동 앱/RSS/게임 인수는 구분한다. EP3b의 FR-222 문서 간
참조 재매핑 복사는 여전히 다음 미완료 코드 항목이다.

2026-10-17 [맵 간 복사](DOCUMENT_TRANSFER.md)를 구현했다. 선택 UNIT/Sprite와
위치·일반 TRIG/MBRF의 문자열/위치/스위치/UPRP/PCM 사운드 closure를 새 ID로
매핑한다. 대상의 참조 중인 빈 위치와 경로 충돌을 보호하고 전체를 한 Undo로
적용한다. 실제 MPQ/사운드 왕복과 600/1200px 자동 회귀를 추가했다. 일반 전송
화면은 원시/EUD 트리거·두다드/지형을 직접 이식하지 않으며 실제 게임 인수로 간주하지 않는다.
전체 잔여 요청의 코드/인수 구분과 순서는 [완료 추적표](COMPLETION_TRACKER.md)를 따른다.

이어서 같은 타일셋의 raw/ISOM 혼합 영역·완전한 다수 DD2/확인된 overlay를 다른
문서에 이식하도록 확대했다. 기존 solver를 재사용하고 위치 이름을 새 ID로 복사한
뒤 MRGN 중복 배치를 막는다. 좌표/용량/기존 두다드와의 충돌·양쪽 문서/레이어·
source 자산·target session을 다시 검사한다. Cut/원본 Undo는 전송 화면에 노출하지
않는다. 실제 자체 제작 두 MPQ의 raw/ISOM 왕복은 확인했으며 게임 인수와 구분한다.

### EP4. 지형·보조 표시

- [x] versioned raw/ISOM 사용자 브러시 metadata와 저장/로드·자료 검증
- [x] 검증된 평지 ISOM 좌우/상하 대칭·경사로/두다드 미지원 대응표·기존 solver 재사용
- [x] 높이/건설/이동 가능의 읽기 전용 분석 탭·미확인/출처·문서/자료 캐시
- [x] 픽셀 거리 측정과 실제 전력/크립 수집 미지원·전체 미확인 표시
- [x] DAT 무기/시야 범위·검증된 전력 projection 및 주 편집 캔버스 통합
- [ ] PAR-11/12의 외부 왕복·게임 관찰·revision cache/profile 예산

2026-10-17: [사용자 지형 브러시](USER_TERRAIN_BRUSHES.md)의 schema v1,
보관함 저장/로드·자료 검증, 평지 ISOM 대칭·지원표와 preview/Undo를 구현했다.
방향 미검증 전환/경사로/두다드는 거절하며 FR-219 보조 표시와 게임 인수는 남는다.
검증: 집중 19 통과/1 skip(링크 생성 권한), 실제 MPQ 왕복 2개 포함,
전체 2,284 통과/72 조건부 skip, analyze 무이슈, Windows Debug 빌드와
native CTest 7/7. 전체 format은 기존 미수정 인프라 테스트 3개 차이로 exit 1이며
변경 파일은 통과했다. 환경 Flutter 3.47.5/Dart 3.13.4로 기준 3.44.8/3.12와
다르다. 실제 앱/게임/외부 에디터·clean Windows는 미실행이다.

2026-10-18: [지도 분석](TERRAIN_ANALYSIS.md)에 VF4 높이·CV5 건설·VF4 이동 가능
overlay/미확인, 픽셀 거리 측정과 실제 전력/크립 수집 미지원 표시를 구현했다.
숫자 자료만 읽고 원본/dirty/Undo를 바꾸지 않는 별도 지도이며, 주 편집 지도와
DAT 무기/시야·검증된 전력 projection은 후속이다. source revision·문서/자산
수명·4096 LRU와 viewport 계측을 검증했다. native/로컬 8타일셋과 실행 결과는
위 문서의 시나리오/지원표/성능 기록을 따른다.
집중 84개·별도 실제 CASC/프로세스 11개·native CTest 7/7·Windows Debug 빌드와
최종 analyze를 통과했다. 기본 전체 실행의 atlas 2개 집계 테스트 timeout은
원래 검사를 개별 scenario로 분리해 수정했으며, 최종 기본 `flutter test`는
2326 통과/72 조건부 skip이다(그중 24개 증가는 기존 검사 집계 단위 변경).
전체 format은 기존 미수정 파일 3개 차이로 exit 1, 변경 파일은 포맷 차이가 없다.
기준과 다른 Flutter 3.47.5/Dart 3.13.4, 공유 작업 트리이며 게임/실제 앱/DPI·
clean Windows/release profile/RSS는 미실행이다. 실제 수집 미지원 결정을 유지한다.

2026-10-18 후속: [주 편집 지도 보조 표시](EDITOR_OVERLAYS.md)에 높이/건설·이동,
DAT 기본 시야·터렛 포함 최소/최대 사거리, P1~P8 배치 설계 전력장을 통합했다.
기존 전력 supplier 검증과 psi 도형을 공유하며 원본/Undo/배치 선택·캔버스 state를
보존한다. 실제 전력·크립은 미지원/미확인이고 기본 도형을 유효 게임 범위로
주장하지 않는다. 선택/원/공급자 상한과 출처·문서/설치 무효화, 좁은 화면을 검증했다.
집중 87개, 전체 2350 통과/72 조건부 skip, 실제 CASC 2개, 최종 analyze 무이슈,
Windows Debug 빌드·native CTest 7/7을 확인했다. 첫 전체 실행에서 검출한
로케이션 도구 가림 회귀를 수정하고 전체 재실행했다. format은 기존 미수정
인프라 테스트 3개 차이로 exit 1이며 이번 변경은 차이가 없다. SDK는 기준과 다른
Flutter 3.47.5/Dart 3.13.4다. 상세 실행/분석/상한은 위 문서를 따른다.
게임/외부·release profile/RSS 인수는 남으며 다음 코드 단계는 EP5 L0/L1이다.

### EP5. 언어·소스

- [x] L0 선언 API/파서 feasibility·라이선스 ADR와 L1 snapshot/raw 보존·원자 적용
- [x] L2 일반 epScript -> TRIG/GUI와 L3 Python/L4 Lua 제한 선언 전환·원문/새 파일 보호
- [x] L5 공통 액션 EUD/native Python·공식 EPS→Python·실제 빌드/미적용 초안 crash 복구
- [ ] L6 임의 Python/Lua 역변환 검토·게임/외부/배포 인수 (native Lua runtime 미지원)
- [x] 소스 루트/여러 파일·검색·정적 완성·원본 위치·외부 변경/루트 이탈 검증
- [ ] PAR-13/ML-01~12 및 일반 모드 외부 실행 0·임의 번역 거절 검증

2026-10-18: [일반 트리거 언어 전환](TRIGGER_SCRIPT_LANGUAGES.md)과
[ADR-0023](decisions/0023-portable-trigger-declarations.md)을 구현했다. TRIG 코드
보기에서 세 언어 제한 call AST·진단/완성/강조·변환 미리보기/명시 채택,
원문/주석 보관·새 파일 저장·원자 적용/Undo를 제공한다. 일반 경로의 euddraft와
사용자 코드 실행은 0회다. 22조건/57액션·raw/EUDX·현재 CHK 귀속과 상한을
검증했다. 집중 117 통과/1 링크 권한 skip, 실제 frontend syntax 1개·실제 MPQ
왕복 1개 통과. L5 EUD/free/native code·미적용 초안 crash 복구·여러 소스·L6
외부/배포 인수는 완료하지 않았다. 전체 2467 통과/75 조건부 skip·analyze 무이슈,
Windows Debug 빌드·native CTest 7/7과 최종 실제 syntax/MPQ 2개를 확인했다.
format은 기존 미수정 테스트 3개 차이로 exit 1이며 이번 변경 파일은 차이가 없다.
SDK는 기준과 다른 Flutter 3.47.5/Dart 3.13.4다. 실제 앱/게임/배포는 미실행이며
상한·실패 수정과 전체 결과는 위 문서를 따른다.

2026-10-19: [EUD 소스 번역·Python·초안 복구](EUD_SOURCE_TRANSLATION_RECOVERY.md),
[ADR-0024](decisions/0024-eud-source-translation-and-draft-recovery.md)를 구현했다.
공식 compiler의 no-VM helper로 자유 EPS→Python, 공통 액션·훅 세 언어 모델,
native .py 편집/새 파일/안전 빌드, 문서별 미적용 초안의 기존 checkpoint 연결과
수동 복구를 제공한다. 임의 Python/Lua 역변환과 native Lua 빌드는 지원하지 않는다.
실제 compiler 전환·3개 실제 맵 빌드/재열기·프로세스 강제 종료 복구 5종을 확인했다.
모든 원문/원본을 보존하며 실제 열린 앱/게임을 조작하지 않았다. 전체 게이트는
연결 문서에 기록하며 다중 파일 workspace와 게임/외부/clean Windows 인수는 남는다.
최종 analyze 무이슈·전체 2,544 통과/79 조건부 skip·실제 통합 5/5·Windows Debug와
native CTest 7/7을 확인했다. SDK 차이와 기존 미수정 3개 파일의 포맷 차이는 유지된다.

2026-10-19 FR-320: [여러 소스 편집](SOURCE_WORKSPACE.md)과
[ADR-0025](decisions/0025-static-source-workspace.md)를 구현했다. 루트/파일 트리·
다중 탭·실행 없는 선언/import 색인/검색·원본 진단 이동, 외부 변경·안전 저장,
모든 탭의 schema v3 복구와 빌드 의존 목록/지문 재검증을 연결했다.
전체 LSP·동적 import 해석·native Lua와 게임/배포 인수는 완료 범위가 아니다.
상세 실행·검증 결과와 상한은 위 문서를 따른다.

### EP6. 결과·품질·출시

- [ ] FR-107 게임 실행 인자 조사·포트 또는 수동 fallback·출력별 관찰 기록
- [ ] FR-226 선택 codec/게임 사운드와 FR-227 이미지 출력의 feasibility·라이선스·상한 조사 후 출시 포함 여부 결정
- [ ] PAR-14/15, 개인정보 로그·접근성/DPI·초보 과제·성능/메모리·깨끗한 Windows M8 게이트
- [ ] 기능별 구현/자동/앱/게임/배포 판정과 알려진 미지원·마이그레이션을 릴리스 문서에 명시

각 코드 작업은 설명이 필요한 참조 재매핑/footprint/ISOM 부분에 계약 주석을
붙이고 포맷·analyze·test와 변경 유형별 추가 게이트를 수행한다. 일반 데이터와
native EUD 실행 경계, 원본·unknown CHK 보존 정책은 어떤 단계에서도 완화하지 않는다.
