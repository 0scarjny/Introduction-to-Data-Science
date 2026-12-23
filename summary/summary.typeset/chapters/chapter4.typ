#import "../template.typ": *

#let cin = rgb("#2b74c4")
#let chid = rgb("#c06a12")
#let cout = rgb("#23885a")
#let cerr = rgb("#cf4480")
#let key(c, x) = text(c, weight: "bold", x)

// Neural network sketch. layers: arrays of neuron labels, colours: one per layer.
// edge-labels: (from layer, from neuron, to neuron, label, position 0..1)
#let net(w, h, layers, colours, r: 9pt, edge-labels: (), out: ()) = block(width: w, height: h, {
  let n = layers.len()
  let pad = r + 2pt
  let pos(l, i) = {
    let k = layers.at(l).len()
    let x = pad + l / (n - 1) * (w - 2 * pad - if out.len() > 0 { 18pt } else { 0pt })
    let y = h * (i + 0.5) / k
    (x, y)
  }
  for l in range(n - 1) {
    for i in range(layers.at(l).len()) {
      for j in range(layers.at(l + 1).len()) {
        place(line(start: pos(l, i), end: pos(l + 1, j), stroke: 0.5pt + luma(150)))
      }
    }
  }
  for (l, i, j, body, t) in edge-labels {
    let (a, b) = (pos(l, i), pos(l + 1, j))
    let x = a.at(0) + (b.at(0) - a.at(0)) * t
    let y = a.at(1) + (b.at(1) - a.at(1)) * t
    place(dx: x - 10pt, dy: y - 5pt, box(width: 20pt, height: 10pt, align(center + horizon, box(fill: white, inset: 1pt, text(8pt, body)))))
  }
  for l in range(n) {
    for (i, body) in layers.at(l).enumerate() {
      let (x, y) = pos(l, i)
      place(dx: x - r, dy: y - r, circle(radius: r, fill: colours.at(l).lighten(85%), stroke: 0.8pt + colours.at(l),
        align(center + horizon, text(8pt, body))))
    }
  }
  for (i, body) in out.enumerate() {
    let (x, y) = pos(n - 1, i)
    place(dx: x + r + 3pt, dy: y - 5pt, text(8.5pt, body))
  }
})

#chapter(4)[Neural networks]

#topic([1. Structure],
  tile[The network][
    #align(center)[
      #net(205pt, 78pt, (([$x_1$], [$x_2$], [$x_3$]), ([], [], [], []), ([$hat(y)$],)), (cin, chid, cout))
      #v(-4pt)
      #box(width: 215pt, text(9pt)[#key(cin)[Input layer] #h(1fr) #key(chid)[Hidden layer] #h(1fr) #key(cout)[Output layer]])
    ]
    *Feed-forward:* information goes from left to right, without loops.
  ],
  tile[What one neuron computes][
    Weighted sum of its inputs plus a constant, then the *activation function* $phi$:
    $ hat(y) = phi(underbrace(beta_0 + beta_1 x_1 + ... + beta_p x_p, z)) $
    *Example:* inputs $x_1 = 1$, $x_2 = 2$ \
    Weights $beta_0 = -1$, $beta_1 = 1$, $beta_2 = 0.5$ \
    $z = -1 + 1 dot 1 + 0.5 dot 2 = 1$ \
    With the sigmoid: $hat(y) = 1 \/ (1 + e^(-1)) = 0.73$
  ],
  tile[Shallow or deep?][
    - *Shallow:* one hidden layer
    - *Deep:* several hidden layers
    In a deep network, use many neurons in the first layer, so that little information is lost.
  ],
  tile[Prepare the inputs][
    Activation functions react most around 0. \
    *Example:* age 30, with min 20, max 60, $mu = 40$, $sigma = 10$
    #table(columns: (auto, 1fr, auto), align: (left, center, right), inset: (x: 2pt, y: 4pt),
      [*To $[0, 1]$*], [$(x - min) \/ (max - min)$], [0.25],
      [*To $[-1, 1]$*], [$2 (x - min) \/ (max - min) - 1$], [−0.5],
      [*Centred*], [$(x - mu) \/ sigma$], [−1])
    Use $mu$ and $sigma$ of the *training* set for all the data.
  ],
  tile(span: 2)[How many parameters?][
    #grid(columns: (1.1fr, 1fr), gutter: 14pt, align: horizon,
      [With $p$ inputs, one hidden layer of $q$ neurons and one output:
      $ underbrace(q (p + 1), "hidden layer") + underbrace((q + 1), "output") $],
      [Each neuron has one weight per input, *plus one constant*. \
      *Example:* $p = 3$, $q = 8$: \ $8 dot (3 + 1) + (8 + 1) = 41$ parameters])
  ],
)

