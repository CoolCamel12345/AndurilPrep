# BeamAnalysisTool: Cantilever Beam (Version 1.1)

> **Educational practice project only.** This tool is **not** validated for
> real engineering design. All "measurement" data is **synthetic**:
> computer-generated noise added to analytical predictions. It is not real
> test data. The strength allowables and factors of safety are
> **placeholders**, not design values.

Version 1.1 adds a **margin of safety (MS) check** for yield and ultimate
strength, cross-section stress diagnostics, a load-sensitivity sweep and an
optional load-ramp animation on top of the Version 1.0 bending analysis.
Version 1.0 behavior and benchmarks are unchanged.

## Model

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
| `run_benchmarks.m` | Compares MATLAB results with hand-calculated values (v1.0 regression + v1.1) |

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
4. Run the main analysis:
   ```matlab
   main_cantilever
   ```

To try other inputs, edit section 1 of `main_cantilever.m`.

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
- Beam inputs are still validated by `validate_inputs`: P must be > 0, so a
  zero or negative load never reaches the MS check.

## Sign conventions

- x is measured from the fixed end.
- y is measured **upward** from the neutral axis.
- Deflection is positive **upward**, so the beam's deflection is negative (it bends down).
- Moment is positive when **sagging**. This cantilever has **hogging**
  (negative) moment: the top fiber is in tension and the bottom fiber is in compression.
- Stress and strain are positive in tension.
- Margin-of-safety inputs are positive **magnitudes** (see above).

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
relative error of 1 × 10⁻⁶. There are 53 checks:

- **v1.0 regression (15):** section properties, reactions, moment, stress,
  deflection and physics sign checks, unchanged from Version 1.0.
- **MS math (19):** hand-calculated RF/MS, the MS = 0 boundary, MS < 0 →
  FAIL, zero and near-zero demand → NaN / `NO_DEMAND`, and rejection of
  negative applied stress, non-positive allowables/FS and σ_u < σ_y.
- **Span, limit loads, sweep and cross-section (19):** MS at L/2, critical
  location, limit loads, sweep margins at 5000 N, neutral-axis and
  outer-fiber stress/strain.

## Limitations (Version 1.1)

- Cantilever with a single tip load only.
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
| **v1.1** | **Margin of safety (yield and ultimate), cross-section diagnostics, load sweep, optional animation** |
| v1.2 | More supports (simply supported, overhangs), distributed loads, superposition |
| v1.3 | Cross-section library (I-beam, tube, channel): A, centroid, I, c (top/bottom), first moment Q, shear flow |
| v1.4 | 1D/2D finite-element beam solver, verified against the closed-form results |
| v1.5 | Column buckling: Euler and Johnson parabola, selected by slenderness ratio L/r |
| v1.6 | Combined loading (axial + bending + torsion), von Mises equivalent stress, MS checks |

The strength check works on a stress-magnitude array, so later versions only
need to provide a new demand (another support case, an unsymmetric section,
FEA results, von Mises stress) to reuse `margin_of_safety` unchanged.
