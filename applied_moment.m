function load = applied_moment(C, x)
% APPLIED_MOMENT  Concentrated couple (point moment) on the beam.
%
%   load = applied_moment(C, x)
%
%   C - couple [N*m], positive COUNTERCLOCKWISE (right-hand rule, z out of
%       the page, with x to the right and y up); negative = clockwise
%   x - position along the beam [m]
%
%   A couple has no net force, so it changes the support reactions only
%   through moment equilibrium, and causes a JUMP in M(x) (not in V(x)).
%
%   Educational practice project - not validated for engineering design.

    load = struct('type', 'moment', 'value', C, 'x1', x, 'x2', x);
end
