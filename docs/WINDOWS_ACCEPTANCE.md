# Windows Release 인수 기록 · 2026-12-29

## 계획

실제 Windows의 배율과 고대비 신호를 같은 편집기 프로세스의 Flutter 뷰,
MediaQuery 및 Material 테마와 대조한다. 자체 제작 맵과 로컬 프리뷰를
이용해 사용자 원본 및 설정과 분리된 환경에서 저장과 제거를 확인한다.
Windows x64, Flutter 3.47.5, Dart 3.13.4, PowerShell 7.7에서 수행했다.
아래 명령은 프로젝트 루트에서 하나씩 실행한다. 검증용 진입점이 Release
실행 파일을 일시적으로 대체하므로 동시에 배포하거나 빌드하지 않는다.
스크립트는 종료 시 lib/main.dart를 복원한다. 강제 중단 시에는
`flutter build windows --release --no-pub --target lib/main.dart`로 다시 빌드한다.

## 실행과 관찰

### 고대비와 DPI

`./tool/check_windows_display.ps1`은 새로 시작한 편집기 창만 각 화면으로
이동한다. **기본 명령은 시스템 배율과 고대비 설정을 변경하지 않는다.**
배율이 다른 화면을 연결한 경우에도 동일 명령으로 확인할 수 있다.
`-ObserveSeconds 30`은 마지막 화면에서 30초 동안 추가로 관찰한다.

`-CycleHighContrast`는 모든 앱에 영향을 미치는 선택 사항이다. 사용자 허용
후에만 실행한다. 이미 고대비가 켜진 환경에서는 시작하지 않는다.
SystemParametersInfoW로 현재 플래그를 읽고 켜짐 비트만 설정한다.
설정 저장 플래그 없이 변경을 알리고 finally에서 끈 뒤 상태를 재확인한다.
실행 도중 강제 종료하면 복원 코드가 실행되지 않을 수 있다.

| 같은 Release 프로세스 | Win32 DPI | Flutter 뷰 / MediaQuery DPI | Windows / Flutter / 테마 고대비 | Flutter 오류 |
| --- | ---: | ---: | --- | ---: |
| 주 화면 | 96 | 96 / 96 | 꺼짐 / 꺼짐 / 꺼짐 | 0 |
| 보조 화면 이동 | 96 | 96 / 96 | 꺼짐 / 꺼짐 / 꺼짐 | 0 |
| 보조 화면 전환 | 96 | 96 / 96 | 켜짐 / 켜짐 / 켜짐 | 0 |
| 보조 화면 복원 | 96 | 96 / 96 | 꺼짐 / 꺼짐 / 꺼짐 | 0 |

두 모니터는 각각 1920×1080이다. 모든 표본에서 클라이언트 크기는 물리·논리
1264×681이었다. 별도 프로세스에서 SystemInformation.HighContrast가 False로
복원된 것도 확인했다. 실행별 보고서는 `.dart_tool/display-<GUID>/samples.json`에
남는다. 두 화면의 배율이 같아 실제 DPI 전환은 미관찰이다. 배율은 변경하지 않았다.
위젯 테스트는 같은 Scaffold를 유지하며 100→150→200→150→100%와 테마 복귀를
검사한다. 숨김 창 내부 상태 검사만으로 패널 가독성이나 화면 잘림을 판정하지 않는다.

### 대표 맵

PowerShell 7.4 이상에서 `./tool/run_windows_regression.ps1`을 실행한다.
Release MPQ 도우미를 사용하는 통합 테스트 66건이 통과했다. 별도 LOCALAPPDATA로
실행한 Release 검증 빌드의 작업공간에서 아래 결과물을 각각 열고 활성 셸과
MapCanvas가 연결됐는지 확인했다. 다른 이름으로 저장하고 문서를 닫았다가
다시 열어 인코딩한 CHK 바이트와 입력 파일 지문을 비교했다.

| 시나리오 | 입력 | 결과 |
| --- | --- | --- |
| R01 | 신규·기존 2인 맵 | 2건 통과 |
| R02 | SCM·SCX 합성 맵 | 2건 통과 |
| R03 | batch32-none의 B 출력 | 1건 통과 |
| R05 | 외부 변경·교체 실패 후 재시도 출력 | 2건 통과 |

7건 모두 CHK 일치, 입력 지문 불변, Flutter 오류 0건이었다. 실행 결과는
`.dart_tool/maps-<GUID>/reopen-<ID>/report.json`에 남는다.
작업공간 API로 수행했으며 파일 선택 대화상자, 실제 플레이, R04 전송 UI,
실제 권한 거부 및 타 편집기에서의 재열기는 별도 인수 항목이다.

### R07 로컬 압축 해제와 제거

PowerShell 7.4 이상에서 `./tool/check_windows_preview.ps1 -Archive <ZIP경로> -ExpectedSha256 <검증값>`을 실행한다.
해시는 신뢰할 수 있는 별도 빌드 기록에서 가져온다. 이 명령은 압축을 푼
실행 파일을 시작하므로 출처가 불확실한 ZIP에 사용하지 않는다.

0.1.0+1 프리뷰 SHA-256은
`F0EAB2FB83800937BDBB4C46216E78744BD19A843C9CEDAC0A2BA315C0B5528B`였다.
새 한글·공백 경로에서 별도 APPDATA와 LOCALAPPDATA로 실행하고 8초 후 응답을
확인했다. 설치 파일 115개의 실행 전후 SHA-256이 일치했다. 시험용 압축
해제본만 제거하고 원본 ZIP과 사용자 폴더 확인 파일의 해시 보존을 확인했다.

## 판정과 남은 범위

실제 고대비 신호와 테마 적용, 동일 배율 모니터 이동, Release 맵 7건 및
개발 PC 압축 해제·제거 검사를 통과했다. 이 PC에는 Windows Sandbox가 없었다.
별도 Windows 환경에서 SDK 없이 실행, 오프라인·읽기 전용 설치, 자산·도구
누락, 복구와 이전 버전 이관은 [프리뷰 인수 절차](WINDOWS_PREVIEW.md)에 남긴다.
게임 싱글·두 클라이언트 멀티 관찰을 포함한 전체 판정은 [출시 기록](RELEASE_1_0.md)을 따른다.
