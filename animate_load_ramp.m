function out = animate_load_ramp(beam, section, allowables, x, opts)
% ANIMATE_LOAD_RAMP  Animate a progressively applied tip load (optional).
%
%   out = animate_load_ramp(beam, section, allowables, x, opts)
%
%   Ramps the tip load from near zero up to opts.P_max_factor times the
%   ultimate limit load (the load at which MS_ultimate = 0) and shows, frame
%   by frame:
%     - the deflected shape v(x) with the load arrow (color = check status)
%     - peak outer-fiber stress vs load, with the factored allowables
%     - yield and ultimate minimum MS vs load, crossing MS = 0
%
%   IMPORTANT: the analysis is linear elastic. Once the actual peak stress
%   exceeds sigma_y (unfactored), real steel would yield and the results
%   are no longer physically valid. The animation keeps going for
%   illustration but labels that region clearly.
%
%   Options (opts struct; any missing field uses the default):
%     num_frames   - number of load steps                         (60)
%     P_max_factor - final load as a multiple of the ultimate
%                    limit load                                   (1.2)
%     export       - 'none', 'gif' or 'mp4'                       ('none')
%     filename     - output file name; extension is added if
%                    missing                                      ('load_ramp')
%     frame_delay  - pause between live frames [s]                (0.05)
%
%   Output (struct):
%     out.sweep - load_sweep results for every frame
%     out.file  - full path of the exported file ('' if none)
%     out.fig   - figure handle
%
%   GIF export uses exportgraphics (R2022a+). MP4 uses VideoWriter, which
%   needs a platform that supports the 'MPEG-4' profile (macOS / Windows).
%
%   Educational practice project - not validated for engineering design.

    if nargin < 5
        opts = struct();
    end
    opts = apply_defaults(opts);

    %% Precompute every frame (cheap: closed-form equations)
    strength0 = strength_check(beam, cantilever_analysis(beam, section, x), allowables);
    P_max     = opts.P_max_factor * strength0.ultimate.P_limit;
    P_values  = linspace(P_max / opts.num_frames, P_max, opts.num_frames);
    sweep     = load_sweep(beam, section, allowables, P_values, x);

    P_kN       = P_values / 1000;
    stress_MPa = sweep.max_stress / 1e6;
    allow_y    = allowables.sigma_y / allowables.FS_y / 1e6;
    allow_u    = allowables.sigma_u / allowables.FS_u / 1e6;
    sigma_y    = allowables.sigma_y / 1e6;
    P_yield_actual = allowables.sigma_y / (sweep.max_stress(1) / P_values(1));  % sigma = sigma_y, no FS

    %% Figure layout
    fig = figure('Name', 'Load ramp animation (educational practice)', ...
                 'Position', [150 100 1100 750]);
    ref = [0.55 0.55 0.55];
    colors.pass  = [0.20 0.70 0.30];
    colors.yield = [0.95 0.60 0.10];
    colors.fail  = [0.90 0.15 0.15];

    % Top: deflected shape
    ax1 = subplot(2, 2, [1 2]);
    hold(ax1, 'on');
    plot(ax1, [0 0], [-1 1] * 1.3 * max(abs(sweep.tip_deflection)) * 1000, ...
         '-', 'Color', ref, 'LineWidth', 6);                       % wall
    plot(ax1, [0 beam.L], [0 0], ':', 'Color', ref);               % undeformed
    h_beam  = plot(ax1, x, zeros(size(x)), '-', 'LineWidth', 4, 'Color', colors.pass);
    % Load arrow drawn as a shaft + triangle marker. (quiver heads distort
    % because the axes mix m horizontally with mm vertically.)
    h_shaft = plot(ax1, [beam.L beam.L], [0 0], '-', 'Color', colors.fail, 'LineWidth', 2.5);
    h_head  = plot(ax1, beam.L, 0, 'v', 'Color', colors.fail, ...
                   'MarkerFaceColor', colors.fail, 'MarkerSize', 10);
    hold(ax1, 'off');
    grid(ax1, 'on');
    xlim(ax1, [-0.05 * beam.L, 1.1 * beam.L]);
    ylim(ax1, [-1.3, 0.3] * max(abs(sweep.tip_deflection)) * 1000);
    xlabel(ax1, 'x [m]');
    ylabel(ax1, 'v [mm]  (true scale in mm)');
    h_title = title(ax1, '');

    % Bottom left: peak stress vs load
    ax2 = subplot(2, 2, 3);
    hold(ax2, 'on');
    yline(ax2, allow_y, '--', '\sigma_y / FS_y', 'Color', colors.yield, 'LineWidth', 1.2);
    yline(ax2, allow_u, '--', '\sigma_u / FS_u', 'Color', colors.fail,  'LineWidth', 1.2);
    yline(ax2, sigma_y, ':',  '\sigma_y (elastic limit)', 'Color', ref, 'LineWidth', 1.2, ...
          'LabelHorizontalAlignment', 'left');
    h_stress     = plot(ax2, NaN, NaN, 'b-', 'LineWidth', 1.5);
    h_stress_now = plot(ax2, NaN, NaN, 'bo', 'MarkerFaceColor', 'b');
    hold(ax2, 'off');
    grid(ax2, 'on');
    xlim(ax2, [0, P_kN(end)]);
    ylim(ax2, [0, 1.1 * max(stress_MPa(end), allow_u)]);
    xlabel(ax2, 'Applied tip load P [kN]');
    ylabel(ax2, 'Peak |\sigma| at x = 0 [MPa]');
    title(ax2, 'Peak stress vs load');

    % Bottom right: margins vs load
    ax3 = subplot(2, 2, 4);
    hold(ax3, 'on');
    yline(ax3, 0, 'r-', 'LineWidth', 1.2);
    h_msy     = plot(ax3, NaN, NaN, 'b-',  'LineWidth', 1.5);
    h_msu     = plot(ax3, NaN, NaN, 'm--', 'LineWidth', 1.5);
    h_msy_now = plot(ax3, NaN, NaN, 'bo', 'MarkerFaceColor', 'b');
    h_msu_now = plot(ax3, NaN, NaN, 'ms', 'MarkerFaceColor', 'm');
    hold(ax3, 'off');
    grid(ax3, 'on');
    xlim(ax3, [0, P_kN(end)]);
    ylim(ax3, [-0.5, 3]);
    xlabel(ax3, 'Applied tip load P [kN]');
    ylabel(ax3, 'Minimum MS [-]');
    title(ax3, 'Margin of safety vs load');
    legend(ax3, [h_msy, h_msu], {'Yield', 'Ultimate'}, 'Location', 'northeast');

    %% Export setup
    out.file = '';
    writer = [];
    switch opts.export
        case 'gif'
            out.file = with_extension(opts.filename, '.gif');
            if isfile(out.file)
                delete(out.file);   % exportgraphics 'Append' would add to an old file
            end
        case 'mp4'
            out.file = with_extension(opts.filename, '.mp4');
            writer = VideoWriter(out.file, 'MPEG-4');
            writer.FrameRate = 20;
            open(writer);
    end

    %% Animate
    tip_arrow_mm = 0.25 * max(abs(sweep.tip_deflection)) * 1000;
    for k = 1:opts.num_frames
        beam.P = P_values(k);
        frame  = cantilever_analysis(beam, section, x);
        v_mm   = frame.deflection * 1000;

        if sweep.MS_ultimate(k) < 0
            col = colors.fail;  state = 'ULTIMATE FAIL (MS_u < 0)';
        elseif sweep.MS_yield(k) < 0
            col = colors.yield; state = 'YIELD FAIL (MS_y < 0), ultimate OK';
        else
            col = colors.pass;  state = 'PASS (both MS >= 0)';
        end
        if P_values(k) > P_yield_actual
            state = [state, '  |  \sigma > \sigma_y: elastic model NOT valid'];
        end

        set(h_beam, 'YData', v_mm, 'Color', col);
        set(h_shaft, 'YData', v_mm(end) + [tip_arrow_mm, 0]);
        set(h_head,  'YData', v_mm(end));
        set(h_title, 'String', sprintf('P = %.0f N   tip v = %.2f mm   |   %s', ...
                                       P_values(k), v_mm(end), state));

        set(h_stress,     'XData', P_kN(1:k), 'YData', stress_MPa(1:k));
        set(h_stress_now, 'XData', P_kN(k),   'YData', stress_MPa(k));
        set(h_msy,     'XData', P_kN(1:k), 'YData', sweep.MS_yield(1:k));
        set(h_msu,     'XData', P_kN(1:k), 'YData', sweep.MS_ultimate(1:k));
        set(h_msy_now, 'XData', P_kN(k),   'YData', sweep.MS_yield(k));
        set(h_msu_now, 'XData', P_kN(k),   'YData', sweep.MS_ultimate(k));

        drawnow;
        switch opts.export
            case 'gif'
                exportgraphics(fig, out.file, 'Append', k > 1);
            case 'mp4'
                writeVideo(writer, getframe(fig));
            otherwise
                pause(opts.frame_delay);
        end
    end

    if ~isempty(writer)
        close(writer);
    end
    if ~isempty(out.file)
        info = dir(out.file);
        out.file = fullfile(info.folder, info.name);
        fprintf('Animation saved to %s\n', out.file);
    end
    out.sweep = sweep;
    out.fig   = fig;
