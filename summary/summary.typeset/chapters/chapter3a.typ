#import "../template.typ": *

// One colour per idea, shared by the picture, the text and the R output
#let trainc = rgb("#2b74c4")
#let valc = rgb("#d9731a")
#let c1 = rgb("#2b74c4")
#let c2 = rgb("#c06a12")
#let c3 = rgb("#8d55bd")
#let c4 = rgb("#23885a")
#let c5 = rgb("#cf4480")
#let r(x, c: black) = text(c, raw(x))
#let chip(body, c) = box(fill: c.lighten(82%), stroke: 0.6pt + c, radius: 2pt, width: 17pt, height: 15pt,
  align(center + horizon, text(9pt, body)))

#chapter([3a])[Cross-validation, bagging and random forests]

#topic([1. k-fold cross-validation],
  tile[Picture for $k = 3$][
    #align(center, grid(columns: (auto, 50pt, 50pt, 50pt, auto), gutter: 4pt, align: horizon + center,
      [], text(9pt)[Bin 1], text(9pt)[Bin 2], text(9pt)[Bin 3], [],
      ..for i in range(3) {
        (text(9pt)[Round #(i + 1)],
         ..range(3).map(j => {
           let c = if i == j { valc } else { trainc }
           rect(width: 50pt, height: 15pt, inset: 1pt, radius: 2pt, fill: c.lighten(80%), stroke: 0.6pt + c,
             align(center + horizon, text(8.5pt, c, if i == j [validate] else [train])))
         }),
         text(9pt)[$->$ error #(i + 1)])
      }))
    A *bin* is one of the $k$ equal groups of data. \
    CV error = mean of the $k$ errors
  ],
  tile[Algorithm][
    + *Split* the data at random into $k$ bins.
    + *Hold out* one bin.
    + *Train* on the other $k - 1$ bins.
    + *Measure* the error on the bin held out.
    + *Repeat* until each bin was held out once.
    + *Average* the $k$ errors.
  ],
  tile[Compared with a simple split][
    #pro The whole dataset is used for training \
    #pro Depends less on one lucky or unlucky split \
    #pro Useful for small datasets \
    #con Slower: $k$ models to fit
  ],
  tile[If there are outliers: stratified k-fold][
    Outliers in the same bin distort the result, \
    e.g. two very large claims (fire, serious accident).
    + *Sort* the data by $y$.
    + *Group* it in buckets of $k$ similar values.
    + Each bin takes *one* value *per bucket*.
    The outliers are spread, so the bins are similar.
  ],
)

#topic([2. Bias-variance tradeoff], color: plum,
  tile[Graph and optimal point][
    #align(center, graph(195pt, 100pt, 10, 9, xlabel: [complexity (depth, number of leaves)], ylabel: [error], at => {
      let xs = range(1, 41).map(i => i / 4)
      let bias(x) = 10 * calc.exp(-0.5 * x)
      let vari(x) = 0.25 * calc.exp(0.32 * x)
      let keep(f) = xs.map(x => (x, f(x))).filter(p => p.at(1) < 8.9)
      guide(at, (5.04, 0), (5.04, 3.05))
      smooth(at, keep(bias), 1.1pt + c1)
      smooth(at, keep(vari), 1.1pt + c2)
      smooth(at, keep(x => 1 + bias(x) + vari(x)), 1.4pt + plum)
      place(line(start: at((0, 1)), end: at((10, 1)), stroke: 0.8pt + luma(120)))
      dots(at, ((5.04, 3.05),), r: 2.6pt, fill: plum)
      tag(at, (4.2, 4.5), [*optimum*])
      tag(at, (0.55, 3.6), text(c1)[bias#super[2]])
      tag(at, (8.5, 3.1), text(c2)[variance])
      tag(at, (6.2, 6.1), text(plum)[total])
      tag(at, (0.15, 1.95), text(luma(90))[noise])
    }))
  ],
  tile[Formula][
    $ underbrace(EE[(Y - hat(g))^2], "total error") = underbrace(sigma^2, "noise") + underbrace("Var"(hat(g)), "variance") + underbrace((EE[hat(g)] - g)^2, "bias"^2) $
    - #text(c1, weight: "bold")[Bias:] the model is too simple (underfitting)
    - #text(c2, weight: "bold")[Variance:] the model changes a lot with new data (overfitting)
    - *Noise:* cannot be removed
    *More leaves:* lower bias, higher variance.
  ],
)

