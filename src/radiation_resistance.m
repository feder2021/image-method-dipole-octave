function r = radiation_resistance(p)
% =========================================================================
% NORMALIZED RADIATION RESISTANCE (Rr / R11)
% Comparison: Free Space, PEC, Ideal Concrete and Lossy Concrete
% Optional argument p: struct with er, h_lambda, material, freq_label, out_dir and
% auto_ylim (see figure_params.m). Without arguments: lossy concrete at 2 GHz.
% =========================================================================

    % Parameters and output folder
    if nargin < 1, p = struct(); end
    p = figure_params(p, linspace(1e-4, 2.5, 1000));
    if ~exist(p.out_dir, 'dir')
        mkdir(p.out_dir);
    end

    % Geometric and simulation parameters
    h_lambda = p.h_lambda;  % Normalized heights for the dipoles (h / lambda)
    x        = 4 * pi * h_lambda;          % Spatial parameter 2*beta*h

    % Dielectric properties of concrete
    er_real     = real(p.er);             % Lossless ideal concrete
    er_lossy = p.er;% Lossy complex concrete at 2 GHz

    % Image coupling factors (alpha) of the Fano model
    alpha_V_free = 0;
    alpha_V_pec  = +1;
    alpha_V_real = -1 / (er_real + 1);
    alpha_V_fano = -1 / (er_lossy + 1);

    alpha_H_free = 0;
    alpha_H_pec  = -1;
    alpha_H_real = -1 / (er_real - 1);
    alpha_H_fano = -1 / (er_lossy - 1);

    %% =========================================================================
    % 1. VERTICAL POLARIZATION (VED)
    %% =========================================================================
    trig_v = (sin(x) ./ (x.^3)) - (cos(x) ./ (x.^2));

    % Normalized resistance by the induced EMF method
    R_free_v = ones(size(h_lambda));
    R_pec_v  = 1 + 3 * trig_v;
    R_real_v = 1 + 3 * real(alpha_V_real) .* trig_v;
    R_fano_v = 1 + 3 * real(alpha_V_fano) .* trig_v;

    % Create the hidden figure and export it to a file
    fig_name = 'Radiation_Resistance_VED';
    fig_v = figure('Name', fig_name, 'Position', [100, 100, 800, 480], 'Color', 'w', 'Visible', 'off');
    hold on;
    col_free = [0.35 0.35 0.35];
    col_pec  = [0.00 0.30 0.70];
    col_real = [0.00 0.50 0.30];
    col_fano = [0.75 0.25 0.15];

    plot(h_lambda, R_free_v, '--', 'Color', col_free, 'LineWidth', 1.3, 'DisplayName', 'Free space');
    plot(h_lambda, R_pec_v,  '-',  'Color', col_pec,  'LineWidth', 1.8, 'DisplayName', 'PEC plane');
    plot(h_lambda, R_real_v, ':',  'Color', col_real, 'LineWidth', 1.6, 'DisplayName', ['Ideal ', p.material, ' (\epsilon_r)']);
    plot(h_lambda, R_fano_v, '-.', 'Color', col_fano, 'LineWidth', 1.6, 'DisplayName', ['Lossy ', p.material, ' (\epsilon_r^*)']);
    grid on; box on; xlim([0 max(h_lambda)]);
    xlabel('Normalized Height (h / \lambda)', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Normalized Resistance (R_t / R_{11})', 'FontSize', 11, 'FontWeight', 'bold');
    title('Vertical Dipole (VED)', 'FontSize', 12, 'FontWeight', 'bold');
    legend('Location', 'northeast', 'FontSize', 9);

    file_path = fullfile(p.out_dir, [fig_name, '.png']);
    print(fig_v, file_path, '-dpng', '-r300');
    close(fig_v);

    %% =========================================================================
    % 2. HORIZONTAL POLARIZATION (HED)
    %% =========================================================================
    trig_h = (sin(x) ./ x) + (cos(x) ./ (x.^2)) - (sin(x) ./ (x.^3));

    % Normalized resistance by the induced EMF method
    R_free_h = ones(size(h_lambda));
    R_pec_h  = 1 + 1.5 * real(alpha_H_pec) .* trig_h;
    R_real_h = 1 + 1.5 * real(alpha_H_real) .* trig_h;
    R_fano_h = 1 + 1.5 * real(alpha_H_fano) .* trig_h;

    % Create the hidden figure and export it to a file
    fig_name = 'Radiation_Resistance_HED';
    fig_h = figure('Name', fig_name, 'Position', [150, 150, 800, 480], 'Color', 'w', 'Visible', 'off');
    hold on;
    plot(h_lambda, R_free_h, '--', 'Color', col_free, 'LineWidth', 1.3, 'DisplayName', 'Free space');
    plot(h_lambda, R_pec_h,  '-',  'Color', col_pec,  'LineWidth', 1.8, 'DisplayName', 'PEC plane');
    plot(h_lambda, R_real_h, ':',  'Color', col_real, 'LineWidth', 1.6, 'DisplayName', ['Ideal ', p.material, ' (\epsilon_r)']);
    plot(h_lambda, R_fano_h, '-.', 'Color', col_fano, 'LineWidth', 1.6, 'DisplayName', ['Lossy ', p.material, ' (\epsilon_r^*)']);
    grid on; box on; xlim([0 max(h_lambda)]);
    xlabel('Normalized Height (h / \lambda)', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Normalized Resistance (R_t / R_{11})', 'FontSize', 11, 'FontWeight', 'bold');
    title('Horizontal Dipole (HED)', 'FontSize', 12, 'FontWeight', 'bold');
    legend('Location', 'southeast', 'FontSize', 9);

    file_path = fullfile(p.out_dir, [fig_name, '.png']);
    print(fig_h, file_path, '-dpng', '-r300');
    close(fig_h);

    % Computed values, for the automated tests (Pruebas/test_limits.m)
    r = struct('h_lambda', h_lambda, ...
               'R_pec_v', R_pec_v, 'R_real_v', R_real_v, 'R_fano_v', R_fano_v, ...
               'R_pec_h', R_pec_h, 'R_real_h', R_real_h, 'R_fano_h', R_fano_h);

end
