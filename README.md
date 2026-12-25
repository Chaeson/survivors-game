# Nightfall Survivors · 밤의 숲

Godot 4.7 기반의 세로 화면 생존 액션 게임입니다. 기존 `vampire-survivors` 프로토타입을 이어서 개발했으며, iOS와 Android가 게임 씬과 GDScript 코드를 공유합니다. 현재 우선 검증 대상은 USB로 연결된 iPhone입니다.

## 플레이

- 처음에는 검의 수호자, 별빛 사냥꾼, 달의 마도사를 선택할 수 있습니다. 상점에서 황혼의 추적자를 해금하면 돌아오는 원형 칼날을 쓸 수 있습니다.
- 화면 아래쪽을 누른 채 드래그하면 이동하며, 가까운 적을 자동 공격합니다.
- 적이 떨어뜨린 푸른 경험치를 모으면 3개 선택지 중 하나로 성장합니다. 생존자의 기본 공격 외에 무기를 3개까지 더 들 수 있고, 무기는 5레벨까지 오른 뒤 짝이 되는 능력을 갖추면 진화합니다. [무기와 진화 표](docs/progression.md#전투-중-무기와-진화)
- 보스는 보물 상자를, 정예는 물약·자석·폭탄 중 하나를 떨어뜨립니다. 생존자 6명은 각자 고유 특성을 가집니다. [아이템과 특성 표](docs/progression.md#바닥-아이템과-보물-상자)
- 전장 4곳과 난이도 4단계(초승달·반달·보름달·월식)가 있습니다. 새벽까지 생존하면 다음 난이도가 열립니다. [전장·난이도 표](docs/progression.md#전장)
- 30초마다 적 레벨이 오릅니다. 숲의 10개 웨이브는 각기 다른 몬스터의 외형과 이동 모션을 사용합니다.
- 45초부터 1분마다 보스가 출현합니다. 초반에는 가시숲의 군주, 후반에는 월식의 군주가 등장하며 5분을 버티면 승리합니다.
- 로비에서 **짧은 밤(5분)**과 **긴 밤(12분)**을 고릅니다. 긴 밤은 무리가 1분마다 바뀌고 보스가 1분부터 90초마다 나오며, 마지막 1분에 붉은 달이 뜹니다. 아래의 시간 설명은 짧은 밤 기준입니다. [밤의 길이 표](docs/progression.md#밤의-길이)
- 달빛 숲의 나무, 돌기둥과 석등은 자유롭게 통과할 수 있습니다.
- 우측 상단 버튼으로 일시정지합니다. 앱을 벗어날 때도 전투가 멈춥니다.
- 로비 상단이나 일시정지 화면의 **설정**에서 배경음악과 효과음 음량, 진동, 화면 흔들림을 조절합니다. 설정은 기기 내 `user://settings.cfg`에 저장합니다.
- 전투가 끝나면 결과와 달 조각을 확인하고 로비에서 다음 전투를 준비합니다.
- Mac에서는 WASD 또는 방향키, 마우스 드래그, Esc 일시정지를 지원합니다.

## 로비와 성장

생존 3초당 1개, 적 3마리 처치당 1개, 완주 시 추가 40개의 달 조각을 받습니다. 게임을 처음 시작하면 0개입니다. 전투 중 얻은 경험치는 그 판에서만 사용합니다.

- **성장**에서 공격력, 최대 체력, 이동 속도, 수집 범위를 각각 5단계까지 올립니다.
- **상점**에서 달 조각 85개로 황혼의 추적자를, 75개로 생존자 공용 보조 무기인 쌍월의 칼날을 해금합니다.
- **의상**에서 서리꽃을 60개로 해금합니다. 새벽까지 생존에 처음 성공하면 새벽의 망토를 얻습니다. 폐허의 성당에서 새벽까지 생존에 처음 성공하면 붉은 달을 얻습니다.
- 의상실의 작은 초상화를 누르면 해당 생존자가 크게 보입니다. **동작 보기**로 달리기와 공격을 확인할 수 있습니다. 잠긴 의상도 미리 볼 수 있습니다. 의상은 공격 효과와 발자취를 바꾸며 피해량과 피격 범위는 유지합니다.
- **전장**에서 폐허의 성당을 110개로 해금합니다. 적의 체력은 15%, 이동 속도는 6% 증가합니다. 석상 가고일, 촛불 망령과 두 보스인 종탑의 파수꾼, 타락한 대천사가 등장합니다. 달 조각 보상은 25% 늘어납니다.

기기 내 `user://moon_profile.cfg`에 최고 기록, 달 조각, 강화 단계, 해금 상태, 착용한 의상과 무기, 선택한 전장을 저장합니다. 첫 실행 때 기존 `user://survival_record.cfg`의 최고 기록을 가져옵니다. 앱 삭제 시 기기 내 진행 기록이 사라질 수 있습니다. [성장과 판매 방식](docs/progression.md)에서 보상 계산 예시와 해금 조건을 확인하세요.

## 밤이 깊어질 때

- 30초 이후부터 잿빛 늑대가, 후반에는 붉은 송곳니가 돌진합니다. 화살표가 나타나면 옆으로 움직이세요. 예고한 방향은 바뀌지 않습니다.
- 1분부터 보라색 고리가 있는 정예가 출현합니다. 출현 확률은 1분에 3%, 3분에 6%, 4분에 10%입니다. 정예는 같은 종류의 적보다 1.3배 크고 체력이 2배이며 경험치를 3배 줍니다.
- 가시숲의 군주는 붉은 원에 가시를 솟게 하고, 연두색 원에 가시나무 정령을 최대 두 마리 소환합니다. 월식의 군주는 방사형 마법탄과 돌진을 번갈아 씁니다. 체력이 30% 이하가 되면 광폭화해 마법탄이 8발에서 12발로 늘어납니다.
- 4분 30초부터 붉은 달이 떠오릅니다. 적 추적 속도가 10% 오르고 새 무리가 여러 방향에서 동시에 접근합니다. 4분 45초에 마지막 월식의 군주가 등장합니다. 5분까지 버티면 승리합니다.

## 로컬 실행

```sh
godot --path . --editor --import --quit
godot --path .
```

Godot 편집기로 `project.godot`를 열고 F6/F5로 실행할 수도 있습니다.

## iPhone 출시 후보

앱 이름은 **밤의 숲**입니다. 유료 앱으로 판매하며 오프라인으로 동작합니다. 광고, 추가 결제와 관련 SDK가 없고 의상 네 벌은 모두 플레이로 얻습니다. 아카이브 스크립트는 광고 SDK나 StoreKit 설정이 섞여 있으면 실패합니다.

```sh
./tools/archive-ios.sh
xcodebuild -exportArchive -archivePath build/appstore/NightfallSurvivors.xcarchive \
  -exportOptionsPlist tools/AppStoreExport.plist \
  -exportPath build/appstore/distribution -allowProvisioningUpdates
godot --path . --resolution 390x845 --fixed-fps 15 --disable-vsync --script tests/store_screenshots.gd
```

아카이브와 앱스토어 서명 IPA를 로컬에 만들며 스토어 업로드는 별도 단계입니다. `build/appstore/screenshots/`에는 임시 프로필로 플레이하며 촬영한 세로 화면 5장이 생성됩니다. 배포용 앱과 기기에서 개발 서명으로 실행하는 앱의 서명 방식이 다릅니다.

- [고객지원과 개인정보 처리방침](https://nightfall-survivors-support.vercel.app/) · [페이지 소스](store/support/index.html)
- [아이콘 원본과 제작 기록](docs/app-icon.md)

## 개발용 iPhone 빌드·설치

필요 환경: Godot **4.7 stable**, Xcode, Apple 개발 서명, 신뢰 연결과 개발자 모드가 활성화된 iPhone.

이 Mac에는 Godot 4.7 iOS 템플릿을 설치했고, 프로젝트의 `.build-tools/templates/ios.zip`에도 사본을 보관합니다. 새 Mac에서는 [공식 4.7 배포 페이지](https://godotengine.org/download/archive/4.7-stable/)의 export templates를 받아 SHA512를 검증하고, `templates/ios.zip`을 해당 프로젝트 경로와 Godot의 `export_templates/4.7.stable/` 경로에 설치하세요. [Godot iOS 내보내기 문서](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_ios.html)를 참고할 수 있습니다.

```sh
xcrun devicectl list devices
./tools/run-ios.sh <연결된-iPhone-UDID>
```

스크립트는 Godot 리소스 가져오기 → Xcode 프로젝트 생성 → 서명 빌드 → 기기 설치 → 실행을 수행합니다. 같은 앱의 데이터는 유지하고 실행 중인 게임은 다시 시작합니다.

- 기본 Apple 팀: `94X56XRSCU`. 다른 팀은 `IOS_TEAM_ID=...`로 지정합니다.
- 번들 ID: `com.chaeson.nightfallsurvivors`
- Xcode 프로젝트: `build/ios/NightfallSurvivors.xcodeproj`
- 빌드 앱: `build/DerivedData/Build/Products/Debug-iphoneos/NightfallSurvivors.app`
- `tools/finalize_ios.py`가 표시 이름과 실행 화면을 설정하고 Godot 템플릿에서 사용하지 않는 빈 권한 설명을 제거합니다.
- App Store 배포는 포함하지 않습니다. 개발 서명의 만료일은 발급된 프로비저닝 프로파일에 따릅니다.

## Android

`export_presets.cfg`에 arm64 Android 프리셋과 오프라인 권한 설정이 준비되어 있습니다. 같은 게임 코드를 사용합니다. Android SDK/JDK와 디버그 키스토어를 Godot에 설정한 다음 내보냅니다.

```sh
mkdir -p build/android
godot --headless --path . --export-debug Android build/android/NightfallSurvivors.apk
```

**Android APK 빌드와 Android 실기기 테스트는 아직 수행하지 않았습니다.**

## 검증

```sh
# 실제 씬을 사용한 입력·전투·성장·일시정지·승패·재시작 테스트
godot --headless --path . --script tests/game_smoke.gd

# 정예 확률·경험치, 회피, 보스 패턴, 붉은 달 전환
godot --headless --path . --fixed-fps 60 --script tests/nightfall_patterns.gd

# 지정한 위치와 시간에 공격을 발동해 화면 캡처
godot --path . --resolution 540x1170 --fixed-fps 30 --script tests/nightfall_preview.gd

# 화면 캡처 포함. 결과는 build/screenshots/에 저장됩니다.
godot --path . --resolution 432x936 --script tests/game_smoke.gd -- --screenshots

# 몬스터 12종의 이동 프레임과 초반·후반 전투 화면을 지정한 위치에 배치해 확인합니다.
godot --path . --resolution 540x1170 --script tests/forest_preview.gd

# 달 조각, 해금 확인, 저장과 다시 열기, 무기, 의상과 성당을 검증합니다.
godot --headless --path . --fixed-fps 60 --script tests/progression.gd
godot --path . --resolution 540x1170 --script tests/progression.gd -- --screenshots

# 전투 중 업그레이드 17종의 뽑기 규칙과 효과를 검증합니다.
godot --headless --path . --fixed-fps 60 --script tests/run_upgrades.gd

# 설정 저장, 모든 음원 파일, 사건별 효과음과 설정 화면을 검증합니다.
godot --headless --path . --fixed-fps 60 --script tests/audio.gd

# 첫 밤 안내의 순서와 한 번만 나오는지를 검증합니다.
godot --headless --path . --fixed-fps 60 --script tests/first_night.gd

# 모든 화면을 영어로 돌며 번역이 빠진 문장과 넘치는 화면을 찾습니다.
godot --headless --path . --fixed-fps 60 --script tests/english.gd

# 맹세별 레벨업 규칙, 달 조각 보너스, 로비 버튼을 검증합니다.
godot --headless --path . --fixed-fps 60 --script tests/vows.gd

# 누적 통계, 업적과 보상 수령, 도감, 영구 강화 8종을 검증합니다.
godot --headless --path . --fixed-fps 60 --script tests/chronicle.gd

# 처치 파티클, 화면 흔들림과 피격 플래시를 검증합니다.
godot --headless --path . --fixed-fps 60 --script tests/battle_fx.gd

# 바닥 아이템, 보물 상자, 생존자 고유 특성을 검증합니다.
godot --headless --path . --fixed-fps 60 --script tests/field_drops.gd

# 무기 슬롯과 레벨, 신규 무기 4종과 진화 7종을 검증합니다.
godot --headless --path . --fixed-fps 60 --script tests/arsenal.gd

# 기본 의상을 포함해 16종의 동작, 윤곽선과 전투 판정을 비교합니다.
godot --headless --path . --script tests/wardrobe.gd
godot --path . --resolution 1120x1176 --script tests/wardrobe.gd -- --screenshots

# 숲과 성당을 각각 5분씩 가속 실행합니다.
godot --headless --path . --fixed-fps 60 --script tests/soak.gd
godot --headless --path . --fixed-fps 60 --script tests/soak.gd -- --chapel

# 전장과 난이도 단계, 생존자 표를 검증합니다.
godot --headless --path . --fixed-fps 60 --script tests/expansion.gd

# 새 전장과 최고 난이도를 가속 실행합니다. --frost, --ember, --eclipse를 조합할 수 있습니다.
godot --headless --path . --fixed-fps 60 --script tests/soak.gd -- --ember --eclipse

# 긴 밤 12분을 가속 실행합니다. --focus를 붙이면 진화를 노리는 선택으로 진행합니다.
godot --headless --path . --fixed-fps 60 --script tests/soak.gd -- --long --focus

# 긴 밤의 길이, 무리, 보스, 붉은 달, 보상을 검증합니다.
godot --headless --path . --fixed-fps 60 --script tests/long_night.gd
```

테스트는 최고 기록을 저장하지 않습니다. 장시간 테스트는 플레이어 무적을 사용하며, 실기기 프레임률이나 일반 플레이 난이도를 측정하는 벤치마크는 아닙니다.

## 구조와 리소스

- `scripts/main.gd`: 게임 상태, 무기, 적 생성, 성장, 승패 처리.
- `scripts/forest_threats.gd`에서 특수 공격 차례, 바닥 예고, 회피 판정과 보스 마법탄을 관리합니다.
- `scripts/player.gd`, `enemy.gd`, `projectile.gd`, `xp_gem.gd`: 전투 구성 요소.
- `scripts/mobile_hud.gd`, `safe_area.gd`, `touch_joystick.gd`: 모바일 UI, 안전 영역, 멀티터치 이동.
- `scripts/survivor_sprite.gd`: 생존자 스프라이트 애니메이션.
- `scripts/forest_bestiary.gd`에서 레벨별 몬스터와 보스의 이동 프레임을 공유합니다. `scripts/moonlit_forest.gd`는 카메라 주변의 지형과 장식을 배치합니다.
- [레벨별 몬스터와 배경 원본 및 제작 기록](docs/forest-art.md)
- [폐허의 성당과 황혼의 추적자 제작 기록](docs/chapel-art.md)
- [기본 의상 외 12벌의 캐릭터별 원본과 생성 요청](docs/wardrobe-art.md)
- `scripts/moon_lodge.gd`와 `scripts/moon_profile.gd`가 로비와 저장을 담당합니다.
- `scripts/sound.gd`가 배경음악과 효과음을, `scripts/game_settings.gd`가 음량, 진동과 화면 흔들림 설정을 담당합니다. `scripts/battle_fx.gd`는 데미지 숫자, 처치 파티클, 화면 흔들림과 피격 플래시를 그립니다. `scripts/run_upgrades.gd`는 전투 중 카드와 무기 슬롯 규칙을, `scripts/weapon_book.gd`는 무기별 레벨 수치와 진화 조건을, `scripts/moon_spells.gd`와 `scripts/weapons/`는 무기의 발동과 효과를 담당합니다.
- `scripts/lpc_animated_sprite.gd`: 기존 LPC 스프라이트 호환 경로.
- `assets/fonts/`: Noto Sans KR 및 SIL Open Font License.
- `assets/sprites/player/survivors/`에는 생존자 6종과 의상 18벌의 투명 4×4 시트가 있습니다. 그림 전체의 제작 방법은 [아트 리메이크](docs/art-remake.md)에 있습니다.
- 기존 LPC 파일과 사용자 작업은 유지했습니다. 모바일 작업 전 주요 파일의 로컬 사본은 `.build-tools/before-mobile/`에 있습니다.

현재 버전은 플레이 가능한 프로토타입입니다. 전투 도중 저장 및 이어하기, Android 스토어 배포는 이후 개발 범위입니다. 배경음악 4곡과 효과음 33개는 모두 CC0 음원이며 [오디오 출처](credits/AUDIO_CREDITS.md)에 기록했습니다.
