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
