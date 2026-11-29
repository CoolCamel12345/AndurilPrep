function allowables = default_allowables()
% DEFAULT_ALLOWABLES  Placeholder strength allowables and factors of safety.
%
%   allowables = default_allowables()
%
%   *** PLACEHOLDER VALUES - CONFIGURABLE DEFAULTS ONLY ***
%   These are generic textbook numbers for a mild structural steel (roughly
%   ASTM A36-like). They are NOT design allowables from a certified source
%   (e.g. MMPDS) and NOT a customer- or program-specified factor of safety.
%   Override any field in main_cantilever.m before using different values.
%
%   Outputs (struct, SI units):
%     allowables.sigma_y - tensile yield strength          250e6 Pa (250 MPa)
%     allowables.sigma_u - ultimate tensile strength       400e6 Pa (400 MPa)
%     allowables.FS_y    - factor of safety on yield       1.25
%     allowables.FS_u    - factor of safety on ultimate    1.50
%     allowables.source  - text label describing where the values came from
%
%   Assumption: the material is isotropic and has the same allowable in
%   tension and compression, so the same check applies to both outer fibers.
%
%   Educational practice project - not validated for engineering design.

    allowables.sigma_y = 250e6;   % [Pa]
    allowables.sigma_u = 400e6;   % [Pa]
    allowables.FS_y    = 1.25;    % [-]
    allowables.FS_u    = 1.50;    % [-]
    allowables.source  = 'PLACEHOLDER: generic structural steel, not a design allowable';
end
