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
% v1.1 MARGIN OF SAFETY HAND CALCULATIONS
% (placeholder allowables: sigma_y = 250 MPa, sigma_u = 400 MPa,
%  FS_y = 1.25, FS_u = 1.50;  MS = Allow/(Applied*FS) - 1 = RF/FS - 1)
% -------------------------------------------------------------------------
% 9)  Yield at x = 0 (sigma = 4.8 MPa):
%       RF_y = 250 / 4.8                                      = 52.083333
%       MS_y = 52.083333 / 1.25 - 1 = 41.666667 - 1           = 40.666667
%
% 10) Ultimate at x = 0:
%       RF_u = 400 / 4.8                                      = 83.333333
%       MS_u = 83.333333 / 1.50 - 1 = 55.555556 - 1           = 54.555556
%
% 11) Exactly critical: applied = 200 MPa, allow = 250 MPa, FS = 1.25
%       MS = 250 / (200 * 1.25) - 1 = 250/250 - 1             = 0  -> PASS
%
% 12) Just failing: applied = 210 MPa, allow = 250 MPa, FS = 1.25
%       MS = 250 / (210 * 1.25) - 1 = 250/262.5 - 1           = -0.047619048 -> FAIL
%
% 13) Zero demand (free end, M = 0): MS = NaN, status NO_DEMAND (not +Inf)
%
% 14) Span-wise yield MS at x = L/2 (sigma = 2.4 MPa):
%       MS_y = 250 / (2.4 * 1.25) - 1 = 250/3 - 1             = 82.333333
%     Critical location is x = 0 (largest moment); yield governs because
%     40.67 < 54.56.
%
% 15) Limit loads (stress is linear in P: sigma_max = 6*P*L/(b*h^2)):
%       sigma per newton = 6*0.5/(0.025*0.05^2) = 3/6.25e-5   = 48000 Pa/N
%       P at MS_y = 0:  250e6 / (1.25 * 48000) = 250e6/60000   = 4166.6667 N
%       P at MS_u = 0:  400e6 / (1.50 * 48000) = 400e6/72000   = 5555.5556 N
%     Check via MS:  P_limit = P*(1 + MS) = 100 * 41.666667   = 4166.6667 N
%
% 16) Load sweep at P = 5000 N (between the two limits):
%       MS_y = 4166.6667/5000 - 1                             = -0.16666667 (FAIL)
%       MS_u = 5555.5556/5000 - 1                             =  0.11111111 (PASS)
%
% 17) Cross-section at x = 0 (M = -50 N*m), sigma(y) = -M*y/I:
%       y = +c = +0.025 m:  sigma = 50*0.025/2.6041667e-7    = +4.8e6 Pa (tension)
%       y =  0 (neutral axis):                                 = 0
%       y = -c:                                                = -4.8e6 Pa
%       strain at y = +c: 4.8e6 / 200e9                        = 2.4e-5 (24 microstrain)
% -------------------------------------------------------------------------
% v1.2 GENERAL SUPPORTS AND LOADS - REACTIONS (same section, E = 200 GPa)
% Loads positive DOWNWARD, reactions positive UPWARD, couples CCW positive.
% -------------------------------------------------------------------------
% A) Simply supported, L = 1 m, full UDL w = 1000 N/m:
%       W = 1000 N at x = 0.5;  R_a = R_b = W/2               = 500 N
% B) Simply supported, L = 1 m, P = 1000 N at x = 0.5:     R_a = R_b = 500 N
% C) Simply supported, L = 1 m, P = 1000 N at x = 0.25:
%       R_b = P*a/L = 1000*0.25/1 = 250 N;  R_a = 1000 - 250  = 750 N
% D) Cantilever, L = 0.5 m, full UDL w = 1000 N/m:
%       R = w*L = 500 N;  M_A = W*x_bar = 500*0.25            = 125 N*m (CCW)
% E) Overhang: pin at 0, roller at 0.75, L = 1 m, P = 1000 N at x = 1.0:
%       sum M about pin: R_b*0.75 = 1000*1.0  -> R_b          = 1333.3333 N
%       R_a = 1000 - 1333.3333                                 = -333.3333 N
%       (negative: the pin must pull DOWN to stop the beam lifting off)
% F) Simply supported, L = 1 m, CCW couple C = 100 N*m at x = 0.5:
%       R_b = -C/L = -100 N (down);  R_a = +100 N (up)
%       (the reactions form a clockwise couple that balances C)
% H) Simply supported, L = 1 m, UDL w = 1000 N/m on 0 <= x <= 0.5:
%       W = 500 N at x = 0.25;  R_b = 500*0.25/1 = 125 N;  R_a = 375 N
% -------------------------------------------------------------------------
% v1.2 MOMENT, SLOPE AND DEFLECTION (handbook formulas, EI = 52083.333 N*m^2,
% c/I = 0.025/2.6041667e-7 = 96000 1/m^3 so sigma = 96000 * M)
% -------------------------------------------------------------------------
% A) SS + UDL:   M(L/2) = w*L^2/8 = 1000/8                    = 125 N*m
%                sigma  = 96000 * 125                          = 12.0e6 Pa
%                v(L/2) = 5*w*L^4/(384*E*I) = 5000/20.0e6      = 2.5e-4 m (down)
%                slope at x = 0: w*L^3/(24*E*I) = 1000/1.25e6  = 8.0e-4 rad (down)
% B) SS + center P: M(L/2) = P*L/4 = 1000/4                    = 250 N*m
%                v(L/2) = P*L^3/(48*E*I) = 1000/2.5e6          = 4.0e-4 m (down)
%                V jumps from +500 N to -500 N at x = L/2 (jump = -P)
% C) SS + P at a = 0.25 (b = 0.75):  M = P*a*b/L = 1000*0.25*0.75 = 187.5 N*m
%                v under load = P*a^2*b^2/(3*E*I*L)
%                             = 1000*0.0625*0.5625/156250      = 2.25e-4 m (down)
% D) Cantilever + UDL (L = 0.5): M(0) = -w*L^2/2               = -125 N*m (hogging)
%                v(L) = w*L^4/(8*E*I) = 62.5/416666.67         = 1.5e-4 m (down)
% E) Overhang (span l = 0.75, overhang a = 0.25, P at tip):
%                M at roller = -P*a = -1000*0.25               = -250 N*m (hogging)
%                v(tip) = P*a^2*(l + a)/(3*E*I) = 62.5/156250  = 4.0e-4 m (down)
%                max uplift in span at x = l/sqrt(3)           = 0.4330127 m
%                  v = P*a*l^2/(9*sqrt(3)*E*I)
%                    = 140.625/811898.8                        = 1.7320508e-4 m (UP)
% F) SS + CCW couple C = 100 at L/2:
%                M(L/2-) = R_a*0.5 = 100*0.5                   = +50 N*m
%                M(L/2+) = 50 - C                              = -50 N*m
%                v(L/2) = 0 (antisymmetric deflected shape)
% G) Superposition, A + B together:
%                M(L/2) = 125 + 250 = 375 N*m;  v(L/2) = 2.5e-4 + 4.0e-4 = 6.5e-4 m
% H) SS + UDL on left half: V(x) = R_a - w*x = 0 at x = 375/1000 = 0.375 m
%                M_max = 375*0.375 - 1000*0.375^2/2
%                      = 140.625 - 70.3125                     = 70.3125 N*m
% -------------------------------------------------------------------------
% v1.2 STRENGTH CHECK ON GENERAL BEAMS (placeholder allowables as above)
% -------------------------------------------------------------------------
% A) SS + UDL: sigma_max = 12 MPa at midspan
%       MS_y = 250/(12*1.25) - 1 = 16.666667 - 1               = 15.666667
%       limit load factor lambda_y = 1 + MS_y                  = 16.666667
%       (i.e. w could rise to 16,666.67 N/m before MS_y = 0)
% E) Overhang: |M| is largest over the ROLLER (x = 0.75), not under the load:
%       sigma = 96000 * 250 = 24 MPa
%       MS_y = 250/(24*1.25) - 1 = 8.3333333 - 1               = 7.3333333
%       MS_u = 400/(24*1.50) - 1 = 11.111111 - 1               = 10.111111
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

