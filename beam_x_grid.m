function x = beam_x_grid(model, section, num_points)
% BEAM_X_GRID  Plotting / evaluation points that include every critical point.
%
%   x = beam_x_grid(model, section, num_points)
%
%   Returns a sorted set of positions made of:
%     1. num_points evenly spaced points from 0 to L
%     2. key points: ends, supports, point loads, couples, UDL start/end
%     3. a point just LEFT of every jump (point load, couple, interior
%        support), so plots show V and M jumping vertically
%     4. every point where V = 0 (dM/dx = 0): a local maximum of |M|.
%        Between key points V is linear (constant w), so each root is
%        found exactly by linear interpolation.
%     5. every point where the slope v' = 0: a local maximum of |v|,
%        found with fzero inside each sign change of the slope.
%   With these points included, max |M| and max |v| from beam_analysis are
%   the true maxima, not limited by grid spacing.
%
%   Educational practice project - not validated for engineering design.

    if nargin < 3
        num_points = 201;
    end
    L     = model.L;
    delta = 1e-9 * L;

    %% Key points and left-of-jump points
    loads = model.loads;
    key = [0, L, [loads.x1], [loads.x2]];
    jumps = [loads([loads.value] ~= 0 & ~strcmp({loads.type}, 'udl')).x1];
    if strcmpi(model.supports.type, 'pin_roller')
        key   = [key, model.supports.x];
        jumps = [jumps, model.supports.x];
    end
    key   = unique(min(max(key, 0), L));
    jumps = jumps(jumps > delta & jumps < L - delta);

    x = unique([linspace(0, L, num_points), key, jumps - delta]);

    %% Zero-shear points (maximum moment), segment by segment
    for i = 1:numel(key) - 1
        x0 = key(i);
        x1 = key(i + 1);
        V0 = beam_analysis(model, section, x0, 'right').shear;
        V1 = beam_analysis(model, section, x1, 'left').shear;
        if V0 * V1 < 0
            x = [x, x0 + (x1 - x0) * V0 / (V0 - V1)]; %#ok<AGROW>
        end
    end

    %% Zero-slope points (maximum deflection)
    x = unique(x);
    slope = beam_analysis(model, section, x).slope;
    tiny  = 1e-12 * max(abs(slope));
    for i = find(slope(1:end-1) .* slope(2:end) < 0 & abs(slope(1:end-1)) > tiny)
        f = @(xx) beam_analysis(model, section, xx).slope;
        x(end + 1) = fzero(f, [x(i), x(i + 1)]); %#ok<AGROW>
    end

    x = unique(x);
end
