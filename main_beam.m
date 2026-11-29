%% main_beam.m
% General beam analysis (Version 1.2): statically determinate supports with
% any combination of point loads, distributed loads and applied couples.
%
% EDUCATIONAL PRACTICE PROJECT ONLY.
% This tool is NOT validated for real engineering design.
%
% Supports (statically determinate):
%   - 'cantilever'  fixed at x = 0, free at x = L
%   - 'pin_roller'  pin at x = a, roller at x = b
%                   a = 0, b = L -> simply supported; otherwise overhanging
%
% Method: singularity (Macaulay) functions for each load, integrated twice
% with the support conditions, then summed (superposition).
%
% Units: SI throughout (m, N, Pa, N*m). Printouts convert for readability.
%
% Sign conventions:
%   - x from the left end; loads positive DOWNWARD; reactions positive UP
%   - applied couples positive COUNTERCLOCKWISE
%   - V = dM/dx; M positive SAGGING (bottom fiber in tension)
%   - deflection and slope positive UP; stress/strain positive in tension
%
% main_cantilever.m (v1.0/v1.1) is unchanged and is still the reference for
% the cantilever tip-load case, including simulated sensor data and the
% load-ramp animation.

clear; clc; close all;

%% 1. Choose a case (edit here)
%   'simply_supported_udl'    L = 1 m, w = 1000 N/m over the full span
%   'simply_supported_point'  L = 1 m, P = 1000 N at L/4
%   'overhang'                pin 0.2 m, roller 1.0 m, L = 1.2 m: UDL + tip load + couple
%   'cantilever_udl'          L = 0.5 m, w = 1000 N/m over the full span
%   'couple'                  simply supported, 100 N*m CCW couple at midspan
%   'v10_cantilever'          the v1.0 case (100 N tip load) - cross-check
%   'custom'                  build your own in example_case() below
case_name = 'overhang';

model = example_case(case_name);

% Strength allowables: *** PLACEHOLDER VALUES, NOT design allowables ***
allowables = default_allowables();   % 250 / 400 MPa, FS 1.25 / 1.50

num_points = 401;                    % plotting resolution (critical points are always added)

%% 2. Validate inputs
validate_beam_model(model);
validate_allowables(allowables);

%% 3. Section, evaluation points, analysis
section  = section_properties(model.b, model.h);
x        = beam_x_grid(model, section, num_points);   % includes V = 0 and v' = 0 points
analysis = beam_analysis(model, section, x);
strength = strength_check(model, analysis, allowables);
[sum_Fy, sum_M] = equilibrium_residual(model, analysis.reactions);

%% 4. Print results
fprintf('=============================================================\n');
fprintf(' GENERAL BEAM ANALYSIS v1.2 (educational practice project only)\n');
fprintf(' Case: %s\n', case_name);
fprintf('=============================================================\n\n');

fprintf('MODEL\n');
fprintf('  Length L = %.4g m,  b x h = %.4g x %.4g m,  E = %.3g Pa\n', ...
        model.L, model.b, model.h, model.E);
fprintf('  I = %.4e m^4,  c = %.4g m\n', section.I, section.c);
if strcmpi(model.supports.type, 'cantilever')
    fprintf('  Supports: cantilever, fixed at x = 0\n\n');
else
    fprintf('  Supports: pin at x = %.4g m, roller at x = %.4g m\n\n', model.supports.x);
end

fprintf('LOADS (positive = downward / counterclockwise)\n');
for k = 1:numel(model.loads)
    fprintf('  %d. %s\n', k, describe_load(model.loads(k)));
end

fprintf('\nREACTIONS (from sum Fy = 0, sum M = 0; positive = upward / CCW)\n');
r = analysis.reactions;
for k = 1:numel(r.force)
    fprintf('  %-16s at x = %.4g m:  %+10.3f N\n', r.labels{k}, r.x(k), r.force(k));
end
if strcmpi(model.supports.type, 'cantilever')
    fprintf('  %-16s           :  %+10.3f N*m\n', 'M_A (CCW)', r.moment);
end
fprintf('  Equilibrium check: sum Fy = %.2e N, sum M = %.2e N*m (should be ~0)\n\n', sum_Fy, sum_M);

fprintf('MAXIMUM VALUES\n');
fprintf('  |M|max = %.4f N*m at x = %.4g m\n', analysis.max_moment, analysis.x_max_moment);
fprintf('  |sigma|max = %.4f MPa (outer fiber)\n', analysis.max_stress / 1e6);
fprintf('  |v|max = %.5f mm at x = %.4g m\n\n', analysis.max_deflection * 1000, analysis.x_max_deflection);

