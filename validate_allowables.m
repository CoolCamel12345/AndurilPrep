function validate_allowables(allowables)
% VALIDATE_ALLOWABLES  Check strength allowables and factors of safety.
%
%   validate_allowables(allowables)
%
%   Errors (the calculation stops):
%     - a required field is missing
%     - a value is not a single finite real number
%     - an allowable or factor of safety is zero or negative
%     - ultimate strength is lower than yield strength (physically impossible)
%
%   Warnings (the calculation continues, but the inputs look unusual):
%     - a factor of safety is below 1.0 (the check would allow loads above
%       the allowable)
%     - FS_u is lower than FS_y (aerospace practice normally uses a larger
%       factor on ultimate than on yield)
%
%   Educational practice project - not validated for engineering design.

    required = {'sigma_y', 'sigma_u', 'FS_y', 'FS_u'};
    for k = 1:numel(required)
        if ~isfield(allowables, required{k})
            error('validate_allowables:missingInput', ...
                  'Missing input: allowables.%s is not defined.', required{k});
        end
    end

    check_positive_scalar(allowables.sigma_y, 'allowables.sigma_y (yield strength) [Pa]');
    check_positive_scalar(allowables.sigma_u, 'allowables.sigma_u (ultimate strength) [Pa]');
    check_positive_scalar(allowables.FS_y,    'allowables.FS_y (factor of safety on yield)');
    check_positive_scalar(allowables.FS_u,    'allowables.FS_u (factor of safety on ultimate)');

    if allowables.sigma_u < allowables.sigma_y
        error('validate_allowables:ultimateBelowYield', ...
              ['allowables.sigma_u = %.6g Pa is less than allowables.sigma_y = %.6g Pa. ', ...
               'Ultimate strength cannot be lower than yield strength.'], ...
              allowables.sigma_u, allowables.sigma_y);
    end

    if allowables.FS_y < 1 || allowables.FS_u < 1
        warning('validate_allowables:factorBelowOne', ...
                ['A factor of safety is below 1.0 (FS_y = %.3g, FS_u = %.3g). ', ...
                 'The check will accept stresses above the allowable.'], ...
                allowables.FS_y, allowables.FS_u);
    end

    if allowables.FS_u < allowables.FS_y
        warning('validate_allowables:ultimateFactorBelowYield', ...
                ['FS_u = %.3g is less than FS_y = %.3g. Aerospace practice normally ', ...
                 'uses a larger factor on ultimate than on yield.'], ...
                allowables.FS_u, allowables.FS_y);
    end
end


%% ---------------------------------------------------------------------
% Helper function (only used inside this file)

function check_positive_scalar(value, name)
    if ~isnumeric(value) || ~isscalar(value) || ~isreal(value) || ~isfinite(value)
        error('validate_allowables:invalidValue', ...
              '%s must be a single finite real number.', name);
    end
    if value <= 0
        error('validate_allowables:nonPositive', ...
              '%s must be greater than zero (got %.6g).', name, value);
    end
end
