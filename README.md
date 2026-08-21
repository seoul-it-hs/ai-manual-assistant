# AI 매뉴얼 챗봇

제품 사용 설명서 PDF를 선택하고 Gemini에게 매뉴얼 내용을 질문하는 Flutter 앱입니다.

이 문서는 **Flutter가 한 번도 설치되지 않은 Windows PC**에서 시작해 Android 앱을 실행하는 과정을 설명합니다. 이 프로젝트는 Android 실행을 기준으로 하며, iPhone·웹·Windows 데스크톱·Firebase·데이터베이스·배포 설정은 다루지 않습니다.

## 0. 전체 순서

1. Git for Windows 설치
2. VS Code 설치 및 Flutter 확장 설치
3. Flutter SDK 설치
4. Android Studio와 Android SDK 설치
5. Android Emulator 또는 실제 스마트폰 준비
6. Android 라이선스 동의와 `flutter doctor` 점검
7. GitHub에서 프로젝트 clone
8. `flutter pub get` 실행
9. Gemini API 키 준비
10. 앱 실행과 테스트

| 도구 | 역할 |
|---|---|
| Git | GitHub에서 코드를 내려받음 |
| VS Code | Flutter 코드를 작성하고 실행함 |
| Flutter SDK | Flutter 앱을 빌드하고 실행함 |
| Android Studio | Android SDK와 Emulator를 준비함 |
| Emulator | PC 안에서 앱을 실행하는 가상 스마트폰 |
| Gemini API 키 | PDF 질문 기능을 사용할 때 필요한 비밀 값 |

## 1. Git for Windows 설치

