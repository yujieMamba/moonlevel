///|
test "Huber IRLS limits a single discordant repeat" {
  let n = Network::new(2, [mark(0, 0.0)], [
    leg(0, 1, 0.0),
    leg(0, 1, 0.0),
    leg(0, 1, 0.0),
    leg(0, 1, 20.0),
  ])
  let r = n.robust()
  assert_true(r.converged)
  near(r.solution.height(1), 0.5)
  assert_true(r.weights[3] < 0.1)
  assert_false(n.robust(max_iterations=1).converged)
  assert_true(r.objective < huber_cost(n, n.adjust(), 1.5))
}

///|
test "slow motion along a tilted Huber plateau is not convergence" {
  let net = parse_survey("M,A,0\nD,A,B,0,1\nD,A,B,0.01,1.000003").network()
  let fit = net.robust()
  let optimum = 0.0015 / 1.000003
  assert_true(
    !fit.converged || (fit.solution.height(1) - optimum).abs() <= 1.0e-8,
  )
  let symmetric = parse_survey("M,A,0\nD,A,B,0,1\nD,A,B,0.01,1").network()
  assert_true(symmetric.robust().converged)
}

///|
test "a small but nonzero clipped force cannot certify a floating component" {
  for d in [1.0 / 33554432.0, 1.0 / 268435456.0] {
    let net = Network::new(2, [mark(0, 0.0)], [
      leg(0, 1, -10.0, s=1.0 - d),
      leg(0, 1, -10.0, s=1.0 + d),
      leg(0, 1, 10.0),
      leg(0, 1, 10.0),
    ])
    assert_false(net.robust().converged)
  }
}

///|
// The four clipped terms tilt the objective by 2*k*d²/(s*(1-d²)),
// but their individually rounded scores sum to zero. The fifth shot
// supplies the only curvature. Its variance amplifies even this tiny tilt.
test "a weak anchor cannot mask an unbalanced Huber score" {
  let s = 1.0 / 524288.0
  let d = 1.0 / 134217728.0
  for repeats in [1, 16, 1024] {
    let data = [leg(0, 1, 0.0, s=100.0)]
    for _ in 0..<repeats {
      data.push(leg(0, 1, -0.01, s=s * (1.0 - d)))
      data.push(leg(0, 1, -0.01, s=s * (1.0 + d)))
      data.push(leg(0, 1, 0.01, s~))
      data.push(leg(0, 1, 0.01, s~))
    }
    let fit = Network::new(2, [mark(0, 0.0)], data).robust()
    let optimum = -3.0 *
      d *
      d *
      10000.0 *
      repeats.to_double() /
      s /
      (1.0 - d * d)
    assert_true(
      !fit.converged || (fit.solution.height(1) - optimum).abs() <= 1.0e-8,
      msg="repeats=\{repeats}",
    )
  }
}

///|
test "symmetric clipping with a weak anchor can still converge" {
  let s = 1.0 / 524288.0
  let net = Network::new(2, [mark(0, 0.0)], [
    leg(0, 1, 0.0, s=100.0),
    leg(0, 1, -0.01, s~),
    leg(0, 1, 0.01, s~),
  ])
  let fit = net.robust()
  assert_true(fit.converged && fit.solution.height(1).abs() < 1.0e-8)
}

///|
test "a Newton step leaving the quadratic piece cannot certify a distant plateau" {
  for a in [1, 2] {
    let b = 3 - a
    let stem = leg(0, a, 100.0, s=100.0)
    let x = leg(a, b, 0.0015, s=0.001)
    let y = leg(a, b, -0.01, s=0.001)
    let z = leg(a, b, 0.018500057, s=0.001000001)
    let xr = leg(b, a, -0.0015, s=0.001)
    let yr = leg(b, a, 0.01, s=0.001)
    let zr = leg(b, a, -0.018500057, s=0.001000001)
    for
      shots in [[stem, x, y, y, z], [z, y, y, x, stem], [yr, zr, stem, xr, yr]] {
      let n = Network::new(3, [mark(0, 0.0)], shots)
      let f = n.robust()
      let gap = f.solution.precision().difference(a, b).value
      let exact = -0.01 + 0.0015 * (1.0 + 1.0 / 1.000001) / 2.0

      assert_true(!f.converged || (gap - exact).abs() <= 1.0e-8)
    }
  }
}
