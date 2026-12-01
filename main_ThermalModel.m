function result = main_ThermalModel(variant, params, run)
%MAIN_THERMALMODEL Solve a historical thermal-pressure variant with user inputs.
% result = main_ThermalModel(variant) prompts for every required scalar.
% result = main_ThermalModel(variant, params, run) uses an explicit configuration.
% No original calibration values or solver settings are supplied.
% Read docs/MODEL_LIMITATIONS.md before interpreting the results.
variant = validatestring(variant, {'baseline','lfp','lfp2','lfp3'});
if nargin == 1
    [params, run] = collect_user_parameters(variant);
elseif nargin ~= 3
    error('BatteryModel:MissingInput', 'Provide a variant, or a variant plus params and run.');
end
validate_user_parameters(variant, params, run);
if strcmp(variant, 'lfp2')
    reactions = {'SEI_d','An_Ele','An_O2','Ele'};
else
    reactions = {'SEI_d','An_Ele','An_O2','An_B','O2_B','Cat','Ele'};
end
y0 = zeros(numel(reactions) + 1, 1);
y0(1) = params.T0_init;
for k = 1:numel(reactions)
    y0(k+1) = params.alpha0.(reactions{k});
end
% Retain the supplied source's integration semantics: no mid-run vent event.
params.vent_triggered = false;
rhs = str2func(['models.' variant '.odes_full']);
pressure = str2func(['models.' variant '.compute_internal_pressure']);
ratesFcn = str2func(['models.' variant '.compute_reaction_rates']);
options = odeset('RelTol', run.RelTol, 'AbsTol', run.AbsTol, 'MaxStep', run.MaxStep);
[t, y] = ode15s(@(time,state) rhs(time,state,params), [0 run.t_end], y0, options);
assert(t(end) >= run.t_end, 'BatteryModel:IncompleteIntegration', ...
    'The ODE solver stopped before the requested end time.');
n = numel(t);
P = zeros(n,3);
Q = zeros(n,numel(reactions));
for i = 1:n
    [P(i,1), P(i,2), P(i,3)] = pressure(y(i,1), y(i,2), params);
    alpha = struct();
    for k = 1:numel(reactions)
        alpha.(reactions{k}) = y(i,k+1);
    end
    % Match the lfp2 ODE's bounded concentrations when computing exported heat.
    if strcmp(variant, 'lfp2')
        for k = 1:numel(reactions)
            name = reactions{k};
            p = params.reaction_params.(name);
            alpha.(name) = min(max(alpha.(name), p.alpha_min), p.alpha_max);
        end
    end
    rates = ratesFcn(alpha, y(i,1), params);
    for k = 1:numel(reactions)
        name = reactions{k};
        Q(i,k) = params.react_mass.(name) * alpha.(name) / params.alpha0.(name) * ...
            params.reaction_dH.(name) * abs(rates.(name));
    end
end
result.variant = variant;
result.time_s = t;
result.state = y;
result.reaction_names = reactions;
result.temperature_K = y(:,1);
result.pressure_kPa = P;
result.reaction_heat_W = Q;
result.total_reaction_heat_W = sum(Q,2);
result.series = table(t, y(:,1), P(:,1), P(:,2), P(:,3), ...
    'VariableNames', {'Time_s','Temperature_K','Pressure_kPa','GasPressure_kPa','VaporPressure_kPa'});
% This flag is an end-of-run diagnostic, NOT a vent onset detector.
result.end_vent_criterion_met = (P(end,1) - params.P_amb) >= params.P_valve;
result.terminal_electrolyte_after_vent = y(end,end);
if result.end_vent_criterion_met
    result.terminal_electrolyte_after_vent = y(end,end) * (1 - params.eta_vent);
end
end
