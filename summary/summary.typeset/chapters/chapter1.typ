#import "../template.typ": *

#chapter(1)[Model assessment and GLMs]

#topic([1. Models and data],
  tile(span: 2)[Parametric vs non-parametric models][
    #table(columns: (auto, 1fr, 1fr), align: left,
      [], [*Parametric*], [*Non-parametric*], rule,
      [Idea], [Shape of $g$ is assumed, only $theta$ is estimated], [No fixed shape for $g$],
      [Examples], [Linear regression, GLM], [Trees, forests, neural networks],
      pro, [Few parameters, easy to estimate and interpret], [Fits almost any relation],
      con, [Assumption may be wrong, misses non-linear effects], [Harder to estimate, overfitting, black box],
    )
  ],
  tile[Types of variables][
    - *Categorical:* groups without order (canton)
    - *Discrete:* countable, ordered (number of claims)
    - *Continuous:* any value in an interval (claim amount)
  ],
  tile[Dummy variables: $d$ categories need $d - 1$][
    Canton in {VD, BE, GE}:
    - $x_1 = 1$ if VD, $x_2 = 1$ if BE
    - GE is $x_1 = x_2 = 0$ (reference category)
  ],
)

#topic([2. Generalized linear models (GLM)], color: teal,
  tile[Idea][
    A link $g$ connects the mean of $Y$ to a linear score:
    $ g(EE[Y | bold(X) = bold(x)]) = underbrace(beta_0 + beta_1 x_1 + ... + beta_p x_p, "score") $
  ],
  tile[The three GLMs][
    #table(columns: (auto, auto, auto, 1fr), align: left,
      [*GLM*], [*Link*], [*Mean*], [*Effect of $x_j$*], rule,
      [Normal], [identity], [score], [additive],
      [Poisson], [$ln$], [$e^"score" > 0$], [multiplicative],
      [Binomial], [logit], [sigmoid(score)], [multiplies the odds],
    )
  ],
  tile(span: 2)[Logit vs sigmoid: inverse functions][
    #grid(columns: (1fr, auto, auto), gutter: 12pt, align: horizon,
      table(columns: (1fr, 1fr), align: center, inset: (x: 2pt, y: 4pt),
        [*Logit*], [*Sigmoid*], rule,
        [$ln(p / (1 - p))$], [$e^s / (1 + e^s)$],
        [probability $->$ score], [score $->$ probability],
        text(red)[$0.7 -> 0.85$], text(red)[$0.85 -> 0.7$],
      ),
      graph(112pt, 66pt, 1.04, 4.6, xmin: -0.04, ymin: -4.6, xlabel: [probability $p$], ylabel: [score $s$],
        xticks: ((0, [0]), (0.5, [0.5]), (1, [1])), yticks: ((-4, [−4]), (0, [0]), (4, [4])), at => {
        guide(at, (0, -4.6), (0, 4.6))
        guide(at, (0.5, -4.6), (0.5, 4.6))
        guide(at, (1, -4.6), (1, 4.6))
        guide(at, (-0.04, 0), (1.04, 0))
        smooth(at, range(0, 37).map(i => { let v = -4.5 + i / 4; (1 / (1 + calc.exp(-v)), v) }), 1.2pt + teal)
        dots(at, ((0.5, 0),), fill: teal)
        dots(at, ((0.7, 0.847),), fill: red)
        tag(at, (0.08, 4.3), text(teal)[*Logit*])
      }),
      graph(112pt, 66pt, 6, 1.06, xmin: -6, ymin: -0.06, xlabel: [score $s$], ylabel: [probability $p$],
        xticks: ((-6, [−6]), (0, [0]), (6, [6])), yticks: ((0, [0]), (0.5, [0.5]), (1, [1])), at => {
        guide(at, (-6, 0), (6, 0))
        guide(at, (-6, 0.5), (6, 0.5))
        guide(at, (-6, 1), (6, 1))
        guide(at, (0, -0.06), (0, 1.06))
        smooth(at, range(0, 49).map(i => { let v = -6 + i / 4; (v, 1 / (1 + calc.exp(-v))) }), 1.2pt + teal)
        dots(at, ((0, 0.5),), fill: teal)
        dots(at, ((0.847, 0.7),), fill: red)
        tag(at, (-5.6, 0.93), text(teal)[*Sigmoid*])
      }))
  ],
  tile[Advantages and limits][
    #pro Easy to interpret and to fit (maximum likelihood) \
    #con Linear score may be too simple \
    #con Collinear variables make $beta$ unstable
  ],
  tile[More flexible score][
    Add a transformed feature as a new variable:
    - *Squared effect:* $x_3 = x_1^2$
    - *Interaction:* $x_3 = x_1 dot x_2$
  ],
)

