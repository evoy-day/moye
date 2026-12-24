// moye — Shared design tokens, cross-platform font stacks, palettes & helpers

#let active-mode = state("moye-mode", "study")

// Cross-platform font stacks:
// Linux/OSS (MiSans / Noto CJK / LXGW WenKai / Fira Code) -> macOS -> Windows -> fallback
#let font-sans = ("MiSans", "Noto Sans CJK SC", "PingFang SC", "Microsoft YaHei", "DejaVu Sans")
#let font-hei = ("Noto Sans CJK SC", "MiSans", "PingFang SC", "Microsoft YaHei", "DejaVu Sans")
#let font-song = ("Liberation Serif", "Noto Serif CJK SC", "Songti SC", "SimSun", "DejaVu Sans")
#let font-serif-en = ("Libertinus Serif", "Liberation Serif", "Times New Roman", "Noto Serif CJK SC", "Songti SC", "SimSun")
#let font-kai = ("LXGW WenKai", "Noto Serif CJK SC", "Kaiti SC", "KaiTi")
#let font-mono = ("Fira Code", "Liberation Mono", "Noto Sans Mono CJK SC", "SF Mono", "Cascadia Mono", "DejaVu Sans Mono")
#let font-math = "New Computer Modern Math"

// Single-span font wrappers (avoid repeating `unknown font family` warnings across call sites)
#let as-sans(body) = {
  set text(font: font-sans)
  body
}
#let as-hei(body) = {
  set text(font: font-hei)
  body
}
#let as-kai(body) = {
  set text(font: font-kai)
  body
}
#let as-mono(body) = {
  set text(font: font-mono, ligatures: false, features: (calt: 0, liga: 0, clig: 0))
  body
}

// Insert zero-width break opportunities inside long unspaced inline code identifiers
// so narrow multi-column tables and cards wrap cleanly instead of overflowing columns.
#let break-inline-code(s) = {
  if s.len() <= 12 {
    s
  } else {
    s.replace("_", "_\u{200B}")
     .replace("/", "/\u{200B}")
     .replace(".", ".\u{200B}")
     .replace("-", "-\u{200B}")
     .replace("::", "::\u{200B}")
  }
}

#let inline-code(it, fill: none, size: 8.2pt, color: none) = {
  let body = if color != none {
    as-mono(text(size: size, fill: color, break-inline-code(it.text)))
  } else {
    as-mono(text(size: size, break-inline-code(it.text)))
  }
  if fill != none {
    highlight(
      fill: fill,
      radius: 2pt,
      extent: 1.8pt,
      top-edge: "ascender",
      bottom-edge: "descender",
      body,
    )
  } else {
    body
  }
}

// Neutral editorial ink tokens
#let ink = rgb("#1E293B")
#let ink-paper = rgb("#111827")
#let muted = rgb("#64748B")
#let muted-paper = rgb("#4B5563")
#let rule = rgb("#CBD5E1")
#let rule-paper = rgb("#9CA3AF")

