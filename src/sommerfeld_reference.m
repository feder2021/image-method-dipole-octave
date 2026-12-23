function r = sommerfeld_reference(p)
% =========================================================================
% EXACT REFERENCE (SOMMERFELD INTEGRAL) VERSUS THE IMAGE (FANO) AND FRESNEL
% MODELS, OVER LOSSY CONCRETE AT 2 GHz
% Resistance: Sommerfeld integral at the dipole (sommerfeld_dipole.m).
% Directivity: far-field pattern in air (Fresnel, exact for the space wave)
% divided by the exact total power, which includes the power that enters
% the dielectric.
% Optional argument p: struct with er, h_lambda, material, freq_label, out_dir and
% auto_ylim (see figure_params.m). Without arguments: lossy concrete at 2 GHz.
% =========================================================================

    if nargin < 1, p = struct(); end
    p = figure_params(p, linspace(0.01, 2.5, 250));
    if ~exist(p.out_dir, 'dir')
        mkdir(p.out_dir);
    end

    er_lossy = p.er;
    er_real  = real(p.er);
    h_lambda = p.h_lambda;

    % Exact reference
    ex  = sommerfeld_dipole(er_lossy, h_lambda);
    ex0 = sommerfeld_dipole(er_real, [0 h_lambda]);   % lossless, includes h = 0

    % Directivity with the exact power: maximum in the upper hemisphere
    theta = linspace(0, pi/2, 4001)';
    s = sin(theta);  sz = cos(theta);  sz2 = sqrt(er_lossy - s.^2);
    g_te = (sz - sz2) ./ (sz + sz2);
    g_tm = (er_lossy * sz - sz2) ./ (er_lossy * sz + sz2);
    [Umax_v, Umax_h] = deal(zeros(size(h_lambda)));
    for i = 1:numel(h_lambda)
        e = exp(-1i * 4 * pi * h_lambda(i) * sz);
        Umax_v(i) = max(s.^2 .* abs(1 + g_tm .* e).^2);
        % HED: H plane (only Gamma_perp) and E plane (only Gamma_par); the maximum is in one of them
        Umax_h(i) = max([abs(1 + g_te .* e).^2; sz.^2 .* abs(1 - g_tm .* e).^2]);
    end
    D_ex_v = 1.5 * Umax_v ./ ex.R_v;
    D_ex_h = 1.5 * Umax_h ./ ex.R_h;

    % Image and Fresnel models of the repository, on the same grid
    pa = p;
    pa.h_lambda = linspace(min(1e-4, min(h_lambda)), max(2.5, max(h_lambda)), 1000);
    a = dielectric_analysis(pa);
    q = @(y) interp1(a.h_lambda, y, h_lambda);

    r = struct('h_lambda', h_lambda, ...
               'R_ex_v', ex.R_v, 'R_ex_h', ex.R_h, ...
               'R_ex_prop_v', ex.R_v_prop, 'R_ex_prop_h', ex.R_h_prop, ...
               'R_ex0_v', ex0.R_v, 'R_ex0_h', ex0.R_h, 'h_lambda0', [0 h_lambda], ...
               'D_ex_v', D_ex_v, 'D_ex_h', D_ex_h, ...
               'R_img_v', q(a.R_img_v), 'R_img_h', q(a.R_img_h), ...
               'R_fresnel_v', q(a.R_fresnel_v), 'R_fresnel_h', q(a.R_fresnel_h), ...
               'D_img_v', q(a.D_img_v), 'D_img_h', q(a.D_img_h), ...
               'D_fresnel_v', q(a.D_fresnel_v), 'D_fresnel_h', q(a.D_fresnel_h));

    %% Plot: three models (4 subplots)
    col_ex      = [0.00 0.00 0.00];
    col_img     = [0.85 0.20 0.10];
    col_fresnel = [0.00 0.45 0.85];
    col_lossless = [0.55 0.55 0.55];

    fig_name = 'Sommerfeld_Reference_Three_Models';
    fig = figure('Name', fig_name, 'Position', [50, 50, 1000, 700], 'Color', 'w', 'Visible', 'off');

    titles = {'a) Radiation resistance - VED', 'b) Radiation resistance - HED', ...
              'c) Directivity - VED', 'd) Directivity - HED'};
    Y = {r.R_ex_v, r.R_img_v, r.R_fresnel_v, r.R_ex0_v; ...
         r.R_ex_h, r.R_img_h, r.R_fresnel_h, r.R_ex0_h; ...
         r.D_ex_v, r.D_img_v, r.D_fresnel_v, []; ...
         r.D_ex_h, r.D_img_h, r.D_fresnel_h, []};
    ylims = {[0 3.5], [0 2], [0 6.5], [0 6.5]};
    ylabels = {'Normalized Resistance (R_t / R_{11})', 'Normalized Resistance (R_t / R_{11})', ...
               'Maximum Directivity (D_{max})', 'Maximum Directivity (D_{max})'};

    for k = 1:4
        subplot(2, 2, k);
        plot(h_lambda, Y{k,1}, '-', 'Color', col_ex, 'LineWidth', 2.0, 'DisplayName', 'Sommerfeld (exact)'); hold on;
        if ~isempty(Y{k,4})
            plot(r.h_lambda0, Y{k,4}, ':', 'Color', col_lossless, 'LineWidth', 1.6, 'DisplayName', 'Sommerfeld lossless');
        end
        plot(h_lambda, Y{k,2}, '-',  'Color', col_img,     'LineWidth', 1.4, 'DisplayName', 'Images');
        plot(h_lambda, Y{k,3}, '--', 'Color', col_fresnel, 'LineWidth', 1.4, 'DisplayName', 'Fresnel');
        grid on; box on; xlim([0 max(h_lambda)]); apply_ylim(p, ylims{k});
        xlabel('Normalized Height (h / \lambda)', 'FontSize', 10, 'FontWeight', 'bold');
        ylabel(ylabels{k}, 'FontSize', 10, 'FontWeight', 'bold');
        title(titles{k}, 'FontSize', 11, 'FontWeight', 'bold');
        if k <= 2
            legend('Location', 'northeast', 'FontSize', 8);
        else
            legend('Location', 'southeast', 'FontSize', 8);
        end
    end

    file_path = fullfile(p.out_dir, [fig_name, '.png']);
    print(fig, file_path, '-dpng', '-r300');
    close(fig);

end
