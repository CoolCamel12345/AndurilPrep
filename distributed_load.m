function load = distributed_load(w, x_start, x_end)
% DISTRIBUTED_LOAD  Uniform distributed load (UDL) over part or all of the span.
%
%   load = distributed_load(w, x_start, x_end)
%
%   w       - load intensity [N/m], positive DOWNWARD; negative = upward
%   x_start - where the load starts [m]
%   x_end   - where the load ends [m]   (x_start < x_end)
%
%   Statically equivalent to a point load W = w*(x_end - x_start) acting at
%   the middle of the loaded length. That resultant is used for reactions;
%   the full distribution is used for V(x), M(x) and deflection.
%
%   Educational practice project - not validated for engineering design.

    load = struct('type', 'udl', 'value', w, 'x1', x_start, 'x2', x_end);
end
