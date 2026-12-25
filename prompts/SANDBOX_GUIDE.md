# Moye (墨页) — Component API & Typst 0.15 Reference Guide

`@local/moye:0.1.0` is a **single unified Typst 0.15+ package** with zero external `@preview` dependencies. One import unlocks all four document modes plus mode-aware academic environments:

```typst
#import "@local/moye:0.1.0": *
```

---

## 1. Template Selection Overview

| Mode | Entrypoint | Best For | Visual Identity |
| :--- | :--- | :--- | :--- |
| **Study Notes** | `#show: study.with(...)` | Lecture guides, exam review handbooks, worked problem sets | `MiSans` / `Noto Sans CJK` + `LXGW WenKai` + `New Computer Modern Math`, 4 restrained themes (`slate`, `forest`, `amber`, `berry`), semantic cards |
| **Cheatsheet** | `#show: cheatsheet.with(...)` | Dense A4 2-column portrait or 3-column landscape formula cards | Tight multi-column grid, color-coded section bars, compact cards, formula rows, zero wasted print margin |
| **Chinese Paper / Report** | `#show: paper-zh.with(...)` | Formal Chinese papers, theses, university lab/course reports | Songti body + Heiti headings + 2em first-line indent + standard three-line tables + GB/T 7714 references; optional cover page (`variant: "report", cover: true`) |
| **English Paper** | `#show: paper-en.with(...)` | IEEE two-column conference/journal papers & arXiv/NeurIPS single-column preprints | `Libertinus Serif` + `New Computer Modern Math`, `style: "ieee"` or `"preprint"`, `booktabs-table`, numbered `algorithm` pseudocode |

---

## 2. Mode-by-Mode Quick Reference

### Mode 1: Study Notes (`study`)

```typst
#import "@local/moye:0.1.0": *

#show: study.with(
  title: "概率论与数理统计 · 期末核心讲义",
  subtitle: "核心分布、极限定理与假设检验",
  course: "期末冲刺复习",
  author: "Moye Study Guide",
  date: "2026-12",
  tags: ("高频必考", "避坑指南"),
  theme: "slate", // "slate" | "forest" | "amber" | "berry"
  toc: true,
)
```

Components:
- `#definition(title: "...")[...]` / `#theorem(title: "...", kind: "定理")[...]` / `#lemma` / `#proposition` / `#corollary` / `#proof[...]`
- `#example(title: "...")[...]` + `#solution(title: "规范解析")[...]`
- `#pitfall(title: "易错点警示")[...]` / `#tip(title: "直觉与解题技巧", kai: true)[...]`
- `#callout(title: "...", kind: "info" | "warn" | "success" | "danger")[...]`
- `#summary-box(title: "本章核心速记")[...]`
- `#formula-card(title: "...", centered: false)[...]` *(left-aligned by default so multi-step lists never accidentally center; display equations `$ ... $` still center automatically; pass `centered: true` only for a single inline formula)*
- `#badge("高频必考", kind: "accent" | "warn" | "danger" | "success" | "muted")`
- `#study-table(columns: (...), headers: (...), ...)` / `#two-col(left, right, gutter: 12pt, ratio: (1fr, 1fr))`
- **Numbering note**: `numbered-headings: true` prints `01` / `1.1` automatically. Write `= 参数估计` directly; if headings already contain `"第一章："`, pass `numbered-headings: false`.

---

### Mode 2: Exam Cheatsheet (`cheatsheet`)

```typst
#import "@local/moye:0.1.0": *

#show: cheatsheet.with(
  title: "数字逻辑考前速查卡",
  subtitle: "核心公式 · 激励表 · 二级结论",
  course: "期末复习",
  date: "A4 双栏打印版",
  columns: 2,            // 2 for portrait; 3 with `landscape: true`
  landscape: false,
  accent-color: "slate", // "slate" | "teal" | "indigo" | "amber" | "rose" | "forest"
)
```

Components:
- `#section-bar("Title", color: "slate")` *(also applied automatically to `= Level-1 Headings`)*
- `#card(title: "...", color: "teal", breakable: true)[...]`
- `#formula-row("Name", $formula$, note: "Optional brief note")`
- `#compact-table(columns: (...), headers: (...), color: "indigo", ...)`
- `#tag("必背", color: "rose")`

---

### Mode 3: Chinese Academic Paper / University Report (`paper-zh`)

```typst
#import "@local/moye:0.1.0": *

#show: paper-zh.with(
  title: "论文题目",
  authors: ((name: "张三", affil: 1), (name: "李四", affil: 2)),
  affiliations: ("单位一，城市 邮编", "单位二，城市 邮编"),
  abstract: [中文摘要正文……],
  keywords: ("关键词一", "关键词二"),
  en-title: "Optional English Title",
  en-abstract: [Optional English abstract...],
  en-keywords: ("Keyword 1", "Keyword 2"),
  variant: "paper", // "paper" | "report" (with `cover: true`, `school`, `course`, `report-meta`)
  columns: 1,       // 1 (default) or 2 (journal two-column)
)
```

