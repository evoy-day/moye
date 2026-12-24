// moye/src/paper-en.typ
// Formal English Academic Paper Template: IEEE Two-Column & arXiv/NeurIPS Preprint (Typst 0.15+)

#import "tokens.typ": (
  active-mode,
  as-mono,
  inline-code,
  font-math,
  font-serif-en as _font-serif,
  ink-paper as _ink,
  muted-paper as _muted,
  rule-paper as _rule,
)

#let _thm-counter = counter("moye-paper-en-thm")
#let _lem-counter = counter("moye-paper-en-lem")
#let _def-counter = counter("moye-paper-en-def")
#let _alg-counter = counter("moye-paper-en-alg")
#let _in-booktabs = state("moye-paper-en-in-booktabs", false)

/// Authentic LaTeX `booktabs` three-line table
#let booktabs-table(
  columns: auto,
  align: center + horizon,
  headers: (),
  ..cells,
) = {
  _in-booktabs.update(true)
  set text(size: 8.8pt)
  set par(first-line-indent: 0pt, leading: 0.62em, justify: false)
  table(
    columns: columns,
    align: align,
    inset: (x: 6.5pt, y: 4.5pt),
    stroke: (x, y) => (
      top: if y == 0 { 1.1pt + black } else if y == 1 { 0.55pt + black } else { none },
      bottom: none,
      left: none,
      right: none,
    ),
    table.header(
      ..headers.map(h => text(weight: "bold", h)),
    ),
    ..cells,
    table.hline(stroke: 1.1pt + black),
  )
  _in-booktabs.update(false)
}

/// Theorem-like environments (classic academic typography)
#let _en-env(label, title: none, ctr: none, italic-body: true, body) = {
  if ctr != none { ctr.step() }
  context {
    let head = if ctr != none { label + " " + ctr.display() } else { label }
    let full = if title != none { head + " (" + title + ")." } else { head + "." }
    block(width: 100%, breakable: true, above: 0.72em, below: 0.72em)[
      #set par(first-line-indent: 0pt)
      #text(weight: "bold", full)
      #h(0.35em)
      #if italic-body { emph(body) } else { body }
    ]
  }
}

#let theorem(title: none, body) = _en-env("Theorem", title: title, ctr: _thm-counter, italic-body: true, body)
#let lemma(title: none, body) = _en-env("Lemma", title: title, ctr: _lem-counter, italic-body: true, body)
#let proposition(title: none, body) = _en-env("Proposition", title: title, ctr: _thm-counter, italic-body: true, body)
#let corollary(title: none, body) = _en-env("Corollary", title: title, ctr: _thm-counter, italic-body: true, body)
#let definition(title: none, body) = _en-env("Definition", title: title, ctr: _def-counter, italic-body: false, body)
#let remark(title: none, body) = _en-env("Remark", title: title, ctr: none, italic-body: false, body)

#let proof(title: "Proof", body) = block(width: 100%, breakable: true, above: 0.55em, below: 0.78em)[
  #set par(first-line-indent: 0pt)
  #emph(title + ".")
  #h(0.35em)
  #body
  #h(1fr)
  #text(font: font-math, size: 9pt, $square$)
]

/// Classic booktabs-framed Algorithm pseudocode block with baseline-aligned line numbers
#let algorithm(title: "Algorithm", inputs: none, outputs: none, breakable: false, ..lines) = {
  _alg-counter.step()
  context {
    let num = _alg-counter.display()
    block(
      width: 100%,
      breakable: breakable,
      above: 0.85em,
      below: 0.95em,
      stroke: (top: 1.1pt + black, bottom: 1.1pt + black),
      inset: (y: 6pt, x: 4.5pt),
    )[
      #set par(first-line-indent: 0pt, leading: 0.62em, justify: false)
      #set text(size: 8.8pt)
      #block(
        width: 100%,
        sticky: true,
        stroke: (bottom: 0.55pt + black),
        inset: (bottom: 4.5pt),
        below: 5.5pt,
      )[
        #text(weight: "bold")[Algorithm #num:] #title
      ]
      #if inputs != none [
        #text(weight: "bold")[Input:] #inputs \
      ]
      #if outputs != none [
        #text(weight: "bold")[Output:] #outputs
        #v(4pt)
      ]
      #grid(
        columns: (1.8em, 1fr),
        column-gutter: 5pt,
        row-gutter: 3.5pt,
        align: (right + top, left + top),
        ..lines.pos().enumerate().map(((idx, line-item)) => (
          pad(top: 0.8pt, text(size: 8pt, fill: _muted, number-width: "tabular", str(idx + 1) + ":")),
          line-item,
        )).flatten(),
      )
    ]
  }
}

