#import "../template.typ": *

#let c1 = rgb("#2b74c4")
#let c2 = rgb("#c06a12")
#let c3 = rgb("#8d55bd")
#let c4 = rgb("#23885a")
#let c5 = rgb("#cf4480")
#let pos = rgb("#1b7a35")
#let neg = rgb("#d0211c")
#let r(x, c: black) = text(c, raw(x))
#let key(c, x) = text(c, weight: "bold", x)
#let output(body) = block(width: 100%, fill: luma(246), inset: 5pt, radius: 2pt, {
  set text(8pt)
  set par(leading: 0.5em)
  body
})

// One AdaBoost round: five points on a line. Circle area = weight.
// areas: (from, to, sign) = what the rule predicts
#let round(title, shares, areas, wrong, note) = {
  let w = 158pt
  let h = 44pt
  let px(x) = (x - 0.4) / 5.2 * w
  align(center, {
    text(9pt, weight: "bold", title)
    block(width: w, height: h, above: 4pt, below: 4pt, {
      for (a, b, s) in areas {
        place(dx: px(a), rect(width: px(b) - px(a), height: h, stroke: none, fill: (if s == "+" { pos } else { neg }).lighten(88%)))
      }
      if areas.len() > 1 { place(line(start: (px(areas.at(0).at(1)), 0pt), end: (px(areas.at(0).at(1)), h), stroke: 1pt)) }
      for (i, s) in ("+", "+", "−", "−", "+").enumerate() {
        let c = if s == "+" { pos } else { neg }
        let rad = 14pt * calc.sqrt(shares.at(i))
        place(dx: px(i + 1) - rad, dy: h / 2 - rad, circle(radius: rad, fill: white, stroke: (if wrong.contains(i + 1) { 2.2pt } else { 0.8pt }) + c,
          align(center + horizon, text(8pt, c, weight: "bold", s))))
      }
    })
    text(9pt, note)
  })
}

#chapter([3b])[Boosting]

#topic([1. The idea of boosting],
  tile[Weak learner][
    A model only slightly better than random guessing, e.g. a tree with one split (*stump*). \
    Boosting adds many of them into one strong model:
    $ hat(g)(x) = sum_(m=1)^M underbrace(alpha_m, "weight") dot underbrace(h(x; theta_m), "weak learner") $
  ],
  tile[In one sentence][
    Train the models *one after the other*. Each new model focuses on the *mistakes* of the previous ones.

    #pro Good predictions, finds non-linear effects \
    #pro No assumption on the shape of $g$ \
    #con Hard to interpret \
    #con Can overfit if there are too many trees
  ],
  tile(span: 2)[Bagging vs boosting][
    #table(columns: (auto, 1fr, 1fr), align: left,
      [], [*Bagging, random forest*], [*Boosting*], rule,
      [Training], [In parallel, each tree is trained on its own], [In sequence, each tree uses the previous ones],
      [Trees], [Deep (strong learners)], [Small (weak learners)],
      [Mainly lowers], [Variance], [Bias],
      [Combination], [Simple average or vote], [Weighted sum or vote],
      [Too many trees?], [No problem, only slower], [Overfitting: choose $M$ by cross-validation],
    )
  ],
)

#topic([2. Sequential learning], color: teal,
  tile[Algorithm][
    + *Start* with the model $hat(g)_0 = 0$.
    + *Fit* the learner and its weight that lower the loss most when added to the current model:
    $ (theta_m, alpha_m) = arg min_(theta, alpha) sum_i L(y_i, hat(g)_(m-1)(x_i) + alpha h(x_i; theta)) $
    3. *Add* it: $hat(g)_m = hat(g)_(m-1) + alpha_m h(x; theta_m)$
    4. *Repeat* steps 2 and 3, $M$ times.
  ],
  tile[Proof: squared error fits the residuals][
    With $L(y, hat(g)) = (y - hat(g))^2$:
    $ L(y_i, hat(g)_m (x_i)) &= (y_i - hat(g)_(m-1)(x_i) - alpha_m h(x_i; theta_m))^2 \
      &= (underbrace(r_i, "residual") - alpha_m h(x_i; theta_m))^2 $
    The new learner is fitted to $r_i = y_i - hat(g)_(m-1)(x_i)$, the error of the previous model.
  ],
  tile[Why is it slow, and what is the fix?][
    - *Slow:* $theta_m$ and $alpha_m$ are optimised together.
    - *Fix:* first find the learner $theta_m$, then its weight $alpha_m$. AdaBoost and gradient boosting do this.
  ],
  tile[Boosting with bootstrap][
    Fit each learner on a bootstrap sample. It does not see all the data, so the model follows the training set less closely: *less overfitting*.
  ],
  tile(span: 2)[Boosting compared with a GLM][
    #pro *More flexible:* finds non-linear effects, can get very close to the data #h(12pt)
    #con *Black box:* a GLM is easier to interpret
  ],
)

