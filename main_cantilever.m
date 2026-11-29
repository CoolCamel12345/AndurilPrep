%% main_cantilever.m
% Cantilever beam analysis - point load at the free end.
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

%% 2. Validate inputs (stops with an error message if anything is wrong)
validate_inputs(beam, sensors);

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

%% 8. Plots
plot_results(analytical, at_sensors, simulated, sensors);

fprintf('Done. Run run_benchmarks.m to verify against hand calculations.\n');


%% ---------------------------------------------------------------------
% Local function (used only by this script). Local functions in scripts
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
