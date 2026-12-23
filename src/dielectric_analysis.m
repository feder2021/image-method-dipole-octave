function r = dielectric_analysis(p)
% =========================================================================
% COMPARATIVE ANALYSIS: FANO MODEL VS. FRESNEL FORMULATION
% Comparison between the dynamic image model and the continuous spectral model
% Optional argument p: struct with er, h_lambda, material, freq_label, out_dir and
% auto_ylim (see figure_params.m). Without arguments: lossy concrete at 2 GHz.
% =========================================================================

    % Parameters and output folder
    if nargin < 1, p = struct(); end
    p = figure_params(p, linspace(1e-4, 2.5, 1000));
    if ~exist(p.out_dir, 'dir')
        mkdir(p.out_dir);
    end

    % Angular grid for the upper half-space (z >= 0)
    theta = linspace(0, pi/2, 600)';

    % Geometric and simulation parameters
    h_lambda = p.h_lambda;  % Normalized heights for the dipoles (h / lambda)
    bh       = 2 * pi * h_lambda;
    x        = 2 * bh;
    D_free_val = 1.5;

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
    % 1. VERTICAL POLARIZATION (VED)
    %% =========================================================================
    % 1.1 Dynamic Image Model (Fano)
    trig_v = sin(x)./(x.^3) - cos(x)./(x.^2);
    R_img_v    = 1 + 3 * real(alpha_V_fano) .* trig_v;
    F_img_v    = 1 + alpha_V_fano .* exp(-1i * 2 * kh_mat .* cos_theta);
    U_img_v    = (sin_theta.^2) .* abs(F_img_v).^2;
    Umax_img_v = max(U_img_v, [], 1);
    D_img_v    = (1.5 * Umax_img_v) ./ R_img_v;

    % 1.2 Continuous Spectral Formulation (Fresnel)
    sqrt_term   = sqrt(er_lossy - sin_theta.^2);
    gamma_tm    = (er_lossy .* cos_theta - sqrt_term) ./ (er_lossy .* cos_theta + sqrt_term);
    F_fresnel_v = 1 + gamma_tm .* exp(-1i * 2 * kh_mat .* cos_theta);
    integrand_v = (sin_theta.^3) .* real(F_fresnel_v);
    R_fresnel_v = 1.5 * trapz(theta, integrand_v, 1);
    U_fresnel_v = (sin_theta.^2) .* abs(F_fresnel_v).^2;
    Umax_fresnel_v = max(U_fresnel_v, [], 1);
    D_fresnel_v = (1.5 * Umax_fresnel_v) ./ R_fresnel_v;

    %% =========================================================================
    % 2. HORIZONTAL POLARIZATION (HED)
    %% =========================================================================
    % 2.1 Dynamic Image Model (Fano)
    trig_h = sin(x)./x + cos(x)./(x.^2) - sin(x)./(x.^3);
    R_img_h    = 1 + 1.5 * real(alpha_H_fano) .* trig_h;
    F_img_h    = 1 + alpha_H_fano .* exp(-1i * 2 * kh_mat .* cos_theta);
    U_img_h    = abs(F_img_h).^2;
    Umax_img_h = max(U_img_h, [], 1);
    D_img_h    = (1.5 * Umax_img_h) ./ R_img_h;

    % 2.2 Continuous Spectral Formulation (Fresnel)
    gamma_te    = (cos_theta - sqrt_term) ./ (cos_theta + sqrt_term);
    F_fresnel_h = 1 + gamma_te .* exp(-1i * 2 * kh_mat .* cos_theta);
    integrand_h = sin_theta .* real(F_fresnel_h);
    R_fresnel_h = trapz(theta, integrand_h, 1);
    U_fresnel_h = abs(F_fresnel_h).^2;
    Umax_fresnel_h = max(U_fresnel_h, [], 1);
    D_fresnel_h = (D_free_val * Umax_fresnel_h) ./ R_fresnel_h;

    %% =========================================================================
    % 3. COMBINED COMPARISON PLOT (4 SUBPLOTS)
    %% =========================================================================
    col_img     = [0.85 0.20 0.10];
    col_fresnel = [0.00 0.45 0.85];

    fig_name = 'Dielectric_Analysis_Fano_vs_Fresnel';
    fig = figure('Name', fig_name, 'Position', [50, 50, 1000, 700], 'Color', 'w', 'Visible', 'off');

    % Subplot a: VED resistance
    subplot(2,2,1);
    plot(h_lambda, R_img_v, '-', 'Color', col_img, 'LineWidth', 1.8, 'DisplayName', 'Images'); hold on;
    plot(h_lambda, R_fresnel_v, '--', 'Color', col_fresnel, 'LineWidth', 1.6, 'DisplayName', 'Fresnel');
    grid on; box on; xlim([0 max(h_lambda)]); apply_ylim(p, [0.7 1.1]);
    xlabel('Normalized Height (h / \lambda)', 'FontSize', 10, 'FontWeight', 'bold');
    ylabel('Normalized Resistance (R_t / R_{11})', 'FontSize', 10, 'FontWeight', 'bold');
    title('a) Radiation resistance - VED', 'FontSize', 11, 'FontWeight', 'bold');
    legend('Location', 'southeast', 'FontSize', 9);

    % Subplot b: HED resistance
    subplot(2,2,2);
    plot(h_lambda, R_img_h, '-', 'Color', col_img, 'LineWidth', 1.8, 'DisplayName', 'Images'); hold on;
    plot(h_lambda, R_fresnel_h, '--', 'Color', col_fresnel, 'LineWidth', 1.6, 'DisplayName', 'Fresnel');
    grid on; box on; xlim([0 max(h_lambda)]); apply_ylim(p, [0.2 1.4]);
    xlabel('Normalized Height (h / \lambda)', 'FontSize', 10, 'FontWeight', 'bold');
    ylabel('Normalized Resistance (R_t / R_{11})', 'FontSize', 10, 'FontWeight', 'bold');
    title('b) Radiation resistance - HED', 'FontSize', 11, 'FontWeight', 'bold');
    legend('Location', 'northeast', 'FontSize', 9);

    % Subplot c: VED directivity
    subplot(2,2,3);
    plot(h_lambda, D_img_v, '-', 'Color', col_img, 'LineWidth', 1.8, 'DisplayName', 'Images'); hold on;
    plot(h_lambda, D_fresnel_v, '--', 'Color', col_fresnel, 'LineWidth', 1.6, 'DisplayName', 'Fresnel');
    grid on; box on; xlim([0 max(h_lambda)]); apply_ylim(p, [0.8 6.5]);
    xlabel('Normalized Height (h / \lambda)', 'FontSize', 10, 'FontWeight', 'bold');
    ylabel('Maximum Directivity (D_{max})', 'FontSize', 10, 'FontWeight', 'bold');
    title('c) Directivity - VED', 'FontSize', 11, 'FontWeight', 'bold');
    legend('Location', 'southeast', 'FontSize', 9);

    % Subplot d: HED directivity
    subplot(2,2,4);
    plot(h_lambda, D_img_h, '-', 'Color', col_img, 'LineWidth', 1.8, 'DisplayName', 'Images'); hold on;
    plot(h_lambda, D_fresnel_h, '--', 'Color', col_fresnel, 'LineWidth', 1.6, 'DisplayName', 'Fresnel');
    grid on; box on; xlim([0 max(h_lambda)]); apply_ylim(p, [0.5 6.5]);
    xlabel('Normalized Height (h / \lambda)', 'FontSize', 10, 'FontWeight', 'bold');
    ylabel('Maximum Directivity (D_{max})', 'FontSize', 10, 'FontWeight', 'bold');
    title('d) Directivity - HED', 'FontSize', 11, 'FontWeight', 'bold');
    legend('Location', 'northeast', 'FontSize', 9);

    % Silent export
    file_path = fullfile(p.out_dir, [fig_name, '.png']);
    print(fig, file_path, '-dpng', '-r300');
    close(fig);

    % Computed values, for the automated tests (Pruebas/test_limits.m)
    r = struct('h_lambda', h_lambda, ...
               'R_img_v', R_img_v, 'R_fresnel_v', R_fresnel_v, ...
               'D_img_v', D_img_v, 'D_fresnel_v', D_fresnel_v, ...
               'R_img_h', R_img_h, 'R_fresnel_h', R_fresnel_h, ...
               'D_img_h', D_img_h, 'D_fresnel_h', D_fresnel_h);

end