#topic([3. Reading a GLM output], color: teal, columns: (1.12fr, 1fr),
  tile[Code and output][
```r
glm(Expensive ~ Sales + CompPrice +
    Advertising + US,
    family = binomial, data = TrainSet)
```
    #table(columns: (1fr, auto, auto, auto), align: (left, right, right, right),
      [], [*Estimate*], [*p-value*], [*$e^beta$*], rule,
      [(Intercept)], [−17.891], [\<0.001 \*\*\*], [],
      [Sales], [−0.828], [\<0.001 \*\*\*], [0.44],
      [CompPrice], [0.158], [\<0.001 \*\*\*], [1.17],
      [Advertising], [0.134], [0.013 \*], [1.14],
      [USYes], [−0.551], [0.434], [0.58],
    )
  ],
  tile[How to interpret][
    - *Link:* `binomial` means logit.
    - *Sign:* $beta > 0$ raises P(Yes), $beta < 0$ lowers it.
    - *Size:* CompPrice $+1$ multiplies the odds $p/(1-p)$ by $e^(0.158) = 1.17$ (+17%), others fixed.
    - *Stars:* US is not significant. Remove it, try another form (log, square) or check collinearity.
    #careful[$beta$ changes the score, not the probability directly.]
  ],
  tile(span: 2)[Example of a prediction: Sales 5, CompPrice 140, Advertising 10, US Yes][
    #grid(columns: (auto, 1fr), gutter: 18pt, align: horizon,
      [$s = -17.891 - 4.141 + 22.050 + 1.340 - 0.551 = 0.81$],
      [$p = e^(0.81) / (1 + e^(0.81)) = 0.69 > 0.5 =>$ *Expensive = Yes*])
  ],
)

#pagebreak()

#topic([4. Measuring the error], color: plum,
  tile[Generalization error][
    The true $g$ is unknown, we only have an estimate $hat(g)$. Its expected error on new data is
    $ op("Err")(hat(g)) = EE[L(Y, hat(g)(bold(X)))] approx 1/n sum_i L(y_i, hat(g)(bold(x)_i)) $
  ],
  tile[Loss functions $L$][
    - *Squared:* $(y - hat(y))^2$
    - *Absolute:* $|y - hat(y)|$
    - *Poisson deviance:* $2(y ln(y\/hat(y)) - y + hat(y))$
  ],
  tile[Training and validation set][
    Fit on *training* (80%), measure on *validation* (20%). The training error is too optimistic.
```r
train <- sample(n, 0.8*n, replace = FALSE)
TrainSet <- data1[train,]
ValidSet <- data1[-train,]
```
    #careful[Draw at random if the data are ordered.]
  ],
  tile[Overfitting][
    The model also learns the noise. Choose the complexity with the lowest *validation* error.
    #align(center, graph(170pt, 62pt, 10, 10, xlabel: [model complexity], ylabel: [error], at => {
      smooth(at, ((0.4, 9), (2, 5.6), (4, 3.4), (6, 2.1), (8, 1.3), (9.8, 0.8)), 1pt + blue)
      smooth(at, ((0.4, 9.6), (2, 6.7), (3.5, 5.2), (5, 4.7), (6.5, 5.2), (8, 6.6), (9.8, 9)), 1pt + red)
      place(line(start: at((5, 0)), end: at((5, 4.7)), stroke: (paint: luma(90), thickness: 0.6pt, dash: "dashed")))
      dots(at, ((5, 4.7),), fill: red)
      tag(at, (4.5, 6.7), [best])
      tag(at, (6.6, 9.8), text(red)[validation])
      tag(at, (7.2, 3.5), text(blue)[training])
    }))
  ],
  tile[Null model vs full model][
    #align(center, graph(190pt, 60pt, 11, 8, xlabel: [$x$], ylabel: [$y$], at => {
      let pts = ((1, 2.1), (2, 3.6), (3, 2.4), (4, 4.6), (5, 3.5), (6, 5.7), (7, 4.4), (8, 6.4), (9, 5.2), (10, 7.1))
      path-line(at, ((0.3, 4.5), (10.8, 4.5)), 1.1pt + plum)
      smooth(at, pts, 0.9pt + blue)
      dots(at, pts)
      tag(at, (0.4, 5.9), text(plum)[null: $overline(y)$])
      tag(at, (6.7, 7.9), text(blue)[full])
    }))
    - *Null:* always $overline(y)$. Underfits, high bias.
    - *Full:* $hat(y)_i = y_i$. Overfits, high variance.
  ],
  tile[What is deviance?][
    $ D = 2 (ell_"full" - ell_"model") $
    $ell$ = log-likelihood: how well the model explains the data. *0 = perfect fit*, higher = worse.
    #set text(10pt)
    #table(columns: (auto, 1fr), align: left, inset: (x: 2pt, y: 3pt),
      [*Normal*], [$sum_i (y_i - hat(y)_i)^2$],
      [*Yes / No*], [$-2 sum_i (y_i ln hat(y)_i + (1 - y_i) ln(1 - hat(y)_i))$],
      [*Poisson*], [$2 sum_i (y_i ln(y_i \/ hat(y)_i) - y_i + hat(y)_i)$])
  ],
)

