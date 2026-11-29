function section = section_properties(b, h)
% SECTION_PROPERTIES  Properties of a solid rectangular cross-section.
%
%   section = section_properties(b, h)
%
%   Inputs:
%     b - width  [m]
%     h - height [m], measured in the direction of bending
%
%   Outputs (struct):
%     section.A - cross-sectional area            A = b*h        [m^2]
%     section.I - second moment of area about the
%                 bending (neutral) axis          I = b*h^3/12   [m^4]
%     section.c - distance from neutral axis to
%                 outer fiber                     c = h/2        [m]
%
%   Educational practice project - not validated for engineering design.

    if b <= 0 || h <= 0
        error('section_properties:nonPositive', ...
              'Width b and height h must both be greater than zero.');
    end

    section.A = b * h;
    section.I = b * h^3 / 12;
    section.c = h / 2;
end
