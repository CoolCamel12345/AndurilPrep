function results = cantilever_analysis(beam, section, x)
% CANTILEVER_ANALYSIS  Closed-form results for a cantilever with a tip load.
%
%   results = cantilever_analysis(beam, section, x)
%
%   Model: fixed at x = 0, free at x = L, downward point load P at x = L.
%   Euler-Bernoulli beam theory (linear elastic, small deflections).
%
%   Inputs:
%     beam    - struct with fields L, E, P   (SI units)
%     section - struct with fields I, c      (from section_properties)
%     x       - vector of positions along the beam, 0 <= x <= L [m]
%
%   Sign conventions:
%     - Deflection positive UPWARD (so this beam deflects negative)
%     - Moment positive when sagging (bottom fiber in tension)
%     - Stress/strain positive in tension
%
%   Equations used:
%     Reactions (equilibrium):  R = P (up),  M_wall = P*L (counterclockwise)
%     Shear force:              V(x) = P
%     Bending moment:           M(x) = -P*(L - x)
%     Bending stress:           sigma(x,y) = -M(x)*y/I
%                               top fiber (y = +c):    sigma_top = -M*c/I
%                               bottom fiber (y = -c): sigma_bot = +M*c/I
%     Surface strain (Hooke):   strain_top = sigma_top / E
%     Deflection:               v(x) = -P*x^2*(3L - x) / (6*E*I)
%     Maximum values:           |M|max     = P*L          (at x = 0)
%                               |sigma|max = P*L*c/I      (at x = 0)
%                               |v|max     = P*L^3/(3EI)  (at x = L)
%
%   Educational practice project - not validated for engineering design.

    P = beam.P;
    L = beam.L;
    E = beam.E;
    I = section.I;
    c = section.c;

    if E * I == 0
        error('cantilever_analysis:zeroStiffness', ...
              'Bending stiffness E*I is zero; deflection cannot be computed.');
    end
    if any(x < 0) || any(x > L)
        error('cantilever_analysis:outsideBeam', ...
              'All positions x must satisfy 0 <= x <= L.');
    end

    % Positions
    results.x = x;

    % Support reactions at the fixed end (x = 0)
    results.reaction_force  = P;       % [N], upward
    results.reaction_moment = P * L;   % [N*m], counterclockwise

    % Internal shear force and bending moment along the beam
    results.shear  = P * ones(size(x));   % [N]
    results.moment = -P * (L - x);        % [N*m], negative = hogging

    % Bending stress at the outer fibers
    results.stress_top    = -results.moment * c / I;   % [Pa], tension
    results.stress_bottom =  results.moment * c / I;   % [Pa], compression

    % Surface bending strain at the top fiber (where a strain gauge would be)
    results.strain_top = results.stress_top / E;       % [m/m]

    % Deflection (positive up, so values are negative)
    results.deflection = -P * x.^2 .* (3*L - x) / (6 * E * I);   % [m]

    % Maximum magnitudes from the closed-form equations
    results.max_moment     = P * L;                  % [N*m]  at x = 0
    results.max_stress     = P * L * c / I;          % [Pa]   at x = 0
    results.max_deflection = P * L^3 / (3 * E * I);  % [m]    at x = L
end