#topic([3. Bootstrap], color: teal,
  tile[Idea][
    Draw $n$ observations *with replacement*. \
    Repeat $B$ times to get $B$ datasets.
    #grid(columns: (auto, 1fr), column-gutter: 6pt, row-gutter: 4pt, align: horizon,
      text(9pt)[Data], [#chip([1], trainc) #chip([2], trainc) #chip([3], trainc) #chip([4], trainc) #chip([5], trainc)],
      text(9pt)[Sample], [#chip([2], teal) #chip([2], teal) #chip([5], teal) #chip([1], teal) #chip([5], teal)],
      text(9pt)[Left out], [#chip([3], valc) #chip([4], valc) #h(3pt) #text(9pt)[these are the *out-of-bag* (OOB) data]])
  ],
  tile[Proof: 63% of the data is in a sample][
    - Not picked in one draw: $1 - 1 / n$
    - Never picked in $n$ draws: $(1 - 1 / n)^n ->  e^(-1)$
    - Picked at least once:
    $ 1 - (1 - 1/n)^n -> 1 - e^(-1) approx 63.2% $
  ],
  tile[Check in R][
```r
n <- 250
share <- replicate(1000, {
  rows <- sample(1:n, n, replace = TRUE)
  length(unique(rows)) / n
})
mean(share)   # result: 0.633
```
  ],
  tile[Advantages and disadvantages][
    #pro Creates many datasets from one \
    #pro Left-out data give a free validation set \
    #pro Averaging the models lowers the variance \
    #con Slower: $B$ models to fit \
    #con Each sample misses about 37% of the data
  ],
)

#topic([4. Bagging = bootstrap + averaging], color: orange,
  tile[Algorithm][
```
for each b = 1, ..., B:
  draw a bootstrap sample
  grow a tree on this sample
return the combined prediction
```
    - *Regression:* average of the $B$ trees
    - *Classification:* majority vote
  ],
  tile[Bias stays the same][
    All the samples come from the same distribution, so every tree has the same expected prediction:
    $ EE[hat(g)_"bagging"] = EE[hat(g)_"one tree"] $
    Only the variance goes down.
  ],
  tile(span: 2)[Proof: the variance goes down][
    Each tree has variance $sigma^2$, and two trees have correlation $rho$:
    $ "Var"(1/B sum_(b=1)^B hat(g)_b) = 1/B^2 (underbrace(B sigma^2, "each tree") + underbrace(B (B - 1) rho sigma^2, "each pair")) = underbrace(rho sigma^2, "stays") + underbrace((1 - rho)/B sigma^2, "goes to 0 with more trees") $
    *Independent trees* ($rho = 0$): $sigma^2 \/ B < sigma^2$. #h(10pt) *Identical trees* ($rho = 1$): $sigma^2$, no gain.
  ],
)

#topic([5. Random forest = bagging + random features], color: blue,
  tile[Algorithm][
```
for each b = 1, ..., B:
  draw a bootstrap sample
  grow a deep tree on it, but at each split:
    pick m of the p features at random
    use the best split among these m
return average or majority vote
```
  ],
  tile[Why it works][
    - A *deep tree* overfits: low bias, high variance. Averaging many of them lowers the variance.
    - Averaging helps only if the trees make *different mistakes* (low $rho$).
    - Random features make the trees different, so $rho$ falls.
  ],
  tile(span: 2)[Tree, bagging or random forest?][
    #table(columns: (auto, 1fr, 1fr, 1fr), align: left,
      [], [*One tree*], [*Bagging*], [*Random forest*], rule,
      [Training data], [All the data], [Bootstrap samples], [Bootstrap samples],
      [Features per split], [All $p$], [All $p$], [Random $m <= p$],
      [Correlation of trees], [–], [High], [Lower],
      [Variance], [High], [Lower], [Lowest],
      [Easy to interpret?], [Yes], [No], [No],
    )
  ],
  tile[Choosing $m$ (`mtry`)][
    #align(center, graph(180pt, 72pt, 10.3, 12.8, xmin: 0.7, ymin: 10, left: 34pt, xlabel: [$m$ (out of $p = 10$ features)], ylabel: [OOB error],
      xticks: range(1, 11).map(i => (i, [#i])), yticks: ((10, [10%]), (11, [11%]), (12, [12%])), at => {
      let e = (12.36, 11.54, 10.67, 10.56, 10.89, 11.37, 11.73, 11.80, 12.24, 12.28)
      let pts = e.enumerate().map(((i, v)) => (i + 1, v))
      path-line(at, pts, 1.2pt + blue)
      dots(at, pts, r: 1.6pt, fill: blue)
      dots(at, (pts.at(3),), r: 3pt, fill: blue)
      tag(at, (8.9, 11.85), [bagging])
    }))
  ],
  tile[Reading the graph][
    - *$m$ too small:* useful features are often missing, each tree is weak
    - *$m = p$:* same as bagging, trees too similar
    - *Usual choice:* $m approx p \/ 3$
    *Best here:* $m = 4$
  ],
)

