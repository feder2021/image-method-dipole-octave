function r = directivity(p)
% =========================================================================
% MAXIMUM DIRECTIVITY AND GAIN OF A DIPOLE OVER AN INTERFACE
% Comparison: Free Space, PEC, Ideal Concrete and Fano Concrete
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
    Ntheta    = 1000;
    theta     = linspace(0, pi/2, Ntheta)';

    % Geometric and simulation parameters
    h_lambda  = p.h_lambda;  % Normalized heights (h / lambda)
    bh        = 2 * pi * h_lambda;
    x         = 2 * bh;
    D_free_val= 1.5;

    theta_mat = repmat(theta, 1, length(bh));
    kh_mat    = repmat(bh, Ntheta, 1);
    sin_theta = sin(theta_mat);
    cos_theta = cos(theta_mat);

    % Dielectric properties of concrete
    er_real     = real(p.er);               % Lossless ideal concrete
    er_lossy = p.er;  % Lossy complex concrete at 2 GHz

    % Image coupling factors (alpha) of the Fano model
    alpha_V_real = -1 / (er_real + 1);
    alpha_V_fano = -1 / (er_lossy + 1);

    alpha_H_pec  = -1;
    alpha_H_real = -1 / (er_real - 1);
    alpha_H_fano = -1 / (er_lossy - 1);

    %% =========================================================================
    % 1. VERTICAL POLARIZATION (VED)
    %% =========================================================================
    % Auxiliary radiation and impedance functions
    trig_v = sin(x)./(x.^3) - cos(x)./(x.^2);

    % Normalized radiation resistances (Rt / R11) by induced EMF
    R_real_v = 1 + 3 * real(alpha_V_real) .* trig_v;
    R_fano_v = 1 + 3 * real(alpha_V_fano) .* trig_v;

    % PEC directivity: D_PEC^V = 6 / [1 + 3*trig_v(2*beta*h)]
    D_pec_v  = 6 ./ (1 + 3 * trig_v);

    % Radiation intensity in air and dynamic directivity/gain
    U_real_v = sin_theta.^2 .* abs(1 + alpha_V_real .* exp(-1i*2*kh_mat.*cos_theta)).^2;
    U_fano_v = sin_theta.^2 .* abs(1 + alpha_V_fano .* exp(-1i*2*kh_mat.*cos_theta)).^2;

    D_real_v = (1.5 * max(U_real_v, [], 1)) ./ R_real_v;
    D_fano_v = (1.5 * max(U_fano_v, [], 1)) ./ R_fano_v;

    % Create the figure and export it
    fig_name = 'Directivity_VED';
    fig_v = figure('Name', fig_name, 'Position', [100, 100, 800, 480], 'Color', 'w', 'Visible', 'off');
    hold on;
    col_free = [0.35 0.35 0.35];
    col_pec  = [0.00 0.30 0.70];
    col_real = [0.00 0.50 0.30];
    col_fano = [0.75 0.25 0.15];

    plot(h_lambda, D_free_val*ones(size(h_lambda)), '--', 'Color', col_free, 'LineWidth', 1.3, 'DisplayName', 'Free space');
    plot(h_lambda, D_pec_v,  '-',  'Color', col_pec,  'LineWidth', 1.8, 'DisplayName', 'PEC plane');
    plot(h_lambda, D_real_v, ':',  'Color', col_real, 'LineWidth', 1.8, 'DisplayName', ['Ideal ', p.material, ' (\epsilon_r)']);
    plot(h_lambda, D_fano_v, '-.', 'Color', col_fano, 'LineWidth', 1.8, 'DisplayName', ['Lossy ', p.material, ' (Fano)']);
    grid on; box on; xlim([0 max(h_lambda)]);
    title('Vertical Dipole (VED)', 'FontSize', 12, 'FontWeight', 'bold');
    xlabel('Normalized Height (h / \lambda)', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Maximum Directivity (D_{max})', 'FontSize', 11, 'FontWeight', 'bold');
    legend('Location', 'northeast', 'FontSize', 9);

    file_path = fullfile(p.out_dir, [fig_name, '.png']);
    print(fig_v, file_path, '-dpng', '-r300');
    close(fig_v);

    %% =========================================================================
    % 2. HORIZONTAL POLARIZATION (HED)
    %% =========================================================================
    % Auxiliary radiation and impedance functions
    trig_h = sin(x)./x + cos(x)./(x.^2) - sin(x)./(x.^3);

    % Normalized radiation resistances (Rt / R11) by induced EMF
    R_pec_h  = 1 + 1.5 * real(alpha_H_pec) .* trig_h;
    R_real_h = 1 + 1.5 * real(alpha_H_real) .* trig_h;
    R_fano_h = 1 + 1.5 * real(alpha_H_fano) .* trig_h;

    % PEC directivity (Balanis - peak envelope tracking)
    num_pec_h = 6 * ones(size(bh));
    num_pec_h(bh <= pi/2) = 6 * sin(bh(bh <= pi/2)).^2;
    D_pec_h = num_pec_h ./ R_pec_h;

    % Radiation intensity in air and dynamic directivity/gain
    U_real_h = abs(1 + alpha_H_real .* exp(-1i*2*kh_mat.*cos_theta)).^2;
    U_fano_h = abs(1 + alpha_H_fano .* exp(-1i*2*kh_mat.*cos_theta)).^2;

    D_real_h = (1.5 * max(U_real_h, [], 1)) ./ R_real_h;
    D_fano_h = (1.5 * max(U_fano_h, [], 1)) ./ R_fano_h;

    % Create the figure and export it
    fig_name = 'Directivity_HED';
    fig_h = figure('Name', fig_name, 'Position', [150, 150, 800, 480], 'Color', 'w', 'Visible', 'off');
    hold on;
    plot(h_lambda, D_free_val*ones(size(h_lambda)), '--', 'Color', col_free, 'LineWidth', 1.3, 'DisplayName', 'Free space');
    plot(h_lambda, D_pec_h,  '-',  'Color', col_pec,  'LineWidth', 1.8, 'DisplayName', 'PEC plane');
    plot(h_lambda, D_real_h, ':',  'Color', col_real, 'LineWidth', 1.8, 'DisplayName', ['Ideal ', p.material, ' (\epsilon_r)']);
    plot(h_lambda, D_fano_h, '-.', 'Color', col_fano, 'LineWidth', 1.8, 'DisplayName', ['Lossy ', p.material, ' (Fano)']);
    grid on; box on; xlim([0 max(h_lambda)]);
    title('Horizontal Dipole (HED)', 'FontSize', 12, 'FontWeight', 'bold');
    xlabel('Normalized Height (h / \lambda)', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Maximum Directivity (D_{max})', 'FontSize', 11, 'FontWeight', 'bold');
    legend('Location', 'northeast', 'FontSize', 9);

    file_path = fullfile(p.out_dir, [fig_name, '.png']);
    print(fig_h, file_path, '-dpng', '-r300');
    close(fig_h);

    % Computed values, for the automated tests (Pruebas/test_limits.m)
    r = struct('h_lambda', h_lambda, ...
               'D_pec_v', D_pec_v, 'D_real_v', D_real_v, 'D_fano_v', D_fano_v, ...
               'D_pec_h', D_pec_h, 'D_real_h', D_real_h, 'D_fano_h', D_fano_h);

end
