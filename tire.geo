// ============================================================================
// Parametric 3D Tire Mesh (No Rim) - 100% Hexahedral & Quadrilateral Elements
// Features:
//   - Realistic 205/55R16-like tire profile (beads, curved sidewalls,
//     crowned carcass/belt, 5 tread ribs, 4 tapered circumferential grooves,
//     staggered sipes across all ribs, and lateral shoulder grooves)
//   - Rim is intentionally omitted (open inner bead seat)
//   - Structured Transfinite + Recombine + Extrude meshing guarantees
//     100% hexahedral 3D elements and 100% quadrilateral 2D elements
//
// Command-line parameters (gmsh -setnumber <name> <value>):
//   scale       Multiplier applied to all node coordinates on export
//               (geometry is built in mm; 0.001 -> metres). Default 1.0
//   elem_order  1 = 8-node hex / 4-node quad, 2 = 27-node hex / 9-node quad.
//               Default 1
//   N_pitch     Number of tread pitches around the circumference. Default 30
// Example:
//   gmsh tire.geo -3 -setnumber scale 0.001 -setnumber elem_order 2 \
//        -format msh2 -o tire.msh
// ============================================================================

DefineConstant[
  scale      = {1.0, Name "Parameters/Scale factor"},
  elem_order = {1,   Choices{1, 2}, Name "Parameters/Element order"},
  N_pitch    = {30,  Name "Parameters/Number of tread pitches"}
];

// --- Geometry Parameters (mm) ---
R_bead      = 203.0;   // Inner bead mounting radius (16" rim seat = 406 mm dia)
R_outer     = 316.0;   // Outer tread crown radius at centerline (z = 0)
c_crown     = 4.0;     // Crown parabolic drop from z=0 to shoulder edge

t_carcass   = 11.0;    // Crown carcass + belt + under-tread thickness
d_groove    = 8.5;     // Circumferential groove depth
d_sipe_base = 2.0;     // Remaining rubber under sipes (sipe depth = d_groove - d_sipe_base)

// Axial coordinates at groove-bottom radius (r_gbot) from left (-) to right (+)
// 5 ribs separated by 4 circumferential grooves:
//   Rib 0 (Left Shoulder):      [-84, -50]
//   Groove 0:                   [-50, -41]
//   Rib 1 (Left Intermediate):  [-41, -18]
//   Groove 1:                   [-18, -10]
//   Rib 2 (Center):             [-10, +10]
//   Groove 2:                   [+10, +18]
//   Rib 3 (Right Intermediate): [+18, +41]
//   Groove 3:                   [+41, +50]
//   Rib 4 (Right Shoulder):     [+50, +84]
z_gbot[] = {-84.0, -50.0, -41.0, -18.0, -10.0, 10.0, 18.0, 41.0, 50.0, 84.0};

// Slight draft taper for grooves and outer shoulder bevel at r_outer
// Positive shift moves edge inward toward rib center
z_top[]  = {-80.0, -50.8, -40.2, -18.8,  -9.2,  9.2, 18.8, 40.2, 50.8, 80.0};

// Crown inner-liner span [-78, +78] scaled proportionally from z_gbot
z_in_scale = 78.0 / 84.0;

// Tread pattern around circumference
dTheta  = 2.0 * Pi / N_pitch;  // Angular span of one pitch

// --- Mesh Density Parameters ---
n_thick   = 3;    // Elements through carcass / sidewall thickness
n_bead    = 3;    // Elements along bead height
n_sw      = 10;   // Elements along curved sidewall arc
n_base    = 1;    // Radial elements in sipe-base layer
n_top     = 3;    // Radial elements in upper tread block layer

// Axial element counts across the 9 crown bands [Rib0, Grv0, Rib1, Grv1, Rib2, Grv2, Rib3, Grv3, Rib4]
n_crown_z[] = {6, 2, 5, 2, 4, 2, 5, 2, 6};

// Enforce recombination globally as an extra safeguard
Mesh.RecombineAll = 1;
Mesh.RecombinationAlgorithm = 2;

