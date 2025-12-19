# mecab_dart

MeCab 일본어 형태소 분석기 Flutter FFI 바인딩

## 특징

- ✅ ipadic, ipadic-NEologd, unidic 사전 지원
- ✅ Windows, Linux, macOS, Android, iOS 지원
- ✅ 품사별 필터링 및 그룹핑 기능
- ✅ 읽기(후리가나), 기본형 추출

## 설치

### 1. pubspec.yaml에 추가

```yaml
dependencies:
  mecab_dart:
    path: ../mecab_dart  # 로컬 경로 또는 git URL
```

### 2. 네이티브 라이브러리 준비

#### Windows
`libmecab.dll`을 다음 중 하나에 배치:
- `windows/libmecab.dll`
- 앱 실행 파일과 같은 디렉토리

#### Linux
```bash
# 시스템 MeCab 설치
sudo apt install libmecab-dev mecab

# NEologd 사전 설치
git clone --depth 1 https://github.com/neologd/mecab-ipadic-neologd.git
cd mecab-ipadic-neologd
./bin/install-mecab-ipadic-neologd -n -y
```

### 3. 사전 경로 확인

```bash
# Linux
ls /usr/lib/x86_64-linux-gnu/mecab/dic/mecab-ipadic-neologd/

# Windows (예시)
dir C:\mecab\dic\mecab-ipadic-neologd\
```

## 사용법

### 기본 사용

```dart
import 'package:mecab_dart/mecab_dart.dart';

void main() async {
  final mecab = Mecab();
  
  // 초기화 (사전 경로 지정)
  await mecab.init(
    '/usr/lib/x86_64-linux-gnu/mecab/dic/mecab-ipadic-neologd',
    true,  // 품사 정보 포함
  );

  // 형태소 분석
  final tokens = mecab.parse('日本語を勉強しています');
  
  for (final token in tokens) {
    print('${token.surface}\t${token.pos}\t${token.baseForm}\t${token.reading}');
  }

  // 메모리 해제
  mecab.destroy();
}
```

### 출력 예시
```
日本語    名詞    日本語    ニホンゴ
を       助詞    を       ヲ
勉強     名詞    勉強     ベンキョウ
し       動詞    する     シ
て       助詞    て       テ
い       動詞    いる     イ
ます     助動詞  ます     マス
```

### 품사별 필터링

```dart
// 조사만 추출
final particles = mecab.extractParticles('私は猫が好きです');
// 결과: [は, が]

// 동사만 추출
final verbs = mecab.extractVerbs('食べて飲んで寝る');
// 결과: [食べ, 飲ん, 寝る]

// 명사만 추출
final nouns = mecab.extractNouns('東京駅から新幹線に乗る');
// 결과: [東京駅, 新幹線]

// 내용어만 추출 (명사, 동사, 형용사, 부사)
final contentWords = mecab.extractContentWords('美しい花が咲いている');
```

### 품사별 그룹핑

```dart
final grouped = mecab.parseGroupedByPos('私は猫が好きです');

grouped.forEach((pos, tokens) {
  print('== $pos ==');
  for (final token in tokens) {
    print('  ${token.surface} (${token.baseForm})');
  }
});
```

출력:
```
== 名詞 ==
  私 (私)
  猫 (猫)
== 助詞 ==
  は (は)
  が (が)
== 形容詞 ==
  好き (好き)
== 助動詞 ==
  です (です)
```

### 분리만 수행 (Wakati)

```dart
final words = mecab.wakati('日本語を勉強する');
// 결과: ['日本語', 'を', '勉強', 'する']
```

### 읽기/기본형 추출

```dart
// 읽기 추출
final readings = mecab.extractReadings('食べる');
// 결과: ['タベル']

// 기본형 추출
final baseForms = mecab.extractBaseForms('食べています');
// 결과: ['食べる', 'て', 'いる', 'ます']
```

## TokenNode 속성

```dart
token.surface         // 표층형 (원문)
token.pos             // 품사 (名詞, 動詞, 助詞 등)
token.posDetail1      // 품사 세분류1
token.posDetail2      // 품사 세분류2
token.posDetail3      // 품사 세분류3
token.conjugationType // 활용형 (一段, 五段 등)
token.conjugationForm // 활용형태 (基本形, 連用形 등)
token.baseForm        // 기본형/원형
token.reading         // 읽기 (カタカナ)
token.pronunciation   // 발음

// 품사 확인 헬퍼
token.isNoun          // 명사인가?
token.isVerb          // 동사인가?
token.isParticle      // 조사인가?
token.isProperNoun    // 고유명사인가?
```

## 품사 상수

```dart
PartOfSpeech.noun           // '名詞'
PartOfSpeech.verb           // '動詞'
PartOfSpeech.adjective      // '形容詞'
PartOfSpeech.particle       // '助詞'
PartOfSpeech.auxiliaryVerb  // '助動詞'
PartOfSpeech.adverb         // '副詞'
PartOfSpeech.conjunction    // '接続詞'

PartOfSpeech.contentWords   // ['名詞', '動詞', '形容詞', '副詞']
PartOfSpeech.functionWords  // ['助詞', '助動詞', '接続詞']
```

## 프로젝트 구조

```
mecab_dart/
├── lib/
│   ├── mecab_dart.dart         # 메인 export
│   └── src/
│       ├── mecab.dart          # Mecab 클래스
│       ├── token_node.dart     # TokenNode 클래스
│       └── native_bindings.dart # FFI 바인딩
├── windows/
│   ├── CMakeLists.txt
│   └── libmecab.dll            # Windows DLL (직접 배치)
├── linux/
│   └── CMakeLists.txt
├── pubspec.yaml
└── README.md
```

## 트러블슈팅

### DLL/SO를 찾을 수 없음
```
MecabException: MeCab DLL not found
```
→ 네이티브 라이브러리 파일이 올바른 위치에 있는지 확인

### 사전을 찾을 수 없음
```
MecabException: MeCab Initialization Failed: Check Pre-Route
```
→ 사전 디렉토리에 `sys.dic`, `matrix.bin` 등이 있는지 확인

### NEologd 설치 실패
→ 충분한 디스크 공간(2GB+)과 메모리(4GB+) 확인

## 라이선스

- mecab_dart: MIT
- MeCab: BSD/LGPL/GPL
- ipadic-NEologd: Apache-2.0
