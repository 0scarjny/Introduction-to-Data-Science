#import "../template.typ": *
#let yes = rgb("#1b7a35")
#let no = rgb("#d0211c")

// One colour per column of the printed tree
#let col(c) = x => text(c, raw(x))
#let sp = col(rgb("#2b74c4"))
#let nn = col(rgb("#c06a12"))
#let dv = col(rgb("#8d55bd"))
#let yv = col(rgb("#23885a"))
#let yp = col(rgb("#cf4480"))

#chapter(2)[Regression and classification trees]

#topic([1. What a tree is],
  tile(span: 2)[Regression vs classification tree][
    #table(columns: (auto, 1fr, 1fr), align: left,
      [], [*Regression tree*], [*Classification tree*], rule,
      [Target $Y$], [Numeric (Price)], [Category (Expensive: Yes / No)],
      [Prediction in a leaf], [Mean of $y$ in the leaf], [Majority class in the leaf],
      [Loss], [Sum of squared errors], [Deviance (how mixed the leaves are)],
    )
  ],
  tile[Example: pruned Carseats tree][
    #align(center, tree(245pt, 166pt, (
      (0.42, 0.06, [CompPrice \< 133.5], none),
      (0.13, 0.28, [1: No], no),
      (0.68, 0.28, [Sales \< 7.76], none),
      (0.46, 0.5, [Advertising \< 12.5], none),
      (0.9, 0.5, [5: No], no),
      (0.26, 0.72, [Sales \< 5.935], none),
      (0.68, 0.72, [4: Yes], yes),
      (0.09, 0.94, [2: Yes], yes),
      (0.43, 0.94, [3: No], no),
    ), ((0, 1, [yes]), (0, 2, [no]), (2, 3, [yes]), (2, 4, [no]), (3, 5, [yes]), (3, 6, [no]), (5, 7, [yes]), (5, 8, [no]))))
    Left branch: the condition is true.
  ],
  tile[The same tree as regions][
    Each leaf is a rectangle. Drawn for Advertising $< 12.5$:
    #align(center, graph(180pt, 118pt, 175, 14, xmin: 90, left: 34pt, xlabel: [CompPrice], ylabel: [Sales],
      xticks: ((133.5, [133.5]),), yticks: ((5.935, [5.94]), (7.76, [7.76])), at => {
      let area(x1, y1, x2, y2, c) = place(polygon(fill: c.lighten(85%), at((x1, y1)), at((x2, y1)), at((x2, y2)), at((x1, y2))))
      area(90, 0, 133.5, 14, no)
      area(133.5, 0, 175, 5.935, yes)
      area(133.5, 5.935, 175, 14, no)
      place(line(start: at((133.5, 0)), end: at((133.5, 14)), stroke: 1pt))
      place(line(start: at((133.5, 5.935)), end: at((175, 5.935)), stroke: 1pt))
      place(line(start: at((133.5, 7.76)), end: at((175, 7.76)), stroke: 1pt))
      let name(x, y, c, b) = { let (a, d) = at((x, y)); place(dx: a - 20pt, dy: d - 5pt, box(width: 40pt, align(center, text(9pt, c, weight: "bold", b)))) }
      name(112, 7, no)[1: No]
      name(154, 3, yes)[2: Yes]
      name(154, 6.85, no)[3: No]
      name(154, 11, no)[5: No]
    }))
    If Advertising $>= 12.5$, regions 2 and 3 become leaf 4 (Yes).
  ],
)

#topic([2. Building a tree], color: teal, columns: (1.1fr, 1fr),
  tile[Algorithm: recursive partitioning][
    + *Start* with all the data in one node, the root.
    + *Try* every feature and every cut-point. Each pair makes two groups: \
      left: feature $<$ cut-point \
      right: feature $>=$ cut-point
    + *Score* each pair. Predict the mean (or majority class) in each group, then add the errors: \
      total error = error left + error right
    + *Split* with the pair that has the lowest total error.
    + *Repeat* steps 2 to 4 in each new node, until a stopping rule is met.
  ],
  tile[Loss of a split: deviance][
    *Regression* (squared errors):
    $ sum_("leaf" j) sum_(i in j) (y_i - overline(y)_j)^2 $
    *Classification* ($hat(p)_(j k)$ = share of class $k$ in leaf $j$):
    $ -2 sum_("leaf" j) sum_("class" k) n_(j k) ln(hat(p)_(j k)) $
    - Pure leaf (all No): 0
    - 50/50 leaf: highest value
  ],
  tile[Which splits are tried?][
    Only one feature per split.
    - *Continuous:* feature $<$ cut-point, for many cut-points
    - *$k$ categories:* $2^(k-1) - 1$ splits in two groups. \ 5 car brands: $2^4 - 1 = 15$
  ],
  tile[Stopping rules][
    A node becomes a leaf if:
    - it has too few observations
    - the loss falls by less than a threshold
    - the tree has reached its maximum size
  ],
)

