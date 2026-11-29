# BeamAnalysisTool: Beam Analysis (Version 1.2)

> **Educational practice project only.** This tool is **not** validated for
> real engineering design. All "measurement" data is **synthetic**:
> computer-generated noise added to analytical predictions. It is not real
> test data. The strength allowables and factors of safety are
> **placeholders**, not design values.

- **Version 1.0:** a cantilever with a tip load: reactions, V, M, stress,
  strain and deflection, plus synthetic sensor data and hand-calc benchmarks.
- **Version 1.1:** a **margin of safety (MS) check** for yield and ultimate
  strength, cross-section stress diagnostics, a load-sensitivity sweep and an
  optional load-ramp animation.
- **Version 1.2:** **general statically determinate beams**. Supports can be
  a cantilever, simply supported or overhanging. Loads can be any mix of point
  loads, full or partial uniform distributed loads, and applied couples. The
  solver uses singularity (Macaulay) functions plus superposition, and the MS
  check works on every case.

Earlier behavior and benchmarks are unchanged. `main_cantilever.m` still runs
the v1.0/v1.1 cantilever, and `main_beam.m` is the general entry point.

## Model (v1.0 / v1.1 cantilever, `main_cantilever.m`)

| Item | Value |
|---|---|
| Supports | Cantilever: fixed at x = 0, free at x = L |
| Cross-section | Solid rectangle, b = 0.025 m wide, h = 0.05 m tall (h in the bending direction) |
| Length | L = 0.5 m |
| Load | Single downward point load P = 100 N at x = L |
| Material | Generic steel, E = 200 GPa |
| Loading type | Bending only (no axial load, no buckling yet) |
| Theory | Euler–Bernoulli: linear elastic, small deflections, plane sections stay plane, shear deformation ignored |

Everything is calculated in SI units. Printouts and plots switch to mm, MPa,
kN and microstrain only to make the numbers easier to read.

### Placeholder strength values (v1.1, configurable)

| Input | Default | Meaning |
|---|---|---|
| `allowables.sigma_y` | 250 MPa | Tensile yield strength |
| `allowables.sigma_u` | 400 MPa | Ultimate tensile strength |
| `allowables.FS_y` | 1.25 | Factor of safety on yield |
| `allowables.FS_u` | 1.50 | Factor of safety on ultimate |

These are generic textbook numbers for a mild structural steel, set in
`default_allowables.m`. They are **not** from a certified source such as
MMPDS and are **not** a program-specified factor of safety. Override any of
them in section 1 of `main_cantilever.m`, e.g. `allowables.FS_u = 1.40;`.
The same allowable is assumed in tension and compression.

## Files

| File | Purpose |
|---|---|
| `main_cantilever.m` | Main script: inputs → validation → analysis → simulated data → comparison → strength check → plots → optional animation |
| `validate_inputs.m` | Stops with a clear error message if any beam/sensor input is missing, non-positive or inconsistent |
| `section_properties.m` | A = b·h, I = b·h³/12, c = h/2 |
| `cantilever_analysis.m` | Reactions, V(x), M(x), stress, strain and deflection |
| `generate_simulated_data.m` | Synthetic deflection and strain readings (2% noise, seed 1) |
| `plot_results.m` | v1.0 plots (shear, moment, stress, deflection, strain) |
| `default_allowables.m` | *v1.1* Placeholder allowables and factors of safety |
| `validate_allowables.m` | *v1.1* Errors on missing / non-positive allowables or σ_u < σ_y; warns on FS < 1 or FS_u < FS_y |
| `margin_of_safety.m` | *v1.1* Core math: RF, MS and PASS / FAIL / NO_DEMAND status |
| `strength_check.m` | *v1.1* Yield and ultimate MS along the span, critical location, limit loads |
| `section_stress_profile.m` | *v1.1* σ_x(y) and ε_x(y) through the depth |
| `load_sweep.m` | *v1.1* Re-runs analysis + strength check over a range of loads |
| `plot_strength_diagnostics.m` | *v1.1* MS / stress / cross-section diagnostic figure |
| `animate_load_ramp.m` | *v1.1* Optional load-ramp animation with GIF / MP4 export |
| `main_beam.m` | *v1.2* General entry point with named example cases |
| `beam_model.m` | *v1.2* Collects L, E, b, h, supports and loads into one model |
| `point_load.m`, `distributed_load.m`, `applied_moment.m` | *v1.2* Load constructors |
| `validate_beam_model.m` | *v1.2* Errors on off-beam supports/loads, coincident pin and roller (mechanism), bad UDL ranges |
| `beam_reactions.m` | *v1.2* Reactions from ΣF = 0 and ΣM = 0, load by load |
| `equilibrium_residual.m` | *v1.2* Independent ΣF / ΣM check of the reactions |
| `beam_analysis.m` | *v1.2* Macaulay + superposition solver: V, M, slope, deflection, stress, strain |
| `beam_x_grid.m` | *v1.2* Evaluation points including every jump, V = 0 and v′ = 0 point |
| `plot_beam_results.m` | *v1.2* Loading diagram, V/M/v diagrams, MS along span, section stress |
| `run_benchmarks.m` | Compares MATLAB results with hand-calculated values (v1.0 regression + v1.1 + v1.2) |

