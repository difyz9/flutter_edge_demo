import 'package:flutter/material.dart';
import 'package:edge_dart/edge_dart.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

void main() {
  runApp(const TTSApp());
}

class TTSApp extends StatelessWidget {
  const TTSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Edge TTS Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const TTSHomePage(),
    );
  }
}

class TTSHomePage extends StatefulWidget {
  const TTSHomePage({super.key});

  @override
  State<TTSHomePage> createState() => _TTSHomePageState();
}

class _TTSHomePageState extends State<TTSHomePage> {
  final TextEditingController _textController = TextEditingController(
    text: '你好，这是一个语音合成演示！Hello, this is a text-to-speech demo!',
  );
  
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  // 当前选择的语音设置
  String _selectedVoice = 'zh-CN-XiaoyiNeural';
  String _rate = '+0%'; // 语速
  String _volume = '+0%'; // 音量
  String _pitch = '+0Hz'; // 音调
  
  bool _isLoading = false;
  bool _isPlaying = false;
  
  // 支持的语音列表
  final Map<String, String> _voices = {
    // 中文语音
    'zh-CN-XiaoyiNeural': '中文 - 晓伊 (女)',
    'zh-CN-YunjianNeural': '中文 - 云健 (男)',
    'zh-CN-YunxiNeural': '中文 - 云希 (男)',
    'zh-CN-XiaoxiaoNeural': '中文 - 晓晓 (女)',
    'zh-CN-YunyangNeural': '中文 - 云扬 (男)',
    'zh-CN-XiaochenNeural': '中文 - 晓辰 (女)',
    'zh-CN-XiaohanNeural': '中文 - 晓涵 (女)',
    'zh-CN-XiaomengNeural': '中文 - 晓梦 (女)',
    'zh-CN-XiaomoNeural': '中文 - 晓墨 (女)',
    'zh-CN-XiaoqiuNeural': '中文 - 晓秋 (女)',
    'zh-CN-XiaoruiNeural': '中文 - 晓睿 (女)',
    'zh-CN-XiaoshuangNeural': '中文 - 晓双 (女)',
    'zh-CN-XiaoxuanNeural': '中文 - 晓萱 (女)',
    'zh-CN-XiaoyanNeural': '中文 - 晓颜 (女)',
    'zh-CN-XiaoyouNeural': '中文 - 晓悠 (女)',
    'zh-CN-XiaozhenNeural': '中文 - 晓甄 (女)',
    'zh-CN-YunfengNeural': '中文 - 云峰 (男)',
    'zh-CN-YunhaoNeural': '中文 - 云皓 (男)',
    'zh-CN-YunjieNeural': '中文 - 云杰 (男)',
    
    // 英文语音
    'en-US-EmmaMultilingualNeural': 'English - Emma (Female)',
    'en-US-AriaNeural': 'English - Aria (Female)',
    'en-US-JennyNeural': 'English - Jenny (Female)',
    'en-US-GuyNeural': 'English - Guy (Male)',
    'en-US-DavisNeural': 'English - Davis (Male)',
    'en-US-AmberNeural': 'English - Amber (Female)',
    'en-US-AnaNeural': 'English - Ana (Female)',
    'en-US-AshleyNeural': 'English - Ashley (Female)',
    'en-US-BrandonNeural': 'English - Brandon (Male)',
    'en-US-ChristopherNeural': 'English - Christopher (Male)',
    'en-US-CoraNeural': 'English - Cora (Female)',
    'en-US-ElizabethNeural': 'English - Elizabeth (Female)',
    'en-US-EricNeural': 'English - Eric (Male)',
    'en-US-JacobNeural': 'English - Jacob (Male)',
    'en-US-JaneNeural': 'English - Jane (Female)',
    'en-US-JasonNeural': 'English - Jason (Male)',
    'en-US-MichelleNeural': 'English - Michelle (Female)',
    'en-US-MonicaNeural': 'English - Monica (Female)',
    'en-US-NancyNeural': 'English - Nancy (Female)',
    'en-US-RogerNeural': 'English - Roger (Male)',
    'en-US-SaraNeural': 'English - Sara (Female)',
    'en-US-SteffanNeural': 'English - Steffan (Male)',
    'en-US-TonyNeural': 'English - Tony (Male)',
    
    // 日文语音
    'ja-JP-NanamiNeural': '日本語 - Nanami (Female)',
    'ja-JP-KeitaNeural': '日本語 - Keita (Male)',
    'ja-JP-AoiNeural': '日本語 - Aoi (Female)',
    'ja-JP-DaichiNeural': '日本語 - Daichi (Male)',
    'ja-JP-MayuNeural': '日本語 - Mayu (Female)',
    'ja-JP-NaokiNeural': '日本語 - Naoki (Male)',
    'ja-JP-ShioriNeural': '日本語 - Shiori (Female)',
    
    // 韩文语音
    'ko-KR-SunHiNeural': '한국어 - SunHi (Female)',
    'ko-KR-InJoonNeural': '한국어 - InJoon (Male)',
    'ko-KR-BongJinNeural': '한국어 - BongJin (Male)',
    'ko-KR-GookMinNeural': '한국어 - GookMin (Male)',
    'ko-KR-JiMinNeural': '한국어 - JiMin (Female)',
    'ko-KR-SeoHyeonNeural': '한국어 - SeoHyeon (Female)',
    'ko-KR-SoonBokNeural': '한국어 - SoonBok (Female)',
    'ko-KR-YuJinNeural': '한국어 - YuJin (Female)',
    
    // 德语语音
    'de-DE-KatjaNeural': 'Deutsch - Katja (Female)',
    'de-DE-ConradNeural': 'Deutsch - Conrad (Male)',
    'de-DE-AmalaNeural': 'Deutsch - Amala (Female)',
    'de-DE-BerndNeural': 'Deutsch - Bernd (Male)',
    'de-DE-ChristelNeural': 'Deutsch - Christel (Female)',
    'de-DE-GiselaNeural': 'Deutsch - Gisela (Female)',
    'de-DE-KasperNeural': 'Deutsch - Kasper (Male)',
    'de-DE-KillianNeural': 'Deutsch - Killian (Male)',
    'de-DE-KlarissaNeural': 'Deutsch - Klarissa (Female)',
    'de-DE-KlausNeural': 'Deutsch - Klaus (Male)',
    'de-DE-LouisaNeural': 'Deutsch - Louisa (Female)',
    'de-DE-MajaNeural': 'Deutsch - Maja (Female)',
    'de-DE-RalfNeural': 'Deutsch - Ralf (Male)',
    'de-DE-TanjaNeural': 'Deutsch - Tanja (Female)',
    
    // 法语语音
    'fr-FR-DeniseNeural': 'Français - Denise (Female)',
    'fr-FR-HenriNeural': 'Français - Henri (Male)',
    'fr-FR-AlainNeural': 'Français - Alain (Male)',
    'fr-FR-BrigitteNeural': 'Français - Brigitte (Female)',
    'fr-FR-CelesteNeural': 'Français - Celeste (Female)',
    'fr-FR-ClaudeNeural': 'Français - Claude (Male)',
    'fr-FR-CoralieNeural': 'Français - Coralie (Female)',
    'fr-FR-EloiseNeural': 'Français - Eloise (Female)',
    'fr-FR-JacquelineNeural': 'Français - Jacqueline (Female)',
    'fr-FR-JeromeNeural': 'Français - Jerome (Male)',
    'fr-FR-JosephineNeural': 'Français - Josephine (Female)',
    'fr-FR-MauriceNeural': 'Français - Maurice (Male)',
    'fr-FR-VivienneNeural': 'Français - Vivienne (Female)',
    'fr-FR-YvesNeural': 'Français - Yves (Male)',
    'fr-FR-YvetteNeural': 'Français - Yvette (Female)',
  };

