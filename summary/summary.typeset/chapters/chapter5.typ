#import "../template.typ": *

#let c1 = rgb("#2b74c4")
#let c2 = rgb("#c06a12")
#let c3 = rgb("#23885a")
#let cerr = rgb("#cf4480")
#let key(c, x) = text(c, weight: "bold", x)
#let seg(at, a, b, c, w: 1pt) = place(line(start: at(a), end: at(b), stroke: w + c))
#let u = (0.43384, 0.90099)
#let data = ((-3.5, -6), (-2.5, -6), (-1.5, -4), (-0.5, 0), (0.5, 2), (1.5, 2), (2.5, 4), (3.5, 8))

#chapter(5)[Principal component analysis (PCA)]

#topic([1. The idea],
  tile[Goal][
    Replace many correlated variables by a *few new ones* that keep most of the information.
    - *Unsupervised:* there is no target $y$
    - *Component 1:* direction in which the data vary the most
    - *Component 2:* next best direction, at a right angle to the first, and so on
  ],
  tile[Picture][
    #align(center, graph(170pt, 92pt, 5, 3.2, xmin: -5, ymin: -3.2, xlabel: [$x_1$], ylabel: [$x_2$], at => {
      let cloud = ((-3.9, -1.9), (-3.3, -2.2), (-3.1, -1.1), (-2.5, -1.7), (-2.2, -0.6), (-1.7, -1.4), (-1.3, -0.2), (-0.9, -0.9), (-0.5, 0.3), (-0.1, -0.5), (0.3, 0.6), (0.6, -0.2), (1.0, 1.0), (1.4, 0.3), (1.8, 1.4), (2.2, 0.7), (2.6, 1.8), (3.0, 1.1), (3.5, 2.2), (3.9, 1.6))
      seg(at, (-4.6, -2.3), (4.6, 2.3), c1, w: 1.4pt)
      seg(at, (-0.75, 1.5), (0.75, -1.5), c2, w: 1.4pt)
      dots(at, cloud, r: 1.5pt)
      tag(at, (2.9, 3.1), key(c1)[comp. 1])
      tag(at, (-1.6, 2.4), key(c2)[comp. 2])
    }))
  ],
  tile(span: 2)[Two goals, same solution][
    Project a point $x$ on a direction $u$ of length 1. Its distance to the centre splits in two (Pythagoras):
    $ underbrace(norm(x)^2, "fixed") = underbrace((u^T x)^2, "kept: variance") + underbrace(norm(x - (u^T x) u)^2, "lost: reconstruction error") $
    The left side does not depend on $u$. So the direction with the *largest variance* is also the one with the *smallest error*.
  ],
)

#topic([2. Algorithm], color: teal,
  tile[Steps][
    + *Centre* the data: subtract the mean of each variable.
    + *Covariance* matrix: $Sigma = 1/n sum_i x_i x_i^T$
    + *Eigenvalues* of $Sigma$, sorted: $lambda_1 >= lambda_2 >= ... >= 0$
    + *Eigenvectors* $u_1, u_2, ...$ of length 1. They are the components.
    + *Project* the data on the first $k$ of them.
  ],
  tile[Projection and reconstruction][
    For one component $u$ (2D $->$ 1D $->$ 2D):
    - *Project:* $z = u^T x$, one number per point
    - *Reconstruct:* $hat(x) = z dot u$, back in 2D, on the line
    - *In one step:* $hat(x) = P x$ with $P = u u^T$
    - *Error:* $x - hat(x)$, at a right angle to the line
    With $k$ components: $hat(x) = sum_(j=1)^k z_j u_j$
  ],
)