## How to run

1. Open MATLAB.
2. Change the current folder to this project, either with the Current Folder
   panel or with:
   ```matlab
   cd(fullfile(userpath, 'BeamAnalysisTool'))
   ```
   (`userpath` is normally `~/Documents/MATLAB`. If yours is different, `cd`
   to the folder directly.)
3. Run the benchmarks first:
   ```matlab
   run_benchmarks
   ```
   Every line should say `PASS`.
4. Run an analysis:
   ```matlab
   main_beam          % v1.2: general supports and loads
   main_cantilever    % v1.0/v1.1: cantilever tip load, sensors, animation
   ```

### Choosing a v1.2 case

In section 1 of `main_beam.m`, set `case_name` to one of:

| `case_name` | Model |
|---|---|
| `'simply_supported_udl'` | L = 1 m, w = 1000 N/m over the full span |
| `'simply_supported_point'` | L = 1 m, P = 1000 N at L/4 |
| `'overhang'` (default) | Pin at 0.2 m, roller at 1.0 m, L = 1.2 m: UDL 2000 N/m + 1500 N tip load + 200 N·m clockwise couple |
| `'cantilever_udl'` | L = 0.5 m, w = 1000 N/m over the full span |
| `'couple'` | Simply supported, 100 N·m counterclockwise couple at midspan |
| `'v10_cantilever'` | The v1.0 case through the new solver (cross-check) |
| `'custom'` | Edit `example_case()` at the bottom of `main_beam.m` |

A model is built like this:
```matlab
model = beam_model(L, E, b, h, ...
                   struct('type', 'pin_roller', 'x', [a b]), ...   % or struct('type', 'cantilever')
                   [point_load(P, x), distributed_load(w, x1, x2), applied_moment(C, x)]);
```

To try other cantilever inputs, edit section 1 of `main_cantilever.m`.

### Plot and animation options

Set these in section 1 of `main_cantilever.m`:

| Option | Default | Effect |
|---|---|---|
| `options.strength_plots` | `true` | Show the margin-of-safety diagnostic figure |
| `options.sweep_points` | `150` | Number of loads in the sensitivity sweep |
| `animation.enable` | `false` | Play the load-ramp animation |
| `animation.export` | `'none'` | `'gif'` (via `exportgraphics`) or `'mp4'` (via `VideoWriter`) |
| `animation.filename` | `'load_ramp'` | Output file, saved in the current folder (`.gif` / `.mp4` are git-ignored) |
| `animation.num_frames` | `60` | Number of load steps |
| `animation.P_max_factor` | `1.2` | Final load as a multiple of the ultimate limit load |

The animation can also be called directly:
```matlab
animate_load_ramp(beam, section, allowables, x_plot, struct('export', 'gif'))
```

## Equations used

### Bending (v1.0)

| Quantity | Equation | Value for this case |
|---|---|---|
| Area | A = b·h | 1.25 × 10⁻³ m² |
| Second moment of area | I = b·h³/12 | 2.604 × 10⁻⁷ m⁴ |
| Reaction force | R = P (upward) | 100 N |
| Reaction moment | M_wall = P·L (counterclockwise) | 50 N·m |
| Shear force | V(x) = P | 100 N (constant) |
| Bending moment | M(x) = −P(L − x) | 50 N·m at x = 0, zero at x = L |
| Bending stress (outer fiber) | σ = M·c/I | 4.8 MPa max, at x = 0 |
| Top-fiber strain | ε = σ/E | 24 µε max, at x = 0 |
| Deflection | v(x) = −P·x²(3L − x)/(6EI) | −0.080 mm at x = L |