%% ========================================================================
% v1.1: MARGIN OF SAFETY MATH (hand calculations 9-13 above)
% =========================================================================
allowables = default_allowables();
validate_allowables(allowables);

ms_y = margin_of_safety(results.max_stress, allowables.sigma_y, allowables.FS_y);
ms_u = margin_of_safety(results.max_stress, allowables.sigma_u, allowables.FS_u);
ms_critical = margin_of_safety(200e6, 250e6, 1.25);
ms_failing  = margin_of_safety(210e6, 250e6, 1.25);
ms_mixed    = margin_of_safety([0, 1e-6, 4.8e6], 250e6, 1.25);  % zero, near-zero, real

fprintf('==========================================================================================\n');
fprintf(' v1.1 MARGIN OF SAFETY (placeholder allowables)\n');
fprintf('------------------------------------------------------------------------------------------\n');
fprintf('%-28s %-5s %15s %15s %12s  %s\n', 'Quantity', 'Unit', 'Hand calc', 'MATLAB', 'Rel. error', 'Result');
fprintf('------------------------------------------------------------------------------------------\n');
ms_benchmarks = {
    'RF yield (x=0)',            '-',     52.083333,     ms_y.RF
    'MS yield (x=0)',            '-',     40.666667,     ms_y.MS
    'RF ultimate (x=0)',         '-',     83.333333,     ms_u.RF
    'MS ultimate (x=0)',         '-',     54.555556,     ms_u.MS
    'MS just failing (210 MPa)', '-',     -0.047619048,  ms_failing.MS
};
num_failed = num_failed + check_values(ms_benchmarks, relative_tolerance);

