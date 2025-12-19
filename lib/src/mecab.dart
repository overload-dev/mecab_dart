import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

import 'native_bindings.dart';
import 'token_node.dart';

/// MeCab 형태소 분석기
///
/// 사용 예시:
/// ```dart
/// final mecab = Mecab();
/// await mecab.init('/usr/lib/x86_64-linux-gnu/mecab/dic/mecab-ipadic-neologd', true);
///
/// final tokens = mecab.parse('日本語を勉強しています');
/// for (final token in tokens) {
///   print('${token.surface}: ${token.pos} (${token.reading})');
/// }
///
/// // 품사별 필터링
/// final nouns = mecab.parseAndFilter('東京駅から新幹線に乗る', [PartOfSpeech.noun]);
/// final particles = mecab.extractParticles('私は猫が好きです');
///
/// mecab.destroy();
/// ```
class Mecab {
  final MecabBindings _bindings = MecabBindings();

  /// MeCab 인스턴스 포인터
  Pointer<Void>? _mecabPtr;

  /// 현재 사용 중인 사전 경로
  String? _currentDicDir;

  /// 초기화 여부
  bool get isInitialized => _mecabPtr != null;

  /// 현재 사전 경로
  String? get dicDir => _currentDicDir;

  /// MeCab 초기화
  ///
  /// [dicDir] - 사전 디렉토리 경로
  /// [includeFeatures] - 품사 정보 포함 여부 (false면 분리만 수행)
  ///
  /// 예시 사전 경로:
  /// - Linux: `/usr/lib/x86_64-linux-gnu/mecab/dic/mecab-ipadic-neologd`
  /// - Windows: `C:\mecab\dic\mecab-ipadic-neologd`
  Future<void> init(String dicDir, [bool includeFeatures = true]) async {
    if (_mecabPtr != null) {
      destroy();
    }

    // mecabrc 파일 확인/생성
    await _ensureMecabrc(dicDir);

    final options = includeFeatures ? '' : '-Owakati';

    _mecabPtr = _bindings.initMecab(
      options.toNativeUtf8(),
      dicDir.toNativeUtf8(),
    );

    if (_mecabPtr == null || _mecabPtr == nullptr) {
      throw MecabException('MeCab MeCab Initialization Failed: Check Pre-Route - $dicDir');
    }

    _currentDicDir = dicDir;
  }

  /// mecabrc 파일 확인 및 생성
  Future<void> _ensureMecabrc(String dicDir) async {
    final mecabrcPath = '$dicDir/mecabrc';
    final mecabrcFile = File(mecabrcPath);

    if (!await mecabrcFile.exists()) {
      await mecabrcFile.create(recursive: true);
      await mecabrcFile.writeAsString('');
    }
  }

  /// 텍스트 형태소 분석
  ///
  /// [input] - 분석할 일본어 텍스트
  /// 반환: TokenNode 리스트
  List<TokenNode> parse(String input) {
    _checkInitialized();

    final resultPtr = _bindings.parse(_mecabPtr!, input.toNativeUtf8());
    final resultStr = resultPtr.toDartString().trim();

    if (resultStr.isEmpty) {
      return [];
    }

    List<String> items;
    if (resultStr.contains('\n')) {
      items = resultStr.split('\n');
    } else {
      items = resultStr.split(' ');
    }

    // EOS 제거 및 빈 항목 필터링
    return items
        .where((item) => item.isNotEmpty && item != 'EOS')
        .map((item) => TokenNode(item))
        .toList();
  }

  /// 형태소 분석 후 특정 품사만 필터링
  ///
  /// [input] - 분석할 텍스트
  /// [targetPos] - 추출할 품사 리스트 (예: ['名詞', '動詞'])
  List<TokenNode> parseAndFilter(String input, List<String> targetPos) {
    return parse(input)
        .where((token) => targetPos.contains(token.pos))
        .toList();
  }

  /// 조사만 추출
  List<TokenNode> extractParticles(String input) {
    return parseAndFilter(input, [PartOfSpeech.particle]);
  }

  /// 동사만 추출
  List<TokenNode> extractVerbs(String input) {
    return parseAndFilter(input, [PartOfSpeech.verb]);
  }

  /// 명사만 추출
  List<TokenNode> extractNouns(String input) {
    return parseAndFilter(input, [PartOfSpeech.noun]);
  }

  /// 형용사만 추출
  List<TokenNode> extractAdjectives(String input) {
    return parseAndFilter(input, [PartOfSpeech.adjective]);
  }

  /// 내용어만 추출 (명사, 동사, 형용사, 부사)
  List<TokenNode> extractContentWords(String input) {
    return parseAndFilter(input, PartOfSpeech.contentWords);
  }

  /// 품사별로 그룹핑
  Map<String, List<TokenNode>> parseGroupedByPos(String input) {
    final tokens = parse(input);
    final grouped = <String, List<TokenNode>>{};

    for (final token in tokens) {
      grouped.putIfAbsent(token.pos, () => []).add(token);
    }

    return grouped;
  }

  /// 분리만 수행 (품사 정보 없이)
  List<String> wakati(String input) {
    return parse(input).map((t) => t.surface).toList();
  }

  /// 읽기(후리가나) 추출
  List<String> extractReadings(String input) {
    return parse(input).map((t) => t.reading).toList();
  }

  /// 기본형 추출
  List<String> extractBaseForms(String input) {
    return parse(input).map((t) => t.baseForm).toList();
  }

  /// MeCab 인스턴스 해제
  void destroy() {
    if (_mecabPtr != null) {
      _bindings.destroyMecab(_mecabPtr!);
      _mecabPtr = null;
      _currentDicDir = null;
    }
  }

  /// 초기화 상태 확인
  void _checkInitialized() {
    if (_mecabPtr == null) {
      throw MecabException('MeCab is not initialized, call init() first.');
    }
  }

  void dispose() {
    // StatefulWidget에서 사용 시
    destroy();
  }
}

/// MeCab 예외
class MecabException implements Exception {
  final String message;

  MecabException(this.message);

  @override
  String toString() => 'MecabException: $message';
}
