"""Generate deterministic tests with exact rational Gauss-Jordan elimination."""
from fractions import Fraction as F
from pathlib import Path


def solve(n, edges):
    # The first point is fixed at 17 m. Augment [normal | rhs | identity].
    size = n - 1
    rows = [[F(0)] * (size * 2 + 1) for _ in range(size)]
    for i in range(size):
        rows[i][size + 1 + i] = F(1)
    for a, b, h, sigma in edges:
        row = [F((p == b) - (p == a)) for p in range(1, n)]
        observed = F(h) - 17 * ((b == 0) - (a == 0))
        for i, c in enumerate(row):
            for j, v in enumerate(row + [observed]):
                rows[i][j] += c * v / sigma**2
    for i in range(size):
        pivot = rows[i][i]
        rows[i] = [v / pivot for v in rows[i]]
        for k in range(size):
            if k != i:
                multiplier = rows[k][i]
                rows[k] = [u - multiplier * v for u, v in zip(rows[k], rows[i])]
    return [r[size:] for r in rows]


def generate():
    count = 0
    tests = []
    for case in range(24):
        n = 3 + case % 6
        pairs = [(i - 1, i) for i in range(1, n)]
        pairs += [(0, n - 1), (1, n - 1), (0, 1)]
        edges = []
        for j, (a, b) in enumerate(pairs):
            if (j + case) % 3 == 0:
                a, b = b, a
            edges.append((a, b, (j * 7 + case * 3) % 19 - 9, 1 + (case + 3*j) % 5))
        lines = [f'test "rational network {case}" {{',
                 f'let q=Network::new({n}, [mark(0,17.0)], [']
        for a, b, h, s in edges:
            lines.append(f'leg({a},{b},{h}.0,s={s}.0),')
        lines.append(']).adjust().precision()')
        for i, row in enumerate(solve(n, edges), 1):
            lines.append(f'near(q.elevation({i}).value,{float(row[0]):.13f})')
            for j, cov in enumerate(row[1:], 1):
                lines.append(f'near(q.covariance({i},{j}),{float(cov):.13f})')
            count += len(row)
        tests.append('\n'.join(lines + ['}']))
    target = Path(__file__).resolve().parents[1] / 'oracle_wbtest.mbt'
    target.write_bytes(('\n\n'.join(tests) + '\n').encode())
    print(len(tests), 'networks,', count, 'rational comparisons')


if __name__ == '__main__':
    generate()
