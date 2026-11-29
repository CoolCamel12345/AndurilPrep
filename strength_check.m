function strength = strength_check(beam, analysis, allowables)
% STRENGTH_CHECK  Yield and ultimate margins of safety along the beam.
%
%   strength = strength_check(beam, analysis, allowables)
%
%   Inputs:
%     beam       - v1.0 beam struct (uses P) or a v1.2 beam_model (no P)
%     analysis   - results from cantilever_analysis or beam_analysis
%                  (uses x, stress_top, stress_bottom)
%     allowables - struct from default_allowables (sigma_y, sigma_u, FS_y, FS_u)
%
%   Demand at each x is the larger outer-fiber stress MAGNITUDE:
%       demand(x) = max(|sigma_top(x)|, |sigma_bottom(x)|)
%   Using magnitudes assumes equal tension and compression allowables
%   (true for the placeholder steel). The sign of each fiber is still
%   available in 'analysis' (top = tension, bottom = compression here).
%
%   Limit load factor: stress is linear in the loads, so scaling EVERY load
%   by a factor lambda scales RF by 1/lambda. The factor that brings the
%   critical point to exactly MS = 0 is
%       lambda_limit = 1 + MS_min
%   For a single load P (v1.0 cantilever) this is P_limit = P * (1 + MS_min).
%
%   Outputs (struct):
%     strength.x         - positions [m]
%     strength.demand    - stress magnitude used in the check [Pa]
%     strength.yield     - margin_of_safety output vs sigma_y / FS_y, plus:
%                            .min_MS, .x_critical, .RF_critical,
%                            .status_critical, .load_factor_limit,
%                            .P_limit (NaN if the model has no single P)
%     strength.ultimate  - same, vs sigma_u / FS_u
%     strength.governing - "yield" or "ultimate" (whichever has lower MS)
%     strength.pass      - true if both checks pass everywhere
%
%   Educational practice project - not validated for engineering design.

    strength.x      = analysis.x;
    strength.demand = max(abs(analysis.stress_top), abs(analysis.stress_bottom));

    if isfield(beam, 'P')
        P = beam.P;
    else
        P = NaN;   % general load set: use load_factor_limit instead
    end
    strength.yield    = check_one(strength.demand, strength.x, P, ...
                                  allowables.sigma_y, allowables.FS_y);
    strength.ultimate = check_one(strength.demand, strength.x, P, ...
                                  allowables.sigma_u, allowables.FS_u);

    if strength.ultimate.min_MS < strength.yield.min_MS
        strength.governing = "ultimate";
    else
        strength.governing = "yield";   % also chosen on a tie or if both NaN
    end
    strength.pass = all(strength.yield.pass) && all(strength.ultimate.pass);
end


%% ---------------------------------------------------------------------
% Helper function (only used inside this file)

function check = check_one(demand, x, P, allowable, FS)
    check = margin_of_safety(demand, allowable, FS);

    if all(check.no_demand)
        % Nothing is loaded: no critical point and no meaningful limit load.
        check.min_MS          = NaN;
        check.x_critical      = NaN;
        check.RF_critical     = NaN;
        check.status_critical = "NO_DEMAND";
        check.load_factor_limit = NaN;
        check.P_limit         = NaN;
        return
    end

    [check.min_MS, idx]   = min(check.MS, [], 'omitnan');
    check.x_critical      = x(idx);
    check.RF_critical     = check.RF(idx);
    check.status_critical = check.status(idx);
    check.load_factor_limit = 1 + check.min_MS;
    check.P_limit         = P * check.load_factor_limit;
end