Components:
- `#three-line-table(columns: (...), align: ..., headers: (...), ...)` *(wrap in `#figure(..., caption: [...])` — table captions automatically appear on top, image captions on bottom)*
- `#definition` / `#theorem` / `#lemma` / `#proposition` / `#corollary` / `#remark` / `#proof` *(automatically styled in formal Chinese Heiti + KaiTi)*
- `#code-listing(lang: "go", caption: [...], ...)`
- `#references("...", "...")` *(GB/T 7714 hanging indent)*

---

### Mode 4: English Academic Paper (`paper-en`)

```typst
#import "@local/moye:0.1.0": *

#show: paper-en.with(
  title: "Paper Title",
  authors: (
    (name: "Alex Chen", affiliation: "Dept. of CS, Mingde University", email: "alex@example.edu"),
  ),
  abstract: [Abstract text...],
  keywords: ("Keyword 1", "Keyword 2"),
  venue: "Conference / Preprint Name",
  style: "ieee", // "ieee" (two-column) | "preprint" (single-column arXiv/NeurIPS)
)
```

Components:
- `#booktabs-table(columns: (...), align: ..., headers: (...), ...)`
- `#theorem` / `#lemma` / `#proposition` / `#corollary` / `#definition` / `#remark` / `#proof` *(automatically styled in formal English academic typography)*
- `#algorithm(title: "...", inputs: [...], outputs: [...], [line 1], [line 2])`
- `#references([...], [...])`

---

## 3. Typst 0.15 Syntax Pitfalls & Best Practices

1. **Math slash `/` vs `\/` (Most Frequent LaTeX Habit Bug)**:
   - In Typst math mode `$...$`, bare `/` is `frac(...)` (vertical fraction).
   - For horizontal separators — Mealy state tables `$S_0 \/ 0$`, I/O `$X \/ Z$`, quantiles `$z_(alpha\/2)$`, inline ratios `$a \/ b$`, units `$"m" \/ "s"$` — **always write `\/`** (or move `/` outside `$...$`).
2. **Never put math symbols inside backticks**: write `$subset.eq$`, `$emptyset$`, `$in$`, `$union$` in math mode instead of `` `subset.eq` ``.
3. **Logic operators**: use `plus.o` ($\oplus$) and `dot.o` ($\odot$) in Typst math.
4. **Block math spacing**: put multi-line equations (`\`), `cases(...)`, and `mat(...)` on their own line with spaces (`$ ... $`).
5. **`//` inside `#references(...)`**: pass quoted strings `"Author. Title[C]//Proc..."` rather than `[...]` so `//` is not treated as a comment.
6. **Vector figures**: export Matplotlib/diagram figures as `.svg` or `220+ DPI` `.png` matching the template palette, placed with `#figure(image("fig.svg", width: 85%), caption: [...])`.
7. **Always inspect rendered output**: compile with `typst compile doc.typ doc.pdf` (or `scripts/typst-check`, see §4), render preview images, and visually audit layout before delivery.

---

## 4. Compile & Self-Check Helper (`scripts/typst-check`)

When working inside the Moye repository, `scripts/typst-check` wraps `typst compile` and reports page count, file size, compile warnings, and last-page fill/character count in one command. Extra `typst compile` flags must be placed after `--`:

```bash
./scripts/typst-check doc.typ doc.pdf
./scripts/typst-check doc.typ doc.pdf --json
./scripts/typst-check doc.typ doc.pdf -- --package-path /path/to/packages --font-path ./fonts --root .
./scripts/typst-check existing.pdf --json   # inspect an existing PDF without compiling
```

- **Human-readable summary**: `OK: doc.pdf | pages=N | size=... KB | last_page_fill=...% (... chars) | warnings=N | ...ms`, followed by up to 5 `warning:` lines and any sparse-page `HINT:`.
- **JSON schema**: `ok`, `pdf`, `pages`, `size_bytes`, `last_page_fill_pct`, `last_page_chars`, `sparse_last_page`, `warnings`, `elapsed_ms` (plus `error` on failure). `--json` may appear anywhere before `--`.
- **Interpreting `sparse_last_page` / `HINT:`**: `true` (or `HINT: last page is sparse ...`) indicates a multi-page document whose last page has very little vertical content fill (<20%) or few characters (<120 when fill <45%); tighten spacing or trim content to avoid a trailing overflow page before visual QA.
- **Optional dependencies**: stdlib-only by default; install `pip install pypdfium2 pillow` for `last_page_fill_pct`, or `pypdf` for the page/character-count fallback (without them the script still runs basic compile-only checks).
- **Note**: `--` passthrough applies to `.typ` inputs only; passing extra compile args with a `.pdf` input fails with a clear error.
