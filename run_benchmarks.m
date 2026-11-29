%% run_benchmarks.m
% Benchmark verification: compare MATLAB results with HAND-CALCULATED values.
%
% The expected values below were worked out by hand and are typed in as
% plain numbers. They are NOT produced by any of the project's MATLAB
% functions, so a mistake in cantilever_analysis.m or section_properties.m
% would show up here as a FAIL.
%
% EDUCATIONAL PRACTICE PROJECT ONLY - not validated for engineering design.
%
% -------------------------------------------------------------------------
% HAND CALCULATIONS  (b = 0.025 m, h = 0.05 m, L = 0.5 m, E = 200e9 Pa, P = 100 N)
% -------------------------------------------------------------------------
% 1) Area:            A = b*h = 0.025 * 0.05                 = 1.25e-3 m^2
%
% 2) Second moment:   I = b*h^3/12
%                       = 0.025 * (0.05)^3 / 12
%                       = 0.025 * 1.25e-4 / 12
%                       = 3.125e-6 / 12                       = 2.6041667e-7 m^4
%
% 3) Reaction force:  sum(Fy) = 0  ->  R - P = 0  ->  R = P   = 100 N
%
% 4) Max moment:      sum(M about wall) = 0 -> M_wall = P*L
%                       = 100 * 0.5                           = 50 N*m
%
% 5) Max stress:      sigma = M*c/I = 6*M/(b*h^2)   (since c = h/2, I = b*h^3/12)
%                       = 6 * 50 / (0.025 * 0.05^2)
%                       = 300 / 6.25e-5                       = 4.8e6 Pa (4.8 MPa)
%
% 6) Max deflection:  delta = P*L^3 / (3*E*I)
%                       E*I   = 200e9 * 2.6041667e-7          = 52083.333 N*m^2
%                       3*E*I = 156250 N*m^2
%                       P*L^3 = 100 * 0.125                   = 12.5 N*m^3
%                       delta = 12.5 / 156250                 = 8.0e-5 m (0.080 mm)
%
% 7) Stress at x = L/2: M(L/2) = P*(L - L/2) = 100 * 0.25     = 25 N*m
%                       sigma = 6*25/(0.025*0.05^2) = 150/6.25e-5 = 2.4e6 Pa
%
% 8) Deflection at x = L/2:  v = P*x^2*(3L - x)/(6*E*I)
%                       = 100 * 0.25^2 * (1.5 - 0.25) / (6 * 52083.333)
%                       = 100 * 0.0625 * 1.25 / 312500
%                       = 7.8125 / 312500                     = 2.5e-5 m (downward)
% -------------------------------------------------------------------------

clear; clc;

%% Inputs for the benchmark case
beam.support       = 'cantilever';
beam.L             = 0.5;
beam.b             = 0.025;
beam.h             = 0.05;
beam.E             = 200e9;
beam.P             = 100;
beam.load_position = 0.5;

sensors.x             = beam.L;  % not used for the benchmark, but required by validation
sensors.noise_percent = 0;
sensors.seed          = 1;

%% MATLAB calculations
validate_inputs(beam, sensors);
section = section_properties(beam.b, beam.h);
results = cantilever_analysis(beam, section, [0, beam.L/2, beam.L]);
% results at index 1 -> x = 0, index 2 -> x = L/2, index 3 -> x = L

%% Benchmark table: {name, units, hand-calculated value, MATLAB value}
% Magnitudes are compared (signs are checked separately below).
benchmarks = {
    'Area A',                    'm^2',   1.25e-3,       section.A
    'Second moment I',           'm^4',   2.6041667e-7,  section.I
    'Reaction force R',          'N',     100,           results.reaction_force
    'Max moment |M| (x=0)',      'N*m',   50,            results.max_moment
    'Max stress |sigma| (x=0)',  'Pa',    4.8e6,         results.max_stress
    'Max deflection |v| (x=L)',  'm',     8.0e-5,        results.max_deflection
    'Stress top fiber (x=L/2)',  'Pa',    2.4e6,         results.stress_top(2)
    'Deflection |v| (x=L/2)',    'm',     2.5e-5,        abs(results.deflection(2))
    'Stress top fiber (x=0)',    'Pa',    4.8e6,         results.stress_top(1)
    'Deflection |v| (x=L)',      'm',     8.0e-5,        abs(results.deflection(3))
};

% Relative tolerance. The hand value for I is rounded to 8 significant
% figures, so 1e-6 (0.0001 %) is tight but fair for closed-form equations.
relative_tolerance = 1e-6;

fprintf('==========================================================================================\n');
fprintf(' BENCHMARK VERIFICATION - cantilever with tip load (educational practice project)\n');
fprintf('==========================================================================================\n');
fprintf('%-28s %-5s %15s %15s %12s  %s\n', 'Quantity', 'Unit', 'Hand calc', 'MATLAB', 'Rel. error', 'Result');
fprintf('------------------------------------------------------------------------------------------\n');

num_failed = 0;
for k = 1:size(benchmarks, 1)
    name     = benchmarks{k, 1};
    units    = benchmarks{k, 2};
    expected = benchmarks{k, 3};
    computed = benchmarks{k, 4};

    if expected == 0
        error('run_benchmarks:zeroExpected', ...
              'Benchmark "%s" has an expected value of zero; use an absolute tolerance instead.', name);
    end
    relative_error = abs(computed - expected) / abs(expected);

    if relative_error <= relative_tolerance
        status = 'PASS';
    else
        status = 'FAIL';
        num_failed = num_failed + 1;
    end

    fprintf('%-28s %-5s %15.6e %15.6e %12.2e  %s\n', ...
            name, units, expected, computed, relative_error, status);
end

%% Sign / direction checks (from the physics, not from the equations)
fprintf('------------------------------------------------------------------------------------------\n');
sign_checks = {
    'Tip deflection is downward (negative)',       results.deflection(3) < 0
    'Fixed-end deflection is zero',                results.deflection(1) == 0
    'Top fiber in tension at fixed end (positive)', results.stress_top(1) > 0
    'Bottom fiber in compression at fixed end',    results.stress_bottom(1) < 0
    'Moment is zero at the free end',              results.moment(3) == 0
};
for k = 1:size(sign_checks, 1)
    if sign_checks{k, 2}
        status = 'PASS';
    else
        status = 'FAIL';
        num_failed = num_failed + 1;
    end
    fprintf('%-75s  %s\n', sign_checks{k, 1}, status);
end

fprintf('==========================================================================================\n');
if num_failed == 0
    fprintf('ALL BENCHMARKS PASSED (relative tolerance = %.0e)\n', relative_tolerance);
else
    fprintf('%d BENCHMARK(S) FAILED - check the calculations before using the results.\n', num_failed);
end
