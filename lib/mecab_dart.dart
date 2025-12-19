/// MeCab 일본어 형태소 분석기 Flutter FFI 바인딩
///
/// ipadic, ipadic-NEologd, unidic-NEologd 사전을 지원합니다.
///
/// 사용 예시:
/// ```dart
/// final mecab = Mecab();
/// await mecab.init('/path/to/mecab-ipadic-neologd', true);
///
/// final tokens = mecab.parse('日本語を勉強しています');
/// for (final token in tokens) {
///   print('${token.surface}: ${token.pos}');
/// }
///
/// mecab.destroy();
/// ```
library mecab_dart;

export 'src/mecab.dart';
export 'src/token_node.dart';
