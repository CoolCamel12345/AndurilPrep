# BeamAnalysisTool: Cantilever Beam (Version 1)

> **Educational practice project only.** This tool is **not** validated for
> real engineering design. All "measurement" data is **synthetic**:
> computer-generated noise added to analytical predictions. It is not real
> test data.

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

Everything is calculated in SI units. Printouts and plots switch to mm, MPa
and microstrain only to make the numbers easier to read.

## Files

| File | Purpose |
|---|---|
| `main_cantilever.m` | Main script: inputs → validation → analysis → simulated data → comparison → plots |
| `validate_inputs.m` | Stops with a clear error message if any input is missing, non-positive or inconsistent |
| `section_properties.m` | A = b·h, I = b·h³/12, c = h/2 |
| `cantilever_analysis.m` | Reactions, V(x), M(x), stress, strain and deflection |
| `generate_simulated_data.m` | Synthetic deflection and strain readings (2% noise, seed 1) |
| `plot_results.m` | Plots of all results |
| `run_benchmarks.m` | Compares MATLAB results with hand-calculated values |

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

## Equations used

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

## Sign conventions

- x is measured from the fixed end.
- Deflection is positive **upward**, so the beam's deflection is negative (it bends down).
- Moment is positive when **sagging**. This cantilever has **hogging**
  (negative) moment: the top fiber is in tension and the bottom fiber is in compression.
- Stress and strain are positive in tension.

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

**Benchmarks** compare MATLAB results with hand calculations that are typed
directly into `run_benchmarks.m`, worked out in its header. The expected
values are not computed by the project's own functions. The tolerance is a
relative error of 1 × 10⁻⁶. There are also physics sign checks, such as
"the tip moves down" and "the top fiber is in tension".

## Limitations (Version 1)

- Cantilever with a single tip load only.
- Bending only: no axial load, buckling or margin of safety yet.
- No yield or strength check: no yield stress is defined.
- Euler–Bernoulli theory loses accuracy for short, deep beams. The code
  warns when L/h < 10.
