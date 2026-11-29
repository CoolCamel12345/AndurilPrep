function load = point_load(P, x)
% POINT_LOAD  Concentrated force on the beam.
%
%   load = point_load(P, x)
%
%   P - force [N], positive DOWNWARD (same convention as v1.0); negative = upward
%   x - position along the beam [m], measured from the left end
%
%   Educational practice project - not validated for engineering design.

    load = struct('type', 'point', 'value', P, 'x1', x, 'x2', x);
end
