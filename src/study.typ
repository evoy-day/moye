// moye/src/study.typ
// Modern, ultra-readable study notes, lecture guides & exam review handbooks (Typst 0.15+)

#import "tokens.typ": (
  active-mode,
  as-kai,
  as-mono,
  as-sans,
  font-math,
  font-sans,
  pill,
  study-palettes,
)

#let _active-palette = state("moye-study-palette", study-palettes.slate)
#let _def-counter = counter("moye-study-def")
#let _thm-counter = counter("moye-study-thm")
#let _ex-counter = counter("moye-study-ex")

/// Inline tag/pill badge: `#badge("高频必考", kind: "warn")`
#let badge(label, kind: "accent") = context {
  let p = _active-palette.get()
  let (fg, bg, bd) = if kind == "warn" {
    (p.amber, p.amber-bg, p.amber-border)
  } else if kind == "danger" or kind == "rose" {
    (p.rose, p.rose-bg, p.rose-border)
  } else if kind == "success" or kind == "teal" {
    (p.teal, p.teal-bg, p.teal-border)
  } else if kind == "muted" {
    (p.muted, p.surface, p.rule)
  } else {
    (p.accent, p.soft, p.soft-border)
  }
  pill(
    label,
    fill: bg,
    fg: fg,
    stroke: 0.5pt + bd,
    size: 7.6pt,
    weight: "medium",
    radius: 3pt,
    px: 5.5pt,
    py: 2.3pt,
    baseline: 0.8pt,
  )
}

/// Internal semantic card builder (breakable by default to prevent awkward half-empty pages)
#let _semantic-card(
  tag: "",
  title: none,
  accent: rgb("#2563EB"),
  bg: rgb("#F4F8FD"),
  border: rgb("#C9DDF4"),
  use-kai: false,
  breakable: true,
  body,
) = block(
  width: 100%,
  breakable: breakable,
  fill: bg,
  stroke: (left: 2.5pt + accent, rest: 0.5pt + border),
  radius: (right: 4.5pt, left: 1.5pt),
  inset: (left: 13pt, right: 13pt, top: 10pt, bottom: 10.5pt),
  above: 1.05em,
  below: 1.15em,
)[
  #set align(left)
  #if tag != "" or title != none [
    #block(width: 100%, sticky: true, below: 0.65em)[
      #set par(leading: 0.6em, justify: false)
      #if tag != "" and title != none [
        #grid(
          columns: (auto, 1fr),
          column-gutter: 7pt,
          align: (left + horizon, left + horizon),
          pill(
            tag,
            fill: white,
            fg: accent,
            stroke: 0.6pt + border,
            size: 7.8pt,
            weight: "bold",
            radius: 2.8pt,
            px: 5.5pt,
            py: 2.4pt,
          ),
          text(
            size: 10pt,
            weight: "bold",
            fill: accent.darken(15%),
            top-edge: "cap-height",
            bottom-edge: "baseline",
            title,
          ),
        )
      ] else if tag != "" [
        #pill(
          tag,
          fill: white,
          fg: accent,
          stroke: 0.6pt + border,
          size: 7.8pt,
          weight: "bold",
          radius: 2.8pt,
          px: 5.5pt,
          py: 2.4pt,
        )
      ] else [
        #text(size: 10pt, weight: "bold", fill: accent.darken(15%), title)
      ]
    ]
  ]
  #if use-kai [
    #as-kai(body)
  ] else [
    #body
  ]
]

/// Definition card (auto-numbered unless `numbered: false`)
#let definition(title: none, numbered: true, breakable: true, body) = {
  if numbered { _def-counter.step() }
  context {
    let p = _active-palette.get()
    let tag = if numbered { "定义 " + _def-counter.display() } else { "定义" }
    _semantic-card(
      tag: tag,
      title: title,
      accent: p.primary,
      bg: p.soft,
      border: p.soft-border,
      breakable: breakable,
      body,
    )
  }
}

