// moye/src/paper-zh.typ
// Formal Chinese Academic Paper & University Course/Lab Report Template (Typst 0.15+)

#import "tokens.typ": (
  active-mode,
  as-hei,
  as-kai,
  as-mono,
  font-math,
  font-song,
  ink-paper as _ink,
  muted-paper as _muted,
  rule-paper as _rule,
)

#let _thm-counter = counter("moye-paper-zh-thm")
#let _def-counter = counter("moye-paper-zh-def")
#let _lem-counter = counter("moye-paper-zh-lem")
#let _in-listing = state("moye-paper-zh-in-listing", false)
#let _in-three-line = state("moye-paper-zh-in-three-line", false)

/// Authentic Chinese academic three-line table (三线表: 1.2pt top / 0.6pt header / 1.2pt bottom)
#let three-line-table(
  columns: auto,
  align: center + horizon,
  headers: (),
  ..cells,
) = {
  _in-three-line.update(true)
  set text(size: 9.2pt)
  set par(first-line-indent: 0pt, leading: 0.72em, justify: false)
  table(
    columns: columns,
    align: align,
    inset: (x: 8pt, y: 5.5pt),
    stroke: (x, y) => (
      top: if y == 0 { 1.2pt + black } else if y == 1 { 0.6pt + black } else { none },
      bottom: none,
      left: none,
      right: none,
    ),
    table.header(
      ..headers.map(h => as-hei(text(size: 9.2pt, weight: "bold", h))),
    ),
    ..cells,
    table.hline(stroke: 1.2pt + black),
  )
  _in-three-line.update(false)
}

/// Formal theorem / lemma / definition / proof environments
#let _env-box(label, title: none, ctr: none, body) = {
  if ctr != none { ctr.step() }
  context {
    let head = if ctr != none { label + " " + ctr.display() } else { label }
    let full-head = if title != none { head + "（" + title + "）" } else { head }
    block(width: 100%, breakable: true, above: 0.85em, below: 0.85em)[
      #set par(first-line-indent: 0pt)
      #as-hei(text(weight: "bold", fill: _ink, full-head + "　"))
      #as-kai(text(fill: _ink, body))
    ]
  }
}

#let theorem(title: none, body) = _env-box("定理", title: title, ctr: _thm-counter, body)
#let lemma(title: none, body) = _env-box("引理", title: title, ctr: _lem-counter, body)
#let definition(title: none, body) = _env-box("定义", title: title, ctr: _def-counter, body)
#let proposition(title: none, body) = _env-box("命题", title: title, ctr: _thm-counter, body)
#let corollary(title: none, body) = _env-box("推论", title: title, ctr: _thm-counter, body)
#let remark(title: none, body) = _env-box("注", title: title, ctr: none, body)

#let proof(title: "证明", body) = block(width: 100%, breakable: true, above: 0.6em, below: 0.9em)[
  #set par(first-line-indent: 0pt)
  #as-hei(text(weight: "bold", fill: _ink, title + "："))
  #body
  #h(1fr)
  #text(font: font-math, size: 9.5pt, $square$)
]

/// Clean framed code listing suitable for formal reports & CS papers
#let code-listing(code, caption: none, lang: none) = {
  let content-block = block(
    width: 100%,
    breakable: true,
    fill: rgb("#F9FAFB"),
    stroke: (top: 0.9pt + rgb("#374151"), bottom: 0.9pt + rgb("#374151")),
    inset: (x: 10pt, y: 8.5pt),
    above: 0.5em,
    below: 0.65em,
  )[
    #_in-listing.update(true)
    #set align(left)
    #set par(first-line-indent: 0pt, leading: 0.66em, justify: false)
    #set text(size: 8.4pt, fill: _ink)
    #as-mono(if type(code) == str { raw(code, lang: lang, block: true) } else { code })
    #_in-listing.update(false)
  ]
  if caption != none {
    figure(content-block, kind: "listing", supplement: [清单], caption: caption)
  } else {
    content-block
  }
}

