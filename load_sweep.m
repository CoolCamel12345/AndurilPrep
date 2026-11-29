function sweep = load_sweep(beam, section, allowables, P_values, x)
% LOAD_SWEEP  Minimum margins of safety as the applied load is varied.
%
%   sweep = load_sweep(beam, section, allowables, P_values, x)
%
%   Re-runs the v1.0 analysis and the strength check for each load in
%   P_values (all other inputs unchanged). Used for the margin-sensitivity
%   plot and the load-ramp animation.
%
%   Inputs:
%     beam       - v1.0 beam struct (P is overwritten for each case)
%     section    - from section_properties
%     allowables - from default_allowables
%     P_values   - vector of load magnitudes, each > 0 [N]
%     x          - positions along the beam to check [m]
%
%   Outputs (struct; each field has one entry per load):
%     sweep.P              - loads [N]
%     sweep.max_stress     - peak outer-fiber stress magnitude [Pa]
%     sweep.tip_deflection - deflection at x = L, signed (negative = down) [m]
%     sweep.MS_yield       - minimum yield MS along the beam
%     sweep.MS_ultimate    - minimum ultimate MS along the beam
%     sweep.P_limit_yield    - load at which yield MS = 0 [N]
%     sweep.P_limit_ultimate - load at which ultimate MS = 0 [N]
%
%   Educational practice project - not validated for engineering design.

    if ~isnumeric(P_values) || isempty(P_values) || any(~isfinite(P_values)) || any(P_values <= 0)
        error('load_sweep:invalidLoads', ...
              'P_values must be a non-empty vector of finite loads greater than zero [N].');
    end

    n = numel(P_values);
    sweep.P              = P_values(:)';
    sweep.max_stress     = zeros(1, n);
    sweep.tip_deflection = zeros(1, n);
    sweep.MS_yield       = zeros(1, n);
    sweep.MS_ultimate    = zeros(1, n);

    for k = 1:n
        beam.P   = P_values(k);
        analysis = cantilever_analysis(beam, section, x);
        strength = strength_check(beam, analysis, allowables);

        sweep.max_stress(k)     = analysis.max_stress;
        sweep.tip_deflection(k) = -analysis.max_deflection;
        sweep.MS_yield(k)       = strength.yield.min_MS;
        sweep.MS_ultimate(k)    = strength.ultimate.min_MS;
    end

    % Limit loads are the same for every case (linear model); take the first.
    beam.P   = P_values(1);
    strength = strength_check(beam, cantilever_analysis(beam, section, x), allowables);
    sweep.P_limit_yield    = strength.yield.P_limit;
    sweep.P_limit_ultimate = strength.ultimate.P_limit;
end
