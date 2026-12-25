# Moye（墨页）

> **Unified CJK / Bilingual Typst 0.15+ Template Suite & AI Agent Skill**
> 一套专为人类与 AI Agent 共同打磨的**单包多模**中文/双语 Typst 排版套件与提示词规范。

[![Typst](https://img.shields.io/badge/Typst-0.15%2B-239DAD?logo=typst&logoColor=white)](https://typst.app)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](./LICENSE)

<p align="center">
  <img src="./assets/showcase.png" alt="Moye (墨页) — Study Notes, Cheatsheet, Chinese & English Paper Showcase" width="100%" />
</p>

---

## 为什么做 Moye（墨页）？

直接让 AI 生成 Typst 文档，往往会踩中一整串固定痛点：字距过挤、卡片误居中、标题编号与正文错位、缺字体变豆腐块、LaTeX 习惯导致数学斜杠 `/` 误排成上下竖分数……

**Moye（墨页）** 把这些实战打磨出来的排版约束沉淀为：

1. **零外网依赖的单包多模 Typst 套件**（`typst.toml` + `lib.typ` + `src/`）：一条 `#import "@local/moye:0.1.0": *` 覆盖 4 类高频学术与学习文档，共享统一的中西文字体回退栈、色彩体系与语义组件；
2. **开箱即用的 AI Agent Skill 与提示词**（`prompts/`）：可直接挂进 Claude Code / Antigravity / Cursor / Codex 或自建沙盒，附带 Typst 0.15 高频避坑清单与多模态视觉自检闭环。

---

## 四套内置模式一览

| 模式 | 入口函数 | 适用场景 | 成品示例 |
| :--- | :--- | :--- | :--- |
| **学习讲义 / 复习笔记** | `#show: study.with(...)` | 课程讲义、期末复习手册、错题精解；4 套克制配色，内置定义/定理/例题/解析/避坑/技巧语义卡片 | [study_demo.pdf](./samples/study_demo.pdf) |
| **考前速查卡** | `#show: cheatsheet.with(...)` | A4 竖版双栏 / 横版三栏公式小抄、真值表、激励表，零浪费高密度排版 | [cheatsheet_demo.pdf](./samples/cheatsheet_demo.pdf) |
| **中文正式论文 / 实验报告** | `#show: paper-zh.with(...)` | 课程/期刊风格中文论文（宋体正文 + 黑体标题 + 2em 首行缩进 + 标准三线表 + GB/T 参考文献）；`variant: "report", cover: true` 自动生成高校实验报告封面 | [paper_zh_demo.pdf](./samples/paper_zh_demo.pdf) · [paper_zh_report_demo.pdf](./samples/paper_zh_report_demo.pdf) |
| **英文正式论文** | `#show: paper-en.with(...)` | `style: "ieee"`（IEEE 双栏会议/期刊）与 `style: "preprint"`（arXiv / NeurIPS 单栏），内置 `booktabs` 三线表与算法伪代码框 | [paper_en_demo.pdf](./samples/paper_en_demo.pdf) |

> **模式自适应语义块**：`#definition`、`#theorem`、`#lemma`、`#proposition`、`#corollary`、`#remark`、`#proof`、`#references` 会根据当前启用的模板自动切换成学习卡片、中文黑体/楷体学术环境或英文斜体学术环境。

### 成品预览

| 学习讲义 (`study`) | 考前双栏速查卡 (`cheatsheet`) |
| :---: | :---: |
| <img src="./assets/study_demo.png" width="380" alt="Moye study notes preview" /> | <img src="./assets/cheatsheet_demo.png" width="380" alt="Moye cheatsheet preview" /> |

| 中文正式论文 (`paper-zh`) | 高校实验报告封面 (`paper-zh` report) | 英文 IEEE 双栏论文 (`paper-en`) |
| :---: | :---: | :---: |
| <img src="./assets/paper_zh_demo.png" width="250" alt="Moye Chinese paper preview" /> | <img src="./assets/paper_zh_report_demo.png" width="250" alt="Moye Chinese lab report cover preview" /> | <img src="./assets/paper_en_demo.png" width="250" alt="Moye English IEEE paper preview" /> |

---

## 快速开始

### 1. 安装 Typst 0.15+

```bash
# macOS (Homebrew)
brew install typst

# Linux / Windows (Cargo / 官方二进制)
# https://github.com/typst/typst/releases
```

### 2. 安装 `@local/moye:0.1.0`

**方式 A：一键安装到全局 `@local` 目录（推荐，之后任意目录可直接 `#import`）**

```bash
# Linux / macOS
./scripts/install-local.sh
```

Windows PowerShell：

```powershell
$dst = "$env:APPDATA\typst\packages\local\moye\0.1.0"
New-Item -ItemType Directory -Force -Path $dst | Out-Null
Copy-Item typst.toml, lib.typ -Destination $dst -Force
Copy-Item src -Destination $dst -Recurse -Force
```

**方式 B：不安装到全局，直接一键编译全部 5 份示例**

```bash
./scripts/compile-examples.sh
```

### 3. 最小文档示例

```typst
#import "@local/moye:0.1.0": *

#show: study.with(
  title: "概率论与数理统计 · 期末核心讲义",
  subtitle: "随机变量分布、极限定理与参数估计",
  course: "期末冲刺",
  date: "2026-12",
  theme: "slate", // "slate" | "forest" | "amber" | "berry"
  toc: true,
)

= 核心抽样分布

#definition(title: "卡方分布")[
  若 $Z_1, dots, Z_n$ 独立同分布于 $N(0, 1)$，则 $chi^2 = sum_(i=1)^n Z_i^2 tilde chi^2(n)$。
]

#pitfall(title: "Typst 数学模式斜杠提示")[
  状态转移表里表示「次态/输出」应写成 `$S_0 \/ 0$`（$S_0 \/ 0$），避免裸 `/` 被排成竖分数。
]
```

编译与自检：

```bash
# 标准编译
typst compile my_notes.typ my_notes.pdf

# 或使用仓库自带体检脚本（编译 + 页数/体积/末页留白/警告检查）
./scripts/typst-check my_notes.typ my_notes.pdf
```

### 4. 编译与排版自检（`scripts/typst-check`）

`scripts/typst-check` 封装 `typst compile` 并对生成的 PDF 做快速体检（页数、文件体积、编译警告、末页填充率与字符数），帮助提前发现末页孤行或大面积留白：

```bash
# 默认输出到同目录 <input>.pdf
./scripts/typst-check my_notes.typ

# 指定输出路径并输出紧凑 JSON（便于 Agent / CI 解析）
./scripts/typst-check my_notes.typ my_notes.pdf --json

# 通过 `--` 将任意参数原样透传给 `typst compile`（如自定义包路径或字体目录）
./scripts/typst-check my_notes.typ out.pdf -- --package-path /path/to/packages --font-path ./fonts

# 直接体检已有 PDF（跳过编译）
./scripts/typst-check my_notes.pdf --json
```

- 核心仅依赖 Python 3.9+ 标准库，可离线运行；如需末页填充率 `last_page_fill_pct` 检测，可选安装 `pip install pypdfium2 pillow`（未安装时会自动回退到 `pypdf` / `PyPDF2` 统计页数与字符数，或仅完成编译检查）。
- 多页文档末页内容过少时会输出 `HINT:` 提示（JSON 中对应 `sparse_last_page: true`）；编译警告超过 5 条时只展示前 5 条并汇总剩余数量。

---

## 字体说明（全平台开箱可用，零豆腐块）

所有模板内置了 **Linux → macOS → Windows** 跨平台中英文字体回退栈（定义集中在 [src/tokens.typ](./src/tokens.typ)）：

- **直接可用**：在 macOS（苹方 / 宋体 / 楷体 / SF Mono）和 Windows（微软雅黑 / 宋体 / 楷体 / Cascadia Mono）上无需额装字体即可直接编译。
- **追求与示例 PDF 100% 一致的出版级观感**，推荐安装以下免费商用字体：
  - 无衬线正文/标题：[MiSans](https://hyperos.mi.com/font) 或 [Noto Sans CJK SC / 思源黑体](https://github.com/notofonts/noto-cjk)
  - 论文正文衬线：[Noto Serif CJK SC / 思源宋体](https://github.com/notofonts/noto-cjk) + [Libertinus Serif](https://github.com/alerque/libertinus)
  - 批注与技巧卡片楷体：[LXGW WenKai（霞鹜文楷）](https://github.com/lxgw/LxgwWenKai)
  - 等宽代码：[Fira Code](https://github.com/tonsky/FiraCode) 或 [JetBrains Mono](https://www.jetbrains.com/lp/mono/)

> **关于 CLI 提示 `warning: unknown font family`**：Typst 会对回退链中当前系统未安装的备用字体名称打印无害提示（例如 Linux 下没有 `PingFang SC`、macOS 下没有 `Microsoft YaHei`），不影响实际渲染，退出码仍为 `0`。

---

## AI Agent 接入指南

[prompts/](./prompts/) 目录提供三种不同粒度的接入方式：

- **[prompts/SKILL.md](./prompts/SKILL.md)**：标准 Agent Skill，直接放到 Claude Code / Antigravity / Cursor / Codex 的 `skills/moye-typst-docs/SKILL.md` 即可自动触发；
- **[prompts/SYSTEM_PROMPT.md](./prompts/SYSTEM_PROMPT.md)**：约 220 字精简系统提示词（中英双语版）+ 多模态视觉自检清单，适合直接嵌进轻量工具/沙盒 Prompt；
- **[prompts/SANDBOX_GUIDE.md](./prompts/SANDBOX_GUIDE.md)**：完整组件 API 与 Typst 0.15 避坑参考手册，适合放进沙盒供 Agent 按需查阅。

---

## 目录结构

```text
moye/
├── typst.toml                   # Typst Package Manifest（符合 Typst Universe 规范）
├── lib.typ                      # 单包统一入口与模式自适应组件路由
├── src/
│   ├── tokens.typ               # 跨平台字体栈、色板与公共基础件
│   ├── study.typ                # 学习讲义 / 复习笔记模式
│   ├── cheatsheet.typ           # 多栏高密度考前速查卡模式
│   ├── paper-zh.typ             # 中文正式学术论文 / 高校实验报告模式
│   └── paper-en.typ             # 英文 IEEE / arXiv 学术论文模式
├── examples/                    # 5 份完整可编译 .typ 示例源码
├── samples/                     # 5 份实编成品 PDF
├── assets/                      # README 首页预览 PNG
├── prompts/                     # Agent Skill、系统提示词与完整组件文档
├── scripts/
│   ├── install-local.sh         # 安装 @local/moye 到本地包目录
│   ├── compile-examples.sh      # 一键编译全部示例与首页预览
│   ├── typst-check              # 编译 + PDF 页数/末页留白/警告自检（支持 --json 与 -- 透传）
│   └── test_typst_check.py      # typst-check 的标准库单元测试
└── LICENSE                      # MIT License
```

---

## License

MIT © 2026 [Evoy (evoy-day)](https://github.com/evoy-day)
