function validate_inputs(beam, sensors)
% VALIDATE_INPUTS  Check all model inputs before any calculation is done.
%
%   validate_inputs(beam, sensors)
%
%   Stops with a meaningful error message if an input is missing,
%   non-numeric, non-finite, non-positive, or physically inconsistent
%   with this model (cantilever, tip load, bending only).
%
%   Educational practice project - not validated for engineering design.

    %% Check that every required input exists
    required_beam_fields = {'support', 'L', 'b', 'h', 'E', 'P', 'load_position'};
    for k = 1:numel(required_beam_fields)
        if ~isfield(beam, required_beam_fields{k})
            error('validate_inputs:missingInput', ...
                  'Missing input: beam.%s is not defined.', required_beam_fields{k});
        end
    end

    required_sensor_fields = {'x', 'noise_percent', 'seed'};
    for k = 1:numel(required_sensor_fields)
        if ~isfield(sensors, required_sensor_fields{k})
            error('validate_inputs:missingInput', ...
                  'Missing input: sensors.%s is not defined.', required_sensor_fields{k});
        end
    end

    %% Boundary condition
    if ~(ischar(beam.support) || isstring(beam.support)) || ~strcmpi(beam.support, 'cantilever')
        error('validate_inputs:invalidSupport', ...
              ['beam.support must be ''cantilever''. Other boundary conditions ', ...
               'are not implemented in this version.']);
    end

    %% Positive scalar inputs
    check_positive_scalar(beam.L, 'beam.L (beam length) [m]');
    check_positive_scalar(beam.b, 'beam.b (section width) [m]');
    check_positive_scalar(beam.h, 'beam.h (section height) [m]');
    check_positive_scalar(beam.E, 'beam.E (Young''s modulus) [Pa]');
    check_positive_scalar(beam.P, 'beam.P (tip load magnitude) [N]');

    %% Load location: this model's equations are only valid for a tip load
    check_finite_scalar(beam.load_position, 'beam.load_position [m]');
    if abs(beam.load_position - beam.L) > 1e-9 * beam.L
        error('validate_inputs:invalidLoadLocation', ...
              ['beam.load_position = %.6g m, but this model only supports a ', ...
               'point load at the free end (x = L = %.6g m).'], ...
              beam.load_position, beam.L);
    end

    %% Physical consistency: Euler-Bernoulli beam theory needs a slender beam
    % (Rule of thumb: L/h of at least about 10. This is a warning, not an
    %  error, because the calculation can still run.)
    slenderness = beam.L / beam.h;
    if slenderness < 10
        warning('validate_inputs:shortBeam', ...
                ['L/h = %.2f is less than 10. Euler-Bernoulli beam theory ', ...
                 'ignores shear deformation and may be inaccurate for short, ', ...
                 'deep beams.'], slenderness);
    end

    %% Sensor locations
    if ~isnumeric(sensors.x) || isempty(sensors.x) || ~isvector(sensors.x) ...
            || any(~isfinite(sensors.x)) || ~isreal(sensors.x)
        error('validate_inputs:invalidSensors', ...
              'sensors.x must be a non-empty vector of finite real numbers [m].');
    end
    if any(sensors.x < 0) || any(sensors.x > beam.L)
        error('validate_inputs:invalidSensors', ...
              'All sensor locations in sensors.x must lie on the beam (0 <= x <= L = %.6g m).', ...
              beam.L);
    end

    %% Noise level and random seed
    check_finite_scalar(sensors.noise_percent, 'sensors.noise_percent [%]');
    if sensors.noise_percent < 0
        error('validate_inputs:invalidNoise', ...
              'sensors.noise_percent must be zero or positive (got %.6g).', ...
              sensors.noise_percent);
    end

    check_finite_scalar(sensors.seed, 'sensors.seed');
    if sensors.seed < 0 || sensors.seed ~= round(sensors.seed)
        error('validate_inputs:invalidSeed', ...
              'sensors.seed must be a non-negative integer (got %.6g).', sensors.seed);
    end
end


%% ---------------------------------------------------------------------
% Helper functions (only used inside this file)

function check_finite_scalar(value, name)
    if ~isnumeric(value) || ~isscalar(value) || ~isreal(value) || ~isfinite(value)
        error('validate_inputs:invalidValue', ...
              '%s must be a single finite real number.', name);
    end
end

function check_positive_scalar(value, name)
    check_finite_scalar(value, name);
    if value <= 0
        error('validate_inputs:nonPositive', ...
              '%s must be greater than zero (got %.6g).', name, value);
    end
end
