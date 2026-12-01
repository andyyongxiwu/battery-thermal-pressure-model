function [coefficients, diagnostics] = fit_antoine(tP, P_MPa, tT, T_C, fit)
%FIT_ANTOINE Fit user-supplied, unsynchronised pressure/temperature records.
%   [COEFFICIENTS, DIAGNOSTICS] = FIT_ANTOINE(tP, P_MPa, tT, T_C, FIT)
%   aligns pressure P_MPa (MPa) at times tP (s) with temperature T_C (degrees
%   Celsius) at times tT (s), then fits the natural-log Antoine expression
%
%       P_kPa = exp(A - B / (T_K + C)) / 1000.
%
%   COEFFICIENTS is the row vector [A, B, C]. The exponential is in Pa before
%   conversion to kPa; B and C use kelvin. Coefficients from an expression
%   whose exponential is already in kPa must not be used interchangeably.
%
%   FIT must be a scalar structure with every field explicitly supplied:
%     p0, lb, ub                 Three-element vectors ordered [A, B, C].
%     MaxFunctionEvaluations     Positive integer evaluation limit.
%     FunctionTolerance          Positive function convergence tolerance.
%     StepTolerance              Positive step convergence tolerance.
%   No calibration values, bounds, starting points or numeric solver defaults
%   are supplied by this function. Other lsqcurvefit controls retain MATLAB's
%   own behaviour. Requires Optimization Toolbox (lsqcurvefit/optimoptions).
%
%   Processing matches the source workflow: remove non-finite sample pairs,
%   sort each record, keep the first sample at each duplicate time, construct
%   the union time axis within their overlap and linearly interpolate. Keep
%   positive pressure samples, restrict to the first pressure maximum, and
%   retain only points at or above all preceding retained pressure values.
%   The least-squares residual is defined in natural-log pressure. No numeric
%   monotonicity tolerance is inserted. No files or plots are created.
%
%   DIAGNOSTICS contains the aligned records, selected fitting records,
%   predicted pressure, log residuals and lsqcurvefit termination information.
%   A successful optimizer exit alone does not establish physical validity.

    narginchk(5, 5);
    validateattributes(tP, {'numeric'}, {'real', 'vector', 'nonempty'}, ...
        mfilename, 'tP');
    validateattributes(P_MPa, {'numeric'}, {'real', 'vector', 'nonempty'}, ...
        mfilename, 'P_MPa');
    validateattributes(tT, {'numeric'}, {'real', 'vector', 'nonempty'}, ...
        mfilename, 'tT');
    validateattributes(T_C, {'numeric'}, {'real', 'vector', 'nonempty'}, ...
        mfilename, 'T_C');
    if ~isstruct(fit) || ~isscalar(fit)
        error('battery:FitOptions', 'fit must be a scalar structure.');
    end
    required = {'p0', 'lb', 'ub', 'MaxFunctionEvaluations', ...
        'FunctionTolerance', 'StepTolerance'};
    missing = required(~isfield(fit, required));
    if ~isempty(missing)
        error('battery:FitOptions', 'Missing explicitly required fit fields: %s.', ...
            strjoin(missing, ', '));
    end
    validateattributes(fit.p0, {'numeric'}, ...
        {'real', 'vector', 'numel', 3, 'finite'}, mfilename, 'fit.p0');
    validateattributes(fit.lb, {'numeric'}, ...
        {'real', 'vector', 'numel', 3, 'nonnan'}, mfilename, 'fit.lb');
    validateattributes(fit.ub, {'numeric'}, ...
        {'real', 'vector', 'numel', 3, 'nonnan'}, mfilename, 'fit.ub');
    validateattributes(fit.MaxFunctionEvaluations, {'numeric'}, ...
        {'real', 'scalar', 'finite', 'integer', 'positive'}, ...
        mfilename, 'fit.MaxFunctionEvaluations');
    validateattributes(fit.FunctionTolerance, {'numeric'}, ...
        {'real', 'scalar', 'finite', 'positive'}, ...
        mfilename, 'fit.FunctionTolerance');
    validateattributes(fit.StepTolerance, {'numeric'}, ...
        {'real', 'scalar', 'finite', 'positive'}, ...
        mfilename, 'fit.StepTolerance');

    p0 = double(fit.p0(:).');
    lb = double(fit.lb(:).');
    ub = double(fit.ub(:).');
    if any(lb >= ub) || any(p0 < lb | p0 > ub)
        error('battery:FitBounds', ...
            'Require lb < ub elementwise and lb <= p0 <= ub.');
    end

    [tP, P_MPa] = clean_record(tP, P_MPa, 'pressure');
    [tT, T_C] = clean_record(tT, T_C, 'temperature');
    tmin = max(min(tP), min(tT));
    tmax = min(max(tP), max(tT));
    if tmin >= tmax
        error('battery:FitOverlap', 'The records must overlap over a time interval.');
    end
    t_union = unique([tP; tT]);
    t_union = t_union(t_union >= tmin & t_union <= tmax);
    pressure = interp1(tP, P_MPa, t_union, 'linear') * 1000;
    temperature = interp1(tT, T_C, t_union, 'linear') + 273.15;
    valid = isfinite(pressure) & isfinite(temperature) & pressure > 0;
    t = t_union(valid);
    pressure = pressure(valid);
    temperature = temperature(valid);
    if isempty(t) || any(temperature <= 0)
        error('battery:FitData', ...
            'Need positive finite pressure and positive absolute temperature.');
    end

    [~, imax] = max(pressure);
    indices = (1:imax).';
    indices = indices(pressure(indices) >= cummax(pressure(indices)));
    t_fit = t(indices);
    T_fit = temperature(indices);
    P_fit = pressure(indices);
    if numel(T_fit) < numel(p0) || numel(unique(T_fit)) < numel(p0)
        error('battery:FitSamples', ...
            'Need at least three distinct fitting temperatures before the pressure peak.');
    end
    if any(-T_fit >= lb(3) & -T_fit <= ub(3))
        error('battery:FitSingularity', ...
            'The supplied C bounds allow T_K + C = 0 at a fitting temperature.');
    end

    log_model = @(p, temp) p(1) - p(2) ./ (temp + p(3)) - log(1000);
    options = optimoptions('lsqcurvefit', 'Display', 'off', ...
        'MaxFunctionEvaluations', fit.MaxFunctionEvaluations, ...
        'FunctionTolerance', fit.FunctionTolerance, ...
        'StepTolerance', fit.StepTolerance);
    [coefficients, resnorm, residual, exitflag, output, lambda, jacobian] = ...
        lsqcurvefit(log_model, p0, T_fit, log(P_fit), lb, ub, options);
    coefficients = coefficients(:).';

    diagnostics.aligned_time_s = t;
    diagnostics.aligned_temperature_K = temperature;
    diagnostics.aligned_pressure_kPa = pressure;
    diagnostics.fit_time_s = t_fit;
    diagnostics.fit_temperature_K = T_fit;
    diagnostics.fit_pressure_kPa = P_fit;
    diagnostics.predicted_fit_pressure_kPa = exp(log_model(coefficients, T_fit));
    diagnostics.log_residuals = residual;
    diagnostics.resnorm = resnorm;
    diagnostics.exitflag = exitflag;
    diagnostics.output = output;
    diagnostics.lambda = lambda;
    diagnostics.jacobian = jacobian;
end

function [time, values] = clean_record(time, values, label)
    time = double(time(:));
    values = double(values(:));
    if numel(time) ~= numel(values)
        error('battery:FitRecordSize', ...
            'The %s times and values must have equal lengths.', label);
    end
    valid = isfinite(time) & isfinite(values);
    time = time(valid);
    values = values(valid);
    [time, order] = sort(time);
    values = values(order);
    [time, first] = unique(time, 'stable');
    values = values(first);
    if numel(time) < 2
        error('battery:FitRecordSamples', ...
            'The %s record needs at least two finite, distinct sample times.', label);
    end
end