#pagebreak()

#topic([3. Gradient boosting], color: plum,
  tile[Algorithm (two steps)][
    + *Start* with a simple model (0 or the mean).
    + *Direction:* compute the pseudo-residuals
    $ r_i = - (partial L(y_i, hat(g)(x_i))) / (partial hat(g)(x_i)) $
    #h(12pt) and fit a small tree $h(x; theta_m)$ to them.
    3. *Speed:* find the weight $alpha_m$ with the lowest loss.
    4. *Add* it: $hat(g)_m = hat(g)_(m-1) + nu dot alpha_m h(x; theta_m)$
    5. *Repeat* $M$ times.
  ],
  tile[Pseudo-residuals and learning rate][
    The negative gradient says in which direction to move each prediction to lower the loss. For squared error it is twice the residual: $r_i = 2 (y_i - hat(g)(x_i))$.

    *Learning rate* (shrinkage) $nu in (0, 1)$: keep only a part of each step.
    - $alpha_m$: computed by the algorithm, changes at each step
    - $nu$: chosen by you, always the same
  ],
  tile[Effect of the learning rate][
    #align(center, graph(185pt, 92pt, 3000, 1.02, xmin: 0, ymin: 0.6, left: 34pt, xlabel: [number of trees $M$], ylabel: [validation deviance],
      xticks: ((0, [0]), (1000, [1000]), (2000, [2000]), (3000, [3000])), yticks: ((0.6, [0.6]), (0.8, [0.8]), (1, [1.0])), at => {
      let x = (1, 25, 50, 100, 150, 200, 300, 400, 500, 750, 1000, 1500, 2000, 3000)
      let show-curve(y, c, best) = {
        let pts = x.zip(y).filter(p => p.at(1) < 1.02)
        path-line(at, pts, 1.2pt + c)
        dots(at, (best,), r: 2.8pt, fill: c)
      }
      show-curve((0.864, 0.853, 0.843, 0.824, 0.807, 0.793, 0.768, 0.748, 0.732, 0.703, 0.685, 0.668, 0.664, 0.670), c1, (2021, 0.664))
      show-curve((0.860, 0.780, 0.733, 0.686, 0.669, 0.665, 0.671, 0.683, 0.694, 0.720, 0.750, 0.818, 0.887, 1.024), c2, (185, 0.664))
      show-curve((0.821, 0.675, 0.703, 0.763, 0.826, 0.903, 1.03, 2, 2, 2, 2, 2, 2, 2), c5, (21, 0.671))
      tag(at, (270, 0.985), text(c5)[$nu = 0.1$])
      tag(at, (1650, 0.93), text(c2)[$nu = 0.01$])
      tag(at, (2250, 0.725), text(c1)[$nu = 0.001$])
    }))
  ],
  tile[Reading the graph][
    #table(columns: (1fr, 1fr, 1fr), align: center,
      [*$nu$*], [*Best $M$*], [*Deviance*], rule,
      text(c5)[0.1], [21], [0.671],
      text(c2)[0.01], [185], [0.664],
      text(c1)[0.001], [2021], [0.664],
    )
    - *Small $nu$:* a little better, but many more trees
    - *Large $nu$:* fast, but overfits quickly
    - *After the best $M$* the error rises again: choose $M$ by cross-validation
  ],
)

