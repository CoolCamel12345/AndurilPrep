%% main_cantilever.m
% Cantilever beam analysis - point load at the free end.
% Version 1.1: adds yield/ultimate margin of safety, stress diagnostics and
% an optional load-ramp animation on top of the v1.0 bending analysis.
%
% EDUCATIONAL PRACTICE PROJECT ONLY.
% This tool is NOT validated for real engineering design.
%
% Model:
%   - Cantilever: fixed at x = 0, free at x = L
%   - Solid rectangular cross-section (h is in the direction of bending)
%   - Single downward point load P at x = L
%   - Bending only (no axial load), Euler-Bernoulli beam theory
%
% Units: SI throughout (m, N, Pa, N*m). Plots and printouts convert to
% mm, MPa and microstrain only for readability.
%
% Sign conventions:
%   - x is measured from the fixed end (x = 0) toward the free end (x = L)
%   - P is entered as a positive magnitude and acts DOWNWARD
%   - Deflection is positive UPWARD, so the beam deflects negative
%   - Bending moment is positive when it puts the bottom fiber in tension
%     (sagging). A cantilever with a downward tip load has negative
%     (hogging) moment: the top fiber is in tension.

clear; clc; close all;

%% 1. Inputs (SI units)
beam.support       = 'cantilever';  % only 'cantilever' is supported
beam.L             = 0.5;           % beam length [m]
beam.b             = 0.025;         % section width [m]
beam.h             = 0.05;          % section height, direction of bending [m]
beam.E             = 200e9;         % Young's modulus, generic steel [Pa]
beam.P             = 100;           % tip load magnitude, acting downward [N]
beam.load_position = 0.5;           % load location [m] (must equal L)

% Simulated sensor settings (SYNTHETIC data - not real measurements)
sensors.x             = [0.25 0.50 0.75 1.00] * beam.L;  % sensor locations [m]
sensors.noise_percent = 2;   % noise std. dev. as % of largest sensor reading
sensors.seed          = 1;   % fixed random seed so results are repeatable

num_points = 201;            % number of points used to plot along the beam

% v1.1 strength allowables and factors of safety.
% *** PLACEHOLDER VALUES (generic structural steel), NOT design allowables ***
% Override any field here, e.g.  allowables.FS_u = 1.40;
allowables = default_allowables();   % sigma_y 250 MPa, sigma_u 400 MPa, FS_y 1.25, FS_u 1.50

% v1.1 output options
options.strength_plots = true;   % margin-of-safety / cross-section diagnostic figure
options.sweep_points   = 150;    % number of loads in the margin-sensitivity sweep

animation.enable       = false;        % true = play the load-ramp animation
animation.export       = 'none';       % 'none', 'gif' or 'mp4'
animation.filename     = 'load_ramp';  % saved in the current folder (git-ignored)
animation.num_frames   = 60;
animation.P_max_factor = 1.2;          % final load = 1.2 x ultimate limit load

%% 2. Validate inputs (stops with an error message if anything is wrong)
validate_inputs(beam, sensors);
validate_allowables(allowables);

%% 3. Cross-section properties
section = section_properties(beam.b, beam.h);

%% 4. Analytical predictions
x_plot     = linspace(0, beam.L, num_points);
analytical = cantilever_analysis(beam, section, x_plot);     % along the beam
at_sensors = cantilever_analysis(beam, section, sensors.x);  % at sensor points

%% 5. Simulated (synthetic) measurements
simulated = generate_simulated_data(at_sensors, sensors);

%% 6. Print results summary
fprintf('=============================================================\n');
fprintf(' CANTILEVER BEAM ANALYSIS (educational practice project only)\n');
fprintf('=============================================================\n\n');

fprintf('INPUTS\n');
fprintf('  Length L                   = %.4f m\n', beam.L);
fprintf('  Width b                    = %.4f m\n', beam.b);
fprintf('  Height h                   = %.4f m\n', beam.h);
fprintf('  Young''s modulus E          = %.3e Pa\n', beam.E);
fprintf('  Applied load P (downward)  = %.2f N at x = %.4f m\n\n', ...
        beam.P, beam.load_position);

fprintf('SECTION PROPERTIES\n');
fprintf('  Area A                     = %.4e m^2\n', section.A);
fprintf('  Second moment of area I    = %.4e m^4\n', section.I);
fprintf('  Outer-fiber distance c     = %.4f m\n\n', section.c);

fprintf('SUPPORT REACTIONS (fixed end, x = 0)\n');
fprintf('  Vertical reaction R        = %.2f N (upward)\n', analytical.reaction_force);
fprintf('  Reaction moment M_wall     = %.2f N*m (counterclockwise)\n\n', ...
        analytical.reaction_moment);

fprintf('ANALYTICAL PREDICTIONS (closed-form equations)\n');
fprintf('  Shear force V(x)           = %.2f N (constant along beam)\n', beam.P);
fprintf('  Max |bending moment|       = %.2f N*m at x = 0 (fixed end)\n', ...
        analytical.max_moment);
