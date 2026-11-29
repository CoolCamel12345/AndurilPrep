function fig = plot_strength_diagnostics(beam, section, analysis, strength, profile, sweep, allowables)
% PLOT_STRENGTH_DIAGNOSTICS  v1.1 margin-of-safety and stress diagnostic plots.
%
%   fig = plot_strength_diagnostics(beam, section, analysis, strength, ...
%                                   profile, sweep, allowables)
%
%   Panels:
%     1. Bending moment M(x) and outer-fiber stress |sigma|(x) along the span
%     2. Yield and ultimate margin of safety along the span (MS = 0 line)
%     3. Margin sensitivity: minimum MS vs applied load P (load sweep)
%     4. Bending stress sigma_x(y) through the depth at the critical section
%     5. Bending strain epsilon_x(y) through the depth at the critical section
%     6. Text summary of the check
%
%   MS grows without bound as the stress goes to zero (near the free end),
%   so the MS axes are clipped to keep the region near MS = 0 readable.
%   Points with no demand (NaN) are simply not drawn.
%
%   Values are converted to mm, MPa, kN and microstrain for readability only.
%
%   Educational practice project - not validated for engineering design.

    x = analysis.x;
    ref = [0.55 0.55 0.55];   % neutral gray: readable in light and dark themes
    y_mm = profile.y * 1000;
    c_mm = section.c * 1000;
    allow_y = allowables.sigma_y / allowables.FS_y;   % max stress allowed by yield check
    allow_u = allowables.sigma_u / allowables.FS_u;   % max stress allowed by ultimate check

    fig = figure('Name', 'Margin of safety diagnostics (educational practice)', ...
                 'Position', [120 80 1250 820]);

    %% 1. Moment and stress along the span
    subplot(2, 3, 1);
    yyaxis left;
    plot(x, analysis.moment, 'LineWidth', 1.5);
    ylabel('M [N\cdotm]');
    yyaxis right;
    plot(x, strength.demand / 1e6, '--', 'LineWidth', 1.5);
    ylabel('|\sigma|_{outer fiber} [MPa]');
    grid on;
    xlabel('x [m]');
    title('Moment and outer-fiber stress');
    legend('M(x)  (negative = hogging)', '|\sigma(x)| = |M| c / I', 'Location', 'best');

    %% 2. Margin of safety along the span
    subplot(2, 3, 2);
    plot(x, strength.yield.MS, 'b-', 'LineWidth', 1.5);
    hold on;
    plot(x, strength.ultimate.MS, 'm--', 'LineWidth', 1.5);
    yline(0, 'r-', 'LineWidth', 1.2);
    plot(strength.yield.x_critical, strength.yield.min_MS, 'bo', 'MarkerFaceColor', 'b');
    plot(strength.ultimate.x_critical, strength.ultimate.min_MS, 'ms', 'MarkerFaceColor', 'm');
    hold off;
    grid on;
    xlabel('x [m]');
    ylabel('Margin of safety [-]');
    title(sprintf('MS along span at P = %.0f N', beam.P));
    ylim(ms_axis_limits([strength.yield.min_MS, strength.ultimate.min_MS]));
    legend(sprintf('Yield  (min %.2f)', strength.yield.min_MS), ...
           sprintf('Ultimate  (min %.2f)', strength.ultimate.min_MS), ...
           'MS = 0  (fail below)', 'Location', 'northwest');

    %% 3. Margin sensitivity to load
    subplot(2, 3, 3);
    P_kN = sweep.P / 1000;
    plot(P_kN, sweep.MS_yield, 'b-', 'LineWidth', 1.5);
    hold on;
    plot(P_kN, sweep.MS_ultimate, 'm--', 'LineWidth', 1.5);
    yline(0, 'r-', 'LineWidth', 1.2);
    xline(beam.P / 1000, ':', 'Color', ref, 'LineWidth', 1.5);
    plot(sweep.P_limit_yield / 1000, 0, 'bo', 'MarkerFaceColor', 'b');
    plot(sweep.P_limit_ultimate / 1000, 0, 'ms', 'MarkerFaceColor', 'm');
    hold off;
    grid on;
    xlabel('Applied tip load P [kN]');
    ylabel('Minimum MS [-]');
    title('Margin sensitivity to load');
    ylim([-1, 3]);
    legend('Yield', 'Ultimate', 'MS = 0', sprintf('Current P = %.0f N', beam.P), ...
           sprintf('P_{lim,y} = %.0f N', sweep.P_limit_yield), ...
           sprintf('P_{lim,u} = %.0f N', sweep.P_limit_ultimate), ...
           'Location', 'northeast');

    %% 4. Stress through the depth at the critical section
    subplot(2, 3, 4);
    sigma_MPa = profile.sigma / 1e6;
    fill([sigma_MPa, 0, 0], [y_mm, y_mm(end), y_mm(1)], [0.75 0.85 1.0], 'EdgeColor', 'none');
    hold on;
    plot(sigma_MPa, y_mm, 'b-', 'LineWidth', 1.5);
    yline(0, '-.', 'Neutral axis', 'Color', ref, 'LineWidth', 1.2, 'LabelHorizontalAlignment', 'left');
    yline( c_mm, ':', 'Top fiber (y = +c)', 'Color', ref, 'LabelHorizontalAlignment', 'left');
    yline(-c_mm, ':', 'Bottom fiber (y = -c)', 'Color', ref, ...
          'LabelHorizontalAlignment', 'right', 'LabelVerticalAlignment', 'top');
    % Factored yield allowable, drawn only when it is within the plotted range
    xline( allow_y / 1e6, 'r--', '+\sigma_y / FS_y', 'LabelVerticalAlignment', 'bottom');
    xline(-allow_y / 1e6, 'r--', '-\sigma_y / FS_y', 'LabelVerticalAlignment', 'bottom');
    hold off;
    grid on;
    xlabel('\sigma_x [MPa]  (positive = tension)');
    ylabel('y [mm] from neutral axis');
    title(sprintf('\\sigma_x(y) = -M y / I  at x = %.3g m', strength.yield.x_critical));
    xlim(1.15 * max(abs(sigma_MPa)) * [-1 1]);   % allowable lines may be off-scale
    ylim(1.25 * c_mm * [-1 1]);

    %% 5. Strain through the depth at the critical section
    subplot(2, 3, 5);
    strain_ue = profile.strain * 1e6;
    plot(strain_ue, y_mm, 'b-', 'LineWidth', 1.5);
    hold on;
    yline(0, '-.', 'Neutral axis', 'Color', ref, 'LineWidth', 1.2, 'LabelHorizontalAlignment', 'left');
    yline( c_mm, ':', 'Color', ref);
    yline(-c_mm, ':', 'Color', ref);
    plot(strain_ue([1 end]), y_mm([1 end]), 'bo', 'MarkerFaceColor', 'b');
    hold off;
    grid on;
    xlabel('\epsilon_x [\mu\epsilon]  (positive = tension)');
    ylabel('y [mm] from neutral axis');
    title('\epsilon_x(y) = \sigma_x / E  (linear: plane sections)');
    xlim(1.15 * max(abs(strain_ue)) * [-1 1]);
    ylim(1.25 * c_mm * [-1 1]);

    %% 6. Summary text
    subplot(2, 3, 6);
    axis off;
    lines = {
        '\bfStrength check summary\rm'
        sprintf('P = %.0f N,  |\\sigma|_{max} = %.3f MPa', beam.P, max(strength.demand) / 1e6)
        sprintf('Yield:  \\sigma_y = %.0f MPa, FS = %.2f', allowables.sigma_y / 1e6, allowables.FS_y)
        sprintf('   min MS = %.3f  (%s)', strength.yield.min_MS, strength.yield.status_critical)
        sprintf('Ultimate:  \\sigma_u = %.0f MPa, FS = %.2f', allowables.sigma_u / 1e6, allowables.FS_u)
        sprintf('   min MS = %.3f  (%s)', strength.ultimate.min_MS, strength.ultimate.status_critical)
        sprintf('Governing: %s at x = %.3g m', strength.governing, strength.yield.x_critical)
        ''
        '\itPlaceholder allowables, not design values.'
        '\itEducational practice project only.'
    };
    text(0, 0.95, lines, 'VerticalAlignment', 'top', 'FontSize', 10);
end


%% ---------------------------------------------------------------------
% Helper function (only used inside this file)

function limits = ms_axis_limits(min_values)
% Show MS = 0 and the minimum margins, without letting the large values
% near the free end squash the plot.
    lowest = min(min_values, [], 'omitnan');
    if isnan(lowest)
        limits = [-1, 1];
        return
    end
    limits = [min(-1, lowest - 1), max(1, 3 * (lowest + 1))];
end