// Output scaling and element order (see parameters at the top)
Mesh.ScalingFactor         = scale;
Mesh.ElementOrder          = elem_order;
Mesh.SecondOrderIncomplete = 0;   // complete 27-node hex / 9-node quad

// ============================================================================
// Helper: Crown radial profiles as a function of axial position z
// ============================================================================
Function CalcRadii
  // Input: z_val
  // Outputs: r_out_val, r_sipe_val, r_gbot_val, r_in_val
  z_norm = z_val / 84.0;
  r_out_val  = R_outer - c_crown * z_norm * z_norm;
  r_gbot_val = r_out_val - d_groove;
  r_sipe_val = r_gbot_val + d_sipe_base;
  r_in_val   = r_gbot_val - t_carcass;
Return

// ============================================================================
// 1. Build Initial 2D Cross-Section at theta = 0 (in x-z plane, y = 0)
//    Convention for EVERY quad surface:
//      Curve Loop = {bot, right, -top, -left}
//      so Boundary[0]=bot, [1]=right, [2]=top, [3]=left
//      and Extrude out[2]=bot, out[3]=right, out[4]=top, out[5]=left
// ============================================================================

// --- Left Bead & Sidewall points ---
pL_in_0  = newp; Point(pL_in_0)  = {203.0, 0,  -70.0};
pL_in_1  = newp; Point(pL_in_1)  = {218.0, 0,  -72.5};
pL_in_2  = newp; Point(pL_in_2)  = {240.0, 0,  -85.0};
pL_in_3  = newp; Point(pL_in_3)  = {262.0, 0,  -91.5};
pL_in_4  = newp; Point(pL_in_4)  = {280.0, 0,  -87.5};

pL_out_0 = newp; Point(pL_out_0) = {203.0, 0,  -84.0};
pL_out_1 = newp; Point(pL_out_1) = {218.0, 0,  -86.5};
pL_out_2 = newp; Point(pL_out_2) = {242.0, 0,  -98.0};
pL_out_3 = newp; Point(pL_out_3) = {264.0, 0, -102.5}; // Max half-width = 102.5 mm (205 mm tire)
pL_out_4 = newp; Point(pL_out_4) = {285.0, 0,  -97.5};

// --- Right Bead & Sidewall points ---
pR_in_0  = newp; Point(pR_in_0)  = {203.0, 0,   70.0};
pR_in_1  = newp; Point(pR_in_1)  = {218.0, 0,   72.5};
pR_in_2  = newp; Point(pR_in_2)  = {240.0, 0,   85.0};
pR_in_3  = newp; Point(pR_in_3)  = {262.0, 0,   91.5};
pR_in_4  = newp; Point(pR_in_4)  = {280.0, 0,   87.5};

pR_out_0 = newp; Point(pR_out_0) = {203.0, 0,   84.0};
pR_out_1 = newp; Point(pR_out_1) = {218.0, 0,   86.5};
pR_out_2 = newp; Point(pR_out_2) = {242.0, 0,   98.0};
pR_out_3 = newp; Point(pR_out_3) = {264.0, 0,  102.5};
pR_out_4 = newp; Point(pR_out_4) = {285.0, 0,   97.5};

// --- Crown points across the 10 axial stations (k = 0..9) ---
frac_sipe = d_sipe_base / d_groove;
For k In {0:9}
  z_val = z_gbot[k];
  Call CalcRadii;
  z_in_k   = z_val * z_in_scale;
  z_top_k  = z_top[k];
  z_sipe_k = z_val + frac_sipe * (z_top_k - z_val);

  // Use crown radius at each axial coordinate
  z_val_in = z_in_k;
  z_norm_g = z_val / 84.0;
  z_norm_t = z_top_k / 84.0;
  z_norm_s = z_sipe_k / 84.0;

  r_in_k   = (R_outer - c_crown * z_norm_g * z_norm_g) - d_groove - t_carcass;
  r_gbot_k = (R_outer - c_crown * z_norm_g * z_norm_g) - d_groove;
  r_sipe_k = (R_outer - c_crown * z_norm_s * z_norm_s) - d_groove + d_sipe_base;
  r_top_k  = (R_outer - c_crown * z_norm_t * z_norm_t);

  p_in[k]   = newp; Point(p_in[k])   = {r_in_k,   0, z_in_k};
  p_gbot[k] = newp; Point(p_gbot[k]) = {r_gbot_k, 0, z_val};
  p_sipe[k] = newp; Point(p_sipe[k]) = {r_sipe_k, 0, z_sipe_k};
  p_top[k]  = newp; Point(p_top[k])  = {r_top_k,  0, z_top_k};
