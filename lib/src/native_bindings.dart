import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

// Native function type definitions
typedef InitMecabNative = Pointer<Void> Function(
  Pointer<Utf8> options,
  Pointer<Utf8> dicdir,
);
typedef InitMecabDart = Pointer<Void> Function(
  Pointer<Utf8> options,
  Pointer<Utf8> dicdir,
);

typedef ParseNative = Pointer<Utf8> Function(
  Pointer<Void> mecab,
  Pointer<Utf8> input,
);
typedef ParseDart = Pointer<Utf8> Function(
  Pointer<Void> mecab,
  Pointer<Utf8> input,
);

typedef DestroyMecabNative = Void Function(Pointer<Void> mecab);
typedef DestroyMecabDart = void Function(Pointer<Void> mecab);

typedef NativeAddNative = Int32 Function(Int32 x, Int32 y);
typedef NativeAddDart = int Function(int x, int y);

/// MeCab 네이티브 라이브러리 바인딩
class MecabBindings {
  static MecabBindings? _instance;
  
  late final DynamicLibrary _lib;
  late final InitMecabDart initMecab;
  late final ParseDart parse;
  late final DestroyMecabDart destroyMecab;
  late final NativeAddDart nativeAdd;

  MecabBindings._() {
    _lib = _loadLibrary();
    _bindFunctions();
  }

  /// 싱글톤 인스턴스
  factory MecabBindings() {
    _instance ??= MecabBindings._();
    return _instance!;
  }

  /// 플랫폼별 라이브러리 로드
  DynamicLibrary _loadLibrary() {
    if (Platform.isAndroid) {
      return DynamicLibrary.open('libmecab_dart.so');
    } else if (Platform.isWindows) {
      return _loadWindowsLibrary();
    } else if (Platform.isLinux) {
      return _loadLinuxLibrary();
    } else if (Platform.isMacOS) {
      return DynamicLibrary.process();
    } else if (Platform.isIOS) {
      return DynamicLibrary.process();
    } else {
      throw UnsupportedError('Platform not supported: ${Platform.operatingSystem}');
    }
  }

  /// Windows 라이브러리 로드
  DynamicLibrary _loadWindowsLibrary() {
    final executableDir = Directory(Platform.resolvedExecutable).parent.path;
    
    // 가능한 DLL 경로들
    final possiblePaths = [
      '$executableDir\\libmecab.dll',
      '$executableDir\\mecab.dll',
      '$executableDir\\libmecab_dart.dll',
      'libmecab.dll',
    ];

    for (final path in possiblePaths) {
      try {
        return DynamicLibrary.open(path);
      } catch (_) {
        continue;
      }
    }

    throw StateError(
      'MeCab DLL not found, please check the following path:\n'
      '${possiblePaths.join('\n')}',
    );
  }

  /// Linux 라이브러리 로드
  DynamicLibrary _loadLinuxLibrary() {
    final possiblePaths = [
      'libmecab_dart.so',
      'libmecab.so',
      '/usr/lib/libmecab.so',
      '/usr/local/lib/libmecab.so',
    ];

    for (final path in possiblePaths) {
      try {
        return DynamicLibrary.open(path);
      } catch (_) {
        continue;
      }
    }

    // 마지막으로 process() 시도
    return DynamicLibrary.process();
  }

  /// FFI 함수 바인딩
  void _bindFunctions() {
    initMecab = _lib
        .lookup<NativeFunction<InitMecabNative>>('initMecab')
        .asFunction<InitMecabDart>();

    parse = _lib
        .lookup<NativeFunction<ParseNative>>('parse')
        .asFunction<ParseDart>();

    destroyMecab = _lib
        .lookup<NativeFunction<DestroyMecabNative>>('destroyMecab')
        .asFunction<DestroyMecabDart>();

    try {
      nativeAdd = _lib
          .lookup<NativeFunction<NativeAddNative>>('native_add')
          .asFunction<NativeAddDart>();
    } catch (_) {
      // native_add가 없을 수 있음 (선택적)
      nativeAdd = (x, y) => x + y;
    }
  }
}
