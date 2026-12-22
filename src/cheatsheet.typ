// moye/src/cheatsheet.typ
// High-density, crisp multi-column exam cheatsheet & formula reference card (Typst 0.15+)

#import "tokens.typ": (
  active-mode,
  cheatsheet-colors,
  as-mono,
  font-math,
  font-sans,
  ink,
  muted,
  rule,
)

/// Micro inline pill: `#tag("必背", color: "rose")`
#let tag(label, color: "slate") = {
  let c = cheatsheet-colors.at(color, default: cheatsheet-colors.slate)
  box(
    fill: c.bg,
    stroke: 0.45pt + c.bd,
    radius: 2pt,
    inset: (x: 4pt, y: 1.7pt),
    baseline: 0.7pt,
    text(
      size: 6.8pt,
      weight: "bold",
      fill: c.fg,
      top-edge: "cap-height",
      bottom-edge: "baseline",
      label,
    ),
  )
}

/// Column-spanning clean editorial section divider (zero heavy dark fill; crisp in print)
#let section-bar(title, color: "slate") = {
  let c = cheatsheet-colors.at(color, default: cheatsheet-colors.slate)
  v(0.75em, weak: true)
  block(
    width: 100%,
    sticky: true,
    stroke: (bottom: 0.65pt + c.bd),
    inset: (bottom: 3.8pt),
    below: 0.55em,
    grid(
      columns: (auto, 1fr),
      column-gutter: 5.5pt,
      align: (left + horizon, left + horizon),
      box(
        width: 2.6pt,
        height: 9pt,
        radius: 1pt,
        fill: c.fg,
      ),
      text(
        size: 8.9pt,
        weight: "bold",
        fill: c.fg,
        top-edge: "cap-height",
        bottom-edge: "baseline",
        title,
      ),
    ),
  )
}

/// Compact reference card (breakable by default so columns pack cleanly)
#let card(title: none, color: "slate", breakable: true, body) = {
  let c = cheatsheet-colors.at(color, default: cheatsheet-colors.slate)
  block(
    width: 100%,
    breakable: breakable,
    stroke: 0.6pt + c.bd,
    radius: 3.5pt,
    clip: true,
    above: 0.4em,
    below: 0.55em,
  )[
    #set align(left)
    #if title != none [
      #block(
        width: 100%,
        sticky: true,
        fill: c.bg,
        stroke: (bottom: 0.5pt + c.bd),
        inset: (x: 7pt, y: 4.2pt),
        below: 0pt,
        text(
              size: 8.2pt,
          weight: "bold",
          fill: c.fg,
          top-edge: "cap-height",
          bottom-edge: "baseline",
          title,
        ),
      )
    ]
    #block(
      width: 100%,
      fill: white,
      inset: (x: 7pt, y: 5.5pt),
      body,
    )
  ]
}

/// Compact formula row (`name | formula | optional note`)
#let formula-row(name, formula, note: none) = block(
  width: 100%,
  inset: (y: 4pt),
  below: 0pt,
  stroke: (bottom: 0.35pt + rule.lighten(35%)),
)[
  #grid(
    columns: (auto, 1fr),
    column-gutter: 7pt,
    align: (left + horizon, right + horizon),
    text(size: 7.9pt, weight: "medium", fill: ink, name),
    formula,
  )
  #if note != none [
    #v(2pt)
    #text(size: 7.2pt, fill: muted, note)
  ]
]

/// Compact table tailored for dense cheatsheets
#let compact-table(
  columns: auto,
  align: left + horizon,
  headers: (),
  color: "slate",
  ..cells,
) = {
  let c = cheatsheet-colors.at(color, default: cheatsheet-colors.slate)
  block(width: 100%, above: 0.35em, below: 0.45em)[
    #set par(justify: false, leading: 0.58em)
    #table(
      columns: columns,
      align: align,
      inset: (x: 5pt, y: 4.5pt),
      stroke: (x, y) => (
        top: if y == 0 { 0.9pt + c.fg } else { 0.35pt + rule.lighten(25%) },
        bottom: 0.35pt + rule.lighten(25%),
        left: none,
        right: none,
      ),
      fill: (_, y) => if y == 0 { c.bg } else if calc.odd(y) { white } else { rgb("#F8FAFC") },
      table.header(
        ..headers.map(h => text(size: 7.5pt, weight: "bold", fill: c.fg, h)),
      ),
      ..cells,
      table.hline(stroke: 0.9pt + c.fg),
    )
  ]
}