/// Theorem / core law card
#let theorem(title: none, kind: "定理", numbered: true, breakable: true, body) = {
  if numbered { _thm-counter.step() }
  context {
    let p = _active-palette.get()
    let tag = if numbered { kind + " " + _thm-counter.display() } else { kind }
    block(
      width: 100%,
      breakable: breakable,
      stroke: 0.75pt + p.soft-border,
      radius: 5pt,
      clip: true,
      above: 1.05em,
      below: 1.15em,
    )[
      #set align(left)
      #block(
        width: 100%,
        sticky: true,
        fill: p.soft,
        inset: (x: 13pt, y: 7.5pt),
        below: 0pt,
        stroke: (bottom: 0.55pt + p.soft-border),
      )[
        #set par(leading: 0.6em, justify: false)
        #if title != none [
          #grid(
            columns: (auto, 1fr),
            column-gutter: 7.5pt,
            align: (left + horizon, left + horizon),
            text(size: 9.5pt, weight: "bold", fill: p.primary, number-width: "tabular", top-edge: "cap-height", bottom-edge: "baseline", tag),
            text(size: 9.8pt, weight: "medium", fill: p.ink, top-edge: "cap-height", bottom-edge: "baseline", title),
          )
        ] else [
          #text(size: 9.5pt, weight: "bold", fill: p.primary, number-width: "tabular", tag)
        ]
      ]
      #block(
        width: 100%,
        fill: white,
        inset: (x: 13pt, y: 10pt),
        body,
      )
    ]
  }
}

/// Worked example box
#let example(title: none, numbered: true, breakable: true, body) = {
  if numbered { _ex-counter.step() }
  context {
    let p = _active-palette.get()
    let tag = if numbered { "例题 " + _ex-counter.display() } else { "例题" }
    _semantic-card(
      tag: tag,
      title: title,
      accent: p.accent,
      bg: p.surface,
      border: p.rule,
      breakable: breakable,
      body,
    )
  }
}

/// Clean solution block (pairs with `#example`)
#let solution(title: "规范解析", breakable: true, body) = context {
  let p = _active-palette.get()
  block(
    width: 100%,
    breakable: breakable,
    stroke: (left: 2pt + p.teal),
    inset: (left: 12pt, top: 5pt, bottom: 6pt, right: 6pt),
    above: 0.65em,
    below: 1.15em,
  )[
    #set align(left)
    #block(width: 100%, sticky: true, below: 0.52em)[
      #set par(leading: 0.6em, justify: false)
      #grid(
        columns: (auto, 1fr),
        column-gutter: 5pt,
        align: (left + horizon, left + horizon),
        text(size: 7.8pt, fill: p.teal, top-edge: "bounds", bottom-edge: "bounds", "▶"),
        text(size: 9.6pt, weight: "bold", fill: p.teal, top-edge: "cap-height", bottom-edge: "baseline", title),
      )
    ]
    #body
  ]
}

/// Pitfall / exam trap callout
#let pitfall(title: "易错点警示", breakable: true, body) = context {
  let p = _active-palette.get()
  _semantic-card(
    tag: "避坑",
    title: title,
    accent: p.amber,
    bg: p.amber-bg,
    border: p.amber-border,
    breakable: breakable,
    body,
  )
}

/// Intuition / study tip callout (rendered in warm KaiTi / LXGW WenKai by default)
#let tip(title: "直觉与解题技巧", kai: true, breakable: true, body) = context {
  let p = _active-palette.get()
  _semantic-card(
    tag: "技巧",
    title: title,
    accent: p.teal,
    bg: p.teal-bg,
    border: p.teal-border,
    use-kai: kai,
    breakable: breakable,
    body,
  )
}

/// General-purpose callout (`kind`: "info" | "warn" | "success" | "danger")
#let callout(title: none, kind: "info", breakable: true, body) = context {
  let p = _active-palette.get()
  let (tag, ac, bg, bd) = if kind == "warn" {
    ("注意", p.amber, p.amber-bg, p.amber-border)
  } else if kind == "success" {
    ("要点", p.teal, p.teal-bg, p.teal-border)
  } else if kind == "danger" {
    ("重点", p.rose, p.rose-bg, p.rose-border)
  } else {
    ("说明", p.accent, p.soft, p.soft-border)
  }
  _semantic-card(tag: tag, title: title, accent: ac, bg: bg, border: bd, breakable: breakable, body)
}

/// Chapter / section summary card
#let summary-box(title: "本章核心速记", breakable: true, body) = context {
  let p = _active-palette.get()
  block(
    width: 100%,
    breakable: breakable,
    fill: p.soft,
    stroke: (top: 2pt + p.primary, rest: 0.55pt + p.soft-border),
    radius: (bottom: 5pt, top: 2pt),
    inset: (x: 13pt, y: 11pt),
    above: 1.1em,
    below: 1.15em,
  )[
    #set align(left)
    #block(width: 100%, sticky: true, below: 0.65em)[
      #set par(leading: 0.6em, justify: false)
      #grid(
        columns: (auto, 1fr),
        column-gutter: 6pt,
        align: (left + horizon, left + horizon),
        text(size: 8pt, fill: p.primary, top-edge: "bounds", bottom-edge: "bounds", "◆"),
        text(size: 10.3pt, weight: "bold", fill: p.primary, top-edge: "cap-height", bottom-edge: "baseline", title),
      )
    ]
    #body
  ]
}