#let act(title, f, formula, note, ymin, ymax, yt, exact: none) = align(center, {
  text(10pt, weight: "bold", title)
  block(above: 4pt, below: 3pt, graph(118pt, 50pt, 4, ymax, xmin: -4, ymin: ymin, left: 22pt,
    xticks: ((-4, [−4]), (0, [0]), (4, [4])), yticks: yt, at => {
      guide(at, (0, ymin), (0, ymax))
      if ymin < 0 { guide(at, (-4, 0), (4, 0)) }
      if exact != none { path-line(at, exact, 1.3pt + teal) } else {
        smooth(at, range(0, 33).map(i => { let x = -4 + i / 4; (x, f(x)) }), 1.3pt + teal)
      }
    }))
  text(9.5pt, formula)
  linebreak()
  text(9pt, note)
})

#topic([2. Activation functions], color: teal,
  tile(span: 2)[How they behave][
    #grid(columns: (1fr, 1fr, 1fr), row-gutter: 9pt, column-gutter: 4pt,
      act([Sigmoid], x => 1 / (1 + calc.exp(-x)), $1 \/ (1 + e^(-x))$, [from 0 to 1, like a probability], 0, 1.1, ((0, [0]), (1, [1]))),
      act([tanh], x => calc.tanh(x), $(e^x - e^(-x)) \/ (e^x + e^(-x))$, [from −1 to 1, centred on 0], -1.1, 1.1, ((-1, [−1]), (0, [0]), (1, [1]))),
      act([Step], none, $1 "if" x > 0, "else" 0$, [on or off, like a split in a tree], 0, 1.1, ((0, [0]), (1, [1])), exact: ((-4, 0), (0, 0), (0, 1), (4, 1))),
      act([ReLU], none, $max(x, 0)$, [0 if negative, else unchanged], 0, 4.2, ((0, [0]), (4, [4])), exact: ((-4, 0), (0, 0), (4, 4))),
      act([Softplus], x => calc.ln(1 + calc.exp(x)), $ln(1 + e^x)$, [smooth version of ReLU], 0, 4.2, ((0, [0]), (4, [4]))),
      act([ELU], none, $e^x - 1 "if" x < 0, "else" x$, [like ReLU, but down to −1], -1.2, 4.2, ((-1, [−1]), (0, [0]), (4, [4])),
        exact: range(0, 17).map(i => (-4 + i / 4, calc.exp(-4 + i / 4) - 1)) + ((4, 4),)))
    Smooth functions are easier to train, because training uses their derivative.
  ],
  tile(span: 2)[Which activation in the output neuron, and which loss?][
    #table(columns: (1.1fr, 1.5fr, 1.7fr), align: left,
      [*Target $y$*], [*Output activation*], [*Loss*], rule,
      [Number], [Identity: $phi(x) = x$], [Squared error],
      [Yes / No], [Sigmoid: between 0 and 1], [Bernoulli deviance],
      [Number of claims], [Exponential: $e^x > 0$], [Poisson deviance: $2 (y ln(y \/ hat(y)) - y + hat(y))$])
  ],
)

#topic([3. Training the network], color: plum,
  tile[Before training][
    + *Prepare* the data: missing values, dummy variables, centred inputs.
    + *Choose* the activation functions.
    + *Initialise* the weights, e.g. at random.
    + *Set* the learning rate $lambda$, e.g. 0.01 or 0.001.
  ],
  tile[Backpropagation][
    + *Forward:* compute the prediction $hat(y)$.
    + *Error:* compare $hat(y)$ with $y$.
    + *Backward:* find how much each weight adds to the error (its *gradient*), from output to input.
    + *Update* each weight:
    $ beta_"new" = beta_"old" - lambda dot (partial L) / (partial beta) $
    5. *Repeat* until a stopping rule is met.
  ],
  tile[Gradient of a weight: chain rule][
    $ (partial L) / (partial beta) = underbrace((partial L) / (partial hat(y)), "loss") dot underbrace((partial hat(y)) / (partial z), "activation" phi'(z)) dot underbrace((partial z) / (partial beta), "input of the weight") $
    $z$ is the weighted sum in the neuron, $hat(y) = phi(z)$.
  ],
  tile[Loss functions $L$][
    - *Numeric $y$:* squared error $sum_i (y_i - hat(y)_i)^2$
    - *Yes / No:* deviance, with $y_i in {0, 1}$
    $ -2 sum_i (y_i ln hat(y)_i + (1 - y_i) ln(1 - hat(y)_i)) $
  ],
  tile[Epochs and batch size][
    - *Batch size:* number of observations used for one update of the weights
    - *Epoch:* one pass through all the training data
    *Example:* 800 observations, batch size 16, 10 epochs: $800 \/ 16 = 50$ updates per epoch, 500 in total.
  ],
  tile[Three datasets][
    - *Training* (e.g. 70%): fit the weights
    - *Validation* (15%): choose the model, e.g. the number of neurons
    - *Test* (15%): one final check, never used to choose
  ],
  tile(span: 2)[Learning rate: the size of the steps][
    #let gd(title, note, pts, c) = align(center, {
      text(10pt, weight: "bold", title)
      block(above: 4pt, below: 3pt, graph(125pt, 56pt, 3.2, 9.5, xmin: -3.2, xlabel: [weight $beta$], ylabel: [loss], at => {
        smooth(at, range(0, 25).map(i => { let x = -3 + i / 4; (x, x * x) }), 1pt + luma(120))
        let q = pts.map(x => (x, x * x))
        path-line(at, q, 0.9pt + c)
        dots(at, q, r: 2pt, fill: c)
      }))
      text(9.5pt, note)
    })
    #grid(columns: (1fr, 1fr, 1fr),
      gd([Too low], [many small steps, slow], (-2.8, -2.55, -2.32, -2.11, -1.92, -1.75), cin),
      gd([Good], [reaches the minimum], (-2.8, -1.4, -0.7, -0.35, -0.1), cout),
      gd([Too high], [overshoots, the loss can rise], (-1.6, 1.95, -2.35, 2.85), cerr))
  ],
)

