# 1.0 제작 흐름과 출시 검증

2026-12-28 · 기준 e5a0e2a. [개발 계획](DEVELOPMENT_PLAN.md)의 기존 체크박스가
완료 판정의 원본이다. 새 맵과 기존 맵을 각각 끝까지 제작하고, 원본을 보존하며,
실제로 실행한 일반/EUD 출력을 구별할 수 있어야 한다. 아래 표의 부분 구현은
개별 기능이 있어도 전체 제작 흐름의 인수가 남은 경우다.

## 명세 대비 구현과 남은 작업

| 순서 | 코드·테스트에서 확인한 범위 | 다음 구현과 합격 근거 |
|---|---|---|
| A · M6.2 / EP0 | [삭제 계약](DOODAD_DELETION.md), ObjectEditingController, SaveMapController, 아래 MPQ 회귀 | 거절 사례별 선택·이력 불변 확인, 실제 카탈로그와 일치하는 입력으로 R03 외부 재저장과 통행 확인. 재현 없이 허용 범위를 넓히지 않는다. |
| B · EP1 | [배치 미리보기](PLACEMENT_PREVIEW.md), [스냅](PLACEMENT_GRID_SNAP.md), [클릭 재계산·재확인과 검사/자유 정책표](CATALOG_PLACEMENT_PREFLIGHT.md), 터렛·관계 필수 단독 배치 거절 | 지원 예외 확대에 필요한 유형별 근거와 실제 게임의 충돌·전력·크립 비교가 남는다. |
| B · M6.3 / EP2 | typed 설정 편집기, [DAT·CRGB·참조 치환](SETTINGS_TRIGGER_EDITING.md), 아래 기본값·플레이어 상속과 색상 버전 전환 회귀 | 무기·업그레이드·연구·클로킹·생산·세력·확장 색상을 한 항목만 바꿔 게임 비교한다. |
| C · M6.4~M7 / EP3~4 | [ISOM](ISOM_BRUSHES.md), [기본 도구](BASIC_EDITING_TOOLS.md), [시작 위치·소유자 경고 이동](SELECTION_NAVIGATION.md), DocumentTransferController와 전송 대화상자, 일반 트리거·브리핑 | 새/기존 맵에서 안개·시작점·자원·경사로·문자열·WAV·목표 편집과 나머지 검사 항목 이동을 연결 검증한다. 위치·문자열·사운드 ID 전후 표시, 충돌·취소·오래된 계획 폐기·단일 Undo를 R04로 확인한다. |
| C · EP5 | [소스 작업 공간](SOURCE_WORKSPACE.md), [초안 복구](EUD_SOURCE_TRANSLATION_RECOVERY.md), RecoverySnapshot | 지원 밖 표현의 원문·위치 보존과 일반 경로 외부 컴파일러 호출 0회를 검증한다. 강제 종료 후 원본/복구본 선택과 외부 변경 차단을 R05로 확인한다. |
| D · FR-107 | 일반 저장·EUD 빌드 분리, 결과 지문과 소스 재검사, Windows 결과 폴더 열기, 로컬 관찰 기록과 61개 필드 집계 | 확인된 게임 실행 경로와 실제 관찰이 남는다. |
| D · M6.3.1~2 | [EUD 보완](EUD_COMPLETION.md), 후보 61개와 공유 대상, epScript/Python 빌드 | 필드별 공유 대상·초기/실행 규칙·도구 버전·싱글/멀티 기록. 실드는 배치·생성·변신·회복별로 관찰하고 강제 보충하지 않는다. 공유 무기 대조군과 동일 출력·명령 순서의 두 클라이언트에서 주기·재사용·승패·연결을 비교한다. 미관찰 조합은 실험으로 유지한다. |
| E · M8 / EP6 | Windows Debug 빌드와 native 자동 검사 | 기준 SDK 재현, 같은 PC Release 소형/대형/다중 문서 열기·저장·드래그 p95·최대/종료 RSS 반복 측정. 20% 악화는 조사 제안이다. 키보드·고대비·DPI 100/150/200·한영·로그 비식별·고지·자산 목록·변경 기록·이전 프로젝트 이관을 검토한다. |

