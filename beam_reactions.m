function reactions = beam_reactions(model)
% BEAM_REACTIONS  Support reactions from static equilibrium.
%
%   reactions = beam_reactions(model)
%
%   Each load is first replaced by its static resultant:
%     point load P at x:            W = P,                  x_bar = x
%     UDL w from x1 to x2:          W = w*(x2 - x1),         x_bar = (x1 + x2)/2
%     couple C at x:                W = 0, couple C (CCW positive)
%   (W is positive DOWNWARD.)
%
%   Cantilever, fixed at x = 0 (unknowns: R up, M_A counterclockwise):
%     sum Fy = 0:           R   = sum(W)
%     sum M about x = 0:    M_A = sum(W * x_bar) - sum(C)
%
%   Pin at x = a, roller at x = b (unknowns: R_a, R_b, both up):
%     sum M about the pin:  R_b = [sum(W*(x_bar - a)) - sum(C)] / (b - a)
%     sum Fy = 0:           R_a = sum(W) - R_b
%
%   Reactions are computed load-by-load and summed (superposition), so the
%   contribution of every load is also returned.
%
%   Outputs (struct):
%     reactions.x         - positions of the force reactions [m]
%     reactions.force     - force reactions, positive UPWARD [N]
%     reactions.moment    - fixed-end reaction moment, CCW positive [N*m]
%                           (0 for pin_roller supports)
%     reactions.per_load  - one row per load: [force reactions..., moment]
%     reactions.labels    - names of the reactions, for printing
%
%   Educational practice project - not validated for engineering design.

    loads = model.loads;
    n = numel(loads);

    switch lower(char(model.supports.type))
        case 'cantilever'
            reactions.x      = 0;
            reactions.labels = {'R (fixed end)', 'M_A (fixed end, CCW)'};
            per_load = zeros(n, 2);
            for k = 1:n
                [W, x_bar, C] = resultant(loads(k));
                per_load(k, :) = [W, W * x_bar - C];
            end

        case 'pin_roller'
            a = model.supports.x(1);
            b = model.supports.x(2);
            reactions.x      = [a, b];
            reactions.labels = {'R_a (pin)', 'R_b (roller)', 'moment (none)'};
            per_load = zeros(n, 3);
            for k = 1:n
                [W, x_bar, C] = resultant(loads(k));
                R_b = (W * (x_bar - a) - C) / (b - a);
                per_load(k, :) = [W - R_b, R_b, 0];
            end
    end

    reactions.per_load = per_load;
    totals             = sum(per_load, 1);
    reactions.force    = totals(1:end-1);
    reactions.moment   = totals(end);
end


%% ---------------------------------------------------------------------
% Helper function (only used inside this file)

function [W, x_bar, C] = resultant(load)
% Static resultant of one load: downward force W at x_bar, plus couple C (CCW).
    switch load.type
        case 'point'
            W = load.value;  x_bar = load.x1;                  C = 0;
        case 'udl'
            W = load.value * (load.x2 - load.x1);
            x_bar = (load.x1 + load.x2) / 2;                   C = 0;
        case 'moment'
            W = 0;           x_bar = load.x1;                  C = load.value;
    end
end
