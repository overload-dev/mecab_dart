/// MeCab 형태소 분석 결과 토큰
///
/// ipadic/ipadic-NEologd 사전 기준 features 인덱스:
/// - 0: 품사 (名詞, 動詞, 助詞 등)
/// - 1: 품사 세분류1 (固有名詞, 一般, 格助詞 등)
/// - 2: 품사 세분류2
/// - 3: 품사 세분류3
/// - 4: 활용형 (一段, 五段 등)
/// - 5: 활용형태 (基本形, 連用形 등)
/// - 6: 기본형/원형
/// - 7: 읽기 (カタカナ)
/// - 8: 발음
class TokenNode {
  /// 표층형 (원문에 나타난 형태)
  final String surface;

  /// 품사 및 세부 정보 리스트
  final List<String> features;

  /// 생성자 (MeCab 출력 라인으로부터)
  TokenNode._(this.surface, this.features);

  /// MeCab 출력 라인 파싱
  factory TokenNode(String item) {
    final arr = item.split('\t');
    
    if (arr.isEmpty) {
      return TokenNode._('', []);
    }

    final surface = arr[0];
    List<String> features;

    if (arr.length >= 2) {
      features = arr[1].split(',');
    } else {
      features = [];
    }

    return TokenNode._(surface, features);
  }

  /// 품사 (예: 名詞, 動詞, 助詞)
  String get pos => features.isNotEmpty ? features[0] : '*';

  /// 품사 세분류1 (예: 固有名詞, 一般, 格助詞)
  String get posDetail1 => features.length > 1 ? features[1] : '*';

  /// 품사 세분류2
  String get posDetail2 => features.length > 2 ? features[2] : '*';

  /// 품사 세분류3
  String get posDetail3 => features.length > 3 ? features[3] : '*';

  /// 활용형 (예: 一段, 五段・ラ行)
  String get conjugationType => features.length > 4 ? features[4] : '*';

  /// 활용형태 (예: 基本形, 連用形)
  String get conjugationForm => features.length > 5 ? features[5] : '*';

  /// 기본형/원형 (예: 食べる, 見る)
  String get baseForm => features.length > 6 ? features[6] : surface;

  /// 읽기 (カタカナ)
  String get reading => features.length > 7 ? features[7] : '*';

  /// 발음
  String get pronunciation => features.length > 8 ? features[8] : '*';

  /// 명사인지 확인
  bool get isNoun => pos == '名詞';

  /// 동사인지 확인
  bool get isVerb => pos == '動詞';

  /// 형용사인지 확인
  bool get isAdjective => pos == '形容詞';

  /// 조사인지 확인
  bool get isParticle => pos == '助詞';

  /// 조동사인지 확인
  bool get isAuxiliaryVerb => pos == '助動詞';

  /// 부사인지 확인
  bool get isAdverb => pos == '副詞';

  /// 접속사인지 확인
  bool get isConjunction => pos == '接続詞';

  /// 기호인지 확인
  bool get isSymbol => pos == '記号';

  /// 고유명사인지 확인
  bool get isProperNoun => pos == '名詞' && posDetail1 == '固有名詞';

  /// MeCab 형식 문자열 출력
  String toMecabFormat() {
    return '$surface\t${features.join(',')}';
  }

  @override
  String toString() => toMecabFormat();

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TokenNode &&
        other.surface == surface &&
        _listEquals(other.features, features);
  }

  @override
  int get hashCode => surface.hashCode ^ features.hashCode;

  static bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// 품사 상수
class PartOfSpeech {
  static const String noun = '名詞';
  static const String verb = '動詞';
  static const String adjective = '形容詞';
  static const String particle = '助詞';
  static const String auxiliaryVerb = '助動詞';
  static const String adverb = '副詞';
  static const String conjunction = '接続詞';
  static const String interjection = '感動詞';
  static const String symbol = '記号';
  static const String filler = 'フィラー';
  static const String other = 'その他';

  /// 내용어 (명사, 동사, 형용사, 부사)
  static const List<String> contentWords = [noun, verb, adjective, adverb];

  /// 기능어 (조사, 조동사, 접속사)
  static const List<String> functionWords = [particle, auxiliaryVerb, conjunction];
}