fprintf('------------------------------------------------------------------------------------------\n');
ms_checks = {
    'Baseline yield check passes (MS >= 0)',              ms_y.pass && ms_y.status == "PASS"
    'Exactly critical MS = 0 is PASS (boundary)',         ms_critical.MS == 0 && ms_critical.status == "PASS"
    'MS < 0 is FAIL',                                     ~ms_failing.pass && ms_failing.status == "FAIL"
    'Zero demand gives NaN MS, not +Inf',                 isnan(ms_mixed.MS(1)) && ~isinf(ms_mixed.MS(1))
    'Zero demand flagged NO_DEMAND',                      ms_mixed.status(1) == "NO_DEMAND" && ms_mixed.no_demand(1)
    'Near-zero demand (1e-6 Pa) flagged NO_DEMAND',       ms_mixed.status(2) == "NO_DEMAND" && isnan(ms_mixed.MS(2))
    'Real demand in same array still computed',           ms_mixed.status(3) == "PASS" && abs(ms_mixed.MS(3) - 40.666667) < 1e-5
    'Negative applied stress is rejected',                throws(@() margin_of_safety(-4.8e6, 250e6, 1.25), 'margin_of_safety:negativeApplied')
    'Zero allowable is rejected',                         throws(@() margin_of_safety(4.8e6, 0, 1.25),      'margin_of_safety:nonPositiveAllowable')
    'Negative allowable is rejected',                     throws(@() margin_of_safety(4.8e6, -250e6, 1.25), 'margin_of_safety:nonPositiveAllowable')
    'Zero factor of safety is rejected',                  throws(@() margin_of_safety(4.8e6, 250e6, 0),     'margin_of_safety:nonPositiveFS')
    'Negative factor of safety is rejected',              throws(@() margin_of_safety(4.8e6, 250e6, -1.5),  'margin_of_safety:nonPositiveFS')
    'validate_allowables: sigma_u < sigma_y rejected',    throws(@() validate_allowables(setfield(allowables, 'sigma_u', 200e6)), 'validate_allowables:ultimateBelowYield')
    'validate_allowables: FS_y <= 0 rejected',            throws(@() validate_allowables(setfield(allowables, 'FS_y', 0)),        'validate_allowables:nonPositive')
};
num_failed = num_failed + check_flags(ms_checks);