#topic([4. AdaBoost: boosting for Yes / No], color: orange,
  tile[Idea and loss][
    Classes are $y in {-1, 1}$. Points that were misclassified get *more weight* in the next round. \
    It is sequential learning with the *exponential loss*:
    $ L(y, hat(g)) = e^(-y dot hat(g)(x)) $
    Right sign: small loss. Wrong sign: large loss.
  ],
  tile[Algorithm][
    #set enum(spacing: 1em)
    + *Start* with equal weights $w_i = 1$.
    + *Fit* a weak learner with these weights.
    + *Error:* $"err" = "weight of wrong points" / "total weight"$
    + *Say* of the learner: $alpha = 1/2 ln((1 - "err") / "err")$
    + *New weights:* wrong $times e^alpha$, right $times e^(-alpha)$
    + *Repeat* steps 2 to 5, $M$ times.
    + *Predict* the sign of $sum_m alpha_m h_m (x)$.
  ],
  tile[Where the weights come from][
    Add a learner and split the exponential:
    $ e^(-y_i (hat(g)_(m-1) + alpha h)) = underbrace(e^(-y_i hat(g)_(m-1)(x_i)), "weight" w_i) dot e^(-y_i alpha h(x_i)) $
    Here $y_i h(x_i) = 1$ if right, $-1$ if wrong. Total loss (as a share of the weight):
    $ (1 - "err") e^(-alpha) + "err" e^alpha $
    Derivative $= 0$ gives $alpha = 1/2 ln((1 - "err") / "err")$.
  ],
  tile[Say $alpha$ of a learner][
    #align(center, graph(175pt, 92pt, 1, 2.2, ymin: -2.2, xlabel: [error of the learner], ylabel: [$alpha$],
      xticks: ((0, [0]), (0.5, [0.5]), (1, [1])), yticks: ((-1, [−1]), (0, [0]), (1, [1])), at => {
      guide(at, (0, 0), (1, 0))
      guide(at, (0.5, -2.2), (0.5, 2.2))
      let a(e) = 0.5 * calc.ln((1 - e) / e)
      smooth(at, range(0, 49).map(i => { let e = 0.0125 + i / 48 * 0.975; (e, a(e)) }), 1.3pt + orange)
      dots(at, ((0.1, a(0.1)), (0.3, a(0.3)), (0.5, 0)), r: 2pt, fill: orange)
      tag(at, (0.13, 1.5), [0.1 $->$ 1.10])
      tag(at, (0.27, 1.02), [0.3 $->$ 0.42])
      tag(at, (0.53, 0.55), [0.5 $->$ 0])
    }))
    Good learner: big say. Random guess: no say.
  ],
)

#topic([5. AdaBoost example with 5 points], color: orange,
  tile(span: 2)[#grid(columns: (1fr, auto, 1fr), [Picture], text(10pt, weight: "regular")[circle size = weight, thick circle = misclassified], [])][
    #grid(columns: (1fr, 1fr, 1fr), gutter: 6pt,
      round([Round 1], (0.2, 0.2, 0.2, 0.2, 0.2), ((0.4, 2.5, "+"), (2.5, 5.6, "−")), (5,), [Point 5 is wrong: its weight doubles]),
      round([Round 2], (0.125, 0.125, 0.125, 0.125, 0.5), ((0.4, 4.5, "−"), (4.5, 5.6, "+")), (1, 2), [Point 5 is right, points 1 and 2 are wrong]),
      round([Round 3], (0.25, 0.25, 0.0833, 0.0833, 0.3333), ((0.4, 5.6, "+"),), (3, 4), [Points 3 and 4 are wrong]))
    #text(9pt)[Background: what the rule predicts, #text(pos)[green = +], #text(neg)[red = −].]
  ],
  tile[Numbers][
    #table(columns: (auto, 1fr, auto, auto, auto), align: (center, left, center, center, center),
      [*Round*], [*Rule: predict + if*], [*Wrong*], [*err*], [*$alpha$*], rule,
      [1], [$x < 2.5$], [5], [0.20], [0.693],
      [2], [$x > 4.5$], [1, 2], [0.25], [0.549],
      [3], [always], [3, 4], [0.17], [0.805],
    )
    Round 1: $"err" = 1\/5$, $alpha = 0.5 ln(0.8\/0.2) = 0.693$ \
    Weights: wrong $1 times e^0.693 = 2$, right $1 times e^(-0.693) = 0.5$ \
    Round 2: $"err" = (0.5 + 0.5)\/4 = 0.25$
  ],
  tile[Final vote][
    - *Points 1, 2:* $0.693 - 0.549 + 0.805 = 0.949 ->$ #text(pos, weight: "bold")[+]
    - *Points 3, 4:* $-0.693 - 0.549 + 0.805 = -0.437 ->$ #text(neg, weight: "bold")[−]
    - *Point 5:* $-0.693 + 0.549 + 0.805 = 0.661 ->$ #text(pos, weight: "bold")[+]
    All 5 points are right, although each rule alone makes mistakes.
  ],
)

