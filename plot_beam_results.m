function fig = plot_beam_results(model, section, analysis, strength, allowables, title_text)
% PLOT_BEAM_RESULTS  Loading diagram, V/M/v diagrams and strength check (v1.2).
%
%   fig = plot_beam_results(model, section, analysis, strength, allowables, title_text)
%
%   Panels:
%     1. Loading / free-body diagram: supports, applied loads (red) and the
%        computed reactions (green), drawn in their actual directions
%     2. Shear force V(x)            (jumps at point loads and supports)
%     3. Bending moment M(x)         (max |M| marked; jumps at couples)
%     4. Deflection v(x)             (max |v| marked)
%     5. Yield / ultimate margin of safety along the span
%     6. Bending stress sigma_x(y) through the depth at the critical section
%     7. Text summary
%
%   'analysis' should be evaluated on a beam_x_grid so jumps are drawn
%   vertically and the true maxima are included.
%
%   Educational practice project - not validated for engineering design.

    if nargin < 6
        title_text = 'Beam analysis';
    end
    x   = analysis.x;
    L   = model.L;
    ref = [0.55 0.55 0.55];          % neutral gray for both light and dark themes
    col.load     = [0.90 0.20 0.20];
    col.reaction = [0.20 0.70 0.30];

    fig = figure('Name', [title_text ' (educational practice)'], 'Position', [100 50 1250 980]);
    sgtitle(fig, title_text, 'FontWeight', 'bold');

    %% 1. Loading / free-body diagram
    ax = subplot(4, 2, [1 2]);
    hold(ax, 'on');
    draw_beam_diagram(ax, model, analysis.reactions, L, ref, col);
    hold(ax, 'off');
    xlim(ax, [-0.08 * L, 1.08 * L]);
    ylim(ax, [-2.0, 2.0]);
    set(ax, 'YTick', []);
    xlabel(ax, 'x [m]');
    title(ax, 'Loading diagram  (red = applied loads, green = reactions)');
    box(ax, 'on');

    %% 2. Shear force
    subplot(4, 2, 3);
    plot(x, analysis.shear, 'b-', 'LineWidth', 1.5);
    yline(0, '-', 'Color', ref);
    grid on;
    xlabel('x [m]');  ylabel('V [N]');
    title('Shear force V(x) = dM/dx');
    xlim([0 L]);

    %% 3. Bending moment
    subplot(4, 2, 4);
    plot(x, analysis.moment, 'b-', 'LineWidth', 1.5);
    hold on;
    yline(0, '-', 'Color', ref);
    i_m = find(x == analysis.x_max_moment, 1);
    plot(x(i_m), analysis.moment(i_m), 'ro', 'MarkerFaceColor', 'r');
    text(x(i_m), analysis.moment(i_m), sprintf('  |M|_{max} = %.4g N\\cdotm\n  at x = %.4g m', ...
         analysis.max_moment, x(i_m)), 'VerticalAlignment', 'middle', 'FontSize', 9);
    hold off;
    grid on;
    xlabel('x [m]');  ylabel('M [N\cdotm]');
    title('Bending moment M(x)  (positive = sagging)');
    xlim([0 L]);

    %% 4. Deflection
    subplot(4, 2, 5);
    plot(x, analysis.deflection * 1000, 'b-', 'LineWidth', 1.5);
    hold on;
    yline(0, ':', 'Color', ref);
    plot_supports_on_axis(model, ref);
    i_v = find(x == analysis.x_max_deflection, 1);
    plot(x(i_v), analysis.deflection(i_v) * 1000, 'ro', 'MarkerFaceColor', 'r');
    text(x(i_v), analysis.deflection(i_v) * 1000, sprintf('  |v|_{max} = %.4g mm\n  at x = %.4g m', ...
         analysis.max_deflection * 1000, x(i_v)), 'FontSize', 9);
    hold off;
    grid on;
    xlabel('x [m]');  ylabel('v [mm]');
    title('Deflection v(x)  (positive = up)');
    xlim([0 L]);

    %% 5. Margin of safety along the span
    subplot(4, 2, 6);
    plot(x, strength.yield.MS, 'b-', 'LineWidth', 1.5);
    hold on;
    plot(x, strength.ultimate.MS, 'm--', 'LineWidth', 1.5);
    yline(0, 'r-', 'LineWidth', 1.2);
    plot(strength.yield.x_critical, strength.yield.min_MS, 'bo', 'MarkerFaceColor', 'b');
    plot(strength.ultimate.x_critical, strength.ultimate.min_MS, 'ms', 'MarkerFaceColor', 'm');
    hold off;
    grid on;
    xlabel('x [m]');  ylabel('MS [-]');
    title('MS along span  (gaps = no demand)');
    xlim([0 L]);
    ylim(ms_axis_limits([strength.yield.min_MS, strength.ultimate.min_MS]));
    legend(sprintf('Yield (min %.3g)', strength.yield.min_MS), ...
           sprintf('Ultimate (min %.3g)', strength.ultimate.min_MS), ...
           'MS = 0', 'Location', 'northoutside', 'Orientation', 'horizontal');

    %% 6. Stress through the depth at the critical section
    subplot(4, 2, 7);
    x_crit = strength.yield.x_critical;
    if isnan(x_crit)
        M_crit = 0;  x_crit = 0;
    else
        M_crit = analysis.moment(find(x == x_crit, 1));
    end
    profile = section_stress_profile(M_crit, section, model.E);
    s_MPa = profile.sigma / 1e6;
    y_mm  = profile.y * 1000;
    fill([s_MPa, 0, 0], [y_mm, y_mm(end), y_mm(1)], [0.75 0.85 1.0], 'EdgeColor', 'none');
    hold on;
    plot(s_MPa, y_mm, 'b-', 'LineWidth', 1.5);
    yline(0, '-.', 'Neutral axis', 'Color', ref, 'LabelHorizontalAlignment', 'left');
    yline( section.c * 1000, ':', 'Color', ref);
    yline(-section.c * 1000, ':', 'Color', ref);
    hold off;
    grid on;
    xlabel('\sigma_x [MPa]  (positive = tension)');
    ylabel('y [mm]');
    title(sprintf('\\sigma_x(y) = -M y / I at critical x = %.4g m', x_crit));
    smax = max(abs(s_MPa));
    if smax > 0
        xlim(1.2 * smax * [-1 1]);
    end
    ylim(1.25 * section.c * 1000 * [-1 1]);

    %% 7. Summary
    subplot(4, 2, 8);
    axis off;
    r = analysis.reactions;
    lines = {'\bfReactions\rm'};
    for k = 1:numel(r.force)
        lines{end + 1} = sprintf('   %s at x = %.3g m:  %+.4g N', ...
                                 strrep(r.labels{k}, '_', '\_'), r.x(k), r.force(k)); %#ok<AGROW>
    end
    if strcmpi(model.supports.type, 'cantilever')
        lines{end + 1} = sprintf('   M_A (CCW):  %+.4g N\\cdotm', r.moment);
    end
    lines = [lines, {
        sprintf('\\bfMax\\rm |M| = %.4g N\\cdotm,  |\\sigma| = %.4g MPa', analysis.max_moment, analysis.max_stress / 1e6)
        sprintf('\\bfMax\\rm |v| = %.4g mm at x = %.4g m', analysis.max_deflection * 1000, analysis.x_max_deflection)
        sprintf('\\bfMS\\rm yield = %.3g (%s),  ultimate = %.3g (%s)', ...
                strength.yield.min_MS, strength.yield.status_critical, ...
                strength.ultimate.min_MS, strength.ultimate.status_critical)
        sprintf('Governing: %s.  Limit load factor = %.3g', strength.governing, ...
                min(strength.yield.load_factor_limit, strength.ultimate.load_factor_limit))
        sprintf('\\itAllowables: %.0f / %.0f MPa, FS %.2f / %.2f (placeholders)', ...
                allowables.sigma_y / 1e6, allowables.sigma_u / 1e6, allowables.FS_y, allowables.FS_u)
        '\itEducational practice project only.'}'];
    text(0, 1, lines, 'VerticalAlignment', 'top', 'FontSize', 9.5);
end


%% ---------------------------------------------------------------------
% Helper functions (only used inside this file)

function draw_beam_diagram(ax, model, reactions, L, ref, col)
    % Beam
    plot(ax, [0 L], [0 0], '-', 'Color', ref, 'LineWidth', 7);

    % Supports
    switch lower(model.supports.type)
        case 'cantilever'
            plot(ax, [0 0], [-1.2 1.2], '-', 'Color', ref, 'LineWidth', 5);
            for yy = -1.1:0.3:1.1
                plot(ax, [-0.04 0] * L, [yy - 0.15, yy], '-', 'Color', ref);   % hatching
            end
        case 'pin_roller'
            a = model.supports.x(1);  b = model.supports.x(2);
            plot(ax, a, -0.28, '^', 'MarkerSize', 13, 'Color', ref, 'MarkerFaceColor', ref);
            plot(ax, b, -0.22, 'o', 'MarkerSize', 10, 'Color', ref, 'MarkerFaceColor', ref);
            plot(ax, [a a b b] + [-0.03 0.03 -0.03 0.03] * L, [-0.45 -0.45 -0.4 -0.4], ...
                 'LineStyle', 'none');
            plot(ax, a + [-0.03 0.03] * L, [-0.45 -0.45], '-', 'Color', ref, 'LineWidth', 2);
            plot(ax, b + [-0.03 0.03] * L, [-0.40 -0.40], '-', 'Color', ref, 'LineWidth', 2);
    end

    % Applied loads (red)
    for k = 1:numel(model.loads)
        ld = model.loads(k);
        switch ld.type
            case 'point'
                if ld.value >= 0, ys = [1.5 0.12]; else, ys = [-1.5 -0.12]; end
                draw_arrow(ax, ld.x1, ys, col.load);
                text(ax, ld.x1, ys(1), sprintf(' P = %.4g N', abs(ld.value)), ...
                     'Color', col.load, 'VerticalAlignment', 'bottom', 'FontSize', 9);
            case 'udl'
                top = 0.75;
                patch(ax, [ld.x1 ld.x2 ld.x2 ld.x1], [0.1 0.1 top top], col.load, ...
                      'FaceAlpha', 0.15, 'EdgeColor', col.load);
                for xa = linspace(ld.x1, ld.x2, max(3, round(10 * (ld.x2 - ld.x1) / L) + 1))
                    if ld.value >= 0
                        draw_arrow(ax, xa, [top 0.12], col.load, 6);
                    else
                        draw_arrow(ax, xa, [0.12 top], col.load, 6);
                    end
                end
                text(ax, (ld.x1 + ld.x2) / 2, top + 0.1, sprintf('w = %.4g N/m %s', abs(ld.value), ...
                     ternary(ld.value >= 0, '(down)', '(up)')), 'Color', col.load, ...
                     'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 9);
            case 'moment'
                th = linspace(deg2rad(-60), deg2rad(240), 40);
                rx = 0.04 * L;  ry = 0.55;
                if ld.value < 0, th = fliplr(th); end
                plot(ax, ld.x1 + rx * cos(th), ry * sin(th), '-', 'Color', col.load, 'LineWidth', 2);
                head = ternary(ld.value >= 0, '<', '>');
                plot(ax, ld.x1 + rx * cos(th(end)), ry * sin(th(end)), head, ...
                     'Color', col.load, 'MarkerFaceColor', col.load, 'MarkerSize', 7);
                % Label BELOW the beam so it never collides with a UDL label above
                text(ax, ld.x1, -0.7, sprintf('C = %.4g N\\cdotm %s', abs(ld.value), ...
                     ternary(ld.value >= 0, '(CCW)', '(CW)')), 'Color', col.load, ...
                     'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', 'FontSize', 9);
        end
    end

    % Reactions (green), drawn in their actual direction
    for k = 1:numel(reactions.force)
        R = reactions.force(k);
        if abs(R) < 1e-9, continue; end
        if R > 0, ys = [-1.6 -0.55]; else, ys = [-0.55 -1.6]; end
        draw_arrow(ax, reactions.x(k), ys, col.reaction);
        text(ax, reactions.x(k), -1.75, sprintf('%.4g N %s', abs(R), ternary(R > 0, '(up)', '(down)')), ...
             'Color', col.reaction, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', 'FontSize', 9);
    end
    if strcmpi(model.supports.type, 'cantilever') && abs(reactions.moment) > 1e-9
        text(ax, 0.02 * L, 1.35, sprintf('M_A = %.4g N\\cdotm %s', abs(reactions.moment), ...
             ternary(reactions.moment > 0, '(CCW)', '(CW)')), 'Color', col.reaction, 'FontSize', 9);
    end
end

function draw_arrow(ax, x, ys, color, head_size)
% Vertical arrow from ys(1) to ys(2), head at ys(2).
    if nargin < 5, head_size = 9; end
    plot(ax, [x x], ys, '-', 'Color', color, 'LineWidth', 2);
    head = ternary(ys(2) < ys(1), 'v', '^');
    plot(ax, x, ys(2), head, 'Color', color, 'MarkerFaceColor', color, 'MarkerSize', head_size);
end

function plot_supports_on_axis(model, ref)
    if strcmpi(model.supports.type, 'pin_roller')
        plot(model.supports.x, [0 0], '^', 'Color', ref, 'MarkerFaceColor', ref, 'MarkerSize', 8);
    else
        plot(0, 0, 's', 'Color', ref, 'MarkerFaceColor', ref, 'MarkerSize', 8);
    end
end

function limits = ms_axis_limits(min_values)
% Keep MS = 0 and the minimum margins readable; MS grows without bound
% where the stress goes to zero.
    lowest = min(min_values, [], 'omitnan');
    if isnan(lowest)
        limits = [-1, 1];
        return
    end
    limits = [min(-1, lowest - 1), max(1, 3 * (lowest + 1))];
end

function out = ternary(condition, a, b)
    if condition, out = a; else, out = b; end
end