1. [Git for Windows 공식 설치 페이지](https://git-scm.com/install/windows)를 엽니다.
2. Windows 64비트 설치 파일을 내려받아 실행합니다.
3. 대부분의 화면에서는 기본값을 유지하고 `Next`를 누릅니다.
4. 다음 항목이 나오면 반드시 선택되어 있는지 확인합니다.

   ~~~text
   Git from the command line and also from 3rd-party software
   ~~~

   이 옵션이 Git을 Windows PATH에 등록합니다.

5. 설치가 끝나면 PowerShell을 새로 열고 확인합니다.

~~~powershell
git --version
~~~

버전 번호가 출력되면 성공입니다.

## 2. VS Code와 Flutter 확장 설치

### VS Code

1. [VS Code 공식 Windows 설치 안내](https://code.visualstudio.com/docs/setup/windows)를 엽니다.
2. `User setup` 설치 파일을 내려받습니다.
3. 설치 파일을 실행하고 기본값으로 설치합니다.
4. VS Code를 실행합니다.

### Flutter 확장

1. VS Code 왼쪽의 퍼즐 모양 `Extensions`를 누릅니다.
2. `Flutter`를 검색합니다.
3. 게시자가 `Dart Code`인 Flutter 확장을 설치합니다.
4. Dart 확장도 함께 설치되었는지 확인합니다.

## 3. Flutter SDK 설치

Flutter 확장만 설치해서는 Flutter SDK가 설치된 것이 아닙니다.

### 방법 A: VS Code로 설치하기 (추천)

1. VS Code에서 `Ctrl + Shift + P`를 누릅니다.
2. `Flutter: New Project`를 선택합니다.
3. Flutter SDK 위치를 묻는 화면에서 `Download SDK`를 선택합니다.
4. 다음처럼 사용자 권한으로 쓸 수 있는 위치를 선택합니다.

   ~~~text
   C:\src\flutter
   ~~~

   `C:\Program Files`처럼 관리자 권한이 필요한 폴더는 피합니다.

5. `Clone Flutter`를 누릅니다.
6. 완료되면 `Add SDK to PATH`를 누릅니다.
7. VS Code와 PowerShell을 모두 닫았다가 다시 엽니다.

공식 안내: [Install Flutter using VS Code](https://docs.flutter.dev/install/with-vs-code)

### 방법 B: 수업 PPT의 Chocolatey 방식

A와 B를 둘 다 설치하지 말고 한 가지 방법만 선택합니다.

1. [Chocolatey 공식 설치 안내](https://chocolatey.org/install)에 따라 Chocolatey를 설치합니다.
2. 관리자 권한 PowerShell에서 실행합니다.

~~~powershell
choco install flutter -y
~~~

3. 설치가 끝날 때까지 창을 닫지 않습니다.
4. PowerShell을 새로 열고 확인합니다.

~~~powershell
flutter --version
dart --version
~~~

`429 Too Many Requests`가 나오면 반복 실행하지 말고 잠시 기다린 뒤 한 번만 다시 실행합니다. Chocolatey가 어렵다면 방법 A를 사용합니다.

이 프로젝트는 Dart SDK 3.13.0 이상을 요구합니다.

## 4. Android Studio와 Android SDK 설치

1. [Android Studio 공식 설치 페이지](https://developer.android.com/studio/install.html)를 엽니다.
2. Windows용 `.exe`를 내려받아 실행합니다.
3. Android Studio와 Android Virtual Device가 선택되어 있는지 확인합니다.
4. 기본값으로 설치합니다.
5. 첫 실행 Setup Wizard에서는 `Standard` 설치를 선택합니다.
6. 약관에 동의하고 SDK 다운로드가 끝날 때까지 기다립니다.

VS Code는 코드 작성에, Android Studio는 Android SDK와 Emulator 준비에 사용합니다.

### SDK Platforms

Android Studio에서 다음 메뉴로 이동합니다.

~~~text
More Actions → SDK Manager
~~~

프로젝트를 열었다면 `Tools → SDK Manager`를 사용해도 됩니다.

1. `SDK Platforms@@ 탭을 엽니다.
2. 현재 수업 자료 기준으로 `Android API Level 36@@을 선택합니다.
3. 공식 Flutter 안내에 더 최신 안정 API가 표시되면 그 안내를 우선합니다.
4. `Apply` → `OK` → 설치 완료 대기 → `Finish` 순서로 진행합니다.

### SDK Tools

다음 항목을 선택합니다.

~~~text
Android SDK Build-Tools
Android SDK Command-line Tools (latest)
Android Emulator
Android SDK Platform-Tools
CMake
NDK (Side by side)
~~~

특히 `Android SDK Command-line Tools (latest)`와 `Android SDK Platform-Tools`가 빠지면 라이선스 확인이나 기기 연결이 실패할 수 있습니다.

공식 안내: [Set up Android development](https://docs.flutter.dev/platform-integration/android/setup)

## 5. Android 라이선스와 Emulator

### 라이선스 동의

PowerShell에서 실행하고 모든 질문에 `y`를 입력합니다.

~~~powershell
flutter doctor --android-licenses
~~~

다음 문장이 나오면 성공입니다.

~~~text
All SDK package licenses accepted.
~~~

### Emulator 만들기

1. Android Studio에서 `More Actions → Device Manager`로 이동합니다.
2. `Create Device@@ 또는 `+`를 누릅니다.
3. `Phone`을 선택합니다.
4. 기기 모델을 선택하고 `Next`를 누릅니다.
5. Android System Image를 선택하거나 다운로드합니다.
6. x64 PC는 x86_64 이미지, ARM PC는 ARM64 이미지를 선택합니다.
7. 가능하면 `Google APIs`가 포함된 이미지를 선택합니다.
8. `Additional settings@@에서 Graphics acceleration을 `Hardware`로 설정합니다.
9. `Finish`를 누릅니다.
10. Device Manager에서 ▶ 버튼을 눌러 Emulator를 실행합니다.

Emulator가 느리면 BIOS/UEFI에서 CPU 가상화(Intel VT-x 또는 AMD-V)가 켜져 있는지 확인합니다. 실제 Android 스마트폰을 USB로 연결해도 됩니다.

## 6. 설치 상태 점검

~~~powershell
git --version
flutter --version
dart --version
java -version
flutter doctor -v
~~~

`flutter doctor -v`에서 다음 항목을 확인합니다.

~~~text
Flutter
Android toolchain
Android Studio
~~~

Android 실행에 필요한 항목의 오류를 모두 해결합니다. `[!]` 또는 `[✗]`가 있으면 그 줄의 안내를 따라 조치한 뒤 `flutter doctor`를 다시 실행합니다.

Android Studio에 포함된 Java 17을 사용하는 경우 별도의 Java를 설치하지 않아도 됩니다. Java 오류가 나오면 `java -version`와 `flutter doctor -v`의 Java 경로를 확인합니다.

## 7. GitHub에서 프로젝트 내려받기

이 단계에서는 새 프로젝트를 만들지 않습니다. 이미 만들어진 프로젝트를 clone하므로 `flutter create`를 실행하지 않습니다.

1. GitHub 저장소의 `Code` 버튼을 누릅니다.
2. `HTTPS` 주소를 복사합니다.
3. PowerShell에서 저장할 폴더로 이동합니다.

~~~powershell
cd $HOME\Documents\GitHub
~~~

4. 아래 주소를 실제 저장소 주소로 바꾸어 실행합니다.

~~~powershell
git clone https://github.com/YOUR_GITHUB_ID/ai-manual-assistant.git
cd ai-manual-assistant
~~~

5. VS Code로 엽니다.

~~~powershell
code .
~~~

6. 패키지를 설치합니다.

~~~powershell
flutter pub get
~~~

패키지를 하나씩 설치하지 않습니다. `pubspec.yaml`과 `pubspec.lock`을 기준으로 `flutter pub get`이 필요한 패키지를 자동으로 준비합니다.

`android/local.properties`, `.dart_tool`, `build`는 PC별 설정 또는 자동 생성 파일입니다. 직접 만들거나 GitHub에 올리지 않습니다.

## 8. Gemini API 키 만들기

1. [Google AI Studio API 키 페이지](https://aistudio.google.com/app/apikey)를 엽니다.
2. Google 계정으로 로그인합니다.
3. `Create API key`를 눌러 키를 만듭니다.
4. 키를 복사해 안전한 곳에 보관합니다.
5. 가능하면 Gemini API 사용으로 제한합니다.

공식 안내: [Using Gemini API keys](https://ai.google.dev/gemini-api/docs/api-key)

### 반드시 지킬 보안 규칙

- API 키는 비밀번호처럼 취급합니다.
- GitHub, 채팅, 화면 공유, 스크린샷에 실제 키를 남기지 않습니다.
- Dart 코드에 실제 키를 직접 작성하지 않습니다.
- 실제 서비스나 공개 배포 앱에서는 모바일 앱에 API 키를 넣지 말고 별도 서버를 사용합니다.
- 키가 노출되면 Google AI Studio에서 즉시 폐기하고 새 키를 만듭니다.
- 선택한 PDF 내용은 Gemini API로 전송될 수 있으므로 개인정보가 든 문서를 사용하지 않습니다.

## 9. API 키를 앱에 전달하기

중요: 이 앱은 `.env` 파일을 읽지 않습니다. 다음 `--dart-define` 값으로만 API 키와 모델명을 전달합니다.

~~~text
GOOGLE_GENAI_MODEL
GOOGLE_GENAI_API_KEY
~~~

현재 커밋된 `.vscode/launch.json`에는 다음 자리표시자가 있습니다.

~~~text
GOOGLE_GENAI_MODEL=gemini-3.6-flash
GOOGLE_GENAI_API_KEY=YOUR_GEMINI_API_KEY_HERE
~~~

### 방법 A: VS Code F5로 실행하기

1. VS Code에서 `.vscode/launch.json`을 엽니다.
2. `YOUR_GEMINI_API_KEY_HERE`만 실제 키로 바꿉니다.

~~~json
"--dart-define=GOOGLE_GENAI_API_KEY=YOUR_GEMINI_API_KEY_HERE"
~~~

3. 파일을 저장합니다.
4. VS Code 아래쪽에서 Android Emulator 또는 스마트폰을 선택합니다.
5. `Run and Debug`에서 `AI Manual Assistant`를 선택합니다.
6. `F5`를 누릅니다.

실제 키가 들어간 `launch.json@@을 commit하거나 push하지 않습니다. 수업이 끝나면 자리표시자 상태로 되돌립니다.

~~~powershell
git restore .vscode\launch.json
~~~

### 방법 B: PowerShell에서 한 번만 전달하기

키를 `launch.json`에 저장하지 않으려면 다음처럼 실행합니다.

~~~powershell
$geminiApiKey = "YOUR_REAL_GEMINI_API_KEY"
flutter run -d DEVICE_ID `
  --dart-define="GOOGLE_GENAI_MODEL=gemini-3.6-flash" `
  --dart-define="GOOGLE_GENAI_API_KEY=$geminiApiKey"
Remove-Variable geminiApiKey
~~~

`DEVICE_ID`는 다음 명령으로 확인합니다.

~~~powershell
flutter devices
~~~

API 키나 모델명을 바꾼 뒤에는 Hot Reload가 아니라 앱을 완전히 종료하고 다시 실행합니다. `String.fromEnvironment` 값은 빌드할 때 들어갑니다.

## 10. 기기 확인과 앱 실행

### 기기 확인

~~~powershell
flutter devices
~~~

Android Emulator 또는 실제 Android 스마트폰이 목록에 하나 이상 보이면 준비가 끝났습니다.

실제 스마트폰은 다음 순서로 준비합니다.

1. 설정에서 개발자 옵션을 켭니다.
2. USB 디버깅을 켭니다.
3. USB 케이블로 PC와 연결합니다.
4. 스마트폰의 USB 디버깅 허용 창에서 허용합니다.
5. `flutter devices`를 다시 실행합니다.

### VS Code에서 실행

1. Android 기기를 선택합니다.
2. `Run and Debug`에서 `AI Manual Assistant`를 선택합니다.
3. `F5`를 누릅니다.

### PowerShell에서 실행

~~~powershell
flutter run -d DEVICE_ID
~~~

API 키를 `launch.json`에 넣지 않았다면 9장의 방법 B처럼 `--dart-define`을 함께 전달합니다.

앱이 실행되면 다음 순서로 사용합니다.

1. `PDF 선택`을 누릅니다.
2. 질문할 PDF 매뉴얼을 선택합니다.
3. 질문 입력창에 매뉴얼 내용에 관한 질문을 입력합니다.
4. 전송 버튼을 누릅니다.

한 매뉴얼 세션에서 질문은 최대 30개까지 사용할 수 있습니다. 인터넷 연결이 없거나 API 키가 잘못되면 Gemini 답변을 받을 수 없습니다.

## 11. clone 직후 검증하기

~~~powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
~~~

- `flutter analyze`: Dart 코드 분석
- `flutter test`: 자동 테스트 실행
- `flutter build apk --debug`: Android debug APK 빌드

APK는 다음 위치에 생성됩니다.

~~~text
build\app\outputs\flutter-apk\app-debug.apk
~~~

그다음 Emulator나 스마트폰에서 앱을 실행해 PDF 선택과 질문까지 직접 확인합니다.

## 12. 자주 생기는 문제

### `'flutter' is not recognized`

1. VS Code와 PowerShell을 모두 닫았다가 다시 엽니다.
2. `flutter --version`을 다시 실행합니다.
3. 계속 실패하면 Flutter SDK의 `bin` 폴더가 PATH에 있는지 확인합니다.

예:

~~~text
C:\src\flutter\bin
~~~

### Android licenses 오류

~~~powershell
flutter doctor --android-licenses
~~~

모든 질문에 `y`를 입력합니다. 계속 실패하면 SDK Manager에서 `Android SDK Command-line Tools (latest)`를 설치합니다.

### `flutter devices`에 기기가 없음

- Emulator가 실행 중인지 확인합니다.
- 스마트폰 USB 디버깅과 허용 창을 확인합니다.
- USB 케이블을 바꾸어 봅니다.
- `flutter devices`를 다시 실행합니다.

### Java 또는 Gradle 오류

~~~powershell
flutter clean
flutter pub get
flutter build apk --debug
~~~

`android/local.properties`, `android/gradlew`, Gradle wrapper 같은 파일은 PC별 또는 Flutter가 생성하는 파일입니다. 먼저 `flutter pub get`과 빌드를 실행합니다.

### Gemini API 키가 없다는 오류

- 이름이 `GOOGLE_GENAI_API_KEY`인지 확인합니다.
- 자리표시자를 실제 키로 바꾸었는지 확인합니다.
- 키를 넣은 뒤 앱을 완전히 다시 실행합니다.
- `.env`만 만들면 작동하지 않습니다.

### Gemini 모델을 찾을 수 없음

현재 기본 모델은 `gemini-3.6-flash`입니다. Google AI Studio에서 사용할 수 있는 모델명인지 확인하고 `GOOGLE_GENAI_MODEL` 값을 바꿉니다.

### API 키를 실수로 Git에 올림

1. Google AI Studio에서 해당 키를 즉시 폐기합니다.
2. 새 키를 만듭니다.
3. 선생님에게 알립니다.
4. 이미 GitHub에 push한 키는 파일을 삭제해도 기록에 남을 수 있습니다.

## 마지막 체크리스트

- [ ] `git --version`이 출력됩니다.
- [ ] `flutter --version`과 `dart --version`이 출력됩니다.
- [ ] `flutter doctor`에서 Android 오류를 해결했습니다.
- [ ] `flutter devices`에 Android 기기가 보입니다.
- [ ] `flutter pub get`이 성공했습니다.
- [ ] Gemini API 키를 만들었습니다.
- [ ] 실제 API 키를 GitHub에 올리지 않았습니다.
- [ ] `flutter test`가 통과했습니다.
- [ ] `flutter build apk --debug`가 성공했습니다.
- [ ] 앱에서 PDF를 선택했습니다.
- [ ] PDF에 질문하고 Gemini 답변을 받았습니다.

## 공식 문서

- [Flutter를 VS Code로 설치](https://docs.flutter.dev/install/with-vs-code)
- [Flutter Android 개발환경 설정](https://docs.flutter.dev/platform-integration/android/setup)
- [Flutter VS Code 확장 사용법](https://docs.flutter.dev/tools/vs-code)
- [Android Studio 설치](https://developer.android.com/studio/install.html)
- [VS Code Windows 설치](https://code.visualstudio.com/docs/setup/windows)
- [Git for Windows 설치](https://git-scm.com/install/windows)
- [Gemini API 키 사용](https://ai.google.dev/gemini-api/docs/api-key)