%% ========================================================================
% v1.1: SPAN-WISE STRENGTH, LIMIT LOADS, LOAD SWEEP, SECTION PROFILE (14-17)
% =========================================================================
strength = strength_check(beam, results, allowables);         % x = [0, L/2, L]
sweep    = load_sweep(beam, section, allowables, [100, 5000, 4166.6666666667], [0, beam.L/2, beam.L]);
profile  = section_stress_profile(results.moment(1), section, beam.E, 3);  % y = [-c, 0, +c]

fprintf('------------------------------------------------------------------------------------------\n');
fprintf(' v1.1 SPAN-WISE STRENGTH, LIMIT LOADS AND CROSS-SECTION PROFILE\n');
fprintf('------------------------------------------------------------------------------------------\n');
span_benchmarks = {
    'MS yield (x=L/2)',          '-',     82.333333,     strength.yield.MS(2)
    'Min MS yield along beam',   '-',     40.666667,     strength.yield.min_MS
    'P limit yield (MS_y=0)',    'N',     4166.6667,     strength.yield.P_limit
    'P limit ultimate (MS_u=0)', 'N',     5555.5556,     strength.ultimate.P_limit
    'Sweep MS_y at 5000 N',      '-',     -0.16666667,   sweep.MS_yield(2)
    'Sweep MS_u at 5000 N',      '-',     0.11111111,    sweep.MS_ultimate(2)
    'Section sigma at y=+c',     'Pa',    4.8e6,         profile.sigma(3)
    'Section sigma at y=-c',     'Pa',    -4.8e6,        profile.sigma(1)
    'Section strain at y=+c',    'm/m',   2.4e-5,        profile.strain(3)
};
num_failed = num_failed + check_values(span_benchmarks, relative_tolerance);

fprintf('------------------------------------------------------------------------------------------\n');
span_checks = {
    'Critical location is the fixed end (x = 0)',        strength.yield.x_critical == 0 && strength.ultimate.x_critical == 0
    'Free end (M = 0) is NO_DEMAND in both checks',      strength.yield.status(3) == "NO_DEMAND" && strength.ultimate.status(3) == "NO_DEMAND"
    'Yield governs for the placeholder allowables',      strength.governing == "yield"
    'Baseline (100 N) passes overall',                   strength.pass
    'Sweep: MS_y = 0 at the yield limit load',           abs(sweep.MS_yield(3)) < 1e-9
    'Sweep: 5000 N fails yield but passes ultimate',     sweep.MS_yield(2) < 0 && sweep.MS_ultimate(2) >= 0
    'Neutral axis (y = 0) has zero stress',              profile.sigma(2) == 0
    'Top fiber tension / bottom compression (hogging)',  profile.sigma(3) > 0 && profile.sigma(1) < 0
    'Profile outer fiber matches v1.0 stress_top',       abs(profile.sigma(3) - results.stress_top(1)) < 1e-6
    'Zero or negative load rejected by load_sweep',      throws(@() load_sweep(beam, section, allowables, [0 100], 0), 'load_sweep:invalidLoads')
};
num_failed = num_failed + check_flags(span_checks);