#topic([6. Random forest in R], color: teal, columns: (1.12fr, 1fr),
  tile[Code][
```r
forest <- randomForest(
  formula = Expensive ~ Sales + CompPrice +
            Advertising + US,
  data = TrainSet,
  ntree = 500, mtry = 2,
  nodesize = 1, maxnodes = NULL,
  cutoff = c(0.5, 0.5),
  importance = TRUE)
```
  ],
  tile[Settings to know][
    - `ntree`: number of trees $B$
    - `mtry`: features tried at each split $m$
    - `nodesize`: minimum size of a leaf
    - `maxnodes`: maximum number of leaves
    - `cutoff`: share of votes needed per class
    - `importance`: also measure the features
  ],
  tile[Reading the output][
    #block(width: 100%, fill: luma(246), inset: 5pt, radius: 2pt)[
      #set text(8pt)
      #set par(leading: 0.5em)
      #r("> print(forest)") \
      #r("Call: randomForest(...)") \
      #r("       Type of random forest: classification") \
      #r("             Number of trees: ")#r("500", c: c1) \
      #r("No. of variables tried at each split: ")#r("2", c: c2) \
      #r(" ") \
      #r("  OOB estimate of  error rate: ")#r("13.2%", c: c3) \
      #r("Confusion matrix:") \
      #r("     No Yes ")#r("class.error", c: c5) \
      #r("No  ")#r("209  10", c: c4)#r("   ")#r("0.0456621", c: c5) \
      #r("Yes  ")#r("23   8", c: c4)#r("   ")#r("0.7419355", c: c5)
    ]
  ],
  tile[What it says][
    - #text(c1, weight: "bold")[500] trees, #text(c2, weight: "bold")[2] features tried per split
    - #text(c3, weight: "bold")[13.2%]: error on the out-of-bag data
    - #text(c4, weight: "bold")[Matrix]: here rows = truth, columns = prediction
    - #text(c5, weight: "bold")[class.error]: errors per class, $10 \/ 219$ and $23 \/ 31$
    Rare class: 74% of the true Yes are missed.
  ],
)

#topic([7. Which features matter?], color: plum,
  tile[Measure 1: gain from the splits][
    _How much did the feature help to build the trees?_
    + At each split, note how much the error falls.
    + Give this gain to the feature used in the split.
    + Add up the gains of each feature, over all trees.
    *Example* with 3 splits:
    #table(columns: (1fr, 1fr, 1fr), align: (left, left, center),
      [*Split*], [*Feature*], [*Error falls by*], rule,
      [Tree 1, first], text(c1)[CompPrice], text(c1)[30],
      [Tree 1, second], text(c2)[Sales], text(c2)[12],
      [Tree 2, first], text(c1)[CompPrice], text(c1)[25])
    #text(c1)[CompPrice: $30 + 25 = 55$], #h(4pt) #text(c2)[Sales: 12]
  ],
  tile[Measure 2: shuffle the feature][
    _How much worse are the predictions without it?_
    + Measure the accuracy on the out-of-bag data.
    + Shuffle the values of *one* feature. It no longer has any link with $y$.
    + Predict again with the same trees.
    + Importance = how much the accuracy falls.
    *Example:* shuffle CompPrice, keep the rest.
    #table(columns: (auto, 1fr, 1fr, 1fr), align: center,
      [], [*Store 1*], [*Store 2*], [*Store 3*], rule,
      [CompPrice before], text(c1)[120], text(c1)[140], text(c1)[150],
      [CompPrice after], text(c5)[150], text(c5)[120], text(c5)[140],
      [Sales (same)], [5], [9], [7])
  ],
  tile(span: 2)[Result on the Carseats forest][
    #let bar(v, k, c, unit) = box(baseline: 1.5pt, rect(width: v * k * 1pt, height: 8pt, fill: c.lighten(45%), stroke: none)) + h(4pt) + text(9pt)[#v#unit]
    #table(columns: (auto, 1fr, 1fr), align: left + horizon,
      [], [*Measure 1:* share of the total gain], [*Measure 2:* points of accuracy lost], rule,
      [CompPrice], bar(40.1, 2.8, c1, [%]), bar(4.6, 24, c2, []),
      [Sales], bar(43.5, 2.8, c1, [%]), bar(3.5, 24, c2, []),
      [Advertising], bar(13.4, 2.8, c1, [%]), bar(0.6, 24, c2, []),
      [US], bar(3, 2.8, c1, [%]), bar(0.5, 24, c2, []),
    )
    Both measures agree: *CompPrice and Sales* matter most. If CompPrice is shuffled, a tree loses 4.6 points of accuracy on average. Importance does not say if the effect on $y$ is positive or negative.
  ],
)
