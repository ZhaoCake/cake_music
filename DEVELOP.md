# CakeMusic 开发指南（AI Generated）

## 项目概述

CakeMusic 是一个用 Haskell 编写的音乐领域特定语言（DSL），旨在通过简洁的文本语法创作音乐并生成音频文件。

## 为什么选择 Haskell？

### 函数式编程的优势

- **纯函数式**：音乐变换和组合天然契合函数组合
- **不可变性**：避免音频处理中的竞态条件
- **惰性求值**：可以处理无限音乐序列
- **强类型系统**：编译时保证音乐结构的正确性

### DSL 设计优势

- **语法灵活性**：Haskell 的语法特性使得创建直观的 DSL 成为可能
- **组合子模式**：可以轻松构建复杂的音乐结构
- **高阶函数**：优雅地表达音乐变换和效果

## 项目结构

```text
cakemusic/
├── src/
│   ├── CakeMusic.hs              # 主模块，导出所有功能
│   └── CakeMusic/
│       ├── Core.hs               # 核心数据类型和基本操作
│       ├── Parser.hs             # 文本解析器
│       ├── Synthesis.hs          # 音频合成引擎
│       ├── Timbre.hs            # 音色定义
│       ├── Samples.hs           # 样本管理（待实现）
│       └── Export.hs            # 导出功能（MIDI等）
├── app/
│   └── Main.hs                  # 命令行程序入口
├── test/
│   └── Spec.hs                  # 测试套件
├── examples/                    # 示例音乐文件
└── dist-newstyle/              # Cabal 构建目录
```

## 核心概念

### 数据类型设计

```haskell
-- 音高枚举
data Pitch = C | Cs | D | Ds | E | F | Fs | G | Gs | A | As | B

-- 音符结构
data Note = Note Pitch Octave

-- 时值定义
data Duration = Whole | Half | Quarter | Eighth | ...

-- 音乐结构（递归数据类型）
data Music = 
    Rest Duration                    -- 休止符
    | Tone Note Duration             -- 单音
    | Chord [Note] Duration          -- 和弦
    | Sequence [Music]               -- 序列组合
    | Parallel [Music]               -- 并行组合
    | Tempo Tempo Music              -- 速度控制
```

### 解析器设计

使用 Parsec 库实现的递归下降解析器：

```haskell
-- 主解析函数
musicParser :: Parser Music

-- 支持的语法元素
noteExpr     :: Parser Music  -- C4/4
restExpr     :: Parser Music  -- _/4  
chordExpr    :: Parser Music  -- (C4 E4 G4)/4
sequenceExpr :: Parser Music  -- [note1 note2 ...]
tempoExpr    :: Parser Music  -- tempo(120) [...]
```

### 音频合成架构

```haskell
-- 主合成函数
synthesize :: Music -> Vector Double

-- 波形生成器
generateWave :: Waveform -> Double -> Int -> Vector Double

-- 支持的波形类型
data Waveform = Sine | Square | Sawtooth | Triangle
```

## 环境配置

### 必需工具

1. **GHC (Glasgow Haskell Compiler)**
   - 版本：9.6.7+
   - 安装：通过 GHCup 或系统包管理器

2. **Cabal**
   - 版本：3.12+
   - 通常与 GHC 一起安装

### 依赖库

主要依赖（在 `cakemusic.cabal` 中定义）：

```cabal
build-depends:
    base ^>=4.18.3.0,    -- Haskell 标准库
    containers,          -- 数据结构
    parsec,              -- 解析器组合子
    vector,              -- 高效数组
    bytestring,          -- 字节串处理
    binary,              -- 二进制数据编码
    directory,           -- 文件系统操作
    filepath,            -- 路径处理
    random,              -- 随机数生成
    transformers,        -- Monad 变换器
    mtl,                 -- Monad 类型库
    array,               -- 数组类型
    time                 -- 时间处理
```

## 构建和测试

### 基本命令

```bash
# 清理构建
cabal clean

# 配置项目
cabal configure

# 构建库
cabal build lib:cakemusic

# 构建可执行文件
cabal build exe:cakemusic-exe

# 构建全部
cabal build

# 运行测试
cabal test

# 生成文档
cabal haddock
```

### 开发流程

1. **修改代码**后运行测试确保没有破坏现有功能：

   ```bash
   cabal test
   ```

2. **添加新功能**时先写测试用例：

   ```haskell
   it "新功能描述" $ do
     -- 测试代码
   ```

3. **调试解析器**可以使用 GHCi：

   ```bash
   cabal repl lib:cakemusic
   ```

   ```haskell
   > import CakeMusic.Parser
   > parseMusic "C4/4"
   ```

### 性能分析

启用性能分析：

```bash
cabal configure --enable-profiling
cabal build
cabal run cakemusic-exe -- +RTS -p -RTS -i input.cake -o output.wav
```

## 扩展开发

### 添加新的音符类型

1. 在 `Core.hs` 中扩展 `Music` 数据类型
2. 在 `Parser.hs` 中添加解析规则
3. 在 `Synthesis.hs` 中实现合成逻辑
4. 编写测试用例

### 添加新的音效

1. 在 `Timbre.hs` 中定义音效参数
2. 在 `Synthesis.hs` 中实现音效处理函数
3. 更新解析器支持新语法

### 添加新的导出格式

1. 在 `Export.hs` 中实现导出逻辑
2. 在主程序 `Main.hs` 中添加命令行选项
3. 添加相应的依赖库

## 代码风格

遵循 Haskell 社区标准：

- 使用 4 个空格缩进
- 函数名使用 camelCase
- 类型名使用 PascalCase
- 模块导出列表按字母排序
- 添加类型签名和文档注释

```haskell
-- | 将音符转换为频率（Hz）
frequency :: Note -> Double
frequency (Note pitch octave) = 
    let a4 = 440.0
        semitones = fromIntegral $ (octave - 4) * 12 + fromEnum pitch - fromEnum A
    in a4 * (2 ** (semitones / 12))
```
