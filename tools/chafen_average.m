function [averages, rate] = chafen_average(time, data, group_size)
%CHAFEN_AVERAGE Average consecutive samples and differentiate the averages.
%   [AVERAGES, RATE] = CHAFEN_AVERAGE(TIME, DATA, GROUP_SIZE) uses only the
%   arrays supplied by the caller. TIME and DATA must be equally sized real,
%   finite numeric vectors. TIME must be strictly increasing. GROUP_SIZE must
%   be an explicitly supplied positive integer.
%
%   AVERAGES is a two-column matrix [mean_time, mean_data]. Consecutive,
%   non-overlapping groups are used; an incomplete trailing group is omitted.
%   RATE is [later_mean_time, difference_in_mean_data/difference_in_mean_time].
%   RATE is empty when fewer than two complete groups are available. The
%   derivative units are DATA units divided by TIME units.
%
%   The function reads no files, supplies no experimental values, and creates
%   no figures. The caller controls file import, column selection and plots.

    narginchk(3, 3);
    validateattributes(time, {'numeric'}, ...
        {'real', 'vector', 'nonempty', 'finite'}, mfilename, 'time');
    validateattributes(data, {'numeric'}, ...
        {'real', 'vector', 'nonempty', 'finite'}, mfilename, 'data');
    validateattributes(group_size, {'numeric'}, ...
        {'real', 'scalar', 'finite', 'integer', 'positive'}, ...
        mfilename, 'group_size');

    time = double(time(:));
    data = double(data(:));
    if numel(time) ~= numel(data)
        error('battery:AverageSize', ...
            'time and data must contain the same number of samples.');
    end
    if any(diff(time) <= 0)
        error('battery:AverageTime', 'time must be strictly increasing.');
    end

    num_groups = floor(numel(data) / group_size);
    if num_groups == 0
        error('battery:AverageGroup', ...
            'group_size exceeds the number of supplied samples.');
    end
    last_sample = num_groups * group_size;
    time_matrix = reshape(time(1:last_sample), group_size, []);
    data_matrix = reshape(data(1:last_sample), group_size, []);
    time_avg = mean(time_matrix, 1).';
    data_avg = mean(data_matrix, 1).';

    averages = [time_avg, data_avg];
    rate = [time_avg(2:end), diff(data_avg) ./ diff(time_avg)];
end
