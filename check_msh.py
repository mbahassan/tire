"""Readiness checks for a gmsh msh2 ASCII hex/quad mesh (e.g. from tire.geo).

Usage:
    gmsh tire.geo -3 -format msh2 -o tire.msh
    python3 check_msh.py tire.msh

Reports element types per physical group, duplicate/unused nodes, the
coordinate range, hexes with non-positive corner Jacobians, and whether every
boundary face of the volume mesh is in exactly one physical surface group.
For 27-node hexes only the 8 corner nodes are checked.
"""
import sys, math, collections

path = sys.argv[1]
names, nodes, elems = {}, {}, []
with open(path) as f:
    lines = iter(f.read().split("\n"))
    for line in lines:
        if line == "$PhysicalNames":
            for _ in range(int(next(lines))):
                d, t, n = next(lines).split(maxsplit=2)
                names[(int(d), int(t))] = n.strip('"')
        elif line == "$Nodes":
            for _ in range(int(next(lines))):
                a = next(lines).split()
                nodes[int(a[0])] = tuple(map(float, a[1:4]))
        elif line == "$Elements":
            for _ in range(int(next(lines))):
                a = list(map(int, next(lines).split()))
                ntag = a[2]
                elems.append((a[1], a[3], a[3 + ntag:]))

TYPE = {3: "quad4", 5: "hex8", 10: "quad9", 12: "hex27", 15: "point", 1: "line2", 8: "line3"}
DIM = {3: 2, 5: 3, 10: 2, 12: 3}
print(f"nodes: {len(nodes)}  elements: {len(elems)}")
cnt = collections.Counter((TYPE.get(t, t), names.get((DIM.get(t, -1), p), p)) for t, p, _ in elems)
for (t, n), c in sorted(cnt.items(), key=str):
    print(f"  {t:6s} {n:12s} {c}")
bad = [t for t, _, _ in elems if t not in (3, 5, 10, 12)]
print("non hex/quad elements:", len(bad))

# duplicate nodes (rounded to 1e-6 relative to size)
size = max(math.hypot(x, y) for x, y, z in nodes.values())
tol = size * 1e-7
keys = collections.Counter(tuple(round(c / tol) for c in xyz) for xyz in nodes.values())
print("duplicate node positions:", sum(c - 1 for c in keys.values() if c > 1))
used = {n for _, _, ns in elems for n in ns}
print("unused nodes:", len(set(nodes) - used))
print(f"max radius: {size:.6g}  z range: {min(z for *_, z in nodes.values()):.6g} .. {max(z for *_, z in nodes.values()):.6g}")

# corner Jacobians of hexes (gmsh corner ordering: 0-3 bottom, 4-7 top)
def sub(a, b): return (a[0]-b[0], a[1]-b[1], a[2]-b[2])
def det(u, v, w):
    return (u[0]*(v[1]*w[2]-v[2]*w[1]) - u[1]*(v[0]*w[2]-v[2]*w[0]) + u[2]*(v[0]*w[1]-v[1]*w[0]))
nbr = {0: (1, 3, 4), 1: (2, 0, 5), 2: (3, 1, 6), 3: (0, 2, 7),
       4: (7, 5, 0), 5: (4, 6, 1), 6: (5, 7, 2), 7: (6, 4, 3)}
neg, minratio = 0, 1e9
hexes = [ns for t, _, ns in elems if t in (5, 12)]
for ns in hexes:
    P = [nodes[n] for n in ns[:8]]
    js = [det(sub(P[a], P[i]), sub(P[b], P[i]), sub(P[c], P[i])) for i, (a, b, c) in nbr.items()]
    if min(js) <= 0: neg += 1
    else: minratio = min(minratio, min(js) / max(js))
print(f"hexes with non-positive corner Jacobian: {neg}  (min corner-Jacobian ratio {minratio:.3f})")

# boundary faces of the volume mesh vs. physical surface quads
HF = [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]
fc = collections.Counter(frozenset(ns[i] for i in f) for ns in hexes for f in HF)
bfaces = {f for f, c in fc.items() if c == 1}
print("faces shared by >2 hexes:", sum(1 for c in fc.values() if c > 2))
quads = collections.Counter(frozenset(ns[:4]) for t, _, ns in elems if t in (3, 10))
qset = set(quads)
print(f"boundary faces: {len(bfaces)}  physical quads: {sum(quads.values())}")
print("  boundary faces missing from physical surfaces:", len(bfaces - qset))
print("  physical quads that are interior faces:", len(qset - bfaces))
print("  quads listed in more than one group:", sum(1 for c in quads.values() if c > 1))
