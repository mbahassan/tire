# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Parametric all-hex gmsh tire mesh (`tire.geo`, units mm) for oomph-lib analysis. Details of the file layout and conventions live in the `tire-mesh` skill; load it before editing `tire.geo`.

- Use the gmsh 4.15 CLI (`gmsh` on PATH). The gmsh Python API is not installed; don't write `import gmsh` scripts.
- Export settings vary per run: ask which `-setnumber scale` (1 = mm, 0.001 = m), `-setnumber elem_order` (1 = hex8, 2 = hex27) and format the user wants before writing a final mesh.
- `check_msh.py` only parses **msh2 ASCII** (`-format msh2`). It always exits 0, so read its output.
- Done means: mesh with `-setnumber N_pitch 4`, then run `check_msh.py` on the result (`/verify-mesh` does both). Full 30-pitch builds are slow; only run them when asked.
- Never print the full gmsh log; filter for `Warning|Error`.
- `.gitignore` ignores `*.py`, `*.msh`, `*.vtk`: new scripts need `git add -f` if they should be tracked.
- Ask before committing.