EndFor

// --- Left Bead Surface (s_L_bead) ---
cLb_bot   = newc; Line(cLb_bot)   = {pL_in_0, pL_out_0};
cLb_right = newc; Line(cLb_right) = {pL_out_0, pL_out_1};
cLb_top   = newc; Line(cLb_top)   = {pL_in_1, pL_out_1};
cLb_left  = newc; Line(cLb_left)  = {pL_in_0, pL_in_1};
cl = newcl; Curve Loop(cl) = {cLb_bot, cLb_right, -cLb_top, -cLb_left};
s_L_bead = news; Plane Surface(s_L_bead) = {cl};
Transfinite Curve {cLb_bot, cLb_top}   = n_thick + 1;
Transfinite Curve {cLb_left, cLb_right} = n_bead + 1;
Transfinite Surface {s_L_bead}; Recombine Surface {s_L_bead};

// --- Left Sidewall Surface (s_L_sw) ---
cLsw_right = newc; Spline(cLsw_right) = {pL_out_1, pL_out_2, pL_out_3, pL_out_4, p_gbot[0]};
cLsw_top   = newc; Line(cLsw_top)     = {p_in[0], p_gbot[0]};
cLsw_left  = newc; Spline(cLsw_left)  = {pL_in_1, pL_in_2, pL_in_3, pL_in_4, p_in[0]};
cl = newcl; Curve Loop(cl) = {cLb_top, cLsw_right, -cLsw_top, -cLsw_left};
s_L_sw = news; Plane Surface(s_L_sw) = {cl};
Transfinite Curve {cLsw_top}             = n_thick + 1;
Transfinite Curve {cLsw_left, cLsw_right} = n_sw + 1;
Transfinite Surface {s_L_sw}; Recombine Surface {s_L_sw};

// --- Crown Under-Tread Radial Dividers (k = 0..9) ---
c_cr_rad[0] = cLsw_top;
For k In {1:8}
  c_cr_rad[k] = newc; Line(c_cr_rad[k]) = {p_in[k], p_gbot[k]};
  Transfinite Curve {c_cr_rad[k]} = n_thick + 1;
EndFor
c_cr_rad[9] = newc; Line(c_cr_rad[9]) = {p_in[9], p_gbot[9]};
Transfinite Curve {c_cr_rad[9]} = n_thick + 1;

// --- Crown Under-Tread Blocks (i = 0..8) ---
For i In {0:8}
  c_cr_bot[i] = newc; Line(c_cr_bot[i]) = {p_in[i], p_in[i+1]};
  c_cr_top[i] = newc; Line(c_cr_top[i]) = {p_gbot[i], p_gbot[i+1]};
  cl = newcl; Curve Loop(cl) = {c_cr_bot[i], c_cr_rad[i+1], -c_cr_top[i], -c_cr_rad[i]};
  s_crown[i] = news; Plane Surface(s_crown[i]) = {cl};
  Transfinite Curve {c_cr_bot[i], c_cr_top[i]} = n_crown_z[i] + 1;
  Transfinite Surface {s_crown[i]}; Recombine Surface {s_crown[i]};
EndFor

