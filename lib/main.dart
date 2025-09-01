import 'package:flutter/material.dart';
import 'package:edge_dart/edge_dart.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

void main() {
  runApp(const TTSApp());
}

class TTSApp extends StatelessWidget {
  const TTSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI语音合成工作室',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1),
          brightness: Brightness.light,
        ),
        cardTheme: CardTheme(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1),
          brightness: Brightness.dark,
        ),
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

class _TTSHomePageState extends State<TTSHomePage> with TickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _topicController = TextEditingController();
  final TextEditingController _apiKeyController = TextEditingController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  late TabController _tabController;
  
  // 当前选择的语音设置
  String _selectedVoice = 'zh-CN-XiaoyiNeural';
  String _rate = '+0%';
  String _volume = '+0%';
  String _pitch = '+0Hz';
  
  bool _isLoading = false;
  bool _isPlaying = false;
  bool _isGenerating = false;
  double _progress = 0.0;
  
  // Gemini AI 模型
  GenerativeModel? _model;
  
  // 音频文件列表
  List<AudioFile> _audioFiles = [];
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _textController.text = '欢迎使用AI语音合成工作室！这里可以将文字转换为高质量的语音。';
  }

  @override
  void dispose() {
    _textController.dispose();
    _topicController.dispose();
    _apiKeyController.dispose();
    _audioPlayer.dispose();
    _tabController.dispose();
    super.dispose();
  }

  // 初始化Gemini AI
  void _initializeGemini() {
    if (_apiKeyController.text.isNotEmpty) {
      _model = GenerativeModel(
        model: 'gemini-pro',
        apiKey: _apiKeyController.text,
      );
    }
  }

  // 使用Gemini生成文章
  Future<void> _generateArticle() async {
    if (_topicController.text.isEmpty) {
      _showSnackBar('请输入文章主题');
      return;
    }
    
    if (_model == null) {
      _showSnackBar('请先配置Gemini API Key');
      return;
    }

    setState(() {
      _isGenerating = true;
    });

    try {
      final prompt = '''
请根据主题"${_topicController.text}"写一篇约300-500字的文章，要求：
1. 内容有趣且有教育意义
2. 语言流畅，适合语音播报
3. 结构清晰，有开头、主体和结尾
4. 避免使用复杂的标点符号
请直接返回文章内容，不需要额外说明。
''';

      final content = [Content.text(prompt)];
      final response = await _model!.generateContent(content);
      
      if (response.text != null) {
        setState(() {
          _textController.text = response.text!;
        });
        _showSnackBar('文章生成成功！');
      }
    } catch (e) {
      _showSnackBar('生成失败: $e');
    } finally {
      setState(() {
        _isGenerating = false;
      });
    }
  }

  // 语音合成
  Future<void> _synthesizeSpeech() async {
    if (_textController.text.isEmpty) {
      _showSnackBar('请输入要合成的文本');
      return;
    }

    setState(() {
      _isLoading = true;
      _progress = 0.0;
    });

    try {
      // 模拟进度更新
      for (int i = 0; i <= 100; i += 10) {
        await Future.delayed(const Duration(milliseconds: 100));
        setState(() {
          _progress = i / 100;
        });
      }

      final tts = Communicate(
        _textController.text,
        _selectedVoice,
        rate: _rate,
        volume: _volume,
        pitch: _pitch,
      );

      final tempDir = await getTemporaryDirectory();
      final fileName = 'tts_${DateTime.now().millisecondsSinceEpoch}.mp3';
      final audioFile = File('${tempDir.path}/$fileName');

      await tts.save(audioFile.path);

      // 添加到音频文件列表
      final audioFileInfo = AudioFile(
        name: fileName,
        path: audioFile.path,
        text: _textController.text.length > 50 
            ? '${_textController.text.substring(0, 50)}...' 
            : _textController.text,
        voice: _voices[_selectedVoice] ?? _selectedVoice,
        createdAt: DateTime.now(),
      );
      
      setState(() {
        _audioFiles.insert(0, audioFileInfo);
      });

      await _playAudio(audioFile.path);
      _showSnackBar('语音合成成功！');

    } catch (e) {
      _showSnackBar('语音合成失败: $e');
    } finally {
      setState(() {
        _isLoading = false;
        _progress = 0.0;
      });
    }
  }

  Future<void> _playAudio(String path) async {
    try {
      await _audioPlayer.play(DeviceFileSource(path));
      setState(() {
        _isPlaying = true;
      });

      _audioPlayer.onPlayerComplete.listen((_) {
        setState(() {
          _isPlaying = false;
        });
      });
    } catch (e) {
      _showSnackBar('播放失败: $e');
    }
  }

  Future<void> _stopAudio() async {
    await _audioPlayer.stop();
    setState(() {
      _isPlaying = false;
    });
  }

  // 从文件导入字幕
  Future<void> _importSubtitle() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['srt', 'vtt', 'txt'],
      );

      if (result != null) {
        File file = File(result.files.single.path!);
        String content = await file.readAsString();
        
        // 简单的SRT字幕解析
        String cleanedContent = _parseSrtContent(content);
        
        setState(() {
          _textController.text = cleanedContent;
        });
        
        _showSnackBar('字幕文件导入成功！');
      }
    } catch (e) {
      _showSnackBar('导入失败: $e');
    }
  }

  String _parseSrtContent(String content) {
    // 移除时间码和序号，只保留文本内容
    List<String> lines = content.split('\n');
    List<String> textLines = [];
    
    for (String line in lines) {
      line = line.trim();
      // 跳过空行、数字行和时间码行
      if (line.isNotEmpty && 
          !RegExp(r'^\d+$').hasMatch(line) && 
          !line.contains('-->')) {
        textLines.add(line);
      }
    }
    
    return textLines.join(' ');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // 支持的语音列表
  final Map<String, String> _voices = {
    'zh-CN-XiaoyiNeural': '🇨🇳 晓伊 (女声)',
    'zh-CN-YunjianNeural': '🇨🇳 云健 (男声)',
    'zh-CN-YunxiNeural': '🇨🇳 云希 (男声)',
    'zh-CN-XiaoxiaoNeural': '🇨🇳 晓晓 (女声)',
    'zh-CN-YunyangNeural': '🇨🇳 云扬 (男声)',
    'en-US-EmmaMultilingualNeural': '🇺🇸 Emma (女声)',
    'en-US-AriaNeural': '🇺🇸 Aria (女声)',
    'en-US-JennyNeural': '🇺🇸 Jenny (女声)',
    'en-US-GuyNeural': '🇺🇸 Guy (男声)',
    'ja-JP-NanamiNeural': '🇯🇵 Nanami (女声)',
    'ja-JP-KeitaNeural': '🇯🇵 Keita (男声)',
    'ko-KR-SunHiNeural': '🇰🇷 SunHi (女声)',
    'ko-KR-InJoonNeural': '🇰🇷 InJoon (男声)',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // 自定义AppBar
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.primaryContainer,
                ],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.mic_rounded,
                      size: 32,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'AI语音合成工作室',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => _showSettingsDialog(),
                      icon: Icon(
                        Icons.settings_rounded,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // TabBar
          Container(
            color: Theme.of(context).colorScheme.surface,
            child: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(icon: Icon(Icons.edit_rounded), text: '文本编辑'),
                Tab(icon: Icon(Icons.auto_awesome_rounded), text: 'AI生成'),
                Tab(icon: Icon(Icons.library_music_rounded), text: '音频库'),
              ],
            ),
          ),
          
          // TabBarView
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTextEditTab(),
                _buildAIGenerateTab(),
                _buildAudioLibraryTab(),
              ],
            ),
          ),
          
          // 底部控制栏
          _buildBottomControls(),
        ],
      ),
    );
  }

  Widget _buildTextEditTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 文本输入区域
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.edit_note_rounded, 
                           color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        '文本内容',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: _importSubtitle,
                        icon: const Icon(Icons.upload_file_rounded),
                        label: const Text('导入字幕'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _textController,
                    maxLines: 8,
                    decoration: InputDecoration(
                      hintText: '在这里输入要合成的文本，或者使用AI生成功能...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '字符数: ${_textController.text.length}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // 语音设置
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.record_voice_over_rounded,
                           color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        '语音设置',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // 语音选择
                  _buildDropdownField('语音选择', _selectedVoice, _voices, (value) {
                    setState(() {
                      _selectedVoice = value;
                    });
                  }),
                  
                  const SizedBox(height: 16),
                  
                  // 参数调节
                  Row(
                    children: [
                      Expanded(
                        child: _buildDropdownField(
                          '语速', _rate,
                          {'-50%': '慢速', '-25%': '较慢', '+0%': '正常', '+25%': '较快', '+50%': '快速'},
                          (value) => setState(() => _rate = value),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildDropdownField(
                          '音调', _pitch,
                          {'-50Hz': '低沉', '+0Hz': '正常', '+50Hz': '明亮', '+100Hz': '高亢'},
                          (value) => setState(() => _pitch = value),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIGenerateTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Gemini配置
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.key_rounded,
                           color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Gemini AI 配置',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _apiKeyController,
                    obscureText: true,
                    decoration: InputDecoration(
                      hintText: '请输入Gemini API Key',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.vpn_key_rounded),
                      suffixIcon: IconButton(
                        onPressed: _initializeGemini,
                        icon: const Icon(Icons.check_rounded),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '获取API Key: https://ai.google.dev/',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // 文章生成
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_awesome_rounded,
                           color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'AI文章生成',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _topicController,
                    decoration: InputDecoration(
                      hintText: '请输入文章主题，如：科技发展、环保意识、健康生活等',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.topic_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isGenerating ? null : _generateArticle,
                      icon: _isGenerating
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.auto_awesome_rounded),
                      label: Text(_isGenerating ? '生成中...' : '生成文章'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // 快速模板
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.apps_rounded,
                           color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        '快速模板',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildTemplateChip('科技资讯'),
                      _buildTemplateChip('健康知识'),
                      _buildTemplateChip('教育故事'),
                      _buildTemplateChip('旅游攻略'),
                      _buildTemplateChip('美食介绍'),
                      _buildTemplateChip('历史故事'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioLibraryTab() {
    return Column(
      children: [
        // 统计信息
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: _buildStatCard('总文件', '${_audioFiles.length}', Icons.audiotrack_rounded),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard('今日生成', '${_audioFiles.where((f) => _isSameDay(f.createdAt, DateTime.now())).length}', Icons.today_rounded),
              ),
            ],
          ),
        ),
        
        // 音频文件列表
        Expanded(
          child: _audioFiles.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.library_music_outlined,
                        size: 64,
                        color: Theme.of(context).colorScheme.outline,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '暂无音频文件',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '开始创建你的第一个语音文件吧！',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _audioFiles.length,
                  itemBuilder: (context, index) {
                    final audioFile = _audioFiles[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                          child: Icon(
                            Icons.audiotrack_rounded,
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                          ),
                        ),
                        title: Text(
                          audioFile.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(audioFile.voice),
                            Text(
                              _formatDateTime(audioFile.createdAt),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        trailing: PopupMenuButton(
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              onTap: () => _playAudio(audioFile.path),
                              child: const Row(
                                children: [
                                  Icon(Icons.play_arrow_rounded),
                                  SizedBox(width: 8),
                                  Text('播放'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              onTap: () => _deleteAudioFile(index),
                              child: const Row(
                                children: [
                                  Icon(Icons.delete_rounded),
                                  SizedBox(width: 8),
                                  Text('删除'),
                                ],
                              ),
                            ),
                          ],
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildBottomControls() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 进度条
          if (_isLoading)
            Column(
              children: [
                LinearProgressIndicator(
                  value: _progress,
                  backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                ),
                const SizedBox(height: 8),
                Text(
                  '合成进度: ${(_progress * 100).toInt()}%',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
              ],
            ),
          
          // 控制按钮
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _synthesizeSpeech,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.mic_rounded),
                  label: Text(_isLoading ? '合成中...' : '开始合成'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: _isPlaying ? _stopAudio : null,
                icon: const Icon(Icons.stop_rounded),
                label: const Text('停止'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isPlaying 
                      ? Theme.of(context).colorScheme.error
                      : Theme.of(context).colorScheme.surfaceVariant,
                  foregroundColor: _isPlaying
                      ? Theme.of(context).colorScheme.onError
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownField(
    String label,
    String value,
    Map<String, String> options,
    ValueChanged<String> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
          ),
          items: options.entries.map((entry) {
            return DropdownMenuItem<String>(
              value: entry.key,
              child: Text(entry.value),
            );
          }).toList(),
          onChanged: (newValue) {
            if (newValue != null) {
              onChanged(newValue);
            }
          },
        ),
      ],
    );
  }

  Widget _buildTemplateChip(String label) {
    return ActionChip(
      label: Text(label),
      onPressed: () {
        setState(() {
          _topicController.text = label;
        });
        _generateArticle();
      },
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('设置'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.palette_rounded),
              title: const Text('主题设置'),
              subtitle: const Text('深色/浅色主题'),
              trailing: Switch(
                value: Theme.of(context).brightness == Brightness.dark,
                onChanged: (value) {
                  // 这里可以实现主题切换逻辑
                },
              ),
            ),
            ListTile(
              leading: const Icon(Icons.info_rounded),
              title: const Text('关于应用'),
              subtitle: const Text('版本 1.0.0'),
              onTap: () {
                // 显示关于信息
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  void _deleteAudioFile(int index) {
    setState(() {
      _audioFiles.removeAt(index);
    });
    _showSnackBar('音频文件已删除');
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.month}/${dateTime.day} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}

class AudioFile {
  final String name;
  final String path;
  final String text;
  final String voice;
  final DateTime createdAt;

  AudioFile({
    required this.name,
    required this.path,
    required this.text,
    required this.voice,
    required this.createdAt,
  });
}