네이티브 Lua, 임의 코드 역변환, 전체 LSP, 실시간 전력·크립 수집은 후속이다.
FR-226 선택 코덱과 FR-227 이미지 출력은 라이선스·상한 조사 후 결정한다.
지원 범위를 축소할 경우 별도 ADR을 남기고 미검증 항목과 M8을 열어 둔다.

## A · R03 재현

Windows에서 저장소 루트 기준으로 실행한다. 내보내기 변수는 선택 사항이다.
지정하면 각 경우마다 새 하위 폴더에 자체 제작 원본 A와 앱 저장 경로로 만든
삭제본 B를 복사한다. 테스트용 합성 레시피는 실제 게임의 타일·두다드 대응을
보증하지 않는다. 로컬 카탈로그와 다르면 해당 입력의 게임 판정을 보류한다.

```powershell
flutter build windows --debug
$env:MAP_ARCHIVE_HELPER_PATH = (Resolve-Path build/windows/x64/map_archive_helper/Debug/map_archive_helper.exe).Path
$env:R03_EXPORT_DIR = Join-Path $PWD '.dart_tool/R03'
flutter test test/integration/doodad_deletion_roundtrip_test.dart
$pair = Get-ChildItem $env:R03_EXPORT_DIR -Directory -Filter 'R03-batch32-none-*' | Sort-Object LastWriteTime -Descending | Select-Object -First 1
dart tool/compare_map_sections.dart "$($pair.FullName)/A.scx" "$($pair.FullName)/B.scx"
Remove-Item Env:R03_EXPORT_DIR
```

고정 ID는 R03-모드-오버레이다. 마지막 임의 폴더 접미사는 실행 구분용이다.
오버레이는 none, pureSprite, spriteUnit이며 batch32는 none만 사용한다.

| 모드 또는 거부 사례 | 기대값 |
|---|---|
| active-single / single | (48,48) 픽셀의 DD2 상태 0 / 1 삭제, 관련 오버레이만 제거 |
| batch / batch32 | 2개 / 32개 일괄 삭제. 32개는 타일 x=1~16, y=1~2의 MTXM 3200→1, DD2 264→8바이트 |
| mixed / unit-addon / unit-nydus / location / all | 선택 스프라이트와 해당 유닛 관계·미참조 위치 처리, 미선택 위치 보존 |
| neighbor, neighbor-other, neighbor-candidates 각각 -single / -batch | 같은 종류·다른 종류·복수 후보 이웃의 원시 DD2, 지형, 잔존 THG2 보존 |
| 거부 33개 / 귀속 불명 / 복원 근거 부족 | doodad_batch_deletion_test 및 doodad_deletion_plan_test를 참조한다. 앱에서 바이트·선택·Undo 깊이 불변을 각각 기록한다. |

성공 시 삭제 직후 Undo 깊이 1, Undo 원문 복원, Redo와 B 재열기 CHK 일치,
A 바이트 불변을 검사한다. 외부 비교는 A 복사본에서 같은 선택·삭제·Undo·Redo
후 S로 저장하고 B를 외부에서 C로 별도 저장한다. 앱에서 S와 C를 열고 위
명령의 두 인수를 B/S, B/C로 바꿔 비교한다. SHA-256과 섹션 이름 순서,
동명 섹션 출현 순번별 길이·지문, 공통 구간에서 다른 레코드 수와 앞 32개
인덱스를 출력한다. 좌표는 왼쪽 DIM 기준이다. 삽입·삭제로 밀린 레코드는
객체 종류·소유자·관계·위치 참조를 대조한다. 도구는 의미 동등성이나 MPQ
내 다른 리소스의 일치 여부를 판정하지 않는다. 게임에서 B/C 통행과 잔상을 확인한다.

## B · 설정 조합

[60개 회귀](../test/domain/chk/settings_defaults_matrix_test.dart)는 각 행의 세 쌍에
정상·누락·중복·1바이트 부족·1바이트 초과를 적용한다. 정상은 기본→사용자→기본
변경 시 대상 설정 섹션만 수정한다. 별도로 플레이어 섹션에서 편집 가능한 마지막
플레이어 P8의 마지막 항목 상속 비트만 바꾸고 같은 값 재적용 시 무변경,
복귀 시 미지 섹션 포함 전체 바이트 일치를 검사한다. 나머지는
대상 설정 섹션 편집 거부와 원문 보존을 확인한다.

