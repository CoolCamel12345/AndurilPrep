function ms = margin_of_safety(applied, allowable, FS)
% MARGIN_OF_SAFETY  Reserve factor and margin of safety for a stress check.
%
%   ms = margin_of_safety(applied, allowable, FS)
%
%   Equations:
%     Reserve factor:    RF = allowable / applied
%     Margin of safety:  MS = allowable / (applied * FS) - 1  =  RF / FS - 1
%
%   Pass / fail:
%     MS >= 0  -> PASS  (the factored load is at or below the allowable)
%     MS <  0  -> FAIL
%
%   SIGN CONVENTION - inputs are MAGNITUDES:
%     applied   - applied stress magnitude(s), any size array, each >= 0 [Pa]
%                 The caller must pass abs(stress). A negative value is an
%                 ERROR, not silently flipped, because it usually means a
%                 signed stress was passed by mistake.
%     allowable - allowable stress, single value > 0 [Pa]
%     FS        - factor of safety, single value > 0 [-]
%
%   ZERO / NEAR-ZERO DEMAND:
%     If applied <= zero_tol * allowable (zero_tol = 1e-12), there is no
%     meaningful demand at that point (e.g. the free end of a cantilever,
%     where M = 0). MS and RF are returned as NaN with status "NO_DEMAND",
%     instead of a huge (or infinite) positive margin that could be mistaken
%     for a real result. NO_DEMAND points count as passing but are left out
%     when looking for the minimum margin.
%
%   Outputs (struct; arrays are the same size as 'applied'):
%     ms.RF        - reserve factor (NaN where no demand)
%     ms.MS        - margin of safety (NaN where no demand)
%     ms.pass      - logical, true where MS >= 0 or no demand
%     ms.no_demand - logical, true where demand is zero / near zero
%     ms.status    - string array: "PASS", "FAIL" or "NO_DEMAND"
%
%   Educational practice project - not validated for engineering design.

    zero_tol = 1e-12;   % relative to the allowable

    %% Input checks
    if ~isnumeric(applied) || ~isreal(applied) || isempty(applied) || any(~isfinite(applied(:)))
        error('margin_of_safety:invalidApplied', ...
              'applied must be a non-empty array of finite real stress magnitudes [Pa].');
    end
    if any(applied(:) < 0)
        error('margin_of_safety:negativeApplied', ...
              ['applied contains negative values. Pass stress MAGNITUDES, ', ...
               'e.g. margin_of_safety(abs(stress), ...).']);
    end
    check_positive_scalar(allowable, 'allowable', 'margin_of_safety:nonPositiveAllowable');
    check_positive_scalar(FS,        'FS',        'margin_of_safety:nonPositiveFS');

    %% Calculation
    no_demand = applied <= zero_tol * allowable;

    RF = allowable ./ applied;
    RF(no_demand) = NaN;
    MS = RF ./ FS - 1;

    status = repmat("PASS", size(applied));
    status(MS < 0)   = "FAIL";        % NaN < 0 is false, so NO_DEMAND is untouched
    status(no_demand) = "NO_DEMAND";

    ms.RF        = RF;
    ms.MS        = MS;
    ms.pass      = no_demand | MS >= 0;
    ms.no_demand = no_demand;
    ms.status    = status;
end


%% ---------------------------------------------------------------------
% Helper function (only used inside this file)

function check_positive_scalar(value, name, id)
    if ~isnumeric(value) || ~isscalar(value) || ~isreal(value) || ~isfinite(value) || value <= 0
        error(id, '%s must be a single finite real number greater than zero.', name);
    end
end