#topic([3. Example by hand], color: orange,
  tile[Data and covariance][
    8 points, already centred:
    #{
      set text(9.5pt)
      table(columns: (auto,) + (1fr,) * 8, align: center, inset: (x: 1pt, y: 3pt),
        [*$x_1$*], [−3.5], [−2.5], [−1.5], [−0.5], [0.5], [1.5], [2.5], [3.5],
        [*$x_2$*], [−6], [−6], [−4], [0], [2], [2], [4], [8])
    }
    $ C = X^T X = mat(sum x_1^2, sum x_1 x_2; sum x_1 x_2, sum x_2^2) = mat(42, 84; 84, 176) $
    #text(9.5pt)[Dividing by $n$ would not change the directions.]
  ],
  tile[Eigenvalues][
    Solve $det(C - lambda I) = 0$:
    $ (42 - lambda)(176 - lambda) - 84^2 = 0 \
      lambda^2 - 218 lambda + 336 = 0 $
    $lambda_1 = 216.45$ and $lambda_2 = 1.55$

    Component 1 keeps $216.45 \/ 218 = 99.3%$ of the variance.
  ],
  tile[Eigenvector of $lambda_1$][
    First row of $(C - lambda_1 I) u = 0$, with $u = (a, b)$:
    $ (42 - 216.45) a + 84 b = 0 => b = 2.077 a $
    Take $(1, 2.077)$, divide by its length #box[$sqrt(1^2 + 2.077^2)$]:
    $ u_1 = vec(0.434, 0.901), quad u_2 = vec(0.901, -0.434) $
    Check: $u_1^T u_2 = 0$, right angle.
  ],
  tile[Projection of the points][
    #grid(columns: (auto, 1fr), gutter: 6pt,
      graph(80pt, 144pt, 5, 9, xmin: -5, ymin: -9, left: 20pt, xlabel: [$x_1$], ylabel: [$x_2$],
        xticks: ((-4, [−4]), (0, [0]), (4, [4])), yticks: ((-8, [−8]), (0, [0]), (8, [8])), at => {
        seg(at, (-4.3, -4.3 * 2.077), (4.3, 4.3 * 2.077), c1, w: 0.8pt)
        for p in data {
          let z = p.at(0) * u.at(0) + p.at(1) * u.at(1)
          let q = (z * u.at(0), z * u.at(1))
          dots(at, (q,), r: 1.4pt, fill: c1)
          dots(at, (p,), r: 1.4pt)
          seg(at, p, q, cerr, w: 1.3pt)
        }
      }),
      [Last point $x = (3.5, 8)$:
      - $z = 0.434 dot 3.5 + 0.901 dot 8$ \ $#h(8pt) = 8.73$
      - $hat(x) = 8.73 dot u_1 = (3.79, 7.86)$
      Black: data, #key(c1)[blue]: projected, #key(cerr)[pink]: error.

      Total squared error $= 1.55 = lambda_2$.])
  ],
)

#pagebreak(weak: true)

#topic([4. Application: Swiss interest rates], color: plum,
  tile[Problem][
    Yields of Swiss government bonds, 329 months, *13 maturities* (1 to 30 years). The 13 columns move almost together: correlation 0.99 between 1 and 2 years.

    Each column is *standardised* first (mean 0, variance 1), so that every maturity has the same weight.
  ],
  tile[Eigenvalues][
    #table(columns: (1.3fr, 1fr, 1fr, 1fr), align: center,
      [*Component*], [*$lambda$*], [*Share*], [*Total*], rule,
      text(c1)[1], [12.50], [96.2%], [96.2%],
      text(c2)[2], [0.44], [3.4%], [99.5%],
      text(c3)[3], [0.05], [0.4%], [99.9%])
    Share $= lambda \/ 13$, because the 13 variances of 1 add up to 13. *3 numbers instead of 13* describe each curve.
  ],
  tile[Weights of the 3 components][
    #align(center, graph(180pt, 96pt, 30, 0.6, ymin: -0.6, left: 28pt, xlabel: [maturity (years)], ylabel: [weight],
      xticks: ((1, [1]), (10, [10]), (20, [20]), (30, [30])), yticks: ((-0.5, [−0.5]), (0, [0]), (0.5, [0.5])), at => {
      let m = (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 15, 20, 30)
      guide(at, (0, 0), (30, 0))
      path-line(at, m.zip((0.261, 0.273, 0.278, 0.281, 0.282, 0.282, 0.282, 0.282, 0.281, 0.281, 0.277, 0.274, 0.270)), 1.3pt + c1)
      path-line(at, m.zip((0.547, 0.394, 0.272, 0.174, 0.092, 0.022, -0.037, -0.088, -0.131, -0.168, -0.290, -0.352, -0.412)), 1.3pt + c2)
      path-line(at, m.zip((0.503, 0.184, -0.050, -0.182, -0.244, -0.261, -0.250, -0.222, -0.183, -0.139, 0.091, 0.280, 0.546)), 1.3pt + c3)
      tag(at, (12.5, 0.4), key(c1)[1])
      tag(at, (24, -0.42), key(c2)[2])
      tag(at, (24, 0.53), key(c3)[3])
    }))
  ],
  tile[What the components mean][
    - #key(c1)[1, level:] almost constant weights. The whole curve moves up or down.
    - #key(c2)[2, slope:] weights fall with the maturity. Short and long rates move in opposite directions.
    - #key(c3)[3, curvature:] V shape. The middle moves against the two ends.
    The *sign* of a component is arbitrary: $u$ and $-u$ are the same direction.
  ],
)