| VER | 유닛 / 사용 | 업그레이드 / 레벨 | 기술 / 연구 |
|---|---|---|---|
| 63 | UNIS / PUNI | UPGS / UPGR | TECS / PTEC |
| 206 | UNIx / PUNI | UPGx / PUPx | TECx / PTEx |

추가 3건은 VER 205에서 P8의 사용자 색상을 지정해 206으로 전환한다.
COLR·미지 섹션·위 확장 설정 쌍의 바이트 보존과 전환 후 편집 대상을 확인한다.
별도 배치 회귀 4건은 합성 capability의 Subunit 및 관계 필수 플래그 각각에
대해 UNIT·THG2의 미리보기와 실제 명령이 같은 코드로 거절되고 세션·Undo가
유지되는지 확인한다. 특정 ID 전체에 대한 예외 허용을 추가하지 않는다.

## B·C 자동 검증 기록

2026-12-28 Windows, Flutter 3.47.5 / Dart 3.13.4. 기준 SDK 3.44.8 검증은
별도다. B 단계에서 Windows 빌드와 병행한 전체 실행 중 지형 분석·객체
스프라이트·트리거 변환 시간 상한을 초과했다. 상한을 변경하지 않고 성능
테스트를 순차 실행해 23개 통과, 이후 단독 전체 실행에서 2,887개 통과와
135개 조건부 건너뜀을 확인했다. Release 성능 측정으로 사용하지 않는다.

C 단계는 Windows Debug의 MAP_ARCHIVE_HELPER_PATH와 SDK의 DART_EXECUTABLE_PATH를
지정하고 아래 test/integration 파일을 순차 실행했다. 9건 통과이며 전체
테스트와 합산하지 않는다. 개별 자동 검증으로 R01~07 통합 판정을 대체하지 않는다.

| 관련 범위 | 테스트 파일 | 확인한 동작 |
|---|---|---|
| R01·02 | new_map_roundtrip_test, settings_trigger_archive_smoke_test | 신규 MPQ·사운드 저장과 재열기, 기존 출력 보호, CRGB·트리거 치환 바이트 보존 |
| R04 | document_transfer_roundtrip_test, mixed_document_transfer_roundtrip_test, multi_map_workspace_roundtrip_test | 일반 트리거·PCM 참조, raw/ISOM 두다드와 오버레이, 원본 둘 보존, 비활성 문서 Save As와 Undo 분리 |
| 일반 제작 | trigger_script_archive_smoke_test | 세 언어의 동일 일반 맵 저장 결과와 원본 보존 |
| R05 | autosave_roundtrip_test, trigger_draft_crash_recovery_test | 편집 맵·WAV 복구와 Save As, 테스트 작성 프로세스 강제 종료 후 정상 초안 복구와 불완전 세대 제외 |

## C 단계 재현과 보존 범위

Windows Debug helper를 빌드한 뒤 저장소 루트에서 아래 두 파일을 실행한다.
UMS_ACCEPTANCE_DIR은 선택 사항이다. 지정하면 매번 새 폴더를 만들어 성공한
제작·저장 사례의 결과와 기존 맵 입력 복사본을 내보낸다. 사용자 맵은 읽지 않는다.

```powershell
$env:MAP_ARCHIVE_HELPER_PATH = (Resolve-Path build/windows/x64/map_archive_helper/Debug/map_archive_helper.exe).Path
$env:UMS_ACCEPTANCE_DIR = Join-Path $PWD '.dart_tool/ums-acceptance'
flutter test -j 1 test/integration/ums_creation_roundtrip_test.dart test/integration/document_transfer_roundtrip_test.dart
Remove-Item Env:UMS_ACCEPTANCE_DIR
```

- R01은 신규 세션과 자체 제작 SCX 재열기에서 같은 명령을 사용한다.
  32×32 맵의 타일 (4,8)~(24,8)을 칠하고 P1 안개를 해제한다. 시작 위치는
  (128,256)과 (896,768), P1 유닛 #0은 (176,272), 목표 위치 #1은
  (736,224)~(800,320)이다. P1의 Bring 1 이상 → Victory와 P1·P2의
  브리핑 텍스트→WAV→대기 순서, 문자열과 사운드 참조를 다시 읽는다.
  편집 전체 Undo/Redo를 거친 뒤 저장한다. helper가 없으면 메모리 제작만 실행한다.
  합성 타일과 유닛 자료, 10ms 무음 PCM이므로 실제 통행·소리·승패는 별도 확인한다.
