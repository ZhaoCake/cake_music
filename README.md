# CakeMusic 🎵

> 用 Haskell 编写的音乐领域特定语言，让代码奏响音符

CakeMusic 是一个自娱自乐（bushi）的音乐合成工具，通过简洁的文本语法创作音乐并生成低质量音频文件。

> 以下内容大体由AI辅助生成，可能不完全准确，请以实际代码为准。相当不成熟，不过可以勉强用用了，考研期间，有空再继续。

## ✨ 特色功能

🎼 **直观语法** - 用简单的文本描述复杂的音乐结构  
🎹 **多种音色** - 内置钢琴、吉他、长笛、管风琴等音色  
🔊 **高质量合成** - 支持多种波形的音频合成引擎  
📝 **多行支持** - 支持复杂的多声部和嵌套结构  
⚡ **类型安全** - Haskell 强类型系统保证音乐结构正确性  
🚀 **函数式设计** - 利用函数组合构建复杂音乐作品

## 🚀 快速开始

### 1️⃣ 安装环境

```bash
# 安装项目依赖
cabal build

# 或直接运行
cabal run cakemusic-exe
```

### 2️⃣ 创作第一首曲子

创建 `song.cake` 文件：

```cake
tempo(120) [
  C4/4 D4/4 E4/4 F4/4
  G4/2 G4/2
  A4/4 A4/4 G4/2
]
```

### 3️⃣ 生成音频

```bash
cakemusic-exe -i song.cake -o output.wav
```

```bash
PS D:\WorkSpace\cakemusic> cabal run cakemusic-exe -- --help
Build profile: -w ghc-9.6.7 -O1
In order, the following will be built (use -v for more details):
 - cakemusic-0.1.0.0 (lib) (configuration changed)
 - cakemusic-0.1.0.0 (exe:cakemusic-exe) (dependency rebuilt)
Configuring library for cakemusic-0.1.0.0...
Preprocessing library for cakemusic-0.1.0.0...
Building library for cakemusic-0.1.0.0...
Preprocessing executable 'cakemusic-exe' for cakemusic-0.1.0.0...
Building executable 'cakemusic-exe' for cakemusic-0.1.0.0...
cakemusic - A Haskell DSL for music composition

Usage: cakemusic-exe (-i|--input FILE) (-o|--output FILE) [-f|--format FORMAT]

  Compile CakeMusic notation to audio

Available options:
  -i,--input FILE          Input music file
  -o,--output FILE         Output audio file
  -f,--format FORMAT       Output format (wav, midi)
  -h,--help                Show this help text
```

```bash
PS D:\WorkSpace\cakemusic> cabal run cakemusic-exe -- -i examples/dongfanghong.cake -o dongfanghong.wav 
Build profile: -w ghc-9.6.7 -O1
In order, the following will be built (use -v for more details):
 - cakemusic-0.1.0.0 (lib) (file README.md changed)
 - cakemusic-0.1.0.0 (exe:cakemusic-exe) (dependency rebuilt)
Preprocessing library for cakemusic-0.1.0.0...
Building library for cakemusic-0.1.0.0...
Preprocessing executable 'cakemusic-exe' for cakemusic-0.1.0.0...
Building executable 'cakemusic-exe' for cakemusic-0.1.0.0...
Successfully parsed music from examples/dongfanghong.cake
Rendering to WAV: dongfanghong.wav
Done!
```

就这么简单！🎉

## 🏗️ 技术亮点

### 为什么选择 Haskell？

- **🔒 类型安全**: 编译时捕获错误，确保音乐结构正确
- **🧩 函数组合**: 音乐变换天然契合函数式编程
- **⚡ 惰性求值**: 高效处理复杂音乐结构
- **📝 DSL 友好**: 语法灵活，易于扩展

### 🏛️ 架构设计

