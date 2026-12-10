<p align="center">
  <img src="docs/icon.png" width="128" alt="LCD Timer 아이콘">
</p>

<h1 align="center">LCD Timer for Mac</h1>

<p align="center">
  오래된 전자기기의 LCD 화면처럼 생긴 미니멀한 macOS 타이머 앱
</p>

<p align="center">
  <img src="docs/screenshot.png" width="720" alt="LCD Timer 스크린샷">
</p>

## 특징

- **막대 게이지**: 왼쪽 LCD의 검정 막대 20개가 남은 시간에 비례해서 하나씩 사라져요.
- **7세그먼트 숫자**: 오른쪽 LCD에 남은 시간을 보여줘요. 꺼진 조각이 옅게 비치는 LCD 느낌까지 살렸어요.
  - 1시간 이하는 **분.초** (`60.00`)
  - 1시간을 넘게 설정하면 **시.분.초** (`1.30.00`), 최대 9시간 59분 59초
- **종료 알림**: 0이 되면 소리가 나고 숫자가 깜빡여요.
- **항상 위에 표시**: 다른 창 위에 띄워 둘 수 있어요.
- 외부 라이브러리 없이 SwiftUI만으로 만들었어요.

<p align="center">
  <img src="docs/screenshot-hours.png" width="720" alt="1시간이 넘는 타이머">
</p>

## 설치

### 필요한 것

- macOS 15 (Sequoia) 이상
- [Xcode](https://apps.apple.com/app/xcode/id497799835) 또는 Xcode Command Line Tools (`xcode-select --install`)

### 설치 방법

```sh
git clone https://github.com/pomiboy/LCD-Timer-for-Mac.git
cd LCD-Timer-for-Mac
./build-app.sh --install
```

빌드가 끝나면 `/Applications/LCDTimer.app`에 설치되고, Launchpad나 Spotlight에서 **LCD Timer**로 실행할 수 있어요.

설치 없이 앱만 만들려면 `./build-app.sh`를 실행하세요. 프로젝트 폴더에 `LCDTimer.app`이 생겨요.

> 자기 맥에서 직접 빌드한 앱이라 "확인되지 않은 개발자" 경고 없이 바로 실행돼요.

### 업데이트

```sh
git pull
./build-app.sh --install
```

## 사용법

| 동작 | 방법 |
|---|---|
| 시작 / 일시정지 | ▶ 버튼 또는 <kbd>Space</kbd> |
| 리셋 | ↺ 버튼 또는 <kbd>R</kbd> |
| 시간 설정 | ⏱ 버튼 → 시/분/초 조절 또는 5·25·60·90분 프리셋 |
| 항상 위에 표시 | 📌 버튼 |
| 창 이동 | 틀의 빈 곳을 잡고 끌기 |
| 종료 | <kbd>⌘</kbd> <kbd>Q</kbd> |

## 개발

```sh
swift build        # 빌드
swift run          # 실행
swift test         # 테스트
```

Xcode에서 `Package.swift`를 열어 편집하고 실행할 수도 있어요.

| 파일 | 역할 |
|---|---|
| `LCDTimerApp.swift` | 앱 진입점, 테두리 없는 타이머 창 생성 |
| `TimerModel.swift` | 남은 시간 계산, 시작/정지/리셋, 표시 형식 |
| `ContentView.swift` | 전체 배치와 버튼 |
| `LCDPanel.swift` | 회색 LCD 화면 부품 |
| `BarGaugeView.swift` | 막대 게이지 |
| `SevenSegmentView.swift` | 7세그먼트 숫자 |
| `TimeSettingView.swift` | 시간 설정 팝업 |
| `AppIcon.swift` | 앱 아이콘 (빌드할 때 코드로 그려서 만든다) |

화면 디자인을 이미지로 확인하려면 `swift run LCDTimer --snapshot snapshots`를 실행하세요.

## 라이선스

[MIT](LICENSE)
