---
name: moye-typst-docs
description: Generate publication-grade Chinese/bilingual study notes, multi-column exam cheatsheets, Chinese academic papers/lab reports, and English IEEE/preprint papers as PDFs using the unified Moye (墨页) Typst 0.15+ package (`@local/moye:0.1.0`), with visual self-verification and LaTeX-to-Typst pitfall guards.
---

# Moye (墨页) — Typst Document Generation Skill

Use this skill whenever the user asks to generate a polished PDF handout, study guide, exam review notes, formula cheatsheet, university lab report, or Chinese/English academic paper.

## 1. Choose the Right Mode (Single Package, Four Modes)

Always import the unified `@local/moye:0.1.0` package instead of styling raw Typst from scratch (zero external `@preview` dependencies; works 100% offline):

| Document Type | Import & Entrypoint | Best For |
| :--- | :--- | :--- |
| **Study Notes / Handout** | `#import "@local/moye:0.1.0": *` + `#show: study.with(...)` | Lecture guides, exam review books, worked problem sets (`theme: "slate" \| "forest" \| "amber" \| "berry"`) |
| **Exam Cheatsheet** | `#import "@local/moye:0.1.0": *` + `#show: cheatsheet.with(...)` | Dense A4 2-col portrait or 3-col landscape formula & quick-reference cards |
| **Chinese Academic Paper / Lab Report** | `#import "@local/moye:0.1.0": *` + `#show: paper-zh.with(...)` | Course papers, journal drafts (2em first-line indent, three-line tables, GB/T refs), or university reports (`variant: "report", cover: true`) |
| **English Academic Paper** | `#import "@local/moye:0.1.0": *` + `#show: paper-en.with(...)` | `style: "ieee"` (two-column conference/journal) or `style: "preprint"` (single-column arXiv/NeurIPS) with `booktabs-table` & `algorithm` |

Shared environments (`#definition`, `#theorem`, `#lemma`, `#proposition`, `#corollary`, `#remark`, `#proof`, `#references`) automatically adapt their visual style and language to the active document template.

See [SANDBOX_GUIDE.md](./SANDBOX_GUIDE.md) for the complete component API.

## 2. Typst 0.15 Mandatory Pitfall Rules (Read Before Writing `.typ`)

1. **Bare `/` in math mode `$...$` creates a vertical fraction (`frac`), NOT an inline slash!**
   - Opposite of LaTeX: writing `$S_0 / 0$`, `$X / Z$`, or `$z_(alpha/2)$` renders a tall stacked fraction.
   - Whenever you mean an **inline horizontal slash separator** (state transition tables `next-state/output` like `$S_0 \/ 0$`, I/O `$X \/ Z$`, subscript quantiles `$z_(alpha\/2)$`, ratios `$a \/ b$`, units `$"m" \/ "s"$`), **ALWAYS escape it as `\/`** (or put `/` outside `$...$`, e.g. `$S_0$/0`).
   - Only use bare `/` when you truly want a stacked mathematical fraction.
2. **Never put Typst math symbols inside backticks**: write `$subset.eq$`, `$emptyset$`, `$in$`, `$union$` in math mode—never `` `subset.eq` ``, which prints literal ASCII.
3. **XOR / XNOR operators**: use `plus.o` ($\oplus$) and `dot.o` ($\odot$) in Typst math mode.
4. **Block equations must have spaces inside `$ ... $`**: multi-line equations (`\`), `cases(...)`, and `mat(...)` must be placed on their own line as block math `$ ... $` so they never collide vertically inside lists.
5. **Strings with `//` inside `#references(...)`**: pass plain quoted strings (`"Author. Title[C]//Proc. Conf..."`) instead of content brackets `[...]` so `//` is not parsed as a Typst line comment.
6. **Avoid duplicate heading numbers**: `study` enables `numbered-headings: true` by default (`01`, `1.1`). Write `= Chapter Title` directly, or pass `numbered-headings: false` if your headings already contain `"第一章：..."`.
7. **Do not override template chrome with harsh raw styles**: avoid `stroke: 1pt` black grids or loud pure red/blue boxes; use built-in semantic components (`#study-table`, `#three-line-table`, `#booktabs-table`, `#compact-table`, `#definition`, `#theorem`, `#pitfall`, `#tip`, `#formula-card`, `#card`).

## 3. Compile & Mandatory Visual QA Workflow

1. Write the `.typ` source file.
2. Compile cleanly (prefer `scripts/typst-check` when available in the repository; otherwise fall back to `typst compile`):
   ```bash
   # Preferred: compile + page/fill/warning self-check
   ./scripts/typst-check doc.typ doc.pdf

   # Pass extra typst compile flags after `--`
   ./scripts/typst-check doc.typ doc.pdf -- --package-path <dir-containing-local/moye/0.1.0>

   # Fallback: plain typst compile
   typst compile doc.typ doc.pdf
   ```
   *(If using an uninstalled checkout, pass `--package-path <dir-containing-local/moye/0.1.0>` after `--` to `typst-check`, pass it directly to `typst compile`, or set `TYPST_PACKAGE_PATH`. Use `--json` for compact machine-readable output, or `./scripts/typst-check doc.pdf --json` to inspect an existing PDF.)*
3. **Always visually inspect rendered pages before delivering the PDF**:
   - Check the `typst-check` summary first: investigate any `warning:` lines or a sparse last page (`sparse_last_page: true` / `HINT: last page is sparse ...`) and tighten spacing or trim content before visual QA.
   - Render pages to PNG (`typst compile --format png --ppi 150 doc.typ page-{n}.png` or `pdftoppm -png -r 150 doc.pdf page`) and inspect at least pages 1–4 plus the final page with your vision tool.
   - Check specifically for:
     - Stacked fractions where inline slashes `\/` were intended (tables, FSMs, subscripts, units);
     - Awkward page breaks, orphan headings, clipped wide tables, or overflowing equations;
     - Unintended centering inside cards or cramped vertical spacing.
4. Fix any visual defect, recompile, and re-verify before handing the final PDF to the user.