- R02는 VER 63의 최소 합성 SCM과 VER 205 SCX에서 P2 종족만 1→2로
  바꾼다. SIDE 한 바이트 외 전체 CHK, 한글 문자열, 두 XTRA 사이의 ZZZZ,
  WAV 리소스 및 원본 지문을 검사한다. 최소 SCM은 보존 검사용이며 게임 호환
  판정에 사용하지 않는다.
- R04는 미리보기를 취소하고, 준비된 대상에 같은 사운드 경로를 대문자로
  등록해 기존 계획과 새 충돌 계획을 모두 거절한다. 충돌 원인을 Undo한 뒤
  재시도한다. 이동한 위치 #6의 새 ID, 이름의 원시 바이트와 사운드 참조,
  대상의 단일 Undo 및 두 원본 지문을 검사한다.
- R05는 테스트 전용 임시 대상에 저장 중 외부 바이트 추가와 백업 직후
  접근 거부 오류를 각각 주입한다. 외부 변경 보존 또는 백업 복원, 문서·이력
  불변, 명시적 재시도를 확인한다. 실제 Windows ACL 변경은 수행하지 않는다.
  Save As 취소·동시 요청에는 이전 출력이 반환되지 않는다.

## D 단계 결과 확인

테스트 메뉴에서 일반 맵은 기존 Save As, EUD는 준비된 빌드 명령을 사용한다.
단순 컴파일러 종료 코드로 결과를 만들지 않는다. 검증과 승격에 성공한 출력만
MapTestArtifact에 담는다. EUD는 빌드 ID·도구 버전·베이스와 진입 소스 지문을
포함한다. 설정 전용 빌드의 진입 소스는 없다. TestMapController는 이번 요청의
결과와 활성 문서 상태를 대조하며 지문 조회 전후에 다시 확인한다.
저장 도중 새 편집이 남은 경우, 실패·취소·과거 결과에는 새 실행 경로를 안내하지
않는다. 대화상자에 표시된 SHA-256은 확인 당시의 값이다. 안내·폴더 열기·기록
직전에 EUD 베이스와 진입 파일, 빌드 시 고정한 소스 작업공간의 파일 수·상대
경로·리비전을 다시 확인한다. 설정 전용은 베이스만 확인한다. 소스 빌드에
목록이 없으면 테스트를 허용하지 않는다. 작업공간 밖의 외부 도구 의존성이나
사용자가 수동으로 게임을 여는 순간까지 감시하지 않는다.

### 로컬 관찰 기록

결과 창을 유지한 채 직접 게임에서 확인한 뒤 **테스트 결과 기록**에서
시나리오 ID, 게임 버전과 환경, 기대값, 관찰값, 근거, 판정(통과/실패/판정 보류)을
입력한다. 실행 여부나 판정을 추정하지 않는다. 저장 실패 시 입력을 유지한다.
각 기록은 `%LOCALAPPDATA%\blackvrice\StarCraftMapEditor\observations\<고유 폴더>\record.json`
아래 UTF-8 JSON으로 저장한다. 임시 파일을 다시 읽어 검증하고 이름을 바꾼다.
같은 결과물의 재관찰도 별도 파일이며 맵과 CHK를 수정하지 않는다.
출력 SHA-256·종류·크기·생성/기록 UTC, EUD 빌드 ID·도구 버전과 베이스/진입
지문을 함께 남긴다. 입력한 근거와 환경은 평문이므로 공유 전 확인한다.

일반 시나리오는 R01 등으로 기록한다. EUD 필드별 집계에는
`필드키/대상ID/init 또는 runtime/sp 또는 mp/사례` 형식을 사용한다.

- `unit.maxShield/0/init/sp/placed`처럼 실드 두 필드는 placed, created,
  morphed, recovered를 나눈다. 현재 실드를 강제로 채우지 않는다.
- `weapon.cooldown/1/runtime/mp/shared`는 공유 무기 ID와 대조군의 유닛 ID를
  근거에 남긴다. 두 클라이언트의 출력 지문·명령 순서를 맞추고 각 환경과
  주기·재사용·승패·연결을 별도로 기록한다. 숫자는 입력 형식 예시다.

