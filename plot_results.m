function plot_results(analytical, at_sensors, simulated, sensors)
% PLOT_RESULTS  Plot analytical predictions and simulated measurements.
%
%   plot_results(analytical, at_sensors, simulated, sensors)
%
%   Solid lines   = analytical predictions (closed-form equations)
%   Circles       = analytical predictions at the sensor locations
%   Red markers   = SIMULATED measurements (synthetic, not real test data)
%
%   Values are converted to mm, MPa and microstrain for readability only.
%
%   Educational practice project - not validated for engineering design.

    x = analytical.x;

    figure('Name', 'Cantilever beam analysis (educational practice)', ...
           'Position', [100 100 1100 800]);

    % 1. Shear force
    subplot(3, 2, 1);
    plot(x, analytical.shear, 'b-', 'LineWidth', 1.5);
    grid on;
    xlabel('x [m]');
    ylabel('V [N]');
    title('Shear force V(x)');

    % 2. Bending moment
    subplot(3, 2, 2);
    plot(x, analytical.moment, 'b-', 'LineWidth', 1.5);
    grid on;
    xlabel('x [m]');
    ylabel('M [N\cdotm]');
    title('Bending moment M(x)  (negative = hogging)');

    % 3. Bending stress at top and bottom fibers
    subplot(3, 2, 3);
    plot(x, analytical.stress_top / 1e6, 'b-', 'LineWidth', 1.5);
    hold on;
    plot(x, analytical.stress_bottom / 1e6, 'm--', 'LineWidth', 1.5);
    hold off;
    grid on;
    xlabel('x [m]');
    ylabel('\sigma [MPa]');
    title('Bending stress at outer fibers');
    legend('Top fiber (tension)', 'Bottom fiber (compression)', 'Location', 'best');

    % 4. Deflection: analytical vs simulated
    subplot(3, 2, 4);
    plot(x, analytical.deflection * 1000, 'b-', 'LineWidth', 1.5);
    hold on;
    plot(sensors.x, at_sensors.deflection * 1000, 'bo', 'MarkerSize', 7);
    plot(simulated.x, simulated.deflection * 1000, 'rx', 'MarkerSize', 10, 'LineWidth', 2);
    hold off;
    grid on;
    xlabel('x [m]');
    ylabel('v [mm]');
    title('Deflection v(x)  (negative = downward)');
    legend('Analytical', 'Analytical at sensors', 'SIMULATED (synthetic)', 'Location', 'southwest');

    % 5. Top-fiber strain: analytical vs simulated
    subplot(3, 2, 5);
    plot(x, analytical.strain_top * 1e6, 'b-', 'LineWidth', 1.5);
    hold on;
    plot(sensors.x, at_sensors.strain_top * 1e6, 'bo', 'MarkerSize', 7);
    plot(simulated.x, simulated.strain_top * 1e6, 'rx', 'MarkerSize', 10, 'LineWidth', 2);
    hold off;
    grid on;
    xlabel('x [m]');
    ylabel('\epsilon [\mu\epsilon]');
    title('Top-fiber strain  (positive = tension)');
    legend('Analytical', 'Analytical at sensors', 'SIMULATED (synthetic)', 'Location', 'northeast');

    % 6. Text note
    subplot(3, 2, 6);
    axis off;
    text(0, 0.8, 'Educational practice project only.', 'FontWeight', 'bold');
    text(0, 0.6, 'Red markers are SIMULATED data (synthetic),');
    text(0, 0.5, 'not real experimental measurements.');
    text(0, 0.3, sprintf('Noise: %.1f%% of largest sensor reading, seed = %d', ...
                         sensors.noise_percent, sensors.seed));
end