#topic([6. Boosting in R], color: blue, columns: (1.36fr, 1fr),
  tile[AdaBoost: `boosting()` (exam 2024)][
```r
model <- boosting(Y ~ ., data = TrainSet,
  boos = FALSE, mfinal = 3,
  control = rpart.control(maxdepth = 1))
```
    #output[
      #r("> print(model$trees[1])") \
      #r("[[1]]") \
      #r("n= 2000") \
      #r(" ") \
      #r("node), ")#r("split", c: c1)#r(", ")#r("n", c: c2)#r(", ")#r("loss", c: c3)#r(", ")#r("yval", c: c4)#r(", ")#r("(yprob)", c: c5) \
      #r("      * denotes terminal node") \
      #r(" ") \
      #r("1) ")#r("root", c: c1)#r(" ")#r("2000", c: c2)#r(" ")#r("0.4960", c: c3)#r(" ")#r("-1", c: c4)#r(" ")#r("(0.5079995 0.4920005)", c: c5) \
      #r(" 2) ")#r("X5< 1.29472", c: c1)#r(" ")#r("1801", c: c2)#r(" ")#r("0.4095", c: c3)#r(" ")#r("-1", c: c4)#r(" ")#r("(0.5492170 0.4507830)", c: c5)#r(" *") \
      #r(" 3) ")#r("X5>=1.29472", c: c1)#r(" ")#r("199", c: c2)#r(" ")#r("0.0130", c: c3)#r(" ")#r("1", c: c4)#r(" ")#r("(0.1324814 0.8675186)", c: c5)#r(" *")
    ]
  ],
  tile[The five inputs][
    - `Y ~ .`: $Y$ from all other variables
    - `data`: the training set
    - `boos`: draw bootstrap samples? Here no
    - `mfinal`: number of trees $M$
    - `control`: here stumps (depth 1)
    #key(c3)[loss] = weight of the wrong points
    #align(center, tree(170pt, 56pt, (
      (0.5, 0.16, [X5 \< 1.29472], none),
      (0.2, 0.82, [−1], neg),
      (0.8, 0.82, [1], pos),
    ), ((0, 1, [yes]), (0, 2, [no]))))
  ],
  tile[Error against the number of trees][
```r
idx <- seq(from = 1, to = 400, by = 10)
err <- 0; ind <- 1
for (i in idx) {   # 1, 11, ..., 391 trees
  model <- boosting(Y ~ ., data = TrainSet,
    boos = FALSE, mfinal = i,
    control = rpart.control(maxdepth = 1))
  err[ind] <- predict(model, ValidSet)$error
  ind <- ind + 1
}
plot(idx, err)
```
  ],
  tile[Result][
    #align(center, graph(150pt, 84pt, 400, 0.5, ymin: 0, left: 34pt, xlabel: [number of trees], ylabel: [validation error],
      xticks: ((0, [0]), (200, [200]), (400, [400])), yticks: ((0, [0]), (0.2, [0.2]), (0.4, [0.4])), at => {
      let e = (0.462, 0.371, 0.345, 0.31, 0.327, 0.313, 0.28, 0.272, 0.254, 0.242, 0.249, 0.23, 0.218, 0.22, 0.216, 0.21, 0.203, 0.192, 0.198, 0.194, 0.2, 0.199, 0.191, 0.188, 0.184, 0.186, 0.18, 0.173, 0.167, 0.17, 0.175, 0.166, 0.168, 0.166, 0.164, 0.161, 0.16, 0.158, 0.157, 0.156)
      dots(at, e.enumerate().map(((i, v)) => (1 + 10 * i, v)), r: 1.6pt, fill: blue)
    }))
    1 stump: 46% error, almost random. \
    391 stumps: 16%, and it flattens out.
  ],
  tile[Gradient boosting: `gbm()`][
```r
model <- gbm(
  formula = Expensive ~ Sales + CompPrice +
            Advertising + US,   # Expensive = 0/1
  data = TrainSet,
  distribution = "bernoulli",
  n.trees = 1000, interaction.depth = 3,
  shrinkage = 0.01, cv.folds = 5)
best <- gbm.perf(model, method = "cv")  # 254
```
  ],
  tile[Settings to know][
    - `distribution`: loss, `bernoulli` for Yes/No, `gaussian` for squared error
    - `n.trees`: number of trees $M$
    - `interaction.depth`: depth of each tree
    - `shrinkage`: learning rate $nu$
    - `cv.folds`: $k$ of the cross-validation
    *Result:* 254 trees is the best size.
  ],
)
