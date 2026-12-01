function plot_results(result)
%PLOT_RESULTS Plot an explicit result structure using automatic axis limits.
t = result.time_s;
temperature_C = result.temperature_K - 273.15;
figure('Name','Thermal-pressure model','NumberTitle','off');
subplot(2,2,1);
plot(t, temperature_C); grid on;
xlabel('Time (s)'); ylabel('Temperature (deg C)');
subplot(2,2,2);
plot(t, result.pressure_kPa); grid on;
xlabel('Time (s)'); ylabel('Pressure (kPa)');
legend('Total','Generated gas','Electrolyte vapor','Location','best');
subplot(2,2,3);
plot(t, result.state(:,2:end)); grid on;
xlabel('Time (s)'); ylabel('Reaction fraction');
legend(result.reaction_names, 'Interpreter','none','Location','best');
subplot(2,2,4);
if numel(t) > 1
    plot(temperature_C, gradient(temperature_C,t));
end
grid on; xlabel('Temperature (deg C)'); ylabel('dT/dt (K/s)');
end
