///|
pub(all) struct CriticalLine {
  index : Int32
  isolated : Array[Int32]
}

///|
/// Connect all controls to a virtual root. A bridge of this augmented graph
/// isolates stations precisely when its deletion removes every datum path.
priv struct BridgeScan {
  graph : Array[Array[Link]]
  order : Array[Int32]
  low : Array[Int32]
  preorder : Array[Int32]
  critical : Array[CriticalLine]
  real_edges : Int32
}

///|
fn BridgeScan::visit(self : BridgeScan, p : Int32, incoming : Int32) -> Unit {
  let start = self.preorder.length()
  self.order[p] = start
  self.low[p] = start
  self.preorder.push(p)
  for link in self.graph[p] {
    if link.index == incoming {
      continue
    }
    let child = link.other
    if self.order[child] < 0 {
      let offset = self.preorder.length()
      self.visit(child, link.index)
      self.low[p] = self.low[p].min(self.low[child])
      if self.low[child] > start && link.index < self.real_edges {
        let isolated = []
        for k in offset..<self.preorder.length() {
          isolated.push(self.preorder[k])
        }
        self.critical.push({ index: link.index, isolated, })
      }
    } else {
      self.low[p] = self.low[p].min(self.order[child])
    }
  }
}

///|
pub fn Network::critical_lines(
  self : Network,
) -> Array[CriticalLine] raise LevelError {
  self.check_datum()
  let graph = self.adjacency()
  let root = self.count
  graph.push([])
  for p, c in self.control {
    if c is Some(_) {
      let index = self.edges.length() + p
      graph[root].push({ other: p, index, })
      graph[p].push({ other: root, index, })
    }
  }
  let state : BridgeScan = {
    graph,
    order: Array::make(root + 1, -1),
    low: Array::make(root + 1, -1),
    preorder: [],
    critical: [],
    real_edges: self.edges.length(),
  }
  state.visit(root, -1)
  state.critical
}
