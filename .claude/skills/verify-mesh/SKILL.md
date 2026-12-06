---
name: verify-mesh
description: Verify tire.geo after a change. Meshes it with a reduced pitch count (N_pitch 4) to a temporary msh2 file, filters the gmsh log for warnings and errors, runs check_msh.py, and reports pass/fail. Use before calling any tire.geo edit done, or when the user asks to check, validate or test the mesh.
---

# Verify the tire mesh

Takes about 7 s. Optional `$ARGUMENTS` are extra gmsh flags (e.g. `-setnumber elem_order 2`); `N_pitch` can be overridden there too (a later `-setnumber` wins).

1. Mesh to a temp file (never overwrite `tire.msh`), showing only problems:
   ```
   out=$(mktemp --suffix=.msh)
   gmsh tire.geo -3 -nt 4 -setnumber N_pitch 4 $ARGUMENTS -format msh2 -o "$out" 2>&1 | grep -E "Warning|Error" | head -30
   ```
   Any `Error` = FAIL; stop and report it with the tire.geo line if gmsh gives one.

2. Check the mesh (msh2 ASCII only; the script always exits 0, so judge the output):
   ```
   python3 check_msh.py "$out"; rm -f "$out"
   ```

3. PASS only if all of these hold:
   - `non hex/quad elements: 0`
   - `duplicate node positions: 0` and `unused nodes: 0`
   - `hexes with non-positive corner Jacobian: 0` (also report the min Jacobian ratio; the baseline is 0.770, flag anything below ~0.3)
   - `faces shared by >2 hexes: 0`
   - `boundary faces missing from physical surfaces: 0`, `physical quads that are interior faces: 0`, `quads listed in more than one group: 0`
   - All 8 physical groups present: Carcass, Tread (hex); BeadSeat, Grooves, InnerCavity, Sidewalls, Sipes, TreadOuter (quad).

4. Report PASS/FAIL in a few lines: node/element counts, min Jacobian ratio, and every failing line verbatim. Don't paste the whole output.
