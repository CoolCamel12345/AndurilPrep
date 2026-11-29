function results = beam_analysis(model, section, x, side)
% BEAM_ANALYSIS  V, M, slope, deflection, stress and strain for a general beam.
%
%   results = beam_analysis(model, section, x)
%   results = beam_analysis(model, section, x, 'left')
%
%   Method: singularity (Macaulay) functions + superposition
%   ---------------------------------------------------------
%   <x - a>^n = (x - a)^n for x >= a, and 0 for x < a.
%
%   Each load, together with its own share of the support reactions (from
%   beam_reactions), gives a bending moment written as a sum of terms
%       M(x) = sum( c_i * <x - a_i>^n_i )
%   using the free body to the LEFT of a cut at x (sagging positive):
%       upward force F at a            ->  +F * <x - a>^1
%       downward point load P at a     ->  -P * <x - a>^1
%       downward UDL w from a to b     ->  -w/2 * <x - a>^2 + w/2 * <x - b>^2
%       CCW couple C at a              ->  -C * <x - a>^0
%       CCW fixed-end moment M_A at 0  ->  -M_A * <x>^0
%   Then, from first principles:
%       shear           V(x)    = dM/dx
%       curvature       E*I*v'' = M(x)              (Euler-Bernoulli)
%       slope           E*I*v'  = integral of M + C1
%       deflection      E*I*v   = double integral of M + C1*x + C2
%   The constants C1, C2 come from the support conditions:
%       cantilever:     v(0) = 0 and v'(0) = 0
%       pin/roller:     v(a) = 0 and v(b) = 0
%   The results for all loads are added together (superposition, valid
%   because the model is linear elastic with small deflections).
%
%   Inputs:
%     model   - from beam_model (validate with validate_beam_model first)
%     section - from section_properties (uses I, c)
%     x       - positions to evaluate, 0 <= x <= L [m]
%     side    - 'right' (default) or 'left': which side of a jump in V or M
%               to report at exactly a point load / couple / support.
%               At x = L the value just inside the beam is always reported.
%
%   Sign conventions (same as v1.0):
%     loads positive DOWN, reactions positive UP, couples CCW positive,
%     V = dM/dx, M positive sagging, v and slope positive UP,
%     stress/strain positive in tension.
%
%   Outputs (struct):
%     x, reactions, shear [N], moment [N*m], slope [rad], deflection [m],
%     stress_top, stress_bottom [Pa], strain_top [m/m],
%     max_moment, x_max_moment, max_stress, max_deflection, x_max_deflection
%       (largest MAGNITUDES among the x values given; use beam_x_grid to
%        make sure the true maxima are included),
%     per_load(k).shear / .moment / .slope / .deflection - each load alone.
%
%   Educational practice project - not validated for engineering design.

    if nargin < 4
        side = 'right';
    end
    L = model.L;
    if any(x < -1e-12 * L) || any(x > L * (1 + 1e-12))
        error('beam_analysis:outsideBeam', 'All positions x must satisfy 0 <= x <= L.');
    end
    EI = model.E * section.I;
    if EI <= 0
        error('beam_analysis:zeroStiffness', 'Bending stiffness E*I must be greater than zero.');
    end

    reactions = beam_reactions(model);
    n_loads   = numel(model.loads);

    results.x         = x;
    results.reactions = reactions;
    results.shear      = zeros(size(x));
    results.moment     = zeros(size(x));
    results.slope      = zeros(size(x));
    results.deflection = zeros(size(x));

    for k = 1:n_loads
        terms = [load_terms(model.loads(k)); ...
                 reaction_terms(model.supports, reactions.x, reactions.per_load(k, :))];
        % A force or couple acting exactly at x = L is applied to the end
        % face. It is in equilibrium with (and already included in) the
        % reactions, and it does not change V, M, slope or deflection
        % anywhere inside 0 <= x <= L. Dropping it means the values reported
        % at x = L are those just INSIDE the beam (e.g. V(L) = P for a tip
        % load, M(L) = C for a tip couple), not the zero beyond the end.
        terms(terms(:, 2) >= L * (1 - 1e-12), :) = [];

        [V, M, S_slope, S_defl] = evaluate_terms(terms, x, side);
        [C1, C2] = integration_constants(model.supports, terms);

        one.shear      = V;
        one.moment     = M;
        one.slope      = (S_slope + C1) / EI;
        one.deflection = (S_defl + C1 * x + C2) / EI;
        results.per_load(k) = one;

        results.shear      = results.shear      + one.shear;
        results.moment     = results.moment     + one.moment;
        results.slope      = results.slope      + one.slope;
        results.deflection = results.deflection + one.deflection;
    end

    % Outer-fiber bending stress and strain (same as v1.0)
    c = section.c;
    I = section.I;
    results.stress_top    = -results.moment * c / I;
    results.stress_bottom =  results.moment * c / I;
    results.strain_top    =  results.stress_top / model.E;

    % Largest magnitudes among the evaluated points
    [results.max_moment, i_m]     = max(abs(results.moment));
    results.x_max_moment          = x(i_m);
    results.max_stress            = results.max_moment * c / I;
    [results.max_deflection, i_v] = max(abs(results.deflection));
    results.x_max_deflection      = x(i_v);