/// Highlighted formula / method card (left-aligned by default; pass `centered: true` for single inline formulas)
#let formula-card(title: none, centered: false, breakable: true, body) = context {
  let p = _active-palette.get()
  block(
    width: 100%,
    breakable: breakable,
    fill: white,
    stroke: 0.75pt + p.soft-border,
    radius: 5pt,
    inset: (x: 13pt, y: 10.5pt),
    above: 0.95em,
    below: 1.05em,
  )[
    #if title != none [
      #block(
        width: 100%,
        sticky: true,
        below: 0.65em,
        inset: (bottom: 4.5pt),
        stroke: (bottom: 0.45pt + p.soft-border),
      )[
        #set align(left)
        #set par(leading: 0.55em, justify: false)
        #text(size: 9.2pt, weight: "bold", fill: p.primary, title)
      ]
    ]
    #if centered [
      #align(center, body)
    ] else [
      #set align(left)
      #body
    ]
  ]
}

/// Two-column side-by-side comparison helper
#let two-col(left, right, gutter: 12pt, ratio: (1fr, 1fr)) = grid(
  columns: ratio,
  column-gutter: gutter,
  left, right,
)

/// Clean modern study table (booktabs + soft tinted header, zero heavy vertical bars)
#let study-table(
  columns: auto,
  align: left + horizon,
  headers: (),
  ..cells,
) = context {
  let p = _active-palette.get()
  block(width: 100%, above: 0.9em, below: 1.05em)[
    #set par(justify: false, leading: 0.78em)
    #table(
      columns: columns,
      align: align,
      inset: (x: 9pt, y: 6.8pt),
      stroke: (x, y) => (
        top: if y == 0 { 1.15pt + p.primary } else if y == 1 { 0.75pt + p.soft-border } else { 0.4pt + p.rule.lighten(30%) },
        bottom: 0.4pt + p.rule.lighten(30%),
        left: none,
        right: none,
      ),
      fill: (_, y) => if y == 0 { p.soft } else if calc.odd(y) { white } else { p.surface },
      table.header(
        ..headers.map(h => text(size: 9.2pt, weight: "bold", fill: p.primary, h)),
      ),
      ..cells,
      table.hline(stroke: 1.1pt + p.primary),
    )
  ]
}

