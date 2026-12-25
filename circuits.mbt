///|
pub(all) struct Circuit {
  steps : Array[Step]
  result : Closure
}

///|
/// Form one independent cycle for each non-tree edge in a breadth-first forest.
pub fn Network::circuits(self : Network) -> Array[Circuit] {
  let adj = self.adjacency()
  let parent = Array::make(self.count, -1)
  let via = Array::make(self.count, -1)
  let depth = Array::make(self.count, 0)
  let tree = Array::make(self.edges.length(), false)
  for root in 0..<self.count {
    if parent[root] >= 0 {
      continue
    }
    parent[root] = root
    let queue = [root]
    let mut head = 0
    while head < queue.length() {
      let here = queue[head]
      head += 1
      for link in adj[here] {
        let p = link.other
        if parent[p] < 0 {
          parent[p] = here
          via[p] = link.index
          tree[link.index] = true
          depth[p] = depth[here] + 1
          queue.push(p)
        }
      }
    }
  }
  let result = []
  for i, e in self.edges {
    if tree[i] {
      continue
    }
    let steps = [Step::{ index: i, reverse: false, }]
    let tail : Array[Step] = []
    let mut a = e.end
    let mut b = e.start
    while a != b {
      if depth[a] >= depth[b] {
        let index = via[a]
        steps.push({ index, reverse: self.edges[index].end == a, })
        a = parent[a]
      } else {
        let index = via[b]
        tail.push({ index, reverse: self.edges[index].start == b, })
        b = parent[b]
      }
    }
    for j = tail.length() - 1; j >= 0; j = j - 1 {
      steps.push(tail[j])
    }
    result.push(Circuit::{ steps, result: self.simple_closure(steps, e.start), })
  }
  result
}

///|
/// A tree path plus a chord contains no repeated edge. Its variance can be
/// accumulated directly without allocating a full edge vector per circuit.
fn Network::simple_closure(
  self : Network,
  steps : Array[Step],
  start : Int32,
) -> Closure {
  let rises = LevelSum::new()
  let variance = LevelSum::new()
  for step in steps {
    let e = self.edges[step.index]
    rises.add_reading(if step.reverse { -e.rise } else { e.rise })
    variance.add(e.sigma * e.sigma)
  }
  let sum = rises.value()
  let sigma = variance.value().sqrt()
  {
    start,
    end: start,
    observed: sum,
    expected: 0.0,
    misclosure: sum,
    sigma,
    standardized: sum / sigma,
  }
}