%% ========================================================================
% v1.2: GENERAL SUPPORTS AND LOADS - REACTIONS AND EQUILIBRIUM (A-H above)
% =========================================================================
ss  = struct('type', 'pin_roller', 'x', [0 1]);     % simply supported, L = 1 m
cases.A = beam_model(1.0, 200e9, 0.025, 0.05, ss, distributed_load(1000, 0, 1));
cases.B = beam_model(1.0, 200e9, 0.025, 0.05, ss, point_load(1000, 0.5));
cases.C = beam_model(1.0, 200e9, 0.025, 0.05, ss, point_load(1000, 0.25));
cases.D = beam_model(0.5, 200e9, 0.025, 0.05, struct('type', 'cantilever'), distributed_load(1000, 0, 0.5));
cases.E = beam_model(1.0, 200e9, 0.025, 0.05, struct('type', 'pin_roller', 'x', [0 0.75]), point_load(1000, 1.0));
cases.F = beam_model(1.0, 200e9, 0.025, 0.05, ss, applied_moment(100, 0.5));
cases.H = beam_model(1.0, 200e9, 0.025, 0.05, ss, distributed_load(1000, 0, 0.5));
case_names = fieldnames(cases);

reac = struct();
for k = 1:numel(case_names)
    validate_beam_model(cases.(case_names{k}));
    reac.(case_names{k}) = beam_reactions(cases.(case_names{k}));
end

fprintf('==========================================================================================\n');
fprintf(' v1.2 GENERAL SUPPORTS AND LOADS - REACTIONS (hand calcs A-H)\n');
fprintf('------------------------------------------------------------------------------------------\n');
fprintf('%-28s %-5s %15s %15s %12s  %s\n', 'Quantity', 'Unit', 'Hand calc', 'MATLAB', 'Rel. error', 'Result');
fprintf('------------------------------------------------------------------------------------------\n');
reaction_benchmarks = {
    'A  SS+UDL: R_a',            'N',     500,           reac.A.force(1)
    'A  SS+UDL: R_b',            'N',     500,           reac.A.force(2)
    'B  SS+center P: R_a',       'N',     500,           reac.B.force(1)
    'C  SS+P at L/4: R_a',       'N',     750,           reac.C.force(1)
    'C  SS+P at L/4: R_b',       'N',     250,           reac.C.force(2)
    'D  Cant+UDL: R',            'N',     500,           reac.D.force(1)
    'D  Cant+UDL: M_A',          'N*m',   125,           reac.D.moment
    'E  Overhang: R_a',          'N',     -333.33333,    reac.E.force(1)
    'E  Overhang: R_b',          'N',     1333.3333,     reac.E.force(2)
    'F  SS+couple: R_a',         'N',     100,           reac.F.force(1)
    'F  SS+couple: R_b',         'N',     -100,          reac.F.force(2)
    'H  SS+half UDL: R_a',       'N',     375,           reac.H.force(1)
    'H  SS+half UDL: R_b',       'N',     125,           reac.H.force(2)
};
num_failed = num_failed + check_values(reaction_benchmarks, relative_tolerance);