`dart run tool/eud_observation_matrix.dart`로 로컬 기록을 읽는다. 별도 관찰
루트 경로를 인수로 줄 수 있다. 표준 출력 JSON에서 61개 필드마다 init/sp,
init/mp, runtime/sp, runtime/mp의 기록을 나열한다. 빈 배열은 미관찰이다.
일반 맵은 제외하며 잘못된 형식·대상 범위·읽기 오류 등은 skipped로 집계한다.
결과의 일치나 호환성을 자동 판정하지 않는다.

## Windows Release 오류 기록과 포맷 기준

Windows Release에서 Flutter 프레임워크 및 루트 isolate의 처리되지 않은
오류를 기존 핸들러에 넘기기 전, 종류별 마지막 보고서를
`%LOCALAPPDATA%\blackvrice\StarCraftMapEditor\failures`의 framework.json과
dispatcher.json에 각각 보관한다. UTC·고정 오류 분류와 앱 패키지 상대 코드 위치
최대 8개만 허용한다. 원문·인자·함수명·사용자 경로와 원시 스택은 보고서에서
제외한다. 자동 전송은 없다. 권한 오류 시 기존 오류 처리를 유지한다.
네이티브 크래시 덤프, 자식 프로세스 로그와 기존 콘솔 출력은 이 범위에 포함되지 않는다.

Flutter 3.44.8 태그가 가리키는 엔진 0cd610717bde95fd88343c64f81c11ba4e5c0010의
Dart 3.12.2로 기존 인프라 테스트 6개의 포맷 차이를 재현한 뒤 별도 정리했다.
638개 파일 기준 Dart 3.12.2 포맷 차이 0건, 설치된 Flutter 3.47.5/Dart
3.13.4에서는 기존 3개와 위 6개가 다르다. 기준 Flutter 전체 빌드와
테스트는 별도 검증이 필요하다.

Windows x64 로컬 스모크(Flutter 3.47.5)는 Debug와 Release 빌드 후 각각
숨김 실행하여 응답을 확인했다. Release 시작 8초 뒤 작업 집합 175,222,784
바이트, 당시까지 최대 204,058,624바이트였다. 맵을 열지 않은 단일 표본이므로
편집 성능의 기준값으로 사용하지 않는다. 실제 소형·대형·다중 문서에서의
반복 측정과 종료 직전 메모리 확인이 남는다.

## Windows 편집 성능과 접근성

### 키보드로 지형 한 칸 편집하기

1. Ctrl+N으로 새 맵을 열고 제목을 입력한다. 시작 지형을 선택한 뒤
   Ctrl+Enter로 만든다. 직접 타일을 고를 때는 Tab으로 이동하고 Enter로 선택한다.
2. F6으로 캔버스에 포커스를 두고 V로 선택 도구를 켠다. Ctrl+Home으로
   화면 중앙에 타일 커서를 놓고 Enter로 원본 타일을 선택한다.
3. Ctrl+방향키로 대상 칸까지 이동한 뒤 B와 Enter로 칠한다. Esc로 커서를
   숨기고 Ctrl+Z와 Ctrl+Y로 실행 취소와 다시 실행을 확인한다.
4. Ctrl+Shift+S로 다른 이름으로 저장한다. Ctrl+W 후 Tab으로 닫기 동작을
   선택하고 Enter로 확인한다. Ctrl+O로 저장본을 다시 열어 변경한 칸을 확인한다.

### 화면 이동과 배율

[Release 측정 절차와 결과](performance/WINDOWS_RELEASE_MAPS.md)는 합성 SCX의
열기·저장·드래그·메모리를 다룬다. 실제 사용자의 대형 맵과 별도로 관리한다.

캔버스에 포커스가 있으면 테두리를 표시한다. 중앙 기준 + 또는 = 키로 확대,
- 키로 축소, Home으로 초기화한다. 확대 중 화살표로 32 논리 픽셀씩 이동하며
Shift를 누르면 128로 늘린다. 편집 드래그·객체 배치 중과 Ctrl/Alt/Meta 조합은
이 단축키에서 제외한다. 고대비 모드는 Material 테마와 캔버스 포커스에 적용한다.
1280×720 논리 크기의 시작 화면에서 배율 1→1.5→2→1.5→1과 고대비
전환을 모의했다. [실제 Windows 검사](WINDOWS_ACCEPTANCE.md)에서 고대비
꺼짐→켜짐→꺼짐과 패널 포커스, 물리 키보드 이동을 확인했다. 두 모니터가
모두 96 DPI였다. 다른 배율 사이의 이동은 보류했다.

