// Shared style for every chapter
#let blue = rgb("#1f4e8c")
#let teal = rgb("#0b6e63")
#let plum = rgb("#8a2f5b")
#let red = rgb("#b3261e")
#let orange = rgb("#a4530a")
#let size = 10.5pt

#let setup(body) = {
  set page(paper: "a4", margin: (x: 0.9cm, top: 0.8cm, bottom: 0.9cm),
    footer-descent: 25%,
    footer: context text(7pt, luma(100))[Introduction to Data Science #h(1fr) #counter(page).display()])
  set text(font: "Libertinus Serif", size: size, lang: "en")
  set par(leading: 0.55em, spacing: 0.75em, justify: false)
  set list(indent: 0pt, body-indent: 4pt, spacing: 0.65em, marker: text(luma(90))[•])
  set table(stroke: none, inset: (x: 3pt, y: 3pt))
  show raw: set text(font: "DejaVu Sans Mono", size: 8pt)
  show raw.where(block: true): it => block(fill: luma(244), width: 100%, inset: 4pt, radius: 2pt, it)
  show math.equation.where(block: true): set block(above: 0.6em, below: 0.6em)
  body
}

#let chapter(number, title) = {
  pagebreak(weak: true)
  block(fill: luma(45), width: 100%, inset: (x: 8pt, y: 6pt), radius: 3pt, below: 9pt,
    text(white, 13pt, weight: "bold")[Chapter #number #h(4pt) #text(weight: "regular", title)])
}

// Big box for a general topic, holding small boxes (tiles) of equal height per row.
#let topic(title, color: blue, columns: (1fr, 1fr), ..tiles) = block(width: 100%, breakable: false,
  below: 9pt, stroke: 0.8pt + color, radius: 3pt, clip: true, fill: color.lighten(90%), {
    block(fill: color, width: 100%, inset: (x: 8pt, y: 4.5pt), below: 0pt,
      text(white, 11.5pt, weight: "bold", title))
    block(width: 100%, inset: 6pt, above: 0pt, {
      show strong: set text(color.darken(15%))
      grid(columns: columns, gutter: 6pt, fill: white, stroke: 0.5pt + color.lighten(45%),
        inset: (x: 7pt, top: 6pt, bottom: 7pt), ..tiles)
    })
  })
#let tile(title, span: 1, body) = grid.cell(colspan: span, {
  block(below: 0.7em, text(size: 11pt, weight: "bold", title))
  body
})

#let careful(body) = block(width: 100%, fill: red.lighten(92%), inset: (x: 4pt, y: 3pt), radius: 2pt,
  above: 0.6em, below: 0.6em)[#text(red, weight: "bold")[Careful:] #body]
#let pro = text(teal, weight: "bold")[+]
#let con = text(red, weight: "bold")[−]
#let rule = table.hline(stroke: 0.5pt + luma(150))

// One colour per cell of the confusion matrix, used everywhere
#let TP = text(rgb("#1b7a35"), weight: "bold")[TP]
#let TN = text(rgb("#1c62c4"), weight: "bold")[TN]
#let FP = text(rgb("#8a2be2"), weight: "bold")[FP]
#let FN = text(rgb("#d0211c"), weight: "bold")[FN]
#let tp(x) = text(rgb("#1b7a35"), x)
#let tn(x) = text(rgb("#1c62c4"), x)
#let fp(x) = text(rgb("#8a2be2"), x)
#let fn(x) = text(rgb("#d0211c"), x)

// Small graphs. Data coordinates are mapped to a w x h box.
// xticks / yticks: arrays of (position, label).
#let graph(w, h, xmax, ymax, xmin: 0, ymin: 0, xlabel: none, ylabel: none, xticks: (), yticks: (), left: auto, items) = {
  let at(p) = ((p.at(0) - xmin) / (xmax - xmin) * w, h - (p.at(1) - ymin) / (ymax - ymin) * h)
  let left = if left != auto { left } else if yticks.len() > 0 { 24pt } else { 10pt }
  let bottom = if xticks.len() > 0 { 21pt } else { 11pt }
  block(width: w + left, height: h + bottom, {
    place(dx: left, box(width: w, height: h, {
      place(line(start: (0pt, h), end: (w, h), stroke: 0.6pt))
      place(line(start: (0pt, 0pt), end: (0pt, h), stroke: 0.6pt))
      for (p, body) in xticks {
        let (x, _) = at((p, ymin))
        place(line(start: (x, h), end: (x, h + 2.5pt), stroke: 0.6pt))
        place(dx: x - 15pt, dy: h + 4pt, box(width: 30pt, align(center, text(7.5pt, body))))
      }
      for (p, body) in yticks {
        let (_, y) = at((xmin, p))
        place(line(start: (-2.5pt, y), end: (0pt, y), stroke: 0.6pt))
        place(dx: -24pt, dy: y - 5pt, box(width: 20pt, height: 10pt, align(right + horizon, text(7.5pt, body))))
      }
      items(at)
    }))
    place(dx: left, dy: h + bottom - 8pt, box(width: w, align(center, text(7.5pt, xlabel))))
    place(box(width: 8pt, height: h, align(center + horizon, rotate(-90deg, reflow: true, text(7.5pt, ylabel)))))
  })
}
#let guide(at, a, b) = place(line(start: at(a), end: at(b),
  stroke: (paint: luma(130), thickness: 0.6pt, dash: "dashed")))
