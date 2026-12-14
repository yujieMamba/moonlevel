///|
pub(all) struct Component {
  points : Array[Int32]
  controls : Array[Int32]
  observations : Int32
  cycles : Int32
}

///|
priv struct Link {
  other : Int32
  index : Int32
}

///|
fn Network::adjacency(self : Network) -> Array[Array[Link]] {
  let graph : Array[Array[Link]] = Array::makei(self.count, _ => [])
  for i, e in self.edges {
    graph[e.start].push({ other: e.end, index: i, })
    graph[e.end].push({ other: e.start, index: i, })
  }
  graph
}

///|
pub fn Network::components(self : Network) -> Array[Component] {
  let graph = self.adjacency()
  let seen = Array::make(self.count, false)
  let groups = []
  for root in 0..<self.count {
    if seen[root] {
      continue
    }
    let points = [root]
    let controls = []
    seen[root] = true
    let mut total = 0
    let mut i = 0
    while i < points.length() {
      let p = points[i]
      if self.control[p] is Some(_) {
        controls.push(p)
      }
      total += graph[p].length()
      for link in graph[p] {
        if !seen[link.other] {
          points.push(link.other)
          seen[link.other] = true
        }
      }
      i += 1
    }
    groups.push(Component::{
      points,
      controls,
      observations: total / 2,
      cycles: total / 2 - points.length() + 1,
    })
  }
  groups
}

///|
pub fn Network::check_datum(self : Network) -> Unit raise LevelError {
  for c in self.components() {
    guard !c.controls.is_empty() else { raise Unanchored(c.points[0]) }
  }
}