#topic([4. Backpropagation example], color: orange, columns: (1fr, 1.25fr),
  tile[Network and data][
    #align(center, net(190pt, 74pt, (([1], [2]), ([3.05], [0.31]), ([3.40],)), (cin, chid, cout), r: 11pt,
      edge-labels: ((0, 0, 0, [1], 0.5), (0, 0, 1, [1], 0.27), (0, 1, 0, [1], 0.27), (0, 1, 1, [−1], 0.5), (1, 0, 0, text(cerr, weight: "bold")[1], 0.5), (1, 1, 0, [1], 0.5))))
    $x_1 = 1$, $x_2 = 2$, true value $y = 2$ \
    Activation: softplus $phi$, no constants \
    We update the #key(cerr)[pink] weight.
  ],
  tile[Step by step][
    + *Forward:* \
      $h_1 = phi(1 dot 1 + 1 dot 2) = phi(3) = 3.05$ \
      $h_2 = phi(1 dot 1 - 1 dot 2) = phi(-1) = 0.31$ \
      $z = 1 dot 3.05 + 1 dot 0.31 = 3.36$, $hat(y) = phi(z) = 3.40$
    + *Error:* $(y - hat(y))^2 = (2 - 3.40)^2 approx 1.95$
    + *Backward:* $underbrace(-2 (2 - 3.396), "loss") dot underbrace(0.967, phi'(3.36)) dot underbrace(3.049, h_1) = 8.2$
  ],
  tile[Update][
    The 8 data points have different gradients. Take their mean: 11.2. With $lambda = 0.001$:
    $ beta_"new" = underbrace(1, beta_"old") - underbrace(0.001, lambda) dot underbrace(11.2, "mean gradient") = 0.989 $
    All weights are updated in the same way.
  ],
  tile[What happens after more steps][
    #table(columns: (1fr, auto, auto), align: (left, center, center),
      [], [*Loss $L$ (8 points)*], [*$hat(y)$ for our point*], rule,
      [Start], [90.5], [3.4],
      [After 1 step], [86.8], [3.3],
      [After 1000 steps], [33.0], [4.3],
      [After many more steps], [1.1], [1.9])
    The total loss falls, even if one point can get worse for a while. True value: 2.
  ],
)