#let path-line(at, pts, stroke) = for i in range(pts.len() - 1) {
  place(line(start: at(pts.at(i)), end: at(pts.at(i + 1)), stroke: stroke))
}
#let smooth(at, pts, stroke) = {
  let q = pts.map(at)
  let n = q.len()
  let parts = (curve.move(q.at(0)),)
  for i in range(n - 1) {
    let a = q.at(calc.max(i - 1, 0))
    let b = q.at(i)
    let c = q.at(i + 1)
    let d = q.at(calc.min(i + 2, n - 1))
    parts.push(curve.cubic(
      (b.at(0) + (c.at(0) - a.at(0)) / 6, b.at(1) + (c.at(1) - a.at(1)) / 6),
      (c.at(0) - (d.at(0) - b.at(0)) / 6, c.at(1) - (d.at(1) - b.at(1)) / 6), c))
  }
  place(curve(stroke: stroke, ..parts))
}
#let dots(at, pts, r: 1.6pt, fill: black) = for p in pts {
  let (x, y) = at(p)
  place(dx: x - r, dy: y - r, circle(radius: r, fill: fill))
}
#let tag(at, p, body) = { let (x, y) = at(p); place(dx: x, dy: y, text(7pt, body)) }

// Small decision tree. nodes: (x, y, body, colour or none), x and y from 0 to 1.
// edges: (from, to, label). Left branch = condition is true.
#let tree(w, h, nodes, edges) = block(width: w, height: h, {
  for (a, b, label) in edges {
    let (p, q) = (nodes.at(a), nodes.at(b))
    let (x1, y1, x2, y2) = (p.at(0) * w, p.at(1) * h, q.at(0) * w, q.at(1) * h)
    place(line(start: (x1, y1), end: (x2, y2), stroke: 0.7pt + luma(110)))
    if label != none {
      place(dx: (x1 + x2) / 2 - 15pt, dy: (y1 + y2) / 2 - 5pt,
        box(width: 30pt, height: 10pt, align(center + horizon, box(fill: white, inset: 1pt, text(7.5pt, luma(80), label)))))
    }
  }
  for (x, y, body, colour) in nodes {
    place(dx: x * w - 50pt, dy: y * h - 9pt, box(width: 100pt, height: 18pt, align(center + horizon,
      box(inset: (x: 4pt, y: 3pt), radius: 3pt,
        fill: if colour == none { luma(240) } else { colour.lighten(85%) },
        stroke: 0.6pt + if colour == none { luma(130) } else { colour },
        text(8.5pt, body)))))
  }
})
