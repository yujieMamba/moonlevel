///|
test "conditional route precision survives a dominant prefix and reversal" {
  let expected = 0.000001 / (1.0 + 1.0e-16).sqrt()
  for sigmas in [(100.0, 0.000001), (0.000001, 100.0)] {
    let route = balance_route(
      [leg(0, 1, 1.0, s=sigmas.0), leg(1, 2, 2.0, s=sigmas.1)],
      0.0,
      3.0,
    )
    let sigma = route[1].elevation.sigma
    assert_true(
      (sigma / expected - 1.0).abs() < 1.0e-12,
      msg="route sigma = \{sigma}",
    )
    assert_eq(route[2].elevation.sigma, 0.0)
  }
}

///|
test "a precise extra observation leaves positive uncertainty in either direction" {
  let fit = Network::new(2, [mark(0, 10.0)], [leg(0, 1, 5.0, s=100.0)])
    .adjust()
    .precision()
  let choices = fit.forecast(1, [
    { start: 0, end: 1, sigma: 0.000001, },
    { start: 1, end: 0, sigma: 0.000001, },
  ])
  let expected = 1.0 / (1.0e12 + 0.0001).sqrt()
  for choice in choices {
    let sigma = choice.target_sigma
    assert_true(
      (sigma / expected - 1.0).abs() < 1.0e-12,
      msg="forecast sigma = \{sigma}",
    )
  }
}

///|
test "two high precision epochs cannot silently predict the midpoint at an endpoint" {
  let observations : Array[Epoch] = [
    { time: 1.0e12 - 0.0001220703125, height: { value: 10.0, sigma: 0.001, }, },
    { time: 1.0e12, height: { value: 12.0, sigma: 0.001, }, },
  ]
  let fit = Some(estimate_trend(observations)) catch {
    Numeric(_) => None
    other => raise other
  }
  if fit is Some(line) {
    let end = line.predict(1.0e12)
    assert_true(
      (end.value - 12.0).abs() < 1.0e-10,
      msg="predicted = \{end.value}",
    )
    near(end.sigma, 0.001)
  }
  let shifted = estimate_trend([
    { time: 0.0, height: observations[0].height, },
    { time: 0.0001220703125, height: observations[1].height, },
  ])
  near(shifted.predict(0.0001220703125).value, 12.0)
}

///|
test "high contrast chains retain a positive interior variance and forecast" {
  let legs = [
    leg(0, 1, 0.0, s=100.0),
    leg(1, 2, 0.0, s=100.0),
    leg(2, 3, 0.0, s=0.000001),
  ]
  let route = balance_route(legs, 0.0, 0.0)
  assert_true((route[2].elevation.sigma / 0.000001 - 1.0).abs() < 1.0e-12)
  let survey = parse_survey("M,A,0\nD,A,B,0,100000\nD,B,C,0,100000")
  let fit = survey.network().adjust().precision()
  let choice : Proposal = { start: 0, end: 2, sigma: 0.000001, }
  let result = fit.forecast(2, [choice])[0]
  assert_true((result.target_sigma / 0.000001 - 1.0).abs() < 1.0e-12)
  near(fit.forecast(1, [choice])[0].target_sigma, 5000.0.sqrt())
  assert_eq(fit.forecast(0, [choice])[0].target_sigma, 0.0)
}

///|
test "maximum observation count, overflow rejection and independent snapshots" {
  let observations = Array::make(8192, leg(0, 1, 0.25, s=0.002))
  let net = Network::new(2, [mark(0, 32.0)], observations)
  observations.push(leg(0, 1, 0.0))
  let overflow = try {
    ignore(Network::new(2, [mark(0, 32.0)], observations))
    false
  } catch {
    TooLarge(_) => true
    other => raise other
  }
  assert_true(overflow)
  let snapshot = net.observations()
  snapshot[0] = leg(1, 0, 15.0)
  let fit = net.adjust()
  assert_eq(fit.degrees(), 8191)
  near(fit.height(1), 32.25)
  near(fit.precision().elevation(1).sigma, 0.002 / 8192.0.sqrt())
}

///|
test "survey rejects malformed station data and preserves subsequent reports" {
  for
    row in [
      "D,A,测点,1,1", "D,A,B,1", "D,A,B,0.000000000000001,1", "D,A,B,1,0.0009",
      "D,A,B,1,100001",
    ] {
    let bad = try {
      ignore(parse_survey("M,A,1\n" + row))
      false
    } catch {
      Invalid(_) => true
      other => raise other
    }
    assert_true(bad)
  }
  let book = parse_survey("M,A,1\nD,A,B,2,1\nD,A,B,2.01,1")
  let names = book.stations()
  names[1] = "unknown"
  let rejected = try {
    ignore(book.report(0.0))
    false
  } catch {
    Invalid(_) => true
    other => raise other
  }
  assert_true(rejected)
  assert_true(book.report(3.0).residuals.contains(",true\n"))
  assert_true(book.report(10.0).heights.contains("B,false,"))
  assert_false(book.report(10.0).residuals.contains(",true\n"))
}

///|
test "Huber tuning changes the bounded score equation without touching observations" {
  let net = Network::new(2, [mark(0, 0.0)], [
    leg(0, 1, 0.0),
    leg(0, 1, 0.0),
    leg(0, 1, 0.0),
    leg(0, 1, 20.0),
  ])
  for threshold in [0.75, 3.0] {
    let fit = net.robust(k=threshold)
    assert_true(fit.converged)
    near(fit.solution.height(1), threshold / 3.0)
  }
  let bad = try {
    ignore(net.robust(k=0.0))
    false
  } catch {
    Invalid(_) => true
    other => raise other
  }
  assert_true(bad)
  near(net.adjust().height(1), 5.0)
}