| 模块 | 职责 | 特色 |
|------|------|------|
| **Core** | 数据类型定义 | 类型安全的音乐表示 |
| **Parser** | 语法解析 | 支持多行嵌套 |
| **Synthesis** | 音频合成 | 多波形引擎 |
| **Timbre** | 音色管理 | 可扩展音色库 |

### 📋 环境要求

- **GHC** ≥ 9.6.7  
- **Cabal** ≥ 3.12  
- **平台**: Windows/Linux/macOS  

> 💡 **详细开发指南**: 查看 [DEVELOP.md](DEVELOP.md)

## 📚 语法速查

| 元素 | 语法 | 示例 | 说明 |
|------|------|------|------|
| **音符** | `音名八度/时值` | `C4/4` | C大调4度四分音符 |
| **升降音** | `音名#/b八度/时值` | `C#4/4`, `Bb4/4` | 升C、降B |
| **时值** | `/数字[.]` | `/1`, `/2.` | 全音符、附点二分音符 |
| **休止符** | `_/时值` | `_/4` | 四分休止符 |
| **和弦** | `(音符...)/时值` | `(C4 E4 G4)/4` | C大调和弦 |
| **音序** | `[音符...]` | `[C4/4 D4/4]` | 顺序演奏 |
| **并行** | `{声部...}` | `{[旋律] [伴奏]}` | 同时演奏 |
| **速度** | `tempo(BPM)` | `tempo(120)` | 设置节拍 |

## 示例

### 简单旋律

```cakemusic
## 🎵 音乐示例

### 简单旋律

```cake
[C4/4 D4/4 E4/4 F4/4 G4/2 _/2]
```

### 小星星 ⭐

```cake
tempo(120) [
  C4/4 C4/4 G4/4 G4/4
  A4/4 A4/4 G4/2
  F4/4 F4/4 E4/4 E4/4
  D4/4 D4/4 C4/2
]
```

### 和弦进行 🎹

```cake
[
  (C4 E4 G4)/1
  (F4 A4 C5)/1  
  (G4 B4 D5)/1
  (C4 E4 G4)/1
]
```

### 多声部作品 🎼

```cake
tempo(120) {
  [
    C5/4 D5/4 E5/4 F5/4
    G5/4 A5/4 B5/4 C6/2
  ]
  [
    (C4 E4 G4)/1
    (F4 A4 C5)/1
  ]
}
```

### 多行旋律（小星星）

```cakemusic
tempo(120) [
  C4/4 C4/4 G4/4 G4/4
  A4/4 A4/4 G4/2
  F4/4 F4/4 E4/4 E4/4
  D4/4 D4/4 C4/2
]
```

### 和弦进行

```cakemusic
[
  (C4 E4 G4)/1
  (F4 A4 C5)/1  
  (G4 B4 D5)/1
  (C4 E4 G4)/1
]
```

### 复杂多声部作品

```cakemusic
tempo(120) {
  [
    C5/4 D5/4 E5/4 F5/4
    G5/4 A5/4 B5/4 C6/2
    _/4
    C6/4 B5/4 A5/4 G5/4
    F5/4 E5/4 D5/4 C5/1
  ]
  [
    (C4 E4 G4)/1
    (F4 A4 C5)/1
    (G4 B4 D5)/1
    (C4 E4 G4)/1
  ]
  [
    C3/1 F3/1 G3/1 C3/1
  ]
}
```

## 架构

库的模块结构：

- `CakeMusic.Core` - 基础数据类型和操作
- `CakeMusic.Parser` - DSL 文本解析
- `CakeMusic.Synthesis` - 音频合成和 WAV 生成
- `CakeMusic.Timbre` - 乐器音色和声音特性
- `CakeMusic.Samples` - 样本加载和管理
- `CakeMusic.Export` - MIDI 和其他格式导出

## 开发

### 构建

```bash
cabal build
```

### 运行测试

```bash
cabal test
```

## 许可证

MIT 许可证 - 详见 LICENSE 文件。

## 贡献

欢迎贡献！请随时提交问题和拉取请求。