// Study theme palettes
#let study-palettes = (
  slate: (
    primary: rgb("#1E3A5F"),
    accent: rgb("#2563EB"),
    soft: rgb("#F4F8FD"),
    soft-border: rgb("#C9DDF4"),
    teal: rgb("#0F766E"),
    teal-bg: rgb("#F2FCFA"),
    teal-border: rgb("#A7E8DC"),
    amber: rgb("#B45309"),
    amber-bg: rgb("#FFFDF2"),
    amber-border: rgb("#F6DA93"),
    rose: rgb("#BE123C"),
    rose-bg: rgb("#FFF5F6"),
    rose-border: rgb("#F8C4CE"),
    ink: rgb("#1E293B"),
    muted: rgb("#64748B"),
    rule: rgb("#CBD5E1"),
    surface: rgb("#F8FAFC"),
  ),
  forest: (
    primary: rgb("#1B4332"),
    accent: rgb("#2D6A4F"),
    soft: rgb("#F2F9F5"),
    soft-border: rgb("#BEE3CC"),
    teal: rgb("#0E7490"),
    teal-bg: rgb("#F1FCFE"),
    teal-border: rgb("#A8E4F0"),
    amber: rgb("#B45309"),
    amber-bg: rgb("#FFFDF2"),
    amber-border: rgb("#F6DA93"),
    rose: rgb("#BE123C"),
    rose-bg: rgb("#FFF5F6"),
    rose-border: rgb("#F8C4CE"),
    ink: rgb("#1F2937"),
    muted: rgb("#5F6F65"),
    rule: rgb("#CBD5D0"),
    surface: rgb("#F7FAF8"),
  ),
  amber: (
    primary: rgb("#5C3A21"),
    accent: rgb("#B45309"),
    soft: rgb("#FDF9F3"),
    soft-border: rgb("#EED5B0"),
    teal: rgb("#1E6B52"),
    teal-bg: rgb("#F2FAF6"),
    teal-border: rgb("#B7E0CE"),
    amber: rgb("#9A3412"),
    amber-bg: rgb("#FFF9F2"),
    amber-border: rgb("#F7CFA7"),
    rose: rgb("#9F1239"),
    rose-bg: rgb("#FFF5F6"),
    rose-border: rgb("#F8C4CE"),
    ink: rgb("#292524"),
    muted: rgb("#78716C"),
    rule: rgb("#D6D3D1"),
    surface: rgb("#FAF8F5"),
  ),
  berry: (
    primary: rgb("#3B2F63"),
    accent: rgb("#6D4C9E"),
    soft: rgb("#F7F5FC"),
    soft-border: rgb("#D7CBEF"),
    teal: rgb("#0F766E"),
    teal-bg: rgb("#F2FCFA"),
    teal-border: rgb("#A7E8DC"),
    amber: rgb("#B45309"),
    amber-bg: rgb("#FFFDF2"),
    amber-border: rgb("#F6DA93"),
    rose: rgb("#BE123C"),
    rose-bg: rgb("#FFF5F6"),
    rose-border: rgb("#F8C4CE"),
    ink: rgb("#1E1B2E"),
    muted: rgb("#6B6680"),
    rule: rgb("#D4D0E2"),
    surface: rgb("#FAF9FD"),
  ),
)

// Cheatsheet accent colors
#let cheatsheet-colors = (
  slate: (fg: rgb("#1E3A5F"), bg: rgb("#F2F6FB"), bd: rgb("#C2D8F2")),
  teal: (fg: rgb("#0F766E"), bg: rgb("#F1FCFA"), bd: rgb("#9CE8DB")),
  indigo: (fg: rgb("#4338CA"), bg: rgb("#F1F4FF"), bd: rgb("#C7D2FE")),
  amber: (fg: rgb("#B45309"), bg: rgb("#FFFDF2"), bd: rgb("#F6DA93")),
  rose: (fg: rgb("#BE123C"), bg: rgb("#FFF4F5"), bd: rgb("#F8C4CE")),
  forest: (fg: rgb("#166534"), bg: rgb("#F2FCF5"), bd: rgb("#B8E6C8")),
)

/// Optically centered pill badge using cap-height to baseline edges
#let pill(
  label,
  fill: rgb("#2563EB"),
  fg: white,
  stroke: none,
  size: 7.8pt,
  weight: "bold",
  radius: 3pt,
  px: 5.5pt,
  py: 2.6pt,
  baseline: 0pt,
) = box(
  fill: fill,
  stroke: stroke,
  radius: radius,
  inset: (x: px, y: py),
  baseline: baseline,
  as-sans(text(
    size: size,
    weight: weight,
    fill: fg,
    number-width: "tabular",
    top-edge: "cap-height",
    bottom-edge: "baseline",
    label,
  )),
)