end


%% ---------------------------------------------------------------------
% Helper functions (only used inside this file)

function terms = load_terms(load)
% Moment terms [coefficient, a, n] for one applied load.
    switch load.type
        case 'point'
            terms = [-load.value, load.x1, 1];
        case 'udl'
            w = load.value;
            terms = [-w/2, load.x1, 2;
                      w/2, load.x2, 2];
        case 'moment'
            terms = [-load.value, load.x1, 0];
    end
end

function terms = reaction_terms(supports, x_reactions, per_load_row)
% Moment terms for the reactions that balance one load.
    forces = per_load_row(1:end-1);
    terms  = [forces(:), x_reactions(:), ones(numel(forces), 1)];
    if strcmpi(supports.type, 'cantilever')
        terms = [terms; -per_load_row(end), 0, 0];   % fixed-end moment M_A
    end
end

function [V, M, S_slope, S_defl] = evaluate_terms(terms, x, side)
% Sum the Macaulay terms for M, dM/dx and the first two integrals.
    V = zeros(size(x));  M = V;  S_slope = V;  S_defl = V;
    for i = 1:size(terms, 1)
        c = terms(i, 1);  a = terms(i, 2);  n = terms(i, 3);
        M       = M       + c * mac(x, a, n, side);
        if n >= 1
            V   = V       + c * n * mac(x, a, n - 1, side);
        end
        S_slope = S_slope + c * mac(x, a, n + 1, side) / (n + 1);
        S_defl  = S_defl  + c * mac(x, a, n + 2, side) / ((n + 1) * (n + 2));
    end
end

function [C1, C2] = integration_constants(supports, terms)
% Constants of integration from the support (boundary) conditions.
    switch lower(supports.type)
        case 'cantilever'
            % v'(0) = 0 and v(0) = 0. Every integrated term vanishes at x = 0
            % (all a >= 0 and powers >= 1), so both constants are zero.
            C1 = 0;
            C2 = 0;
        case 'pin_roller'
            % v(a) = 0 and v(b) = 0:
            %   S(a) + C1*a + C2 = 0
            %   S(b) + C1*b + C2 = 0
            a = supports.x(1);
            b = supports.x(2);
            [~, ~, ~, S] = evaluate_terms(terms, [a, b], 'right');
            C1 = -(S(2) - S(1)) / (b - a);
            C2 = -S(1) - C1 * a;
    end
end

function y = mac(x, a, n, side)
% Macaulay bracket <x - a>^n. For n = 0 it is a unit step; 'side' sets
% whether the step is already "on" exactly at x = a (right-hand limit).
    if n == 0
        if strcmp(side, 'left')
            y = double(x > a);
        else
            y = double(x >= a);
        end
    else
        y = (x > a) .* (x - a).^n;
    end
end
