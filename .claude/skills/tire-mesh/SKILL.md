I can't create files from here, but this draft is ready to save as `/home/iqraa/CAD/gmsh/tire/.claude/skills/tire-mesh/SKILL.md`. It only uses facts we've already established in this conversation.

```markdown
---
name: tire-mesh
description: Work on tire.geo, the parametric all-hex/all-quad gmsh tire mesh (205/55R16-like, no rim) that is meshed for oomph-lib finite-element analysis of a rotating, vertically loaded tire. Use when editing geometry or mesh parameters, scaling, meshing, checking mesh quality, or exporting for oomph-lib.
---

# Tire mesh (tire.geo)

## Facts (don't re-derive these)
- One source file: `tire.geo`, about 470 lines, gmsh built-in kernel (.geo), units mm.
- gmsh 4.15.0 CLI: `/home/iqraa/3rdParty/Gmsh/gmsh-4.15.0/bin/gmsh`.
  There is NO Python API (`import gmsh` fails). Use the CLI only.
- `.gitignore` ignores `*.vtk *.msh *.py`, so generated meshes and any Python
  scripts are not committed. `tire.geo` is tracked.
- Target solver: oomph-lib (3D hex elements, large deformation, rotation +
  vertical load). Rim is omitted; the bead seat is the support boundary.

## File map (read only the section you need, using offset/limit)
| Lines   | Section |
|---------|---------|
| 12-57   | Parameters: radii, thicknesses, z_gbot/z_top stations, N_pitch, mesh counts |
| 62-70   | `CalcRadii` function (crown profile) |
| 80-232  | 2D cross-section at theta=0: beads, sidewalls, 9 crown bands, 5 ribs |
| 240-267 | Pitch pattern: seg_frac, seg_layers, b_on/t_on sipe/groove flags |
| 274-324 | `ReconstructBase` / `ReconstructTop` macros |
| 338-458 | 360-degree extrusion loop (N_pitch x 9 sub-steps) |
| 463-471 | Physical groups |

## Conventions
- Every quad surface: Curve Loop = {bot, right, -top, -left}.
  Extrude output: [0]=front, [1]=volume, [2]=bot, [3]=right, [4]=top, [5]=left.
- Each pitch's seg_frac must sum to 1.0.
- Transfinite counts on opposite edges must match. Changing n_crown_z[i] also
  changes rib_n for the even bands.
- Physical groups: TreadOuter, Grooves, Sipes, Sidewalls, BeadSeat,
  InnerCavity (surfaces); Carcass, Tread (volumes).

## Commands
- Quick check without writing files:
  `gmsh tire.geo -3 -nt 4 -o /dev/null -format msh2 2>&1 | grep -E "Warning|Error|elements|nodes" | tail -30`
- Fast iteration: `-setnumber N_pitch 4` (if the parameter is exposed via DefineConstant).
- Filter the log. Never print the full gmsh log; it is thousands of lines.

## Token rules
- Don't read all of tire.geo. Use the file map above.
- Make small changes with Edit, never rewrite the whole file.
- Mesh with a reduced N_pitch first, and do a full 30-pitch run only for final checks.
```

**What to add to make it more useful:**

1. **The oomph-lib side.** Which reader or format you use (msh2 converted to a custom mesh class?), the element type (8-node `QElement<3,2>` or 27-node `QElement<3,3>`; for nearly incompressible rubber this choice determines whether you need `Mesh.ElementOrder 2`), and how the physical group IDs map to boundary numbers in your driver.
2. **The scale-factor convention, once it exists.** For example, `scale` exposed via `DefineConstant` plus `Mesh.ScalingFactor`, and the command line to set it.
3. **Known pitfalls, as you discover them.** The most likely is the 360° seam: whether the last extruded surface merges with the theta=0 surface or leaves duplicate nodes, which oomph-lib would treat as a cut. The meshing check that's currently running should settle that.
4. **A check script**, for example `scripts/check_mesh.sh` (gitignored if `.py`), that runs gmsh and greps for element counts, element types, and quality warnings. The skill can then just say "run X" instead of reasoning it out each time.
5. **Expected baseline numbers**: node and element counts and minimum quality at default parameters, so a regression is visible at a glance.
6. **A pointer to the oomph-lib driver code**, if it lives in another repo, with its path.

Fill in items 1–3 after the current mesh check finishes, because they depend on its result.
