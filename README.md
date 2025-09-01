# Edge TTS 语音合成应用

一个基于 Microsoft Edge TTS 技术的高质量语音合成 macOS 应用程序，支持多语言、多音色的文本转语音功能。

https://github.com/difyz9/edge_dart

## ✨ 功能特性

- **🎤 500+ 语音选择**: 访问 Microsoft Edge 完整的语音库
- **🌍 多语言支持**: 支持中文、英文、日文、韩文、德语、法语等 40+ 种语言
- **🎛️ 参数调节**: 支持语速、音调、音量的精确控制
- **🔄 实时合成**: 快速高质量的语音合成
- **📱 原生体验**: 专为 macOS 优化的用户界面
- **🎯 类型安全**: 完整的 Dart 类型安全和错误处理

## 🚀 快速开始

### 环境要求

- Flutter SDK 3.7.2+
- macOS 10.14+
- Xcode 12.0+
- Dart 3.0+

### 安装步骤

1. **克隆项目**
   ```bash
   git clone <project-url>
   cd flutter_edge_demo
   ```

2. **安装依赖**
   ```bash
   flutter pub get
   ```

3. **运行应用**
   ```bash
   flutter run -d macos
   ```

## 🎮 使用说明

### 基本操作

1. **输入文本**: 在文本框中输入要合成的内容
2. **选择语音**: 从下拉菜单中选择喜欢的语言和音色
3. **调节参数**: 
   - 语速: -50% 到 +100%
   - 音调: -100Hz 到 +200Hz
   - 音量: -50% 到 +100%
4. **开始合成**: 点击"开始合成"按钮
5. **播放控制**: 使用"停止播放"按钮控制音频

### 支持的语言和音色

#### 中文语音
- 晓伊 (女) - `zh-CN-XiaoyiNeural`
- 云健 (男) - `zh-CN-YunjianNeural`
- 云希 (男) - `zh-CN-YunxiNeural`
- 晓晓 (女) - `zh-CN-XiaoxiaoNeural`
- 更多中文音色...

#### 英文语音
- Emma (女) - `en-US-EmmaMultilingualNeural`
- Aria (女) - `en-US-AriaNeural`
- Jenny (女) - `en-US-JennyNeural`
- Guy (男) - `en-US-GuyNeural`
- 更多英文音色...

#### 其他语言
- 日本語: Nanami, Keita, Aoi, Daichi, Mayu...
- 한국어: SunHi, InJoon, BongJin, GookMin...
- Deutsch: Katja, Conrad, Amala, Bernd...
- Français: Denise, Henri, Alain, Brigitte...

## 🏗️ 项目架构

```
lib/
├── main.dart              # 应用程序入口和主界面
```

### 核心依赖

- **edge_dart**: Microsoft Edge TTS API 的 Dart 实现
- **audioplayers**: 跨平台音频播放器
- **path_provider**: 获取设备文件系统路径
- **cupertino_icons**: iOS 风格图标

## 🔧 技术实现

### 语音合成流程

1. **文本处理**: 接收用户输入的文本
2. **参数配置**: 设置语音、语速、音调、音量
3. **API 调用**: 使用 edge_dart 调用 Microsoft Edge TTS API
4. **文件保存**: 将合成的音频保存到临时目录
5. **音频播放**: 使用 audioplayers 播放音频文件

### 核心代码示例

```dart
// 创建 TTS 实例
final tts = Communicate(
  _textController.text,    // 文本内容
  _selectedVoice,          // 选择的语音
  rate: _rate,             // 语速
  volume: _volume,         // 音量
  pitch: _pitch,           // 音调
);

// 保存音频文件
final tempDir = await getTemporaryDirectory();
final audioFile = File('${tempDir.path}/tts_audio.mp3');
await tts.save(audioFile.path);

// 播放音频
await _audioPlayer.play(DeviceFileSource(audioFile.path));
```

## 🛠️ 开发指南

### 添加新语音

在 `_voices` Map 中添加新的语音选项：

```dart
final Map<String, String> _voices = {
  'voice-id': '显示名称 (性别)',
  // 例如：
  'zh-CN-XinxinNeural': '中文 - 心心 (女)',
};
```

### 自定义参数范围

修改参数选择器的选项列表：

```dart
// 语速选项
options: ['-50%', '-25%', '+0%', '+25%', '+50%', '+75%', '+100%']

// 音调选项  
options: ['-100Hz', '-50Hz', '+0Hz', '+50Hz', '+100Hz', '+150Hz', '+200Hz']
```

## 📱 平台支持

- ✅ **macOS**: 完全支持
- ✅ **Windows**: 兼容支持
- ✅ **Linux**: 兼容支持
- ⚠️ **Web**: 需要额外配置
- ⚠️ **Mobile**: 需要权限配置

## 🔐 权限配置

### macOS 权限

已在以下文件中配置网络权限：

- `macos/Runner/DebugProfile.entitlements`
- `macos/Runner/Release.entitlements`

```xml
<key>com.apple.security.network.client</key>
<true/>
```

## 🚨 故障排除

### 常见问题

**网络连接错误**
- 检查网络连接
- 确认防火墙设置
- 验证网络权限配置

**音频播放失败**
- 检查音频文件是否生成
- 确认临时目录权限
- 验证音频播放器状态

**语音合成失败**
- 验证语音名称拼写
- 检查文本内容是否为空
- 确认 API 连接状态

### 调试模式

使用 Flutter 调试工具：

```bash
# 开启详细日志
flutter run -d macos --verbose

# 检查依赖
flutter doctor

# 清理缓存
flutter clean && flutter pub get
```

## 🤝 贡献指南

1. Fork 本项目
2. 创建功能分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 创建 Pull Request

## 📄 许可证

本项目采用 MIT 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情。

## 🙏 致谢

- [edge_dart](https://github.com/difyz9/edge_dart) - Microsoft Edge TTS 的 Dart 实现
- [audioplayers](https://pub.dev/packages/audioplayers) - Flutter 音频播放插件
- Microsoft Edge TTS 服务

## 📞 支持

如果你在使用过程中遇到问题，请：

1. 查看本 README 的故障排除部分
2. 检查 [Issues](../../issues) 中是否有相关问题
3. 创建新的 Issue 描述你的问题

---

**享受高质量的语音合成体验！** 🎵