fprintf('  Max |bending stress|       = %.4e Pa (%.3f MPa) at x = 0\n', ...
        analytical.max_stress, analytical.max_stress / 1e6);
fprintf('                               (top fiber tension, bottom fiber compression)\n');
fprintf('  Max |deflection|           = %.4e m (%.4f mm) at x = L, downward\n\n', ...
        analytical.max_deflection, analytical.max_deflection * 1000);

%% 7. Compare analytical predictions with SIMULATED measurements
fprintf('-------------------------------------------------------------\n');
fprintf(' ANALYTICAL vs SIMULATED (synthetic data, %.1f%% noise, seed %d)\n', ...
        sensors.noise_percent, sensors.seed);
fprintf(' NOTE: simulated values are computer-generated, NOT real test data.\n');
fprintf('-------------------------------------------------------------\n');

fprintf('\nDeflection [mm] (negative = downward)\n');
fprintf('  %8s %12s %12s %12s %10s\n', 'x [m]', 'Analytical', 'Simulated', 'Difference', 'Diff [%]');
for k = 1:numel(sensors.x)
    predicted = at_sensors.deflection(k) * 1000;
    measured  = simulated.deflection(k) * 1000;
    print_comparison_row(sensors.x(k), predicted, measured);
end

fprintf('\nTop-fiber strain [microstrain] (positive = tension)\n');
fprintf('  %8s %12s %12s %12s %10s\n', 'x [m]', 'Analytical', 'Simulated', 'Difference', 'Diff [%]');
for k = 1:numel(sensors.x)
    predicted = at_sensors.strain_top(k) * 1e6;
    measured  = simulated.strain_top(k) * 1e6;
    print_comparison_row(sensors.x(k), predicted, measured);
end
fprintf('\n(Diff [%%] is "n/a" where the analytical value is zero, to avoid\n');
fprintf(' dividing by zero. The strain at the free end x = L is exactly zero.)\n\n');

%% 8. Strength check: margin of safety (v1.1)
%  MS = Allowable / (Applied * FS) - 1 = RF/FS - 1, using the outer-fiber
%  stress MAGNITUDE at every x. MS >= 0 passes, MS < 0 fails.
strength = strength_check(beam, analytical, allowables);

fprintf('-------------------------------------------------------------\n');
fprintf(' STRENGTH CHECK - MARGIN OF SAFETY (v1.1)\n');
fprintf(' Allowables: %s\n', allowables.source);
fprintf('-------------------------------------------------------------\n');
fprintf('  %-9s %10s %6s %13s %10s %10s %9s %9s %11s\n', 'Check', 'Allow[MPa]', 'FS', ...
        'Allow/FS[MPa]', 'RF', 'MS', 'Status', 'x_crit[m]', 'P_limit[N]');
print_strength_row('Yield',    allowables.sigma_y, allowables.FS_y, strength.yield);
print_strength_row('Ultimate', allowables.sigma_u, allowables.FS_u, strength.ultimate);
fprintf('\n  Governing check: %s.  Overall: ', strength.governing);
if strength.pass
    fprintf('PASS (all MS >= 0)\n');
else
    fprintf('FAIL (at least one MS < 0)\n');
end
fprintf('  P_limit = load at which MS = 0 at the critical point (linear model).\n');
fprintf('  The free end (x = L, M = 0) has no demand: MS is reported as n/a\n');
fprintf('  (NO_DEMAND) rather than an infinite margin.\n\n');

%% 9. Plots
plot_results(analytical, at_sensors, simulated, sensors);

if options.strength_plots
    profile = section_stress_profile(analytical.moment(strength.x == strength.yield.x_critical), ...
                                     section, beam.E);
    P_sweep = linspace(0.01, 1.2, options.sweep_points) * strength.ultimate.P_limit;
    sweep   = load_sweep(beam, section, allowables, P_sweep, x_plot);
    plot_strength_diagnostics(beam, section, analytical, strength, profile, sweep, allowables);
end

%% 10. Optional load-ramp animation
if animation.enable
    animate_load_ramp(beam, section, allowables, x_plot, animation);
end

fprintf('Done. Run run_benchmarks.m to verify against hand calculations.\n');


%% ---------------------------------------------------------------------
% Local functions (used only by this script). Local functions in scripts
% must be placed at the end of the file.
function print_comparison_row(x, predicted, measured)
    difference = measured - predicted;
    if predicted == 0
        fprintf('  %8.4f %12.5f %12.5f %12.5f %10s\n', x, predicted, measured, difference, 'n/a');
    else
        percent_diff = 100 * difference / abs(predicted);
        fprintf('  %8.4f %12.5f %12.5f %12.5f %10.2f\n', x, predicted, measured, difference, percent_diff);
    end
end

function print_strength_row(name, allowable, FS, check)
    fprintf('  %-9s %10.1f %6.2f %13.1f %10.3f %10.3f %9s %9.4f %11.1f\n', ...
            name, allowable / 1e6, FS, allowable / FS / 1e6, check.RF_critical, ...
            check.min_MS, check.status_critical, check.x_critical, check.P_limit);
end