// --- Right Sidewall Surface (s_R_sw) ---
cRsw_right = newc; Spline(cRsw_right) = {p_gbot[9], pR_out_4, pR_out_3, pR_out_2, pR_out_1};
cRsw_top   = newc; Line(cRsw_top)     = {p_in[9], pR_in_1}; // wait: keep right=outer, left=inner!
// Orient R_sw as: bot = c_cr_rad[9] (p_in[9]->p_gbot[9]), right = outer down, top = pR_in_1->pR_out_1, left = inner down
cRsw_top_corr = cRsw_top; // placeholder deleted below - let's use clean names directly:
Delete { Curve{cRsw_top}; }
cRsw_top   = newc; Line(cRsw_top)    = {pR_in_1, pR_out_1};
cRsw_left  = newc; Spline(cRsw_left) = {p_in[9], pR_in_4, pR_in_3, pR_in_2, pR_in_1};
cl = newcl; Curve Loop(cl) = {c_cr_rad[9], cRsw_right, -cRsw_top, -cRsw_left};
s_R_sw = news; Plane Surface(s_R_sw) = {cl};
Transfinite Curve {cRsw_top}             = n_thick + 1;
Transfinite Curve {cRsw_left, cRsw_right} = n_sw + 1;
Transfinite Surface {s_R_sw}; Recombine Surface {s_R_sw};

// --- Right Bead Surface (s_R_bead) ---
cRb_right = newc; Line(cRb_right) = {pR_out_1, pR_out_0};
cRb_top   = newc; Line(cRb_top)   = {pR_in_0, pR_out_0};
cRb_left  = newc; Line(cRb_left)  = {pR_in_1, pR_in_0};
cl = newcl; Curve Loop(cl) = {cRsw_top, cRb_right, -cRb_top, -cRb_left};
s_R_bead = news; Plane Surface(s_R_bead) = {cl};
Transfinite Curve {cRb_top}            = n_thick + 1;
Transfinite Curve {cRb_left, cRb_right} = n_bead + 1;
Transfinite Surface {s_R_bead}; Recombine Surface {s_R_bead};

// --- 5 Tread Ribs (r = 0..4 sitting on Crown[2*r]) ---
// Store rib geometry constants for clean reconstruction after sipes/grooves
For r In {0:4}
  ci = 2 * r;
  rib_n[r] = n_crown_z[ci];

  // Store (r_sipe, z_sipe) and (r_top, z_top) for left & right corners of rib r
  pL_s[] = Point{p_sipe[ci]};   pR_s[] = Point{p_sipe[ci+1]};
  pL_t[] = Point{p_top[ci]};    pR_t[] = Point{p_top[ci+1]};
  rib_rsL[r] = pL_s[0]; rib_zsL[r] = pL_s[2];
  rib_rsR[r] = pR_s[0]; rib_zsR[r] = pR_s[2];
  rib_rtL[r] = pL_t[0]; rib_ztL[r] = pL_t[2];
  rib_rtR[r] = pR_t[0]; rib_ztR[r] = pR_t[2];

  // Lower rib layer (sipe_base)
  cb_r = newc; Line(cb_r) = {p_gbot[ci+1], p_sipe[ci+1]};
  cb_t = newc; Line(cb_t) = {p_sipe[ci], p_sipe[ci+1]};
  cb_l = newc; Line(cb_l) = {p_gbot[ci], p_sipe[ci]};
  cl = newcl; Curve Loop(cl) = {c_cr_top[ci], cb_r, -cb_t, -cb_l};
  s_base[r] = news; Plane Surface(s_base[r]) = {cl};
  Transfinite Curve {cb_l, cb_r} = n_base + 1;
  Transfinite Curve {cb_t}       = rib_n[r] + 1;
  Transfinite Surface {s_base[r]}; Recombine Surface {s_base[r]};

  // Upper rib layer (tread_top)
  ct_r = newc; Line(ct_r) = {p_sipe[ci+1], p_top[ci+1]};
  ct_t = newc; Line(ct_t) = {p_top[ci], p_top[ci+1]};
  ct_l = newc; Line(ct_l) = {p_sipe[ci], p_top[ci]};
  cl = newcl; Curve Loop(cl) = {cb_t, ct_r, -ct_t, -ct_l};
  s_top[r] = news; Plane Surface(s_top[r]) = {cl};
  Transfinite Curve {ct_l, ct_r} = n_top + 1;
  Transfinite Curve {ct_t}       = rib_n[r] + 1;
  Transfinite Surface {s_top[r]}; Recombine Surface {s_top[r]};

  has_base[r] = 1;
  has_top[r]  = 1;
EndFor

