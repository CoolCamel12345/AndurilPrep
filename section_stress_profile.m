function profile = section_stress_profile(M, section, E, num_points)
% SECTION_STRESS_PROFILE  Bending stress and strain through the section depth.
%
%   profile = section_stress_profile(M, section, E, num_points)
%
%   First principles (Euler-Bernoulli, plane sections remain plane):
%     Strain varies linearly with distance y from the neutral axis:
%         epsilon_x(y) = -y / rho = -M * y / (E * I)
%     Hooke's law gives the stress:
%         sigma_x(y)   =  E * epsilon_x = -M * y / I
%     The neutral axis (y = 0) carries zero stress and strain. The extreme
%     values are at the outer fibers y = +c (top) and y = -c (bottom).
%
%   Sign convention (same as v1.0): y is positive UPWARD from the neutral
%   axis, M is positive when sagging, stress/strain positive in tension.
%   A cantilever with a downward tip load has M < 0 (hogging), so the top
%   (y > 0) is in tension and the bottom (y < 0) is in compression.
%
%   Inputs:
%     M          - bending moment at the chosen x, signed [N*m]
%     section    - struct with fields I, c (from section_properties)
%     E          - Young's modulus [Pa]
%     num_points - number of points through the depth (default 101)
%
%   Outputs (struct):
%     profile.y      - positions through the depth, -c to +c [m]
%     profile.sigma  - bending stress sigma_x(y) [Pa]
%     profile.strain - bending strain epsilon_x(y) [m/m]
%     profile.M      - the moment used [N*m]
%
%   Note: for this solid rectangle the neutral axis is at mid-depth, so
%   both outer fibers are a distance c away. Unsymmetric sections (v1.3)
%   will need separate top and bottom distances.
%
%   Educational practice project - not validated for engineering design.

    if nargin < 4
        num_points = 101;
    end
    if ~isnumeric(M) || ~isscalar(M) || ~isreal(M) || ~isfinite(M)
        error('section_stress_profile:invalidMoment', ...
              'M must be a single finite real number [N*m].');
    end
    if E <= 0 || section.I <= 0 || section.c <= 0
        error('section_stress_profile:nonPositive', ...
              'E, section.I and section.c must all be greater than zero.');
    end

    profile.y      = linspace(-section.c, section.c, num_points);
    profile.sigma  = -M * profile.y / section.I;
    profile.strain = profile.sigma / E;
    profile.M      = M;
end