/// Main document template entry point: `#show: study.with(title: "...", ...)`
#let study(
  title: "学习笔记",
  subtitle: none,
  course: none,
  author: none,
  date: none,
  tags: (),
  theme: "slate",
  font-size: 10.2pt,
  toc: false,
  toc-depth: 2,
  numbered-headings: true,
  equation-numbering: "(1)",
  paper: "a4",
  body,
) = {
  let p = study-palettes.at(theme, default: study-palettes.slate)

  set document(title: title, author: if author != none { author } else { () })
  set page(
    paper: paper,
    margin: (top: 23mm, bottom: 22mm, x: 21mm),
    header-ascent: 32%,
    footer-descent: 32%,
    header: context {
      if counter(page).get().first() > 1 {
        let cur-page = here().page()
        let all-h1 = query(selector(heading.where(level: 1)))
        let on-page-h1 = all-h1.filter(h => h.location().page() == cur-page)
        let prev-h1 = query(selector(heading.where(level: 1)).before(here()))
        let current-sec = if on-page-h1.len() > 0 {
          on-page-h1.first().body
        } else if prev-h1.len() > 0 {
          prev-h1.last().body
        } else {
          ""
        }
        let left-label = if course != none { course } else { title }
        set text(size: 7.8pt, fill: p.muted)
        set par(justify: false, leading: 0.5em)
        stack(
          dir: ttb,
          spacing: 4pt,
          grid(
            columns: (auto, 1fr),
            column-gutter: 14pt,
            align: (left + bottom, right + bottom),
            left-label,
            current-sec,
          ),
          line(length: 100%, stroke: 0.45pt + p.rule),
        )
      }
    },
    footer: context {
      set text(size: 7.8pt, fill: p.muted)
      set par(justify: false, leading: 0.5em)
      stack(
        dir: ttb,
        spacing: 4pt,
        line(length: 100%, stroke: 0.45pt + p.rule),
        grid(
          columns: (1fr, auto),
          column-gutter: 12pt,
          align: (left + top, right + top),
          if author != none { author } else if course != none { course } else { "" },
          "第 " + counter(page).display("1 / 1", both: true) + " 页",
        ),
      )
    },
  )

  set text(
    font: font-sans,
    size: font-size,
    fill: p.ink,
    lang: "zh",
    region: "cn",
    cjk-latin-spacing: auto,
  )
  set par(
    leading: 0.80em,
    spacing: 1.05em,
    justify: true,
  )
  show list: set par(justify: false)
  show enum: set par(justify: false)
  set list(
    indent: 0.95em,
    body-indent: 0.6em,
    spacing: 0.85em,
    marker: (text(fill: p.accent, "•"), text(fill: p.muted, "◦"), text(fill: p.muted, "▪")),
  )
  set enum(
    indent: 0.95em,
    body-indent: 0.6em,
    spacing: 0.85em,
  )

  // Headings (optically aligned with tabular numerals & hanging indent on wrap)
  set heading(numbering: if numbered-headings { "1.1" } else { none })
  show heading: set block(sticky: true)

  show heading.where(level: 1): it => {
    v(2.1em, weak: true)
    block(
      width: 100%,
      sticky: true,
      below: 1.35em,
      stroke: (bottom: 0.85pt + p.soft-border),
      inset: (bottom: 6pt),
    )[
      #set par(leading: 0.55em, justify: false)
      #if it.numbering != none [
        #grid(
          columns: (auto, 1fr),
          column-gutter: 8.5pt,
          align: (left + horizon, left + horizon),
          pill(
            counter(heading).display("01"),
            fill: p.soft,
            fg: p.primary,
            stroke: 0.65pt + p.soft-border,
            size: 9.6pt,
            weight: "bold",
            radius: 3.5pt,
            px: 6.5pt,
            py: 3.4pt,
          ),
          text(
            size: 14pt,
            weight: "bold",
            fill: p.primary,
            top-edge: "cap-height",
            bottom-edge: "baseline",
            it.body,
          ),
        )
      ] else [
        #text(size: 14pt, weight: "bold", fill: p.primary, it.body)
      ]
    ]
  }

  show heading.where(level: 2): it => {
    v(1.85em, weak: true)
    block(
      width: 100%,
      sticky: true,
      below: 1.2em,
      stroke: (left: 2.8pt + p.accent),
      inset: (left: 8pt, top: 1.5pt, bottom: 1.5pt),
    )[
      #set par(leading: 0.62em, justify: false)
      #set text(size: 11.8pt, weight: "bold", fill: p.ink)
      #if it.numbering != none [
        #grid(
          columns: (auto, 1fr),
          column-gutter: 6.5pt,
          align: (left + top, left + top),
          text(fill: p.accent, number-width: "tabular", counter(heading).display("1.1")),
          it.body,
        )
      ] else [
        #it.body
      ]
    ]
  }

  show heading.where(level: 3): it => {
    v(1.55em, weak: true)
    block(width: 100%, sticky: true, below: 1.15em)[
      #set par(leading: 0.72em, justify: false)
      #set text(size: 10.6pt, weight: "bold", fill: p.primary)
      #if it.numbering != none [
        #grid(
          columns: (auto, 1fr),
          column-gutter: 5.5pt,
          align: (left + top, left + top),
          text(fill: p.muted, number-width: "tabular", counter(heading).display("1.1.1")),
          it.body,
        )
      ] else [
        #it.body
      ]
    ]
  }

  show heading.where(level: 4): it => {
    v(1.3em, weak: true)
    block(width: 100%, sticky: true, below: 1.0em)[
      #set par(leading: 0.68em, justify: false)
      #set text(size: 10pt, weight: "bold", fill: p.ink)
      #it.body
    ]
  }

  // Math
  show math.equation: set text(font: font-math)
  set math.equation(numbering: equation-numbering)
  show math.equation.where(block: true): set block(above: 0.95em, below: 0.95em)

  // Raw code (inline & block)
  show raw.where(block: false): it => box(
    fill: p.surface,
    stroke: 0.45pt + p.rule.lighten(25%),
    radius: 2.5pt,
    inset: (x: 3.5pt, y: 0pt),
    outset: (y: 2pt),
    as-mono(text(size: 8.6pt, fill: p.primary, it)),
  )
  show raw.where(block: true): it => {
    let has-lang = it.lang != none and str(it.lang).trim() != ""
    let top-pad = if has-lang { 10pt } else { 8.5pt }
    block(
      width: 100%,
      breakable: true,
      clip: true,
      fill: p.surface,
      stroke: (left: 2.5pt + p.accent, rest: 0.55pt + p.rule.lighten(20%)),
      radius: (right: 4pt, left: 1.5pt),
      inset: (x: 11pt, top: top-pad, bottom: 8.5pt),
      above: 0.85em,
      below: 0.95em,
      {
        if has-lang {
          place(
            top + right,
            dx: 11pt,
            dy: -top-pad,
            box(
              fill: p.rule.lighten(58%),
              stroke: (
                left: 0.45pt + p.rule.lighten(22%),
                bottom: 0.45pt + p.rule.lighten(22%),
              ),
              radius: (bottom-left: 3pt),
              inset: (x: 4.5pt, y: 1.5pt),
              text(
                size: 5.8pt,
                weight: "semibold",
                tracking: 0.05em,
                fill: p.muted,
                upper(it.lang),
              ),
            ),
          )
        }
        set text(size: 8.5pt, fill: p.ink)
        set par(leading: 0.7em, justify: false)
        as-mono(it)
      },
    )
  }

  // Quote blocks rendered in warm KaiTi / LXGW WenKai
  show quote.where(block: true): it => block(
    width: 100%,
    breakable: true,
    fill: p.surface,
    stroke: (left: 2.5pt + p.rule),
    inset: (left: 12pt, right: 11pt, y: 8.5pt),
    above: 0.85em,
    below: 0.95em,
    as-kai(text(size: 10pt, fill: p.muted.darken(20%), it.body)),
  )

  // Default table polish
  show table: it => {
    v(1.3em, weak: true)
    it
    v(1.15em, weak: true)
  }
  show table: set par(justify: false, leading: 0.78em)
  set table(
    inset: (x: 8.5pt, y: 6.2pt),
    stroke: (x, y) => (
      top: if y == 0 { 1.1pt + p.primary } else { 0.45pt + p.rule.lighten(25%) },
      bottom: 0.45pt + p.rule.lighten(25%),
      left: none,
      right: none,
    ),
    fill: (_, y) => if y == 0 { p.soft } else if calc.odd(y) { white } else { p.surface },
  )
  show table.cell.where(y: 0): set text(weight: "bold", fill: p.primary, size: 9.2pt)

  // Figures
  set figure(gap: 0.65em)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: it => text(size: 8.8pt, fill: p.muted, it)

  // Links & emphasis
  show link: set text(fill: p.accent)
  show strong: set text(fill: p.ink.darken(15%))

  // Store active mode/palette & reset counters
  active-mode.update("study")
  _active-palette.update(p)
  _def-counter.update(0)
  _thm-counter.update(0)
  _ex-counter.update(0)

  // Compact Editorial Title Banner on Page 1
  block(width: 100%, below: 1.35em)[
    #set par(justify: false)
    #if course != none [
      #text(size: 8.6pt, weight: "bold", fill: p.accent, tracking: 0.06em, course)
      #v(0.3em)
    ]
    #text(size: 20pt, weight: "bold", fill: p.primary, title)
    #if subtitle != none [
      #v(0.35em)
      #as-kai(text(size: 11.4pt, fill: p.muted, subtitle))
    ]
    #if author != none or date != none or tags.len() > 0 [
      #v(0.65em)
      #grid(
        columns: (1fr, auto),
        column-gutter: 10pt,
        align: (left + horizon, right + horizon),
        {
          let meta = ()
          if author != none { meta.push("整理：" + author) }
          if date != none { meta.push(date) }
          text(size: 8.6pt, fill: p.muted, meta.join("   |   "))
        },
        {
          if tags.len() > 0 {
            for t in tags {
              h(4pt)
              badge(t, kind: "accent")
            }
          }
        },
      )
    ]
    #v(0.65em)
    #stack(
      dir: ttb,
      spacing: 2pt,
      line(length: 100%, stroke: 1.5pt + p.primary),
      line(length: 100%, stroke: 0.45pt + p.soft-border),
    )
  ]

  // Optional clean Table of Contents
  if toc [
    #block(
      width: 100%,
      fill: p.surface,
      stroke: 0.6pt + p.soft-border,
      radius: 5pt,
      inset: (x: 14pt, y: 11pt),
      below: 1.35em,
    )[
      #set par(justify: false)
      #text(size: 10.2pt, weight: "bold", fill: p.primary, "目录")
      #v(0.45em)
      #outline(title: none, depth: toc-depth, indent: 1.2em)
    ]
  ]

  body
}
