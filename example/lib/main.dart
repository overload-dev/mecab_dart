import 'dart:io';

import 'package:flutter/material.dart';
import 'package:mecab_dart/mecab_dart.dart';

void main() {
  runApp(const MecabExampleApp());
}

class MecabExampleApp extends StatelessWidget {
  const MecabExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MeCab Dart Example',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const MecabExamplePage(),
    );
  }
}

class MecabExamplePage extends StatefulWidget {
  const MecabExamplePage({super.key});

  @override
  State<MecabExamplePage> createState() => _MecabExamplePageState();
}

class _MecabExamplePageState extends State<MecabExamplePage> {
  final Mecab _mecab = Mecab();
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _dicPathController = TextEditingController();
  
  List<TokenNode> _tokens = [];
  Map<String, List<TokenNode>> _groupedTokens = {};
  String _status = '초기화되지 않음';
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _textController.text = '日本語を勉強しています';
    
    // 플랫폼별 기본 사전 경로
    if (Platform.isLinux) {
      _dicPathController.text = 
          '/usr/lib/x86_64-linux-gnu/mecab/dic/mecab-ipadic-neologd';
    } else if (Platform.isWindows) {
      _dicPathController.text = r'C:\mecab\dic\mecab-ipadic-neologd';
    } else {
      _dicPathController.text = '/path/to/mecab/dic';
    }
  }

  @override
  void dispose() {
    _mecab.destroy();
    _textController.dispose();
    _dicPathController.dispose();
    super.dispose();
  }

  Future<void> _initMecab() async {
    setState(() => _status = '초기화 중...');
    
    try {
      await _mecab.init(_dicPathController.text, true);
      setState(() {
        _status = '초기화 완료: ${_dicPathController.text}';
        _isInitialized = true;
      });
    } catch (e) {
      setState(() {
        _status = '초기화 실패: $e';
        _isInitialized = false;
      });
    }
  }

  void _parse() {
    if (!_isInitialized) {
      setState(() => _status = 'MeCab을 먼저 초기화하세요');
      return;
    }

    final input = _textController.text;
    if (input.isEmpty) return;

    setState(() {
      _tokens = _mecab.parse(input);
      _groupedTokens = _mecab.parseGroupedByPos(input);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MeCab Dart Example'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 사전 경로 입력
            TextField(
              controller: _dicPathController,
              decoration: const InputDecoration(
                labelText: '사전 경로',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            
            // 초기화 버튼
            ElevatedButton(
              onPressed: _initMecab,
              child: const Text('MeCab 초기화'),
            ),
            const SizedBox(height: 8),
            
            // 상태 표시
            Text(_status, style: const TextStyle(color: Colors.grey)),
            const Divider(),
            
            // 입력 텍스트
            TextField(
              controller: _textController,
              decoration: const InputDecoration(
                labelText: '분석할 일본어 텍스트',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            
            // 분석 버튼
            ElevatedButton(
              onPressed: _isInitialized ? _parse : null,
              child: const Text('형태소 분석'),
            ),
            const SizedBox(height: 16),
            
            // 결과 표시
            Expanded(
              child: DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    const TabBar(
                      tabs: [
                        Tab(text: '토큰 목록'),
                        Tab(text: '품사별 그룹'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _buildTokenList(),
                          _buildGroupedList(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTokenList() {
    if (_tokens.isEmpty) {
      return const Center(child: Text('분석 결과가 없습니다'));
    }

    return ListView.builder(
      itemCount: _tokens.length,
      itemBuilder: (context, index) {
        final token = _tokens[index];
        return Card(
          child: ListTile(
            title: Text(
              token.surface,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('품사: ${token.pos} (${token.posDetail1})'),
                Text('기본형: ${token.baseForm}'),
                Text('읽기: ${token.reading}'),
              ],
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }

  Widget _buildGroupedList() {
    if (_groupedTokens.isEmpty) {
      return const Center(child: Text('분석 결과가 없습니다'));
    }

    return ListView(
      children: _groupedTokens.entries.map((entry) {
        return ExpansionTile(
          title: Text(
            '${entry.key} (${entry.value.length}개)',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          children: entry.value.map((token) {
            return ListTile(
              title: Text(token.surface),
              trailing: Text(token.reading),
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}