#topic([3. Advantages and disadvantages], color: orange,
  tile[Advantages][
    #pro Easy to explain and to draw, not a black box \
    #pro Handles missing values (as a category) \
    #pro No link function or shape to choose
  ],
  tile[Disadvantages][
    #con Not robust: small data changes, new tree \
    #con Regression: only a few possible outputs \
    $->$ Improved by bagging, forests and boosting
  ],
)

#pagebreak()

#topic([4. Pruning a tree], color: plum,
  tile[Why not just stop early?][
    A weak split can lead to a very good one below it. So grow a *big tree first*, then cut the branches that do not help. This limits overfitting.
  ],
  tile[Cost-complexity score][
    $ R_alpha (T) = underbrace("SSR or deviance", "error") + underbrace(alpha |T|, "penalty") $
    $|T|$ = number of leaves \
    Keep the tree with the *lowest score*.
  ],
  tile[Effect of $alpha$][
    #align(center, graph(190pt, 92pt, 8.3, 150, xmin: 0.7, xlabel: [number of leaves $|T|$], ylabel: [score $R_alpha$],
      xticks: range(1, 9).map(i => (i, [#i])), yticks: ((0, [0]), (50, [50]), (100, [100])), at => {
      let ssr = (100, 62, 44, 34, 29, 26, 24, 23)
      for (a, c, best) in ((0, blue, 8), (4, teal, 5), (15, orange, 3)) {
        let pts = ssr.enumerate().map(((i, v)) => (i + 1, v + a * (i + 1)))
        smooth(at, pts, 1.2pt + c)
        dots(at, pts, r: 1.5pt, fill: c)
        dots(at, (pts.at(best - 1),), r: 3.2pt, fill: c)
      }
      tag(at, (6.3, 146), text(orange)[$alpha = 15$])
      tag(at, (6.9, 72), text(teal)[$alpha = 4$])
      tag(at, (6.1, 20), text(blue)[$alpha = 0$])
    }))
  ],
  tile[Reading the graph #text(9pt, weight: "regular", style: "italic")[(made-up data)]][
    Score = SSR + $alpha dot$ leaves
    #{
      let best(c, x) = table.cell(fill: c.lighten(80%), text(c, weight: "bold", x))
      set text(9.5pt)
      table(columns: (auto,) + (1fr,) * 8, align: center, inset: (x: 1pt, y: 3pt),
        [*Leaves*], [1], [2], [3], [4], [5], [6], [7], [8], rule,
        text(blue)[SSR ($alpha = 0$)], [100], [62], [44], [34], [29], [26], [24], best(blue)[23],
        text(teal)[$alpha = 4$], [104], [70], [56], [50], best(teal)[49], [50], [52], [55],
        text(orange)[$alpha = 15$], [115], [92], best(orange)[89], [94], [104], [116], [129], [143])
    }
    - *$alpha = 0$:* no penalty, the full tree wins
    - *Larger $alpha$:* fewer leaves
    - *$alpha -> infinity$:* only the root is left
  ],
  tile[When is a cut worth it?][
    Remove a split if the error rises less than the penalty:
    $ R_0("after cut") - R_0("before") < alpha dot "leaves removed" $
    With $alpha = 4$ in the graph:
    - 6 to 5 leaves: $29 - 26 = 3 < 4$, cut
    - 5 to 4 leaves: $34 - 29 = 5 > 4$, keep
  ],
  tile[Choosing $alpha$ by cross-validation][
    + Grow the big tree $T_0$.
    + Raise $alpha$ from 0: this gives smaller and smaller trees $T_0, T_1, ...,$ root.
    + Compute the k-fold error of each one.
    + Keep the $alpha$ with the lowest error.
  ],
  tile(span: 2)[Reading a deviance list][
    Validation deviance of each pruned tree, from 10 leaves down to 1:
    #table(columns: (auto,) + (1fr,) * 10, align: center, inset: (x: 1pt, y: 3pt),
      [*Leaves*], [10], [9], [8], [7], [6], [5], [4], [3], [2], [1], rule,
      [*Dev.*], [*5127*], [5320], [5580], [5368], [5678], [5741], [5965], [6175], [7257], [8291])
    The lowest value is the full tree, so *do not prune*. An overfitted tree would have its lowest value at a smaller size.
  ],
)