// ============================================================================
// 2. Pitch Definition: 9 Angular Sub-Steps per Pitch
//    - Circumferential grooves run continuously across all sub-steps
//    - Sipes (upper layer cut) are staggered across ribs 0..4
//    - Deep lateral shoulder grooves (base+top cut) appear on ribs 0 & 4
// ============================================================================
seg_frac[]   = {0.18, 0.04, 0.18, 0.04, 0.18, 0.04, 0.18, 0.06, 0.10};
seg_layers[] = {   3,    1,    3,    1,    3,    1,    3,    1,    2};

// Active flags [seg * 5 + r] for sipe_base (b_on) and tread_top (t_on)
// Ribs: 0=LeftSh, 1=LeftInt, 2=Center, 3=RightInt, 4=RightSh
b_on[] = {
  1, 1, 1, 1, 1,  // seg 0: all solid
  1, 1, 1, 1, 1,  // seg 1: sipe on Rib 1 & Rib 4 (base stays)
  1, 1, 1, 1, 1,  // seg 2: all solid
  1, 1, 1, 1, 1,  // seg 3: sipe on Rib 2 (base stays)
  1, 1, 1, 1, 1,  // seg 4: all solid
  1, 1, 1, 1, 1,  // seg 5: sipe on Rib 0 & Rib 3 (base stays)
  1, 1, 1, 1, 1,  // seg 6: all solid
  0, 1, 1, 1, 0,  // seg 7: deep lateral shoulder grooves on Rib 0 & Rib 4
  1, 1, 1, 1, 1   // seg 8: all solid (closes smoothly back onto theta=0)
};

t_on[] = {
  1, 1, 1, 1, 1,  // seg 0: all solid
  1, 0, 1, 1, 0,  // seg 1: sipes on Rib 1 & Rib 4
  1, 1, 1, 1, 1,  // seg 2: all solid
  1, 1, 0, 1, 1,  // seg 3: sipe on Rib 2
  1, 1, 1, 1, 1,  // seg 4: all solid
  0, 1, 1, 0, 1,  // seg 5: sipes on Rib 0 & Rib 3
  1, 1, 1, 1, 1,  // seg 6: all solid
  0, 1, 1, 1, 0,  // seg 7: deep lateral shoulder grooves on Rib 0 & Rib 4
  1, 1, 1, 1, 1   // seg 8: all solid
};

// ============================================================================
// 3. Helper Macro: Reconstruct a missing sipe_base[r] or tread_top[r] surface
//    at the current angular position theta using the existing interface curve
//    on top of the surface immediately below it.
// ============================================================================
Macro ReconstructBase
  // Uses: r, theta, s_crown[2*r], rib_rsL[r], rib_zsL[r], rib_rsR[r], rib_zsR[r]
  // Output: s_base[r]
  bnd[] = Boundary{ Surface{s_crown[2*r]}; };
  c_if = Abs(bnd[2]);
  pts[] = PointsOf{ Curve{c_if}; };
  xyz0[] = Point{pts[0]}; xyz1[] = Point{pts[1]};
  If (xyz0[2] < xyz1[2])
    p_bL = pts[0]; p_bR = pts[1];
    c_bot_signed = c_if;
  Else
    p_bL = pts[1]; p_bR = pts[0];
    c_bot_signed = -c_if;
  EndIf
  p_sL = newp; Point(p_sL) = {rib_rsL[r]*Cos(theta), rib_rsL[r]*Sin(theta), rib_zsL[r]};
  p_sR = newp; Point(p_sR) = {rib_rsR[r]*Cos(theta), rib_rsR[r]*Sin(theta), rib_zsR[r]};
  c_r = newc; Line(c_r) = {p_bR, p_sR};
  c_t = newc; Line(c_t) = {p_sL, p_sR};
  c_l = newc; Line(c_l) = {p_bL, p_sL};
  cl = newcl; Curve Loop(cl) = {c_bot_signed, c_r, -c_t, -c_l};
  s_base[r] = news; Plane Surface(s_base[r]) = {cl};
  Transfinite Curve {c_l, c_r} = n_base + 1;
  Transfinite Curve {c_t}      = rib_n[r] + 1;
  Transfinite Surface {s_base[r]}; Recombine Surface {s_base[r]};
Return

