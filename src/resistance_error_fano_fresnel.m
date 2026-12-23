function r = resistance_error_fano_fresnel(p)
% =========================================================================
% PERCENTAGE RELATIVE ERROR IN RADIATION RESISTANCE: FANO VS. FRESNEL
% Comparison between the dynamic image model and the spectral formulation
% Optional argument p: struct with er, h_lambda, material, freq_label, out_dir and
% auto_ylim (see figure_params.m). Without arguments: lossy concrete at 2 GHz.
% =========================================================================

    % Parameters and output folder
    if nargin < 1, p = struct(); end
    p = figure_params(p, linspace(0.01, 2.5, 800));
    if ~exist(p.out_dir, 'dir')
        mkdir(p.out_dir);
    end

    % Angular grid for the upper half-space (z >= 0)
    theta = linspace(0, pi/2, 300)';

    % Geometric and simulation parameters
    h_lambda = p.h_lambda;   % Normalized heights for the dipoles (h / lambda)
    bh       = 2 * pi * h_lambda;
    x        = 2 * bh;

    theta_mat = repmat(theta, 1, length(bh));
    kh_mat    = repmat(bh, length(theta), 1);
    sin_theta = sin(theta_mat);
    cos_theta = cos(theta_mat);

    % Dielectric properties of concrete
    er_lossy = p.er; % Lossy complex concrete at 2 GHz

    % Image coupling factors (alpha) of the Fano model
    alpha_V_fano = -1 / (er_lossy + 1);
    alpha_H_fano = -1 / (er_lossy - 1);

    %% =========================================================================
    % 1. RESISTANCE CALCULATION (FANO VS. FRESNEL) AND ERROR EVALUATION
    %% =========================================================================
    % Resistance from the dynamic image model (Fano)
    trig_v = (sin(x) ./ (x.^3)) - (cos(x) ./ (x.^2));
    trig_h = (sin(x) ./ x) + (cos(x) ./ (x.^2)) - (sin(x) ./ (x.^3));

    R_fano_v = 1 + 3 * real(alpha_V_fano) .* trig_v;
    R_fano_h = 1 + 1.5 * real(alpha_H_fano) .* trig_h;

    % Resistance from the continuous spectral formulation (Fresnel)
    sqrt_term   = sqrt(er_lossy - sin_theta.^2);
    gamma_tm    = (er_lossy .* cos_theta - sqrt_term) ./ (er_lossy .* cos_theta + sqrt_term);
    gamma_te    = (cos_theta - sqrt_term) ./ (cos_theta + sqrt_term);

    integrand_v = sin_theta.^3 .* real(1 + gamma_tm .* exp(-1i * 2 * kh_mat .* cos_theta));
    R_fres_v    = 1.5 * trapz(theta, integrand_v, 1);

    integrand_h = sin_theta .* real(1 + gamma_te .* exp(-1i * 2 * kh_mat .* cos_theta));
    R_fres_h    = trapz(theta, integrand_h, 1);

    % Percentage relative error
    err_R_v = abs((R_fano_v - R_fres_v) ./ R_fres_v) * 100;
    err_R_h = abs((R_fano_h - R_fres_h) ./ R_fres_h) * 100;

    %% =========================================================================
    % 2. PLOTTING AND SILENT EXPORT
    %% =========================================================================
    fig_name = 'Resistance_Error_Fano_vs_Fresnel';
    fig = figure('Name', fig_name, 'Position', [100, 100, 800, 480], 'Color', 'w', 'Visible', 'off');
    hold on;

    plot(h_lambda, err_R_v, '-', 'Color', [0.00 0.45 0.85], 'LineWidth', 1.8, 'DisplayName', 'Resistance Error VED');
    plot(h_lambda, err_R_h, '--', 'Color', [0.85 0.20 0.10], 'LineWidth', 1.8, 'DisplayName', 'Resistance Error HED');

    grid on; box on;
    xlim([0 max(h_lambda)]); apply_ylim(p, [0 40]);
    plot([0 max(h_lambda)], [5 5], 'k:', 'LineWidth', 1.2, 'HandleVisibility', 'off');
    text(0.72 * max(h_lambda), 6.5, 'Reference threshold (5%)', 'FontSize', 9, 'FontWeight', 'bold');

    xlabel('Normalized Height (h / \lambda)', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Relative Percentage Error E_R (%)', 'FontSize', 11, 'FontWeight', 'bold');
    title('Relative Error in Resistance: Fano versus Fresnel Spectrum', 'FontSize', 11, 'FontWeight', 'bold');
    legend('Location', 'northeast', 'FontSize', 9);

    % Silent export
    file_path = fullfile(p.out_dir, [fig_name, '.png']);
    print(fig, file_path, '-dpng', '-r300');
    close(fig);

    % Computed values, for the automated tests (Pruebas/test_limits.m)
    r = struct('h_lambda', h_lambda, 'err_R_v', err_R_v, 'err_R_h', err_R_h);

end
