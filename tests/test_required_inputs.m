function tests = test_required_inputs
%TEST_REQUIRED_INPUTS Verify the release refuses missing private inputs.
tests = functiontests(localfunctions);
end

function test_template_is_unfilled(testCase)
variants = {'baseline','lfp','lfp2','lfp3'};
for k = 1:numel(variants)
    [params, run] = user_parameters_template(variants{k});
    verify_all_nan(testCase, params);
    verify_all_nan(testCase, run);
    verifyError(testCase, @() main_ThermalModel(variants{k},params,run), ...
        'BatteryModel:MissingInput');
end
end

function test_missing_field_is_rejected(testCase)
[params, run] = user_parameters_template('baseline');
params = rmfield(params, 'R_gas');
verifyError(testCase, @() validate_user_parameters('baseline',params,run), ...
    'BatteryModel:MissingInput');
end

function verify_all_nan(testCase, value)
names = fieldnames(value);
for k = 1:numel(names)
    if isstruct(value.(names{k}))
        verify_all_nan(testCase, value.(names{k}));
    else
        verifyTrue(testCase, isnan(value.(names{k})));
    end
end
end
