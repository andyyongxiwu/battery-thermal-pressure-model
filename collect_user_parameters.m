function [params, run] = collect_user_parameters(variant)
%COLLECT_USER_PARAMETERS Interactively request every scalar without defaults.
% Expressions and workspace variable names are not evaluated.
[params, run] = user_parameters_template(variant);
fprintf('Enter your own inputs. Units and definitions: docs/PARAMETERS.md\n');
params = fill_fields(params, 'params');
run = fill_fields(run, 'run');
validate_user_parameters(variant, params, run);
end

function value = fill_fields(value, prefix)
names = fieldnames(value);
for k = 1:numel(names)
    name = names{k};
    path = [prefix '.' name];
    if isstruct(value.(name))
        value.(name) = fill_fields(value.(name), path);
    else
        candidate = NaN;
        while ~(isscalar(candidate) && isreal(candidate) && isfinite(candidate))
            candidate = str2double(input([path ' = '], 's'));
            if ~(isscalar(candidate) && isreal(candidate) && isfinite(candidate))
                fprintf('A finite real scalar is required; there is no default.\n');
            end
        end
        value.(name) = candidate;
    end
end
end
