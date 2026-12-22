# Drop-In System Prompt Snippet for AI Agents

Append the concise snippet below to your coding/document agent's system prompt (only ~220 Chinese characters / ~120 tokens, high KV-cache efficiency).

---

## Chinese Prompt (Recommended for CJK / Bilingual Agents)

```text
【排版与文档生成】生成 PDF 讲义、速查卡、实验报告或中英文论文时，优先使用 Typst 0.15+ 与内置单包 `@local/moye:0.1.0`（零外网依赖，按需 `#show: study.with(...)` / `cheatsheet.with(...)` / `paper-zh.with(...)` / `paper-en.with(...)`，详细组件见 `SANDBOX_GUIDE.md`）。写作严格遵守：
1. Typst 数学模式 `$...$` 中裸 `/` 会排成上下竖分数（与 LaTeX 相反）！凡表横斜杠分隔（如状态表次态/输出 `$S_0 \/ 0$`、输入输出 `$X \/ Z$`、下标 `$z_(alpha\/2)$`、单位 `$"m" \/ "s"$`）必须写成 `\/` 或把 `/` 移出数学模式；仅真分式才用裸 `/`。
2. 禁止将 `subset.eq`、`in` 等数学符号写入反引号代码块；多行公式、`cases`/`mat` 须独立成行用带空格块级 `$ ... $`；含 `[C]//` 或 `https://` 的 `#references` 条目直接传双引号字符串。
3. 编译后必须转图做多模态视觉自检（重点排查：斜杠误排竖分数、表格溢出、异常居中、孤行标题与分页留白），确认无误再交付成品 PDF。
```

## English Prompt (For International Agents)

```text
[Typesetting & PDF Generation] For study guides, cheatsheets, lab reports, and Chinese/English academic papers, use Typst 0.15+ with the unified `@local/moye:0.1.0` package (`study`, `cheatsheet`, `paper-zh`, `paper-en`; zero external dependencies). Follow these strict rules:
1. In Typst math mode `$...$`, bare `/` renders a stacked vertical fraction (unlike LaTeX). For horizontal slash separators (FSM transitions `$S_0 \/ 0$`, subscripts `$z_(alpha\/2)$`, ratios `$a \/ b$`, units `$"m" \/ "s"$`), ALWAYS escape as `\/` (or place `/` outside `$...$`).
2. Never put Typst math symbols inside backticks; put multi-line equations, `cases(...)`, and `mat(...)` in spaced block math `$ ... $`; pass quoted strings to `#references(...)` if entries contain `//`.
3. After `typst compile`, render pages to PNG and visually inspect pages 1–4 + the final page for accidental stacked fractions, table overflow, orphan headings, or cramped spacing before delivering the PDF.
```

---

## Multimodal Visual QA Checklist

When inspecting rendered PNG pages before delivery, check these 5 items:

1. **Math slashes**: Any `$S_0 / 0$` or `$z_(alpha/2)$` accidentally stacked into a tall fraction inside tables or prose? -> Replace `/` with `\/`.
2. **Heading & badge alignment**: Are chapter numbers, section titles, and inline pills cleanly aligned with no duplicated numbering (e.g. `01 第一章`)?
3. **Tables & code blocks**: Any column overflowing the page margin or wrapping into 1-character-wide vertical strips? -> Adjust `columns: (...fr)` ratios.
4. **Pagination & breathing room**: Any orphan heading at the bottom of a page, awkward half-empty page before an unbreakable block, or cramped spacing below level-3 headings?
5. **Fonts & glyphs**: Any missing glyphs (tofu `□`) or accidental raw Typst tokens (`subset.eq`, `alpha`) printed in monospace?