Windows Release 빌드 후 저장소 루트에서 `dart run tool/check_windows_notices.dart`를
실행한다. 참고 고지 3건은 저장소 원문과, 네이티브 고지 10건은 저장소와
Windows x64 빌드의 _deps 원문과 대조한다. 해당 빌드의 SDK와 패키지 캐시,
.dart_tool/package_graph.json 및 package_config.json이 필요하다.
런타임 의존성만 재귀 순회하여 NOTICES 또는 LICENSE의 구성요소 이름과
본문 쌍을 Flutter NOTICES.Z와 대조한다. flutter_localizations는 Flutter
공통 고지를 사용하며 sky_engine은 개별 구성요소 단위로 검사한다.
EUD 파일은 내장 목록의 크기와 SHA-256으로 검증한다. 배포물의 실행 파일은
실행하지 않는다. 고지 누락·변조 검사와 배포 권리 검토는 구분한다.

2027-01-01 현재 로컬 프리뷰 0.1.0+1은 Release 폴더와 새로 압축 해제한
ZIP에서 각각 고지 13건, 런타임 의존성 15개의 구성요소·본문 1,707쌍,
EUD 파일 86건이 일치했다. ZIP의 전체 115개 파일도 빌드 목록과 일치했다.
검사한 ZIP SHA-256은 `569D2C0888D4DA07B2CBC8C649579F6AC8BFCFB49614FB4804D26BF79951FEB6`이다.
정식 배포 후보를 새로 만들 때 그 산출물에 대해 다시 실행한다.

## 출시 기록

PAR-01~15, ML-01~12를 유지한다. 각 실행에 ID·출력 지문·환경/버전·기대값·관찰값·근거를
남긴다. 아래 미실행은 이번 회차에 통합 시나리오를 수행하지 않았다는 뜻이다.
필수 칸 미실행·실패, 원본 변경·유실·동기화 오류가 있으면 해당 범위 출시는 보류한다.

| ID와 합격 관찰 | 구현 | 자동 | 앱 | 외부 | 싱글 | 멀티 | 배포 |
|---|---|---|---|---|---|---|---|
| R01 신규 2인 통로, 양측 브리핑·소리, P1 진입 후에만 승리·P2 대기 | 부분 | 제작·재열기 통과 | 신규·기존 결과 재저장 통과 | — | 미실행 | 미실행 | — |
| R02 기존 SCM/SCX 한 설정 변경, 한글·중복·미지·WAV·원본 보존 | 부분 | 합성 입력 통과 | SCM·SCX 재저장 통과 | 미실행 | 미실행 | — | — |
| R03 혼합 삭제와 이웃·지형 보존 | 부분 | A/B 통과 | batch32 B 재저장 통과 | 미실행 | 미실행 | — | — |
| R04 두 문서 트리거·위치 충돌 취소 후 재시도와 Undo | 부분 | PCM 경로 충돌·재시도 통과 | 미실행 | 미실행 | 미실행 | — | — |
| R05 대상 변경·권한 오류·빌드 실패·복구 후 과거 출력 차단 | 부분 | 저장 오류·복구 개별 통과 | 재시도 결과 재저장 통과 | — | — | — | — |
| R06 실드·사거리·공유 무기 대조군 일치 | 부분 | 미실행 | 미실행 | — | 미실행 | 미실행 | — |
| R07 SDK 없는 일반 사용자 설치→R01·EUD→복구→제거 후 파일 보존 | 부분 | 개발 PC 시험본 제거·보존 통과 | ZIP 실행 응답 | — | 미실행 | — | 별도 PC 미실행 |

— 는 해당 시나리오의 필수 관찰 대상이 아니다. R07은 읽기 전용 설치 폴더,
오프라인, 한글·공백 경로, 자산 없음, 도구 누락과 복구 안내를 각각 확인한다.