#topic([5. Classification performance], color: orange,
  tile[Confusion matrix][
    #align(center, table(columns: 3, align: center, stroke: 0.4pt + luma(150),
      [], [*Pred. No*], [*Pred. Yes*],
      [*True No*], [#TN = #tn[129]], [#FP = #fp[11]],
      [*True Yes*], [#FN = #fn[4]], [#TP = #tp[6]]))
    *Misclassified* $= (#fp[11] + #fn[4]) / 150 = 10%$, *accuracy* $= 90%$
    #careful[`table(pred, true)` puts predictions in the rows. Read the labels first.]
  ],
  tile[Sensitivity and FPR][
    $ "Sensitivity" = #TP / (#TP + #FN) = #tp[6] / (#tp[6] + #fn[4]) = 60% $
    $ "FPR" = #FP / (#FP + #TN) = #fp[11] / (#fp[11] + #tn[129]) = 7.9% $
    - *Sensitivity* matters if a miss (#FN) is serious: weapon
    - *FPR* matters if a false Yes (#FP) is serious: paternity
  ],
  tile[ROC curve][
    #grid(columns: (auto, 1fr), gutter: 8pt,
      graph(128pt, 128pt, 1, 1.1, xlabel: [FPR], ylabel: [Sensitivity],
        xticks: ((0, [0]), (1/3, [0.33]), (2/3, [0.67]), (1, [1])), yticks: ((0, [0]), (0.5, [0.5]), (1, [1])), at => {
        place(polygon(fill: orange.lighten(85%), ..((0, 0), (0, 0.5), (1/3, 0.5), (1/3, 1), (1, 1), (1, 0)).map(at)))
        guide(at, (1/3, 0), (1/3, 0.5))
        guide(at, (2/3, 0), (2/3, 1))
        place(line(start: at((0, 0)), end: at((1, 1)), stroke: 0.7pt + luma(90)))
        path-line(at, ((0, 0), (0, 0.5), (1/3, 0.5), (1/3, 1), (1, 1)), 1.4pt + orange)
        dots(at, ((0, 0), (0, 0.5), (1/3, 0.5), (1/3, 1), (2/3, 1), (1, 1)), r: 2pt, fill: orange)
        tag(at, (0.03, 0.27), [$t = 1$])
        tag(at, (0.03, 0.59), [0.8])
        tag(at, (0.36, 0.59), [0.65])
        tag(at, (0.3, 1.09), [0.5])
        tag(at, (0.63, 1.09), [0.2])
        tag(at, (0.95, 1.09), [0])
        tag(at, (0.36, 0.9), [*AUC = 0.83*])
        tag(at, (0.69, 0.5), [random])
      }),
      [One point per threshold $t$.

       *Low $t$:* more Yes, so both rates rise.

       *Needs* the true class and P(Yes) of each point.])
  ],
  tile[ROC algorithm][
```
for threshold t from 1 to 0:
  predict Yes if P(Yes) > t
  build the confusion matrix
  plot (FPR, Sensitivity)
connect the points
```
    *Data:* P(Yes) = 0.9, 0.7, 0.6, 0.3, 0.1 \
    with truth Yes, No, Yes, No, No.
    #table(columns: (auto, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr), align: center, inset: (x: 2pt, y: 3pt),
      [*$t$*], [1], [0.8], [0.65], [0.5], [0.2], [0], rule,
      [*FPR*], [0], [0], [0.33], [0.33], [0.67], [1],
      [*Sens.*], [0], [0.5], [0.5], [1], [1], [1])
  ],
  tile[AUC: area under the ROC curve][
    Probability that a random Yes scores higher than a random No. Used to compare models.
    - *1:* perfect ranking (curve through top-left)
    - *0.5:* random guessing (diagonal)
  ],
  tile[Rare events: accuracy is misleading][
    Always predicting No gives $140 / 150 = 93%$ accuracy, better than the model above, but *0% sensitivity*. Look at sensitivity and FPR too.
  ],
)