/// Numbered IEEE / arXiv style references block
#let references(title: "References", ..items) = {
  let entries = items.pos()
  v(1.05em, weak: true)
  block(sticky: true, below: 0.55em)[
    #set par(first-line-indent: 0pt)
    #text(size: 10.5pt, weight: "bold", smallcaps(title))
  ]
  set text(size: 8.6pt, fill: _ink)
  set par(first-line-indent: 0pt, leading: 0.62em, justify: true)
  grid(
    columns: (2em, 1fr),
    column-gutter: 5pt,
    row-gutter: 0.45em,
    align: (left + top, left + top),
    ..entries.enumerate().map(((i, item)) => ("[" + str(i + 1) + "]", item)).flatten(),
  )
}

/// Main formal English academic paper template
/// `style`: "ieee" (two-column conference/journal) | "preprint" (single-column arXiv/NeurIPS)
#let paper-en(
  title: "Paper Title",
  authors: (),
  abstract: none,
  keywords: (),
  venue: none,
  date: none,
  style: "ieee",
  paper: "a4",
  body,
) = {
  let is-ieee = (style == "ieee")
  let body-size = if is-ieee { 9.5pt } else { 10.5pt }

  set document(
    title: title,
    author: authors.map(a => if type(a) == dictionary { a.at("name", default: "") } else { str(a) }),
  )

  set page(
    paper: paper,
    margin: if is-ieee {
      (top: 19.5mm, bottom: 21mm, x: 16.5mm)
    } else {
      (top: 24mm, bottom: 24mm, x: 25mm)
    },
    header-ascent: 30%,
    footer-descent: 30%,
    header: context {
      if counter(page).get().first() > 1 {
        set par(first-line-indent: 0pt, justify: false, leading: 0.5em)
        set text(size: 8pt, fill: _muted)
        stack(
          dir: ttb,
          spacing: 3.5pt,
          grid(
            columns: (1fr, auto),
            column-gutter: 12pt,
            align: (left + bottom, right + bottom),
            if venue != none { smallcaps(venue) } else { emph(title) },
            if not is-ieee { counter(page).display("1") } else { "" },
          ),
          line(length: 100%, stroke: 0.4pt + _rule),
        )
      }
    },
    footer: context {
      if is-ieee or counter(page).get().first() == 1 {
        set par(first-line-indent: 0pt, justify: false)
        set text(size: 8.5pt, fill: _muted)
        align(center, counter(page).display("1"))
      }
    },
  )

  set text(
    font: _font-serif,
    size: body-size,
    fill: _ink,
    lang: "en",
  )
  set par(
    leading: if is-ieee { 0.60em } else { 0.72em },
    spacing: if is-ieee { 0.60em } else { 0.72em },
    first-line-indent: if is-ieee { (amount: 1em, all: false) } else { 0pt },
    justify: true,
  )

  // Headings
  show heading: set block(sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  set heading(
    numbering: if is-ieee {
      (..nums) => {
        let arr = nums.pos()
        if arr.len() == 1 { numbering("I.", arr.at(0)) }
        else if arr.len() == 2 { numbering("A.", arr.at(1)) }
        else { numbering("1)", arr.at(2)) }
      }
    } else {
      "1.1"
    },
  )

  show heading.where(level: 1): it => {
    if is-ieee {
      v(1.1em, weak: true)
      block(width: 100%, sticky: true, below: 0.65em)[
        #align(center, text(size: 10pt, weight: "bold", smallcaps({
          if it.numbering != none { counter(heading).display(); h(0.45em) }
          it.body
        })))
      ]
    } else {
      v(1.4em, weak: true)
      block(width: 100%, sticky: true, below: 0.8em)[
        #set text(size: 13pt, weight: "bold", fill: _ink)
        #if it.numbering != none [
          #grid(
            columns: (auto, 1fr),
            column-gutter: 0.6em,
            align: (left + top, left + top),
            text(number-width: "tabular", counter(heading).display("1")),
            it.body,
          )
        ] else [
          #it.body
        ]
      ]
    }
  }
  show heading.where(level: 2): it => {
    if is-ieee {
      v(0.95em, weak: true)
      block(sticky: true, below: 0.62em)[
        #text(size: 9.6pt, style: "italic", {
          if it.numbering != none { counter(heading).display(); h(0.4em) }
          it.body
        })
      ]
    } else {
      v(1.25em, weak: true)
      block(width: 100%, sticky: true, below: 0.85em)[
        #set text(size: 11.2pt, weight: "bold", fill: _ink)
        #if it.numbering != none [
          #grid(
            columns: (auto, 1fr),
            column-gutter: 0.5em,
            align: (left + top, left + top),
            text(number-width: "tabular", counter(heading).display("1.1")),
            it.body,
          )
        ] else [
          #it.body
        ]
      ]
    }
  }
  show heading.where(level: 3): it => {
    if is-ieee {
      v(0.8em, weak: true)
      block(sticky: true, below: 0.58em)[
        #text(size: 9.2pt, style: "italic", {
          if it.numbering != none { counter(heading).display(); h(0.35em) }
          it.body
        })
      ]
    } else {
      v(1.05em, weak: true)
      block(width: 100%, sticky: true, below: 0.8em)[
        #set text(size: 10.2pt, weight: "bold", fill: _muted.darken(25%))
        #if it.numbering != none [
          #grid(
            columns: (auto, 1fr),
            column-gutter: 0.45em,
            align: (left + top, left + top),
            text(number-width: "tabular", counter(heading).display("1.1.1")),
            it.body,
          )
        ] else [
          #it.body
        ]
      ]
    }
  }

  // Math & code
  show math.equation: set text(font: font-math)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 0.75em, below: 0.75em)

  show raw.where(block: false): it => inline-code(it, size: 8.2pt)
  show raw.where(block: true): it => block(
    width: 100%,
    breakable: true,
    fill: rgb("#F9FAFB"),
    stroke: 0.5pt + rgb("#D1D5DB"),
    radius: 2.5pt,
    inset: (x: 8.5pt, y: 6.5pt),
    above: 0.6em,
    below: 0.7em,
    {
      set par(first-line-indent: 0pt, leading: 0.58em, justify: false)
      set text(size: 8pt, fill: _ink)
      as-mono(it)
    },
  )

  // Default booktabs table style
  show table: it => {
    v(0.85em, weak: true)
    it
    v(0.95em, weak: true)
  }
  show table: set par(first-line-indent: 0pt, leading: 0.62em, justify: false)
  set table(
    inset: (x: 6.5pt, y: 4.2pt),
    stroke: (x, y) => (
      top: if y == 0 { 1.1pt + black } else if y == 1 { 0.55pt + black } else { none },
      bottom: none,
      left: none,
      right: none,
    ),
  )
  show table.cell.where(y: 0): set text(weight: "bold", size: 8.8pt)
  show table: it => context {
    if _in-booktabs.get() {
      it
    } else {
      block(stroke: (bottom: 1.1pt + black), it)
    }
  }

  // Figures & captions
  set figure(gap: 0.55em)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure(supplement: if is-ieee { [Fig.] } else { [Figure] })
  show figure.where(kind: table): set figure(
    supplement: if is-ieee { [TABLE] } else { [Table] },
    numbering: if is-ieee { "I" } else { "1" },
  )
  show figure.caption: it => {
    set par(first-line-indent: 0pt, leading: if is-ieee { 0.6em } else { 0.65em }, justify: false)
    set text(hyphenate: false)
    if is-ieee {
      text(size: 8.5pt)[
        #if it.kind == table {
          align(center, stack(
            dir: ttb,
            spacing: 2.5pt,
            smallcaps([#it.supplement #context it.counter.display(it.numbering)]),
            smallcaps(it.body),
          ))
        } else {
          [#it.supplement #context it.counter.display(it.numbering). #it.body]
        }
      ]
    } else {
      text(size: 9pt)[
        #text(weight: "bold")[#it.supplement #context it.counter.display(it.numbering):] #it.body
      ]
    }
  }

  show list: set par(first-line-indent: 0pt, justify: false)
  show enum: set par(first-line-indent: 0pt, justify: false)
  set list(indent: 1em, body-indent: 0.45em, spacing: 0.42em)
  set enum(indent: 1em, body-indent: 0.45em, spacing: 0.42em)

  // Set mode & reset counters
  active-mode.update("paper-en")
  _thm-counter.update(0)
  _lem-counter.update(0)
  _def-counter.update(0)
  _alg-counter.update(0)

  // Title & Authors header (full width)
  block(width: 100%, below: if is-ieee { 1.15em } else { 1.45em })[
    #set par(first-line-indent: 0pt, justify: false)
    #if not is-ieee {
      if venue != none [
        #align(left, text(size: 8.5pt, fill: _muted, smallcaps(venue)))
        #v(0.25em)
      ]
      line(length: 100%, stroke: 2pt + _ink)
      v(0.7em)
    }
    #align(center)[
      #text(size: if is-ieee { 18.5pt } else { 17.5pt }, weight: "bold", fill: _ink, title)
    ]
    #if not is-ieee {
      v(0.7em)
      line(length: 100%, stroke: 0.6pt + _ink)
    }
    #if authors.len() > 0 [
      #v(if is-ieee { 0.85em } else { 0.9em })
      #let cols = calc.min(authors.len(), 3)
      #align(center, grid(
        columns: (1fr,) * cols,
        column-gutter: 12pt,
        row-gutter: 10pt,
        ..authors.map(a => align(center)[
          #if type(a) == dictionary [
            #text(size: 10.2pt, weight: if is-ieee { "regular" } else { "bold" }, a.at("name", default: ""))
            #if a.at("affiliation", default: none) != none [
              \ #text(size: 8.6pt, style: "italic", fill: _muted, a.affiliation)
            ]
            #if a.at("email", default: none) != none [
              \ #as-mono(text(size: 7.6pt, fill: _muted, a.email))
            ]
          ] else [
            #text(size: 10.2pt, str(a))
          ]
        ]),
      ))
    ]
    #if date != none and not is-ieee [
      #v(0.45em)
      #align(center, text(size: 8.8pt, fill: _muted, date))
    ]
  ]

  if is-ieee {
    show: rest => std.columns(2, gutter: 5mm, rest)
    if abstract != none [
      #block(width: 100%, below: 0.7em)[
        #set par(first-line-indent: 0pt, leading: 0.58em, justify: true)
        #text(size: 8.8pt)[
          #text(weight: "bold", style: "italic")[Abstract—]#text(weight: "semibold", abstract)
        ]
      ]
    ]
    if keywords.len() > 0 [
      #block(width: 100%, below: 0.95em)[
        #set par(first-line-indent: 0pt, leading: 0.58em, justify: true)
        #text(size: 8.6pt)[
          #text(weight: "bold", style: "italic")[Index Terms—]#keywords.join(", ").
        ]
      ]
    ]
    body
  } else {
    if abstract != none [
      #block(width: 100%, inset: (x: 16pt), below: 1.3em)[
        #align(center, text(size: 10.2pt, weight: "bold", "Abstract"))
        #v(0.35em)
        #set par(first-line-indent: 0pt, leading: 0.68em, justify: true)
        #text(size: 9.6pt, abstract)
        #if keywords.len() > 0 [
          #v(0.45em)
          #text(size: 9pt, fill: _muted)[*Keywords:* #keywords.join(", ")]
        ]
      ]
    ]
    body
  }
}