% Independent equilibrium check: sum Fy and sum M about x = 0 must vanish
% for every case (computed here from the loads directly, not from
% beam_reactions' formulas).
fprintf('------------------------------------------------------------------------------------------\n');
equilibrium_checks = cell(numel(case_names), 2);
for k = 1:numel(case_names)
    [sum_Fy, sum_M] = equilibrium_residual(cases.(case_names{k}), reac.(case_names{k}));
    scale = 1000;   % N or N*m: every case has loads of order 1 kN
    equilibrium_checks(k, :) = {sprintf('%s  Equilibrium: sum Fy = 0 and sum M = 0', case_names{k}), ...
                                abs(sum_Fy) < 1e-9 * scale && abs(sum_M) < 1e-9 * scale};
end
num_failed = num_failed + check_flags(equilibrium_checks);

fprintf('------------------------------------------------------------------------------------------\n');
m_ok = cases.A;
model_checks = {
    'Overhang pin reaction is negative (pulls down)',     reac.E.force(1) < 0
    'Pure couple: reactions sum to zero force',           abs(sum(reac.F.force)) < 1e-9
    'Support off the beam is rejected',                   throws(@() validate_beam_model(setfield(m_ok, 'supports', struct('type', 'pin_roller', 'x', [0 1.2]))), 'validate_beam_model:supportOffBeam')
    'Pin and roller at the same point rejected',          throws(@() validate_beam_model(setfield(m_ok, 'supports', struct('type', 'pin_roller', 'x', [0.5 0.5]))), 'validate_beam_model:unstableSupports')
    'Unknown support type is rejected',                   throws(@() validate_beam_model(setfield(m_ok, 'supports', struct('type', 'fixed_fixed'))), 'validate_beam_model:invalidSupport')
    'Load off the beam is rejected',                      throws(@() validate_beam_model(setfield(m_ok, 'loads', point_load(100, 1.5))), 'validate_beam_model:loadOffBeam')
    'UDL with x_start >= x_end is rejected',              throws(@() validate_beam_model(setfield(m_ok, 'loads', distributed_load(100, 0.6, 0.4))), 'validate_beam_model:invalidLoad')
    'Empty load list is rejected',                        throws(@() validate_beam_model(setfield(m_ok, 'loads', struct([]))), 'validate_beam_model:noLoads')
};
num_failed = num_failed + check_flags(model_checks);

%% ========================================================================
% v1.2: MOMENT, SLOPE, DEFLECTION, SUPERPOSITION (hand calcs A-H above)
% =========================================================================
sec = section_properties(0.025, 0.05);
cases.G = beam_model(1.0, 200e9, 0.025, 0.05, ss, [distributed_load(1000, 0, 1), point_load(1000, 0.5)]);

rA = beam_analysis(cases.A, sec, [0, 0.5, 1]);
rB = beam_analysis(cases.B, sec, [0, 0.5, 1]);
rB_left = beam_analysis(cases.B, sec, 0.5, 'left');
rC = beam_analysis(cases.C, sec, [0, 0.25, 1]);
rD = beam_analysis(cases.D, sec, [0, 0.5]);
rE = beam_analysis(cases.E, sec, [0, 0.75/sqrt(3), 0.75, 1]);
rF = beam_analysis(cases.F, sec, [0, 0.5, 1]);
rF_left = beam_analysis(cases.F, sec, 0.5, 'left');
rG = beam_analysis(cases.G, sec, [0, 0.5, 1]);
xH = beam_x_grid(cases.H, sec, 50);           % coarse grid on purpose: the
rH = beam_analysis(cases.H, sec, xH);         % V = 0 point must still be found
xE = beam_x_grid(cases.E, sec, 50);

fprintf('------------------------------------------------------------------------------------------\n');
fprintf(' v1.2 MOMENT, SLOPE AND DEFLECTION (Macaulay + superposition vs handbook formulas)\n');
fprintf('------------------------------------------------------------------------------------------\n');
analysis_benchmarks = {
    'A  SS+UDL: M(L/2)',         'N*m',   125,           rA.moment(2)
    'A  SS+UDL: sigma max',      'Pa',    12.0e6,        rA.max_stress
    'A  SS+UDL: |v(L/2)|',       'm',     2.5e-4,        -rA.deflection(2)
    'A  SS+UDL: |slope(0)|',     'rad',   8.0e-4,        -rA.slope(1)
    'B  SS+P: M(L/2)',           'N*m',   250,           rB.moment(2)
    'B  SS+P: |v(L/2)|',         'm',     4.0e-4,        -rB.deflection(2)
    'B  SS+P: V(L/2-)',          'N',     500,           rB_left.shear
    'B  SS+P: V(L/2+)',          'N',     -500,          rB.shear(2)
    'C  P at L/4: M under load', 'N*m',   187.5,         rC.moment(2)
    'C  P at L/4: |v| at load',  'm',     2.25e-4,       -rC.deflection(2)
    'D  Cant+UDL: M(0)',         'N*m',   -125,          rD.moment(1)
    'D  Cant+UDL: |v(L)|',       'm',     1.5e-4,        -rD.deflection(2)
    'E  Overhang: M at roller',  'N*m',   -250,          rE.moment(3)
    'E  Overhang: |v(tip)|',     'm',     4.0e-4,        -rE.deflection(4)
    'E  Overhang: uplift v',     'm',     1.7320508e-4,  rE.deflection(2)
    'F  Couple: M(L/2-)',        'N*m',   50,            rF_left.moment
    'F  Couple: M(L/2+)',        'N*m',   -50,           rF.moment(2)
    'G  A+B: M(L/2)',            'N*m',   375,           rG.moment(2)
    'G  A+B: |v(L/2)|',          'm',     6.5e-4,        -rG.deflection(2)
    'H  Half UDL: x at V = 0',   'm',     0.375,         rH.x_max_moment
    'H  Half UDL: M max',        'N*m',   70.3125,       rH.max_moment
};
num_failed = num_failed + check_values(analysis_benchmarks, relative_tolerance);

% v1.0 regression through the NEW solver: cantilever + tip load must match
% cantilever_analysis point-for-point.
x_reg   = linspace(0, beam.L, 201);
old     = cantilever_analysis(beam, section, x_reg);
new_cant = beam_analysis(beam_model(beam.L, beam.E, beam.b, beam.h, ...
                         struct('type', 'cantilever'), point_load(beam.P, beam.L)), section, x_reg);
match = @(a, b) max(abs(a - b)) <= 1e-9 * max(abs(b));

% Superposition: G analysed in one go must equal A + B analysed separately.
xs  = linspace(0, 1, 101);
sA  = beam_analysis(cases.A, sec, xs);
sB  = beam_analysis(cases.B, sec, xs);
sG  = beam_analysis(cases.G, sec, xs);

[~, iE] = min(abs(xE - 0.75/sqrt(3)));
fprintf('------------------------------------------------------------------------------------------\n');
analysis_checks = {
    'Regression: new solver = v1.0 cantilever (V, M)',   match(new_cant.shear, old.shear) && match(new_cant.moment, old.moment)
    'Regression: new solver = v1.0 cantilever (v, sigma)', match(new_cant.deflection, old.deflection) && match(new_cant.stress_top, old.stress_top)
    'Superposition: M(A+B) = M(A) + M(B) everywhere',    match(sG.moment, sA.moment + sB.moment)
    'Superposition: v(A+B) = v(A) + v(B) everywhere',    match(sG.deflection, sA.deflection + sB.deflection)
    'M = 0 at pinned / free ends (A, B, C, E, F)',       all(abs([rA.moment([1 3]), rB.moment([1 3]), rC.moment([1 3]), rE.moment([1 4]), rF.moment(1)]) < 1e-9)
    'v = 0 at the supports (A, B, E)',                   all(abs([rA.deflection([1 3]), rB.deflection([1 3]), rE.deflection([1 3])]) < 1e-15)
    'Cantilever: slope = 0 and v = 0 at fixed end',      rD.slope(1) == 0 && rD.deflection(1) == 0
    'Couple: v(L/2) = 0 by antisymmetry',                abs(rF.deflection(2)) < 1e-15
    'Overhang: span lifts UP, tip goes DOWN',            rE.deflection(2) > 0 && rE.deflection(4) < 0
    'Grid includes the zero-slope point x = l/sqrt(3)',  abs(xE(iE) - 0.75/sqrt(3)) < 1e-9
    'Point outside the beam is rejected',                throws(@() beam_analysis(cases.A, sec, 1.1), 'beam_analysis:outsideBeam')
};
num_failed = num_failed + check_flags(analysis_checks);

%% ========================================================================
% v1.2: STRENGTH CHECK ON GENERAL BEAMS
% =========================================================================
xA  = beam_x_grid(cases.A, sec, 51);
stA = strength_check(cases.A, beam_analysis(cases.A, sec, xA), allowables);
stE = strength_check(cases.E, beam_analysis(cases.E, sec, xE), allowables);

fprintf('------------------------------------------------------------------------------------------\n');
fprintf(' v1.2 STRENGTH CHECK ON GENERAL BEAMS\n');
fprintf('------------------------------------------------------------------------------------------\n');
general_strength_benchmarks = {
    'A  SS+UDL: min MS yield',   '-',     15.666667,     stA.yield.min_MS
    'A  SS+UDL: load factor y',  '-',     16.666667,     stA.yield.load_factor_limit
    'E  Overhang: min MS yield', '-',     7.3333333,     stE.yield.min_MS
    'E  Overhang: min MS ult',   '-',     10.111111,     stE.ultimate.min_MS
    'E  Overhang: x critical',   'm',     0.75,          stE.yield.x_critical
};
num_failed = num_failed + check_values(general_strength_benchmarks, relative_tolerance);

fprintf('------------------------------------------------------------------------------------------\n');
general_strength_checks = {
    'A  Critical location is midspan',                   abs(stA.yield.x_critical - 0.5) < 1e-12
    'General model has no single P: P_limit is NaN',     isnan(stA.yield.P_limit)
    'v1.0 cantilever: load factor x P = P_limit',        abs(strength.yield.load_factor_limit * beam.P - strength.yield.P_limit) < 1e-9
    'Overhang free tip (M = 0) is NO_DEMAND',            stE.yield.status(end) == "NO_DEMAND"
};
num_failed = num_failed + check_flags(general_strength_checks);

%% ========================================================================
% SUMMARY
% =========================================================================
fprintf('==========================================================================================\n');
if num_failed == 0
    fprintf('ALL BENCHMARKS PASSED (relative tolerance = %.0e)\n', relative_tolerance);
else
    fprintf('%d BENCHMARK(S) FAILED - check the calculations before using the results.\n', num_failed);
end


%% ---------------------------------------------------------------------
% Local functions (used only by this script). Local functions in scripts
% must be placed at the end of the file.

function num_failed = check_values(table, relative_tolerance)
% Print one row per {name, units, hand value, MATLAB value}; return # of FAILs.
    num_failed = 0;
    for k = 1:size(table, 1)
        expected = table{k, 3};
        computed = table{k, 4};
        relative_error = abs(computed - expected) / abs(expected);
        if relative_error <= relative_tolerance
            status = 'PASS';
        else
            status = 'FAIL';
            num_failed = num_failed + 1;
        end
        fprintf('%-28s %-5s %15.6e %15.6e %12.2e  %s\n', ...
                table{k, 1}, table{k, 2}, expected, computed, relative_error, status);
    end
end

function num_failed = check_flags(table)
% Print one row per {description, logical result}; return # of FAILs.
    num_failed = 0;
    for k = 1:size(table, 1)
        if table{k, 2}
            status = 'PASS';
        else
            status = 'FAIL';
            num_failed = num_failed + 1;
        end
        fprintf('%-75s  %s\n', table{k, 1}, status);
    end
end

function tf = throws(fn, expected_id)
% True if calling fn() raises an error with the expected identifier.
    tf = false;
    try
        fn();
    catch err
        tf = strcmp(err.identifier, expected_id);
    end
end

function [sum_Fy, sum_M] = equilibrium_residual(model, reactions)
% Net vertical force (up positive) and net moment about x = 0 (CCW positive)
% of all loads plus reactions. Both must be zero for a body in equilibrium.
    sum_Fy = sum(reactions.force);
    sum_M  = sum(reactions.force .* reactions.x) + reactions.moment;
    for k = 1:numel(model.loads)
        ld = model.loads(k);
        switch ld.type
            case 'point'
                sum_Fy = sum_Fy - ld.value;
                sum_M  = sum_M  - ld.value * ld.x1;     % downward force -> CW about 0
            case 'udl'
                W = ld.value * (ld.x2 - ld.x1);
                sum_Fy = sum_Fy - W;
                sum_M  = sum_M  - W * (ld.x1 + ld.x2) / 2;
            case 'moment'
                sum_M  = sum_M  + ld.value;
        end
    end
end
