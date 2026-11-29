function validate_beam_model(model)
% VALIDATE_BEAM_MODEL  Check a general beam model before any calculation.
%
%   validate_beam_model(model)
%
%   Errors (the calculation stops):
%     - a required field is missing, non-numeric, non-finite or non-positive
%     - an unknown support type, or supports that are off the beam
%     - pin and roller at the same point (the beam would be a mechanism:
%       free to rotate about the pin)
%     - no loads, an unknown load type, or a load that is off the beam
%     - a distributed load with x_start >= x_end
%
%   Warnings:
%     - L/h < 10 (Euler-Bernoulli theory ignores shear deformation)
%
%   Educational practice project - not validated for engineering design.

    required = {'L', 'E', 'b', 'h', 'supports', 'loads'};
    for k = 1:numel(required)
        if ~isfield(model, required{k})
            error('validate_beam_model:missingInput', ...
                  'Missing input: model.%s is not defined.', required{k});
        end
    end

    check_positive_scalar(model.L, 'model.L (beam length) [m]');
    check_positive_scalar(model.E, 'model.E (Young''s modulus) [Pa]');
    check_positive_scalar(model.b, 'model.b (section width) [m]');
    check_positive_scalar(model.h, 'model.h (section height) [m]');
    L   = model.L;
    tol = 1e-9 * L;

    %% Supports
    s = model.supports;
    if ~isstruct(s) || ~isfield(s, 'type')
        error('validate_beam_model:invalidSupport', ...
              'model.supports must be a struct with a ''type'' field.');
    end
    switch lower(char(s.type))
        case 'cantilever'
            % Fixed at x = 0; nothing else to check.
        case 'pin_roller'
            if ~isfield(s, 'x') || ~isnumeric(s.x) || numel(s.x) ~= 2 || any(~isfinite(s.x))
                error('validate_beam_model:invalidSupport', ...
                      'pin_roller supports need model.supports.x = [a b] (pin, roller) [m].');
            end
            if any(s.x < -tol) || any(s.x > L + tol)
                error('validate_beam_model:supportOffBeam', ...
                      'Supports at x = [%.6g %.6g] m must lie on the beam (0 to %.6g m).', ...
                      s.x(1), s.x(2), L);
            end
            if s.x(2) - s.x(1) <= tol
                error('validate_beam_model:unstableSupports', ...
                      ['The pin (x = %.6g m) must be to the left of the roller (x = %.6g m). ', ...
                       'Supports at the same point cannot resist rotation (mechanism).'], ...
                      s.x(1), s.x(2));
            end
        otherwise
            error('validate_beam_model:invalidSupport', ...
                  'Unknown support type ''%s''. Use ''cantilever'' or ''pin_roller''.', char(s.type));
    end

    %% Loads
    loads = model.loads;
    if ~isstruct(loads) || isempty(loads) || ~all(isfield(loads, {'type', 'value', 'x1', 'x2'}))
        error('validate_beam_model:noLoads', ...
              ['model.loads must be a non-empty array made with point_load, ', ...
               'distributed_load or applied_moment.']);
    end
    for k = 1:numel(loads)
        ld = loads(k);
        name = sprintf('model.loads(%d) (%s)', k, ld.type);
        if ~isnumeric(ld.value) || ~isscalar(ld.value) || ~isreal(ld.value) || ~isfinite(ld.value)
            error('validate_beam_model:invalidLoad', '%s: value must be a single finite real number.', name);
        end
        if ~isnumeric([ld.x1 ld.x2]) || any(~isfinite([ld.x1 ld.x2]))
            error('validate_beam_model:invalidLoad', '%s: position must be finite.', name);
        end
        if ld.x1 < -tol || ld.x2 > L + tol
            error('validate_beam_model:loadOffBeam', ...
                  '%s at x = %.6g to %.6g m is off the beam (0 to %.6g m).', name, ld.x1, ld.x2, L);
        end
        switch ld.type
            case {'point', 'moment'}
                % single position, already checked
            case 'udl'
                if ld.x2 - ld.x1 <= tol
                    error('validate_beam_model:invalidLoad', ...
                          '%s: x_start (%.6g m) must be less than x_end (%.6g m).', name, ld.x1, ld.x2);
                end
            otherwise
                error('validate_beam_model:invalidLoad', ...
                      'model.loads(%d): unknown load type ''%s''.', k, ld.type);
        end
    end

    %% Slender-beam assumption
    if L / model.h < 10
        warning('validate_beam_model:shortBeam', ...
                ['L/h = %.2f is less than 10. Euler-Bernoulli beam theory ignores ', ...
                 'shear deformation and may be inaccurate for short, deep beams.'], L / model.h);
    end
end


%% ---------------------------------------------------------------------
% Helper function (only used inside this file)

function check_positive_scalar(value, name)
    if ~isnumeric(value) || ~isscalar(value) || ~isreal(value) || ~isfinite(value)
        error('validate_beam_model:invalidValue', '%s must be a single finite real number.', name);
    end
    if value <= 0
        error('validate_beam_model:nonPositive', '%s must be greater than zero (got %.6g).', name, value);
    end
end