Macro ReconstructTop
  // Uses: r, theta, s_base[r], rib_rtL[r], rib_ztL[r], rib_rtR[r], rib_ztR[r]
  // Output: s_top[r]
  bnd[] = Boundary{ Surface{s_base[r]}; };
  c_if = Abs(bnd[2]);
  pts[] = PointsOf{ Curve{c_if}; };
  xyz0[] = Point{pts[0]}; xyz1[] = Point{pts[1]};
  If (xyz0[2] < xyz1[2])
    p_bL = pts[0]; p_bR = pts[1];
    c_bot_signed = c_if;
  Else
    p_bL = pts[1]; p_bR = pts[0];
    c_bot_signed = -c_if;
  EndIf
  p_tL = newp; Point(p_tL) = {rib_rtL[r]*Cos(theta), rib_rtL[r]*Sin(theta), rib_ztL[r]};
  p_tR = newp; Point(p_tR) = {rib_rtR[r]*Cos(theta), rib_rtR[r]*Sin(theta), rib_ztR[r]};
  c_r = newc; Line(c_r) = {p_bR, p_tR};
  c_t = newc; Line(c_t) = {p_tL, p_tR};
  c_l = newc; Line(c_l) = {p_bL, p_tL};
  cl = newcl; Curve Loop(cl) = {c_bot_signed, c_r, -c_t, -c_l};
  s_top[r] = news; Plane Surface(s_top[r]) = {cl};
  Transfinite Curve {c_l, c_r} = n_top + 1;
  Transfinite Curve {c_t}      = rib_n[r] + 1;
  Transfinite Surface {s_top[r]}; Recombine Surface {s_top[r]};
Return

// ============================================================================
// 4. Extrude Around 360 Degrees and Collect Physical Groups
// ============================================================================
vol_carcass[]     = {};
vol_tread[]       = {};
surf_tread_out[]  = {};
surf_grooves[]    = {};
surf_sipes[]      = {};
surf_sidewalls[]  = {};
surf_bead[]       = {};
surf_inner[]      = {};

theta = 0.0;

// Merge duplicate entities once per angular sub-step instead of after every
// Extrude call (much faster; the default auto-coherence made the full
// 30-pitch model take over an hour to build)
Geometry.AutoCoherence = 0;