The shear and moment follow from equilibrium of a free body cut at x:
dM/dx = V, and with no distributed load dV/dx = 0, so V is constant and M is
linear.

### Stress through the depth (v1.1)

Plane sections stay plane, so strain varies linearly with the distance y
from the neutral axis, and Hooke's law gives the stress:

    ε_x(y) = −M·y / (E·I)        σ_x(y) = E·ε_x = −M·y / I

- At the **neutral axis** (y = 0) stress and strain are zero.
- The largest values are at the **outer fibers**, y = ±c, where |σ| = |M|·c/I.
- For this rectangle the neutral axis is at mid-depth (c = h/2 on both sides).

### Margin of safety (v1.1)

    RF = Allowable / Applied                  (reserve factor)
    MS = Allowable / (Applied · FS) − 1  =  RF / FS − 1

| Check | Allowable | FS | Factored allowable σ/FS | RF at x = 0 | MS at x = 0 |
|---|---|---|---|---|---|
| Yield | 250 MPa | 1.25 | 200.0 MPa | 52.083 | **40.667** |
| Ultimate | 400 MPa | 1.50 | 266.7 MPa | 83.333 | **54.556** |

- **MS ≥ 0 passes; MS < 0 fails.** MS = 0 exactly means the factored stress
  equals the allowable (still a pass).
- **Applied stress** at each x is the larger outer-fiber magnitude,
  max(|σ_top|, |σ_bottom|).
- **Critical location** is the point with the lowest MS: the fixed end here.
  The **governing** check is whichever of yield/ultimate has the lower MS.
- **Limit load.** Stress is linear in P, so MS + 1 scales as 1/P and the load
  that brings the critical point to MS = 0 is P_limit = P·(1 + MS_min):

  | | Hand calculation | Value |
  |---|---|---|
  | Stress per newton at x = 0 | 6L/(b·h²) | 48,000 Pa/N |
  | Yield limit load | 250 MPa / (1.25 × 48,000) | 4166.7 N |
  | Ultimate limit load | 400 MPa / (1.50 × 48,000) | 5555.6 N |

### General beams: Macaulay functions and superposition (v1.2)

**Reactions.** Each load is replaced by its static resultant: P at x; or
W = w·(x₂ − x₁) at the middle of a UDL; or a couple C with no net force.

| Support | Unknowns | Equations |
|---|---|---|
| Cantilever (fixed at 0) | R, M_A | R = ΣW,   M_A = ΣW·x̄ − ΣC |
| Pin at a, roller at b | R_a, R_b | R_b = [ΣW·(x̄ − a) − ΣC]/(b − a),   R_a = ΣW − R_b |

**Moment.** The singularity (Macaulay) bracket is ⟨x − a⟩ⁿ = (x − a)ⁿ for
x ≥ a, and 0 for x < a. Taking the free body to the left of a cut at x
(sagging positive):

| Load | Term in M(x) |
|---|---|
| Upward force F at a (reactions) | +F·⟨x − a⟩¹ |
| Downward point load P at a | −P·⟨x − a⟩¹ |
| Downward UDL w from a to b | −(w/2)·⟨x − a⟩² + (w/2)·⟨x − b⟩² |
| CCW couple C at a (and fixed-end moment M_A at 0) | −C·⟨x − a⟩⁰ |

**Shear and deflection.** From first principles:

    V(x) = dM/dx
    E·I·v″ = M(x)                            (Euler–Bernoulli)
    E·I·v′ = ∫M dx + C₁
    E·I·v  = ∬M dx dx + C₁·x + C₂

The support conditions give C₁ and C₂: v(0) = v′(0) = 0 for a cantilever,
or v(a) = v(b) = 0 for a pin and roller.

**Superposition.** Each load, with its own share of the reactions, is solved
separately and the results are summed. This is valid because the model is
linear elastic with small deflections. `main_beam` prints each load's
contribution at the critical section.

**Critical points.** |M| is a local maximum where V = 0, and |v| is a local
maximum where v′ = 0. `beam_x_grid` adds these points exactly: V is linear
between key points, so its zero is found by linear interpolation, and v′ = 0
is found with `fzero`. It also adds a point just left of every jump, so plots
show jumps as vertical lines. The reported maxima are therefore exact rather
than limited by grid spacing.