fprintf('SUPERPOSITION: contribution of each load at the critical section x = %.4g m\n', ...
        analysis.x_max_moment);
i_crit = find(x == analysis.x_max_moment, 1);
fprintf('  %-45s %12s %12s\n', 'Load', 'M [N*m]', 'v [mm]');
for k = 1:numel(model.loads)
    fprintf('  %-45s %12.4f %12.5f\n', describe_load(model.loads(k)), ...
            analysis.per_load(k).moment(i_crit), analysis.per_load(k).deflection(i_crit) * 1000);
end
fprintf('  %-45s %12.4f %12.5f\n\n', 'TOTAL (sum)', analysis.moment(i_crit), analysis.deflection(i_crit) * 1000);

fprintf('-------------------------------------------------------------\n');
fprintf(' STRENGTH CHECK - MARGIN OF SAFETY\n');
fprintf(' Allowables: %s\n', allowables.source);
fprintf('-------------------------------------------------------------\n');
fprintf('  %-9s %10s %6s %10s %10s %9s %9s %12s\n', 'Check', 'Allow[MPa]', 'FS', 'RF', 'MS', ...
        'Status', 'x_crit[m]', 'Load factor');
print_row('Yield',    allowables.sigma_y, allowables.FS_y, strength.yield);
print_row('Ultimate', allowables.sigma_u, allowables.FS_u, strength.ultimate);
fprintf('\n  Governing: %s.  Load factor = multiple of ALL loads at which MS = 0.\n', strength.governing);
fprintf('  Points with M = 0 have no demand (MS = n/a, not infinite).\n\n');

%% 5. Plots
plot_beam_results(model, section, analysis, strength, allowables, ...
                  ['Beam analysis: ' strrep(case_name, '_', ' ')]);

fprintf('Done. Run run_benchmarks.m to verify against hand calculations.\n');


%% ---------------------------------------------------------------------
% Local functions (used only by this script)

function model = example_case(name)
    E = 200e9;  b = 0.025;  h = 0.05;     % same steel section as v1.0
    switch name
        case 'simply_supported_udl'
            model = beam_model(1.0, E, b, h, struct('type', 'pin_roller', 'x', [0 1.0]), ...
                               distributed_load(1000, 0, 1.0));
        case 'simply_supported_point'
            model = beam_model(1.0, E, b, h, struct('type', 'pin_roller', 'x', [0 1.0]), ...
                               point_load(1000, 0.25));
        case 'overhang'
            model = beam_model(1.2, E, b, h, struct('type', 'pin_roller', 'x', [0.2 1.0]), ...
                               [distributed_load(2000, 0, 1.2), ...
                                point_load(1500, 1.2), ...
                                applied_moment(-200, 0.6)]);
        case 'cantilever_udl'
            model = beam_model(0.5, E, b, h, struct('type', 'cantilever'), ...
                               distributed_load(1000, 0, 0.5));
        case 'couple'
            model = beam_model(1.0, E, b, h, struct('type', 'pin_roller', 'x', [0 1.0]), ...
                               applied_moment(100, 0.5));
        case 'v10_cantilever'
            model = beam_model(0.5, E, b, h, struct('type', 'cantilever'), point_load(100, 0.5));
        case 'custom'
            % Build your own: any supports, any number of loads.
            model = beam_model(1.5, E, b, h, struct('type', 'pin_roller', 'x', [0 1.2]), ...
                               [point_load(800, 0.4), ...
                                distributed_load(500, 0.6, 1.5)]);
        otherwise
            error('main_beam:unknownCase', 'Unknown case_name ''%s''.', name);
    end
end

function text_out = describe_load(ld)
    switch ld.type
        case 'point'
            text_out = sprintf('Point load P = %+.4g N at x = %.4g m', ld.value, ld.x1);
        case 'udl'
            text_out = sprintf('UDL w = %+.4g N/m from x = %.4g to %.4g m', ld.value, ld.x1, ld.x2);
        case 'moment'
            text_out = sprintf('Couple C = %+.4g N*m at x = %.4g m', ld.value, ld.x1);
    end
end

function print_row(name, allowable, FS, check)
    fprintf('  %-9s %10.1f %6.2f %10.3f %10.3f %9s %9.4f %12.3f\n', name, allowable / 1e6, FS, ...
            check.RF_critical, check.min_MS, check.status_critical, check.x_critical, ...
            check.load_factor_limit);
end