#topic([5. Neural network in R], color: blue, columns: (1.12fr, 1fr),
  tile[Code (exam 2022)][
```r
model <- neuralnet(Y ~ ., data = Q,
  hidden = c(3, 4),
  act.fct = "logistic",
  linear.output = TRUE,
  threshold = 0.5,
  stepmax = 1000)
pred <- predict(model, R)
table(R$Y == "-1", pred[, 1] > 0.5)
```
  ],
  tile[Settings to know][
    - `Q`: training set, `R`: validation set
    - `hidden`: neurons in each hidden layer
    - `act.fct`: activation function, here sigmoid
    - `linear.output`: no activation in the output
    - `threshold`: stop if all gradients are below it
    - `stepmax`: maximum number of steps
  ],
  tile[From the code to the network][
    #align(center)[
      #net(225pt, 96pt, (([$X_1$], [$X_2$], [$X_3$]), ([], [], []), ([], [], [], []), ([], [])), (cin, chid, chid, cout), out: ([1], [−1]))
      #v(-4pt)
      #box(width: 228pt, text(9pt)[#key(cin)[3 inputs] #h(1fr) #key(chid)[3 neurons] #h(1fr) #key(chid)[4 neurons] #h(1fr) #key(cout)[2 outputs]])
    ]
  ],
  tile[How to count the neurons][
    - #key(cin)[Input:] one per feature, here $X_1, X_2, X_3$
    - #key(chid)[Hidden:] read `hidden` from left to right. `c(3, 4)` = two layers, 3 then 4 neurons. `hidden = 4` = one layer with 4 neurons.
    - #key(cout)[Output:] one per class (here −1 and 1), or a single one if $Y$ is numeric
    *Total:* $#text(cin)[3] + #text(chid)[3] + #text(chid)[4] + #text(cout)[2] = 12$ neurons
  ],
  tile[Result][
    #align(center, table(columns: 3, align: center, stroke: 0.4pt + luma(150),
      [], [*Pred. 1*], [*Pred. −1*],
      [*True 1*], [525], [238],
      [*True −1*], [55], [1182]))
    Error $= (238 + 55) \/ 2000 = 14.65%$
  ],
  tile[How to reduce the error][
    - *Bigger network:* more layers or neurons, e.g. `hidden = c(5, 5, 5)`
    - *Train longer:* higher `stepmax`
    - *Stop later:* lower `threshold`, e.g. 0.1
    Check on the validation set: risk of overfitting.
  ],
)

#topic([6. Theory and links to other models], color: teal,
  tile(span: 2)[Universal approximation theorem][
    A network with *one hidden layer* and enough neurons can approximate *any continuous function*.
    #let sg(z) = 1 / (1 + calc.exp(-z))
    #let bump(x, l, r, a) = sg(a * (x - l)) - sg(a * (x - r))
    #let target(x) = 0.65 + 0.25 * calc.sin(0.8rad * x) + 0.12 * calc.cos(1.8rad * x)
    #let approx(n) = {
      let edges = range(n + 1).map(i => -1 + 12 * i / n)
      range(0, 161).map(k => {
        let x = k / 16
        (x, range(n).map(i => bump(x, edges.at(i), edges.at(i + 1), 12) * target((edges.at(i) + edges.at(i + 1)) / 2)).sum())
      })
    }
    #let panel(title, g, note) = align(center, {
      text(10pt, weight: "bold", title)
      block(above: 4pt, below: 3pt, g)
      text(9.5pt, note)
    })
    #let fit(n) = graph(132pt, 62pt, 10, 1.15, left: 20pt, xticks: ((0, [0]), (5, [5]), (10, [10])), yticks: ((0, [0]), (1, [1])), at => {
      path-line(at, range(0, 81).map(k => (k / 8, target(k / 8))), 1.6pt + chid)
      path-line(at, approx(n), 1.1pt + cin)
    })
    #grid(columns: (1fr, 1fr, 1fr), gutter: 4pt,
      panel([One bump = 2 neurons], graph(132pt, 62pt, 4, 1.15, xmin: -2, left: 20pt,
        xticks: ((-2, [−2]), (0, [0]), (2, [2]), (4, [4])), yticks: ((0, [0]), (1, [1])), at => {
          let xs = range(0, 97).map(k => -2 + k / 16)
          let dash(c) = (paint: c, thickness: 0.9pt, dash: "dashed")
          smooth(at, xs.map(x => (x, sg(5 * x))), dash(cin))
          smooth(at, xs.map(x => (x, sg(5 * (x - 2)))), dash(chid))
          smooth(at, xs.map(x => (x, bump(x, 0, 2, 5))), 1.6pt + cout)
        }), [#text(cin)[sigmoid 1] − #text(chid)[sigmoid 2] = #text(cout)[bump]]),
      panel([6 bumps = 12 neurons], fit(6), [rough fit of the #text(chid)[target]]),
      panel([15 bumps = 30 neurons], fit(15), [the #text(cin)[network] follows the #text(chid)[target]]))
    *More bumps:* better fit. *Higher slope* (weight in the sigmoids): steeper sides, close to a rectangle.
  ],
  tile(span: 2)[Other models as neural networks][
    - *GLM:* no hidden layer, the activation is the inverse link $g^(-1)$ (e.g. sigmoid = logistic regression)
    - *Linear regression:* all activations are $phi(x) = x$, even in a deep network
    - *Classification tree:* step functions. Each neuron of the first layer is one split.
  ],
  tile[Advantages][
    #pro Very flexible, many non-linear relations \
    #pro Simpler models are special cases \
    #pro Good for large datasets (images, language)
  ],
  tile[Disadvantages][
    #con Many parameters: overfits easily \
    #con Black box, hard to interpret \
    #con Slow, and training may not converge
  ],
)
