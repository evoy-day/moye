// moye (墨页) — Unified CJK/bilingual Typst template suite (Typst 0.15+)
// https://github.com/evoy-day/moye

#import "src/tokens.typ": active-mode
#import "src/study.typ" as _study
#import "src/cheatsheet.typ" as _cheatsheet
#import "src/paper-zh.typ" as _paper-zh
#import "src/paper-en.typ" as _paper-en

// ── Document Templates ────────────────────────────────────────────────────────
#let study = _study.study
#let cheatsheet = _cheatsheet.cheatsheet
#let paper-zh = _paper-zh.paper-zh
#let paper-en = _paper-en.paper-en

// ── Study Components ──────────────────────────────────────────────────────────
#let badge = _study.badge
#let example = _study.example
#let solution = _study.solution
#let pitfall = _study.pitfall
#let tip = _study.tip
#let callout = _study.callout
#let summary-box = _study.summary-box
#let formula-card = _study.formula-card
#let two-col = _study.two-col
#let study-table = _study.study-table

// ── Cheatsheet Components ─────────────────────────────────────────────────────
#let tag = _cheatsheet.tag
#let section-bar = _cheatsheet.section-bar
#let card = _cheatsheet.card
#let formula-row = _cheatsheet.formula-row
#let compact-table = _cheatsheet.compact-table

// ── Paper Components ──────────────────────────────────────────────────────────
#let three-line-table = _paper-zh.three-line-table
#let code-listing = _paper-zh.code-listing
#let booktabs-table = _paper-en.booktabs-table
#let algorithm = _paper-en.algorithm

// ── Mode-Aware Academic & Study Environments ──────────────────────────────────
// Automatically adapt their styling & language to the active document template
// (`study` | `paper-zh` | `paper-en`).

#let definition(title: none, numbered: true, breakable: true, body) = context {
  let mode = active-mode.get()
  if mode == "paper-en" {
    _paper-en.definition(title: title, body)
  } else if mode == "paper-zh" {
    _paper-zh.definition(title: title, body)
  } else {
    _study.definition(title: title, numbered: numbered, breakable: breakable, body)
  }
}

#let theorem(title: none, kind: "定理", numbered: true, breakable: true, body) = context {
  let mode = active-mode.get()
  if mode == "paper-en" {
    _paper-en.theorem(title: title, body)
  } else if mode == "paper-zh" {
    _paper-zh.theorem(title: title, body)
  } else {
    _study.theorem(title: title, kind: kind, numbered: numbered, breakable: breakable, body)
  }
}

#let lemma(title: none, numbered: true, breakable: true, body) = context {
  let mode = active-mode.get()
  if mode == "paper-en" {
    _paper-en.lemma(title: title, body)
  } else if mode == "paper-zh" {
    _paper-zh.lemma(title: title, body)
  } else {
    _study.theorem(title: title, kind: "引理", numbered: numbered, breakable: breakable, body)
  }
}

#let proposition(title: none, numbered: true, breakable: true, body) = context {
  let mode = active-mode.get()
  if mode == "paper-en" {
    _paper-en.proposition(title: title, body)
  } else if mode == "paper-zh" {
    _paper-zh.proposition(title: title, body)
  } else {
    _study.theorem(title: title, kind: "命题", numbered: numbered, breakable: breakable, body)
  }
}

#let corollary(title: none, numbered: true, breakable: true, body) = context {
  let mode = active-mode.get()
  if mode == "paper-en" {
    _paper-en.corollary(title: title, body)
  } else if mode == "paper-zh" {
    _paper-zh.corollary(title: title, body)
  } else {
    _study.theorem(title: title, kind: "推论", numbered: numbered, breakable: breakable, body)
  }
}

#let remark(title: none, breakable: true, body) = context {
  let mode = active-mode.get()
  if mode == "paper-en" {
    _paper-en.remark(title: title, body)
  } else if mode == "paper-zh" {
    _paper-zh.remark(title: title, body)
  } else {
    _study.callout(title: title, kind: "info", breakable: breakable, body)
  }
}

#let proof(title: auto, breakable: true, body) = context {
  let mode = active-mode.get()
  if mode == "paper-en" {
    _paper-en.proof(title: if title == auto { "Proof" } else { title }, body)
  } else if mode == "paper-zh" {
    _paper-zh.proof(title: if title == auto { "证明" } else { title }, body)
  } else {
    _study.solution(title: if title == auto { "证明" } else { title }, breakable: breakable, body)
  }
}

#let references(title: auto, ..items) = context {
  let mode = active-mode.get()
  if mode == "paper-en" {
    _paper-en.references(title: if title == auto { "References" } else { title }, ..items.pos())
  } else {
    _paper-zh.references(title: if title == auto { "参考文献" } else { title }, ..items.pos())
  }
}
