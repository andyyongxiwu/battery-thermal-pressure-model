function [P_kPa, figure_handle] = plot_vapor_pressure(coefficients, T_K)
%PLOT_VAPOR_PRESSURE Evaluate and plot a caller-supplied Antoine curve.
%   [P_KPA, FIGURE_HANDLE] = PLOT_VAPOR_PRESSURE(COEFFICIENTS, T_K) uses
%   COEFFICIENTS = [A, B, C] and the explicitly supplied temperature vector
%   T_K (kelvin). The evaluated expression is
%
%       P_kPa = exp(A - B ./ (T_K + C)) / 1000.
%
%   The exponential is in Pa before conversion to kPa. Use coefficients
%   consistent with this natural-log convention, such as FIT_ANTOINE outputs.
%   P_KPA preserves the shape of T_K. No coefficients, temperature range or
%   sampling grid are supplied by this function. The caller is responsible
%   for restricting temperatures to the validity range of their calibration.

    narginchk(2, 2);
    validateattributes(coefficients, {'numeric'}, ...
        {'real', 'vector', 'numel', 3, 'finite'}, mfilename, 'coefficients');
    validateattributes(T_K, {'numeric'}, ...
        {'real', 'vector', 'nonempty', 'finite', 'positive'}, mfilename, 'T_K');
    coefficients = double(coefficients);
    T_K = double(T_K);
    denominator = T_K + coefficients(3);
    if any(denominator == 0)
        error('battery:VaporSingularity', ...
            'A supplied temperature makes T_K + C equal to zero.');
    end
    P_kPa = exp(coefficients(1) - coefficients(2) ./ denominator) / 1000;
    if any(~isfinite(P_kPa))
        error('battery:VaporOverflow', ...
            'The supplied coefficients and temperatures produce non-finite pressure.');
    end

    figure_handle = figure;
    plot(T_K, P_kPa);
    xlabel('Temperature (K)');
    ylabel('Electrolyte vapor pressure (kPa)');
    title('Antoine vapor-pressure curve');
    grid on;
end
