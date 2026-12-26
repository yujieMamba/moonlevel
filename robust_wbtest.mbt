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