#topic([5. Trees in R], color: blue, columns: (1.12fr, 1fr),
  tile[Code][
```r
# big: the full tree, before pruning
big <- tree(formula = Expensive ~ Sales +
              CompPrice + Advertising + US,
            data = TrainSet,
            split = "deviance",
            minsize = 10, mindev = 0.01)
cv <- cv.tree(big, FUN = prune.misclass)
cv$size; cv$dev  # leaves, CV error (take lowest)
# small: big pruned down to 5 leaves
small <- prune.misclass(big, best = 5)
```
  ],
  tile[Settings to know][
    - `formula`: target \~ features
    - `data`: the training set
    - `split`: criterion used to choose splits
    - `minsize`: smallest node to split ("batch size")
    - `mindev`: lowest deviance to split (share of root)
    - `FUN`: pruning rule, here counts the errors
    - `best`: number of *leaves* to keep
  ],
  tile(span: 2)[Reading the printed tree][
    #grid(columns: (auto, 1fr), gutter: 12pt,
      block(width: 320pt, fill: luma(246), inset: 5pt, radius: 2pt)[
          #set text(8pt)
          #set par(leading: 0.5em)
          #raw("> print(small)") \
          #raw("node), ")#sp("split")#raw(", ")#nn("n")#raw(", ")#dv("deviance")#raw(", ")#yv("yval")#raw(", ")#yp("(yprob)") \
          #raw("      * denotes terminal node") \
          #raw(" ") \
          #raw(" 1) ")#sp("root")#raw(" ")#nn("250")#raw(" ")#dv("187.40")#raw(" ")#yv("No")#raw(" ")#yp("( 0.87600 0.12400 )") \
          #raw("   2) ")#sp("CompPrice < 133.5")#raw(" ")#nn("178")#raw("  ")#dv("65.27")#raw(" ")#yv("No")#raw(" ")#yp("( 0.95506 0.04494 )")#raw(" *") \
          #raw("   3) ")#sp("CompPrice > 133.5")#raw(" ")#nn("72")#raw("  ")#dv("90.21")#raw(" ")#yv("No")#raw(" ")#yp("( 0.68056 0.31944 )") \
          #raw("     6) ")#sp("Sales < 7.76")#raw(" ")#nn("37")#raw("  ")#dv("50.62")#raw(" ")#yv("Yes")#raw(" ")#yp("( 0.43243 0.56757 )") \
          #raw("      12) ")#sp("Advertising < 12.5")#raw(" ")#nn("32")#raw("  ")#dv("44.36")#raw(" ")#yv("No")#raw(" ")#yp("( 0.50000 0.50000 )") \
          #raw("        24) ")#sp("Sales < 5.935")#raw(" ")#nn("19")#raw("  ")#dv("23.70")#raw(" ")#yv("Yes")#raw(" ")#yp("( 0.31579 0.68421 )")#raw(" *") \
          #raw("        25) ")#sp("Sales > 5.935")#raw(" ")#nn("13")#raw("  ")#dv("14.05")#raw(" ")#yv("No")#raw(" ")#yp("( 0.76923 0.23077 )")#raw(" *") \
          #raw("      13) ")#sp("Advertising > 12.5")#raw(" ")#nn("5")#raw("   ")#dv("0.00")#raw(" ")#yv("Yes")#raw(" ")#yp("( 0.00000 1.00000 )")#raw(" *") \
          #raw("     7) ")#sp("Sales > 7.76")#raw(" ")#nn("35")#raw("  ")#dv("15.33")#raw(" ")#yv("No")#raw(" ")#yp("( 0.94286 0.05714 )")#raw(" *")
      ],
      [
        This is the tree drawn in section 1.
        - #sp("split"): condition to enter the node
        - #nn("n"): observations in the node
        - #dv("deviance"): 0 if the node is pure
        - #yv("yval"): predicted class
        - #yp("yprob"): share of No, then Yes
        - `*`: leaf (terminal node)
        - Node $k$ splits into $2k$ and $2k + 1$
        *Line 24:* #nn("19") stores, 68% Yes, so the leaf predicts #yv("Yes").
      ])
  ],
)
