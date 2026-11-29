function model = beam_model(L, E, b, h, supports, loads)
% BEAM_MODEL  Collect the inputs for a general statically determinate beam.
%
%   model = beam_model(L, E, b, h, supports, loads)
%
%   L, E, b, h - length [m], Young's modulus [Pa], section width and height [m]
%   supports   - struct, one of:
%                  struct('type', 'cantilever')
%                      fixed at x = 0, free at x = L
%                  struct('type', 'pin_roller', 'x', [a b])
%                      pin at x = a, roller at x = b (0 <= a < b <= L)
%                      a = 0, b = L      -> simply supported
%                      a > 0 and/or b < L -> overhanging beam
%   loads      - array of loads built with point_load, distributed_load
%                and applied_moment, e.g.
%                  [point_load(1000, 0.5), distributed_load(500, 0, 1)]
%
%   Both support types are statically determinate: the reactions follow
%   from equilibrium alone (sum Fy = 0, sum M = 0).
%
%   Educational practice project - not validated for engineering design.

    model.L        = L;
    model.E        = E;
    model.b        = b;
    model.h        = h;
    model.supports = supports;
    model.loads    = loads;
end