  @override
  void dispose() {
    _textController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _speak() async {
    if (_textController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入要合成的文本')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // 使用 edge_dart 进行语音合成
      final tts = Communicate(
        _textController.text,
        _selectedVoice,
        rate: _rate,
        volume: _volume,
        pitch: _pitch,
      );

      // 获取临时目录
      final tempDir = await getTemporaryDirectory();
      final audioFile = File('${tempDir.path}/tts_audio.mp3');

      // 保存音频文件
      await tts.save(audioFile.path);

      // 播放音频
      await _audioPlayer.play(DeviceFileSource(audioFile.path));
      
      setState(() {
        _isPlaying = true;
      });

      // 监听播放完成
      _audioPlayer.onPlayerComplete.listen((_) {
        setState(() {
          _isPlaying = false;
        });
      });

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('语音合成失败: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _stopAudio() async {
    await _audioPlayer.stop();
    setState(() {
      _isPlaying = false;
    });
  }

  Widget _buildVoiceSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '语音选择',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedVoice,
              isExpanded: true,
              items: _voices.entries.map((entry) {
                return DropdownMenuItem<String>(
                  value: entry.key,
                  child: Text(entry.value),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedVoice = newValue;
                  });
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildParameterSelector({
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: $value',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              items: options.map((option) {
                return DropdownMenuItem<String>(
                  value: option,
                  child: Text(option),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  onChanged(newValue);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edge TTS 语音合成'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 文本输入框
            const Text(
              '输入文本',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _textController,
              maxLines: 4,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: '请输入要合成的文本...',
              ),
            ),
            const SizedBox(height: 24),

            // 语音选择
            _buildVoiceSelector(),
            const SizedBox(height: 24),

            // 语速控制
            _buildParameterSelector(
              label: '语速',
              value: _rate,
              options: ['-50%', '-25%', '+0%', '+25%', '+50%', '+75%', '+100%'],
              onChanged: (value) {
                setState(() {
                  _rate = value;
                });
              },
            ),
            const SizedBox(height: 16),

            // 音调控制
            _buildParameterSelector(
              label: '音调',
              value: _pitch,
              options: ['-100Hz', '-50Hz', '+0Hz', '+50Hz', '+100Hz', '+150Hz', '+200Hz'],
              onChanged: (value) {
                setState(() {
                  _pitch = value;
                });
              },
            ),
            const SizedBox(height: 16),

            // 音量控制
            _buildParameterSelector(
              label: '音量',
              value: _volume,
              options: ['-50%', '-25%', '+0%', '+25%', '+50%', '+75%', '+100%'],
              onChanged: (value) {
                setState(() {
                  _volume = value;
                });
              },
            ),
            const SizedBox(height: 32),

            // 控制按钮
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _speak,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.play_arrow),
                  label: Text(_isLoading ? '合成中...' : '开始合成'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _isPlaying ? _stopAudio : null,
                  icon: const Icon(Icons.stop),
                  label: const Text('停止播放'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 状态提示
            if (_isPlaying)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.volume_up, color: Colors.green),
                      SizedBox(width: 8),
                      Text('正在播放...', style: TextStyle(color: Colors.green)),
                    ],
                  ),
                ),
              ),

            // 功能说明
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '功能说明',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text('• 支持多种语言和音色选择'),
                    const Text('• 可调节语速、音调和音量'),
                    const Text('• 基于 Microsoft Edge TTS 技术'),
                    const Text('• 支持中文、英文、日文、韩文等多种语言'),
                    const SizedBox(height: 8),
                    Text(
                      '当前语音: ${_voices[_selectedVoice]}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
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
}