**Values at x = L.** A load or couple acting exactly at the free end is
applied to the end face. The value reported at x = L is the one just inside
the beam, e.g. V(L) = P for a tip load.

**Handbook checks** (EI = 52,083.33 N·m², σ = 96,000·M for this section):

| Case | Hand calculation | Result |
|---|---|---|
| Simply supported, full UDL, L = 1 m, w = 1 kN/m | wL²/8;  5wL⁴/(384EI) | 125 N·m;  0.250 mm |
| Simply supported, center P = 1 kN | PL/4;  PL³/(48EI) | 250 N·m;  0.400 mm |
| Simply supported, P at L/4 | Pab/L;  Pa²b²/(3EIL) | 187.5 N·m;  0.225 mm |
| Cantilever, full UDL, L = 0.5 m | wL²/2;  wL⁴/(8EI) | 125 N·m;  0.150 mm |
| Overhang (span 0.75 + overhang 0.25), P at tip | R_a = −333.3 N;  −Pa;  Pa²(l + a)/(3EI) | −250 N·m;  0.400 mm |
| Simply supported, 100 N·m couple at L/2 | M jumps ±50 N·m;  v(L/2) = 0 | antisymmetric |
| Simply supported, UDL on left half | V = 0 at x = 0.375 m | M_max = 70.3125 N·m |

**Limit load factor.** For a general load set, `strength_check` reports
λ = 1 + MS_min: the factor on *every* load at which the critical point
reaches MS = 0. For the v1.0 cantilever, P_limit = λ·P.

### MS sign conventions and edge cases

- `margin_of_safety` takes **non-negative stress magnitudes**. The caller passes
  `abs(stress)`. A **negative applied stress is an error**, not silently
  flipped, because it usually means a signed stress was passed by mistake.
- **Zero or near-zero demand** (applied ≤ 10⁻¹² × allowable, e.g. at the free
  end where M = 0) returns **MS = NaN** with status **`NO_DEMAND`**, not a huge
  or infinite margin. It counts as passing but is ignored when finding the
  minimum MS, and is drawn as a gap in plots.
- **Allowables and factors of safety must be > 0.** Zero or negative values
  are errors. σ_u < σ_y is an error. FS < 1 and FS_u < FS_y are warnings.
- In the v1.0 cantilever, `validate_inputs` requires P > 0. In v1.2, loads
  may be negative (upward) or cancel out. That is safe because the MS check
  always works on stress *magnitudes*, and any point with zero moment is
  `NO_DEMAND`.

## Sign conventions

- x is measured from the fixed end.
- y is measured **upward** from the neutral axis.
- Deflection is positive **upward**, so the beam's deflection is negative (it bends down).
- Moment is positive when **sagging**. This cantilever has **hogging**
  (negative) moment: the top fiber is in tension and the bottom fiber is in compression.
- Stress and strain are positive in tension.
- Margin-of-safety inputs are positive **magnitudes** (see above).
- *v1.2:* loads are positive **downward** (negative = upward). Reactions are
  positive **upward**, so a negative reaction is a hold-down. Applied couples
  are positive **counterclockwise** (right-hand rule: x right, y up, z out of
  the page).
- *v1.2:* V = dM/dx. At a point load, V jumps by −P. At a counterclockwise
  couple C, M jumps by −C.

## How to read the output

**Analytical predictions** come from the closed-form equations above. They
are what Euler–Bernoulli theory says *should* happen.

- Maximum moment and stress occur at the **fixed end** (x = 0).
- Maximum deflection occurs at the **free end** (x = L).
- Shear is constant along the beam. The moment varies linearly, and the
  deflection follows a cubic curve.

**Simulated measurements** are the analytical values plus Gaussian noise:

- The noise standard deviation is 2% of the **largest** analytical reading
  across the sensors (like a "% of full scale" accuracy rating). Scaling to
  each individual reading would not work at x = L: the true strain there is
  exactly zero, and 2% of zero is zero.
- Because of that, sensors with small readings show large *percentage*
  differences even though the *absolute* noise is the same everywhere.
  `Diff [%]` is shown as `n/a` where the analytical value is zero.
- The seed is fixed at 1, so the same "random" values appear on every run.

**Strength check table** (printed by `main_cantilever`) lists, for yield and
ultimate: the allowable, FS, factored allowable, RF and MS at the critical
point, PASS/FAIL, the critical x, and the limit load.

**Diagnostic figure** (v1.1), six panels:

1. Moment M(x) and outer-fiber stress |σ(x)| along the span.
2. Yield and ultimate MS along the span. The y-axis is clipped because MS
   grows without bound toward the free end.
3. Margin sensitivity: minimum MS vs load, with the limit loads marked.
4. σ_x(y) through the depth at the critical section, with the neutral axis,
   outer fibers and ±σ_y/FS_y.
5. ε_x(y) through the depth (linear, because plane sections stay plane).
6. Text summary.

**Load-ramp animation** (optional) ramps P to 1.2 × the ultimate limit load.
The beam turns orange when yield MS < 0 and red when ultimate MS < 0.

**Benchmarks** compare MATLAB results with hand calculations that are typed
directly into `run_benchmarks.m`, worked out in its header. The expected
values are not computed by the project's own functions. The tolerance is a
relative error of 1 × 10⁻⁶. There are 122 checks:

- **v1.0 regression (15):** section properties, reactions, moment, stress,
  deflection and physics sign checks, unchanged from Version 1.0.
- **MS math (19):** hand-calculated RF/MS, the MS = 0 boundary, MS < 0 →
  FAIL, zero and near-zero demand → NaN / `NO_DEMAND`, and rejection of
  negative applied stress, non-positive allowables/FS and σ_u < σ_y.
- **Span, limit loads, sweep and cross-section (19):** MS at L/2, critical
  location, limit loads, sweep margins at 5000 N, neutral-axis and
  outer-fiber stress/strain.
- **v1.2 reactions and model checks (28):** hand-calculated reactions for
  seven support/load cases, an independent ΣF = ΣM = 0 check for each, and
  rejection of invalid supports and loads.
- **v1.2 solver (32):** handbook M, slope and deflection; jumps in V and M;
  the zero-shear location; superposition (A + B = A + B); boundary
  conditions; and a **regression** showing the new solver reproduces the
  v1.0 cantilever point for point.
- **v1.2 strength (9):** margins and the load factor on a simply supported
  beam; an overhang whose critical section is over the roller, not under
  the load.

## Limitations (Version 1.2)

- Statically determinate supports only (cantilever fixed at x = 0, or a pin
  and a roller). Indeterminate beams, such as a propped cantilever or
  fixed-fixed beam, are left for the v1.4 finite-element solver.
- Uniform distributed loads only; no linearly varying (triangular) loads yet.
- Solid rectangular section only (v1.3 adds a section library).
- Simulated sensor data and the load-ramp animation are available for the
  v1.0 cantilever only (`main_cantilever.m`).
- Bending only: no axial load, torsion, transverse shear stress or buckling yet.
- **Linear elastic only.** Once the actual (unfactored) stress exceeds σ_y,
  real steel yields and these results are no longer physically valid. The
  animation labels that region instead of hiding it.
- **Ultimate check caveat.** With the placeholder values, σ_u/FS_u = 267 MPa is
  *above* σ_y = 250 MPa, so the ultimate check is evaluated at a stress where
  the material has already yielded. A linear-elastic ultimate check is
  conservative for a solid rectangle in bending, which can carry up to 1.5×
  the first-yield moment (shape factor). Plastic bending methods (e.g.
  Cozzone) are outside the scope of this version.
- Same allowable in tension and compression (isotropic metal assumed).
- Euler–Bernoulli theory loses accuracy for short, deep beams. The code
  warns when L/h < 10.

## Roadmap

| Version | Scope |
|---|---|
| v1.0 | Cantilever, tip load, bending: reactions, V, M, σ, ε, deflection, synthetic test data, benchmarks |
| v1.1 | Margin of safety (yield and ultimate), cross-section diagnostics, load sweep, optional animation |
| **v1.2** | **Simply supported and overhanging beams, distributed loads and couples, Macaulay + superposition solver** |
| v1.3 | Cross-section library (I-beam, tube, channel): A, centroid, I, c (top/bottom), first moment Q, shear flow |
| v1.4 | 1D/2D finite-element beam solver, verified against the closed-form results |
| v1.5 | Column buckling: Euler and Johnson parabola, selected by slenderness ratio L/r |
| v1.6 | Combined loading (axial + bending + torsion), von Mises equivalent stress, MS checks |

The strength check works on a stress-magnitude array, so later versions only
need to provide a new demand (another support case, an unsymmetric section,
FEA results, von Mises stress) to reuse `margin_of_safety` unchanged.