#topic([5. PCA in Python], color: blue, columns: (1.2fr, 1fr),
  tile[Step by step (numpy)][
```python
X = df.drop(columns = "date")
X_norm = (X - X.mean()) / X.std()
cov = X_norm.cov()
values, vectors = np.linalg.eig(cov)
order = np.argsort(values)[::-1]
W = vectors[:, order[:3]]
PC = X_norm.dot(W)
X_hat = np.dot(PC, W.T)
```
  ],
  tile[What each line does][
    - `X_norm`: centre and standardise
    - `cov`: covariance matrix $Sigma$
    - `eig`: eigenvalues and eigenvectors
    - `argsort(...)[::-1]`: sort from large to small
    - `W`: the first 3 eigenvectors
    - `PC`: projection $z$ of each month
    - `X_hat`: reconstruction $hat(x)$, still standardised
  ],
  tile[Short version (sklearn)][
```python
pca = PCA(n_components = 3)
PC = pca.fit_transform(X_norm)
pca.components_   # the 3 eigenvectors
```
  ],
  tile[Back to interest rates][
    Undo the standardisation:
```python
X_hat * X.std().values + X.mean().values
```
  ],
)

#let scatter(title, pts) = align(center, {
  text(10pt, weight: "bold", title)
  block(above: 4pt, below: 3pt, graph(90pt, 90pt, 2.8, 2.8, xmin: -2.8, ymin: -2.8, at => {
    guide(at, (-2.8, 0), (2.8, 0))
    guide(at, (0, -2.8), (0, 2.8))
    dots(at, pts, r: 1.5pt, fill: teal)
  }))
})

#topic([6. Limits of PCA], color: teal,
  tile(span: 2)[Different data, same covariance matrix][
    #let r2 = calc.sqrt(2)
    #grid(columns: (1fr, 1fr, 1fr, 1.25fr), gutter: 4pt, align: horizon,
      scatter([Cross], range(-8, 9).map(i => (i * 0.3, 0)) + range(-8, 9).map(i => (0, i * 0.3))),
      scatter([Four groups], ((r2, 0), (-r2, 0), (0, r2), (0, -r2)).map(c => range(8).map(i => {
        let a = i * 45deg
        let k = if calc.rem(i, 2) == 0 { 0.13 } else { 0.24 }
        (c.at(0) + k * calc.cos(a), c.at(1) + k * calc.sin(a))
      })).flatten().chunks(2)),
      scatter([Ring], range(32).map(i => (r2 * calc.cos(i * 11.25deg), r2 * calc.sin(i * 11.25deg)))),
      [All three have (about)
      $ Sigma = mat(1, 0; 0, 1) $
      PCA only uses $Sigma$, so it sees *no difference* and no best direction.])
  ],
  tile[Limits][
    #con Only linear structure: groups and curves are missed \
    #con A component mixes all the variables, so it can be hard to interpret \
    #con Some information is lost
  ],
  tile[Advantages][
    #pro Fewer variables, faster models \
    #pro The new variables are uncorrelated \
    #pro Makes it possible to plot data in 2D
  ],
)
