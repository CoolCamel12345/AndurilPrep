function [sum_Fy, sum_M] = equilibrium_residual(model, reactions)
% EQUILIBRIUM_RESIDUAL  Net force and moment on the whole beam (should be zero).
%
%   [sum_Fy, sum_M] = equilibrium_residual(model, reactions)
%
%   Adds up every applied load and every reaction directly from their
%   definitions (independently of the formulas inside beam_reactions):
%     sum_Fy - net vertical force, positive UP [N]
%     sum_M  - net moment about x = 0, positive COUNTERCLOCKWISE [N*m]
%   For a body in static equilibrium both are zero (to round-off).
%
%   Educational practice project - not validated for engineering design.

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