/// GB/T 7714-style hanging-indent numbered references list
#let references(title: "参考文献", ..items) = {
  let entries = items.pos()
  v(1.2em, weak: true)
  block(sticky: true, below: 0.65em)[
    #set par(first-line-indent: 0pt)
    #as-hei(text(size: 12pt, weight: "bold", fill: _ink, title))
  ]
  set text(size: 9.2pt, fill: _ink)
  set par(first-line-indent: 0pt, leading: 0.8em, justify: true)
  grid(
    columns: (2.2em, 1fr),
    column-gutter: 5pt,
    row-gutter: 0.5em,
    align: (left + top, left + top),
    ..entries.enumerate().map(((i, item)) => ("[" + str(i + 1) + "]", item)).flatten(),
  )
}

/// Main formal Chinese academic paper / report template
/// `variant`: "paper" (journal/course thesis) | "report" (university lab/design report)
#let paper-zh(
  title: "学术论文标题",
  subtitle: none,
  authors: (),
  affiliations: (),
  abstract: none,
  keywords: (),
  en-title: none,
  en-abstract: none,
  en-keywords: (),
  variant: "paper",
  cover: false,
  school: none,
  course: none,
  report-meta: (),
  date: none,
  header-text: none,
  toc: false,
  columns: 1,
  font-size: auto,
  paper: "a4",
  body,
) = {
  let body-size = if font-size != auto { font-size } else if columns > 1 { 9.5pt } else { 10.5pt }
  let is-report-cover = (variant == "report" and cover)

  set document(
    title: title,
    author: authors.map(a => if type(a) == dictionary { a.at("name", default: "") } else { str(a) }),
  )

  set text(
    font: font-song,
    size: body-size,
    fill: _ink,
    lang: "zh",
    region: "cn",
    cjk-latin-spacing: auto,
  )
  set par(
    leading: if columns > 1 { 0.78em } else { 0.84em },
    spacing: if columns > 1 { 0.84em } else { 0.96em },
    first-line-indent: (amount: 2em, all: true),
    justify: true,
  )

  // Formal headings (unified Heiti, zero indent, hanging align on wrap, sticky)
  set heading(numbering: "1.1")
  show heading: set block(sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)

  show heading.where(level: 1): it => {
    v(1.65em, weak: true)
    block(width: 100%, sticky: true, below: 1.05em)[
      #as-hei({
        set text(size: if columns > 1 { 11.5pt } else { 13.5pt }, weight: "bold", fill: _ink)
        if it.numbering != none {
          grid(columns: (auto, 1fr), column-gutter: 0.6em, align: (left + top, left + top), text(number-width: "tabular", counter(heading).display("1")), it.body)
        } else { it.body }
      })
    ]
  }
  show heading.where(level: 2): it => {
    v(1.5em, weak: true)
    block(width: 100%, sticky: true, below: 1.05em)[
      #as-hei({
        set text(size: if columns > 1 { 10.3pt } else { 11.5pt }, weight: "bold", fill: _ink)
        if it.numbering != none {
          grid(columns: (auto, 1fr), column-gutter: 0.55em, align: (left + top, left + top), text(number-width: "tabular", counter(heading).display("1.1")), it.body)
        } else { it.body }
      })
    ]
  }
  show heading.where(level: 3): it => {
    v(1.3em, weak: true)
    block(width: 100%, sticky: true, below: 1.0em)[
      #as-hei({
        set text(size: body-size, weight: "bold", fill: _ink)
        if it.numbering != none {
          grid(columns: (auto, 1fr), column-gutter: 0.5em, align: (left + top, left + top), text(number-width: "tabular", counter(heading).display("1.1.1")), it.body)
        } else { it.body }
      })
    ]
  }

  // Math
  show math.equation: set text(font: font-math)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 0.9em, below: 0.9em)

  // Lists
  show list: set par(first-line-indent: 0pt, justify: false)
  show enum: set par(first-line-indent: 0pt, justify: false)
  set list(indent: 1.4em, body-indent: 0.55em, spacing: 0.58em)
  set enum(indent: 1.4em, body-indent: 0.55em, spacing: 0.58em)

  // Raw code styling
  show raw.where(block: false): it => box(
    fill: rgb("#F3F4F6"),
    radius: 2pt,
    inset: (x: 3pt, y: 0pt),
    outset: (y: 1.5pt),
    as-mono(text(size: 8.6pt, it)),
  )
  show raw.where(block: true): it => context {
    if _in-listing.get() {
      it
    } else {
      block(
        width: 100%,
        breakable: true,
        fill: rgb("#F9FAFB"),
        stroke: 0.5pt + rgb("#D1D5DB"),
        radius: 2.5pt,
        inset: (x: 9.5pt, y: 7.5pt),
        above: 0.7em,
        below: 0.8em,
        {
          set par(first-line-indent: 0pt, leading: 0.65em, justify: false)
          set text(size: 8.4pt, fill: _ink)
          as-mono(it)
        },
      )
    }
  }

  // Default table fallback = authentic three-line table
  show table: it => {
    v(1.15em, weak: true)
    it
    v(1.05em, weak: true)
  }
  show table: set par(first-line-indent: 0pt, leading: 0.72em, justify: false)
  set table(
    inset: (x: 7.5pt, y: 5pt),
    stroke: (x, y) => (
      top: if y == 0 { 1.2pt + black } else if y == 1 { 0.6pt + black } else { none },
      bottom: none,
      left: none,
      right: none,
    ),
  )
  show table.cell.where(y: 0): it => as-hei(text(weight: "bold", size: 9.2pt, it))
  show table: it => context {
    if _in-three-line.get() {
      it
    } else {
      block(stroke: (bottom: 1.2pt + black), it)
    }
  }

  // Figures & captions
  set figure(gap: 0.6em)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: "listing"): set figure.caption(position: top)
  show figure.caption: it => {
    set par(first-line-indent: 0pt, leading: 0.74em, justify: false)
    text(size: 9.2pt, fill: _ink)[
      #as-hei(text(weight: "bold")[#it.supplement #context it.counter.display(it.numbering)])
      #h(0.6em)
      #it.body
    ]
  }

  // Set mode & reset counters
  active-mode.update("paper-zh")
  _thm-counter.update(0)
  _def-counter.update(0)
  _lem-counter.update(0)

  // Optional formal university cover page
  if is-report-cover {
    page(
      paper: paper,
      margin: (top: 28mm, bottom: 26mm, x: 26mm),
      header: none,
      footer: none,
    )[
      #set par(first-line-indent: 0pt, justify: false)
      #align(center)[
        #v(1.2cm)
        #if school != none [
          #as-hei(text(size: 17pt, weight: "bold", tracking: 0.18em, fill: _ink, school))
          #v(0.5cm)
        ]
        #if course != none [
          #text(size: 14pt, tracking: 0.08em, fill: _muted, course)
          #v(1.6cm)
        ] else [
          #v(1.8cm)
        ]
        #line(length: 82%, stroke: 1.5pt + _ink)
        #v(0.65cm)
        #as-hei(text(size: 22pt, weight: "bold", fill: _ink, title))
        #if subtitle != none [
          #v(0.4cm)
          #as-kai(text(size: 13pt, fill: _muted, subtitle))
        ]
        #v(0.65cm)
        #line(length: 82%, stroke: 0.6pt + _rule)
        #v(3.2cm)
        #if report-meta.len() > 0 [
          #box(width: 72%)[
            #grid(
              columns: (auto, 1fr),
              column-gutter: 12pt,
              row-gutter: 14pt,
              align: (right + bottom, center + bottom),
              ..report-meta.map(pair => (
                as-hei(text(size: 12pt, weight: "bold", pair.at(0) + "：")),
                block(
                  width: 100%,
                  stroke: (bottom: 0.65pt + _ink),
                  inset: (bottom: 3pt),
                  text(size: 12pt, pair.at(1)),
                ),
              )).flatten(),
            )
          ]
        ]
        #v(1fr)
        #if date != none [
          #text(size: 11.5pt, fill: _muted, date)
        ]
        #v(0.8cm)
      ]
    ]
    counter(page).update(1)
  }

  // Main body page geometry & chrome
  let run-header = if header-text != none {
    header-text
  } else if course != none {
    course + " · " + title
  } else {
    title
  }

  set page(
    paper: paper,
    margin: if columns > 1 {
      (top: 22mm, bottom: 21mm, x: 18mm)
    } else {
      (top: 25mm, bottom: 24mm, x: 25mm)
    },
    header-ascent: 32%,
    footer-descent: 32%,
    header: context {
      if counter(page).get().first() > 1 or is-report-cover {
        set par(first-line-indent: 0pt, justify: false, leading: 0.5em)
        set text(size: 8.4pt, fill: _muted)
        stack(
          dir: ttb,
          spacing: 3.5pt,
          align(center, run-header),
          line(length: 100%, stroke: 0.45pt + _rule),
        )
      }
    },
    footer: context {
      set par(first-line-indent: 0pt, justify: false)
      set text(size: 8.8pt, fill: _muted)
      align(center, "— " + counter(page).display("1") + " —")
    },
  )

  // Paper front-matter (when not using separate cover page)
  if not is-report-cover {
    block(width: 100%, below: 1.05em)[
      #set par(first-line-indent: 0pt, justify: false)
      #align(center)[
        #if course != none [
          #text(size: 9.2pt, fill: _muted, course)
          #v(0.35em)
        ]
        #as-hei(text(size: 17pt, weight: "bold", fill: _ink, title))
        #if subtitle != none [
          #v(0.35em)
          #as-kai(text(size: 12pt, fill: _muted, "—— " + subtitle))
        ]
        #if authors.len() > 0 [
          #v(0.75em)
          #as-kai(text(size: 10.8pt, fill: _ink)[
            #authors.map(a => {
              if type(a) == dictionary {
                let sup-part = if a.at("affil", default: none) != none { super(str(a.affil)) } else []
                a.at("name", default: "") + sup-part
              } else {
                str(a)
              }
            }).join(h(1.2em))
          ])
        ]
        #if affiliations.len() > 0 [
          #v(0.35em)
          #text(size: 8.8pt, fill: _muted)[
            #affiliations.enumerate().map(((i, af)) => {
              if affiliations.len() > 1 { "(" + str(i + 1) + ") " + af } else { af }
            }).join(linebreak())
          ]
        ]
        #if date != none [
          #v(0.3em)
          #text(size: 8.6pt, fill: _muted, date)
        ]
      ]
    ]
  }

  // Abstract & Keywords block
  if abstract != none or keywords.len() > 0 or en-abstract != none {
    block(
      width: 100%,
      stroke: (top: 0.6pt + _rule, bottom: 0.6pt + _rule),
      inset: (x: 4pt, y: 10pt),
      above: 0.45em,
      below: 1.25em,
    )[
      #set par(first-line-indent: 0pt, leading: 0.88em, spacing: 0.6em, justify: true)
      #set text(size: 9.4pt, fill: _ink)
      #if abstract != none [
        #as-hei(text(weight: "bold")[摘　要：])
        #abstract
      ]
      #if keywords.len() > 0 [
        #v(0.35em)
        #as-hei(text(weight: "bold")[关键词：])
        #keywords.join("；")
      ]
      #if en-title != none or en-abstract != none [
        #v(0.65em)
        #line(length: 100%, stroke: 0.35pt + _rule.lighten(30%))
        #v(0.45em)
        #set text(size: 9.2pt, lang: "en")
        #if en-title != none [
          #align(center, text(weight: "bold", size: 10.5pt, en-title))
          #v(0.35em)
        ]
        #if en-abstract != none [
          *Abstract:* #en-abstract
        ]
        #if en-keywords.len() > 0 [
          #v(0.3em)
          *Keywords:* #en-keywords.join("; ")
        ]
      ]
    ]
  }

  // Optional TOC
  if toc {
    block(width: 100%, below: 1.15em)[
      #set par(first-line-indent: 0pt)
      #align(center, as-hei(text(size: 12.5pt, weight: "bold", "目　录")))
      #v(0.55em)
      #outline(title: none, depth: 3, indent: 1.4em)
    ]
    if is-report-cover {
      pagebreak(weak: true)
    }
  }

  if columns > 1 {
    show: rest => std.columns(columns, gutter: 6mm, rest)
    body
  } else {
    body
  }
}