/// Main cheatsheet template entry point: `#show: cheatsheet.with(title: "...", ...)`
#let cheatsheet(
  title: "考前速查卡",
  subtitle: none,
  course: none,
  date: none,
  columns: 2,
  landscape: false,
  font-size: 8.2pt,
  accent-color: "slate",
  paper: "a4",
  body,
) = {
  let c = cheatsheet-colors.at(accent-color, default: cheatsheet-colors.slate)

  set document(title: title)
  set page(
    paper: paper,
    flipped: landscape,
    margin: (top: 10.5mm, bottom: 11.5mm, x: 10.5mm),
    footer-descent: 28%,
    footer: context {
      set text(size: 7pt, fill: muted)
      set par(justify: false, leading: 0.45em)
      stack(
        dir: ttb,
        spacing: 3pt,
        line(length: 100%, stroke: 0.35pt + rule),
        grid(
          columns: (1fr, auto),
          column-gutter: 10pt,
          align: (left + top, right + top),
          if course != none { course + " · " + title } else { title },
          "第 " + counter(page).display("1 / 1", both: true) + " 页",
        ),
      )
    },
  )

  set text(
    font: font-sans,
    size: font-size,
    fill: ink,
    lang: "zh",
    region: "cn",
    cjk-latin-spacing: auto,
  )
  set par(leading: 0.64em, spacing: 0.54em, justify: false)
  show list: set par(justify: false)
  show enum: set par(justify: false)
  set list(indent: 0.55em, body-indent: 0.45em, spacing: 0.44em, marker: text(fill: c.fg, "•"))
  set enum(indent: 0.55em, body-indent: 0.45em, spacing: 0.44em)

  // Compact headings mapped cleanly to section pills / subheaders
  set heading(numbering: none)
  show heading: set block(sticky: true)
  show heading.where(level: 1): it => section-bar(it.body, color: accent-color)
  show heading.where(level: 2): it => {
    v(0.7em, weak: true)
    block(width: 100%, sticky: true, below: 0.55em)[
      #grid(
        columns: (auto, 1fr),
        column-gutter: 4pt,
        align: (left + horizon, left + horizon),
        text(size: 7pt, fill: c.fg, top-edge: "bounds", bottom-edge: "bounds", "▶"),
        text(size: 8.5pt, weight: "bold", fill: ink, top-edge: "cap-height", bottom-edge: "baseline", it.body),
      )
    ]
  }
  show heading.where(level: 3): it => {
    v(0.58em, weak: true)
    block(width: 100%, sticky: true, below: 0.52em, text(size: 8pt, weight: "bold", fill: muted.darken(25%), it.body))
  }

  // Math & code
  show math.equation: set text(font: font-math)
  show math.equation.where(block: true): set block(above: 0.5em, below: 0.5em)

  show raw.where(block: false): it => box(
    fill: rgb("#F1F5F9"),
    radius: 2pt,
    inset: (x: 2.5pt, y: 0pt),
    outset: (y: 1.5pt),
    as-mono(text(size: 7.4pt, fill: c.fg, it)),
  )
  show raw.where(block: true): it => block(
    width: 100%,
    breakable: true,
    fill: rgb("#F8FAFC"),
    stroke: 0.45pt + rule,
    radius: 2.5pt,
    inset: 5.5pt,
    above: 0.35em,
    below: 0.45em,
    {
      set text(size: 7.2pt, fill: ink)
      set par(leading: 0.55em)
      as-mono(it)
    },
  )

  show table: it => {
    v(0.55em, weak: true)
    it
    v(0.65em, weak: true)
  }
  show table: set par(justify: false, leading: 0.58em)
  set table(
    inset: (x: 5pt, y: 4.5pt),
    stroke: (x, y) => (
      top: if y == 0 { 0.9pt + c.fg } else { 0.35pt + rule.lighten(25%) },
      bottom: 0.35pt + rule.lighten(25%),
      left: none,
      right: none,
    ),
    fill: (_, y) => if y == 0 { c.bg } else if calc.odd(y) { white } else { rgb("#F8FAFC") },
  )
  show table.cell.where(y: 0): set text(weight: "bold", fill: c.fg, size: 7.5pt)

  active-mode.update("cheatsheet")

  // Clean editorial masthead on Page 1 (light ink-on-paper, zero heavy dark banner)
  block(
    width: 100%,
    below: 0.8em,
  )[
    #grid(
      columns: (1fr, auto),
      column-gutter: 12pt,
      align: (left + bottom, right + bottom),
      stack(
        dir: ttb,
        spacing: 4pt,
        text(size: 13.2pt, weight: "bold", fill: c.fg, title),
        ..if subtitle != none {
          (text(size: 7.8pt, fill: muted, subtitle),)
        } else { () },
      ),
      {
        let meta = ()
        if course != none { meta.push(course) }
        if date != none { meta.push(date) }
        if meta.len() > 0 {
          text(size: 7.6pt, fill: muted, meta.join("  |  "))
        }
      },
    )
    #v(5pt)
    #stack(
      dir: ttb,
      spacing: 1.8pt,
      line(length: 100%, stroke: 1.35pt + c.fg),
      line(length: 100%, stroke: 0.45pt + c.bd),
    )
  ]

  show: rest => std.columns(columns, gutter: 6mm, rest)
  body
}