end


%% ---------------------------------------------------------------------
% Helper functions (only used inside this file)

function opts = apply_defaults(opts)
    defaults = struct('num_frames', 60, 'P_max_factor', 1.2, 'export', 'none', ...
                      'filename', 'load_ramp', 'frame_delay', 0.05);
    names = fieldnames(defaults);
    for k = 1:numel(names)
        if ~isfield(opts, names{k})
            opts.(names{k}) = defaults.(names{k});
        end
    end

    opts.export = lower(char(opts.export));
    if ~ismember(opts.export, {'none', 'gif', 'mp4'})
        error('animate_load_ramp:invalidExport', ...
              'opts.export must be ''none'', ''gif'' or ''mp4'' (got ''%s'').', opts.export);
    end
    if ~isscalar(opts.num_frames) || opts.num_frames < 2 || opts.num_frames ~= round(opts.num_frames)
        error('animate_load_ramp:invalidFrames', 'opts.num_frames must be an integer >= 2.');
    end
    if ~isscalar(opts.P_max_factor) || ~isfinite(opts.P_max_factor) || opts.P_max_factor <= 0
        error('animate_load_ramp:invalidFactor', 'opts.P_max_factor must be greater than zero.');
    end
end

function file = with_extension(name, ext)
    [~, ~, current] = fileparts(name);
    if strcmpi(current, ext)
        file = char(name);
    else
        file = [char(name), ext];
    end
end