For p In {1:N_pitch}
  For sg In {0:8}
    ang  = seg_frac[sg] * dTheta;
    nlay = seg_layers[sg];

    // --- Before extruding: reconstruct any newly reactivated rib layers
    //     and record newly exposed front walls of sipes/lateral grooves ---
    For r In {0:4}
      wb = b_on[sg * 5 + r];
      wt = t_on[sg * 5 + r];

      If (wb == 0 && has_base[r] == 1)
        // Lateral groove front wall (both base and top terminate here)
        surf_grooves[] += s_base[r];
        If (has_top[r] == 1)
          surf_grooves[] += s_top[r];
        EndIf
      ElseIf (wb == 1 && wt == 0 && has_top[r] == 1)
        // Sipe front wall (upper tread terminates here)
        surf_sipes[] += s_top[r];
      EndIf

      If (wb == 1 && has_base[r] == 0)
        Call ReconstructBase;
        // Back wall of lateral groove
        surf_grooves[] += s_base[r];
      EndIf
      If (wt == 1 && has_top[r] == 0)
        Call ReconstructTop;
        If (has_base[r] == 0)
          // Back wall of lateral groove
          surf_grooves[] += s_top[r];
        Else
          // Back wall of sipe
          surf_sipes[] += s_top[r];
        EndIf
      EndIf

      has_base[r] = wb;
      has_top[r]  = wt;
    EndFor

    // --- Extrude Beads & Sidewalls ---
    oLb[] = Extrude {{0,0,1}, {0,0,0}, ang} { Surface{s_L_bead}; Layers{nlay}; Recombine; };
    s_L_bead = oLb[0]; vol_carcass[] += oLb[1];
    surf_bead[] += oLb[2]; surf_sidewalls[] += oLb[3]; surf_inner[] += oLb[5];

    oLsw[] = Extrude {{0,0,1}, {0,0,0}, ang} { Surface{s_L_sw}; Layers{nlay}; Recombine; };
    s_L_sw = oLsw[0]; vol_carcass[] += oLsw[1];
    surf_sidewalls[] += oLsw[3]; surf_inner[] += oLsw[5];

    oRsw[] = Extrude {{0,0,1}, {0,0,0}, ang} { Surface{s_R_sw}; Layers{nlay}; Recombine; };
    s_R_sw = oRsw[0]; vol_carcass[] += oRsw[1];
    surf_sidewalls[] += oRsw[3]; surf_inner[] += oRsw[5];

    oRb[] = Extrude {{0,0,1}, {0,0,0}, ang} { Surface{s_R_bead}; Layers{nlay}; Recombine; };
    s_R_bead = oRb[0]; vol_carcass[] += oRb[1];
    surf_sidewalls[] += oRb[3]; surf_bead[] += oRb[4]; surf_inner[] += oRb[5];

    // --- Extrude Crown Under-Tread (9 bands) ---
    For i In {0:8}
      ocr[] = Extrude {{0,0,1}, {0,0,0}, ang} { Surface{s_crown[i]}; Layers{nlay}; Recombine; };
      s_crown[i] = ocr[0];
      vol_carcass[] += ocr[1];
      surf_inner[] += ocr[2]; // inner cavity liner
      // Odd bands (1, 3, 5, 7) are circumferential groove floors;
      // Even bands are rib bases (also groove floor during lateral shoulder groove cuts)
      If (i % 2 == 1)
        surf_grooves[] += ocr[4];
      Else
        r_idx = i / 2;
        If (has_base[r_idx] == 0)
          surf_grooves[] += ocr[4];
        EndIf
      EndIf
    EndFor

    // --- Extrude Active Tread Ribs ---
    For r In {0:4}
      If (has_base[r] == 1)
        ob[] = Extrude {{0,0,1}, {0,0,0}, ang} { Surface{s_base[r]}; Layers{nlay}; Recombine; };
        s_base[r] = ob[0];
        vol_tread[] += ob[1];
        // Left & right walls: outer shoulder bevels vs circumferential groove walls
        If (r == 0)
          surf_sidewalls[] += ob[5];
          surf_grooves[]   += ob[3];
        ElseIf (r == 4)
          surf_grooves[]   += ob[5];
          surf_sidewalls[] += ob[3];
        Else
          surf_grooves[]   += {ob[3], ob[5]};
        EndIf
        // If upper layer is cut out here, top of sipe_base is the sipe floor
        If (has_top[r] == 0)
          surf_sipes[] += ob[4];
        EndIf
      EndIf

      If (has_top[r] == 1)
        ot[] = Extrude {{0,0,1}, {0,0,0}, ang} { Surface{s_top[r]}; Layers{nlay}; Recombine; };
        s_top[r] = ot[0];
        vol_tread[] += ot[1];
        surf_tread_out[] += ot[4];
        If (r == 0)
          surf_sidewalls[] += ot[5];
          surf_grooves[]   += ot[3];
        ElseIf (r == 4)
          surf_grooves[]   += ot[5];
          surf_sidewalls[] += ot[3];
        Else
          surf_grooves[]   += {ot[3], ot[5]};
        EndIf
      EndIf
    EndFor

    theta += ang;

    // Merge the lateral faces shared by neighbouring extrusions. In the last
    // sub-step this also closes the 360-degree seam onto the theta = 0 faces.
    Coherence;
  EndFor
EndFor

// ============================================================================
// 5. Physical Groups (Only 2D Quadrilaterals and 3D Hexahedra)
// ============================================================================
Physical Surface("TreadOuter")  = {surf_tread_out[]};
Physical Surface("Grooves")     = {surf_grooves[]};
Physical Surface("Sipes")       = {surf_sipes[]};
Physical Surface("Sidewalls")   = {surf_sidewalls[]};
Physical Surface("BeadSeat")    = {surf_bead[]};
Physical Surface("InnerCavity") = {surf_inner[]};

Physical Volume("Carcass")      = {vol_carcass[]};
Physical Volume("Tread")        = {vol_tread[]};
