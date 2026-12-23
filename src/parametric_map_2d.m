function r = parametric_map_2d(p)
% =========================================================================
% INDEPENDENT 2-D HEAT MAPS: RELATIVE ERROR IN DIRECTIVITY (VED and HED)
% Writes two separate graphic files with their own color bars
% Optional argument p: only p.out_dir is used (the map sweeps the permittivity
% itself, see figure_params.m).
% Returns the struct r with the grids (eps_vec, h_vec) and the error matrices in
% percent (err_v, err_h), with one row per permittivity and one column per height.
% =========================================================================

    % Parameters and output folder
    if nargin < 1, p = struct(); end
    p = figure_params(p, []);
    if ~exist(p.out_dir, 'dir')
        mkdir(p.out_dir);
    end

    % Parametric grid (normalized height and real permittivity)
    h_vec   = linspace(0.01, 2.5, 120);
    eps_vec = linspace(2.0, 10.0, 70);
    [H_mat, E_mat] = meshgrid(h_vec, eps_vec);

    Err_mat_v = zeros(size(H_mat));
    Err_mat_h = zeros(size(H_mat));

    % Angular grid for the spectral integration (z >= 0)
    theta = linspace(0, pi/2, 600)';
    sin_theta = sin(theta);
    cos_theta = cos(theta);
    sin2_t = sin_theta.^2;
    sin3_t = sin_theta.^3;

    % Geometric simulation parameters
    h_lambda = h_vec;
    bh       = 2 * pi * h_lambda;
    x        = 2 * bh;
    D_free_val = 1.5;

    % Support matrices for the vectorized height loop
    theta_mat = repmat(theta, 1, length(h_vec));
    kh_mat    = repmat(bh, length(theta), 1);
    sin_t_mat = repmat(sin_theta, 1, length(h_vec));
    cos_t_mat = repmat(cos_theta, 1, length(h_vec));

    % Auxiliary trigonometric functions of the Fano model for the heights
    trig_v = sin(x)./(x.^3) - cos(x)./(x.^2);
    trig_h = sin(x)./x + cos(x)./(x.^2) - sin(x)./(x.^3);

    %% =========================================================================
    % PARAMETRIC SWEEP LOOP OVER THE RELATIVE PERMITTIVITY
    %% =========================================================================
    for i = 1:length(eps_vec)
        er = eps_vec(i);

        % Image coupling factors (alpha) of the Fano model for real er
        alpha_V_fano = -1 / (er + 1);
        alpha_H_fano = -1 / (er - 1);

        %% --- 1. VERTICAL POLARIZATION (VED) ---
        R_img_v    = 1 + 3 * real(alpha_V_fano) .* trig_v;
        F_img_v    = 1 + alpha_V_fano .* exp(-1i * 2 * kh_mat .* cos_t_mat);
        U_img_v    = sin_t_mat.^2 .* abs(F_img_v).^2;
        Umax_img_v = max(U_img_v, [], 1);
        D_img_v    = (1.5 * Umax_img_v) ./ R_img_v;

        sqrt_term   = sqrt(er - sin_t_mat.^2);
        gamma_tm    = (er * cos_t_mat - sqrt_term) ./ (er * cos_t_mat + sqrt_term);
        F_fresnel_v = 1 + gamma_tm .* exp(-1i * 2 * kh_mat .* cos_t_mat);
        integrand_v = sin_t_mat.^3 .* real(F_fresnel_v);
        R_fresnel_v = 1.5 * trapz(theta, integrand_v, 1);
        U_fresnel_v = sin_t_mat.^2 .* abs(F_fresnel_v).^2;
        Umax_fresnel_v = max(U_fresnel_v, [], 1);
        D_fresnel_v = (1.5 * Umax_fresnel_v) ./ R_fresnel_v;

        Err_mat_v(i, :) = abs((D_img_v - D_fresnel_v) ./ D_fresnel_v) * 100;

        %% --- 2. HORIZONTAL POLARIZATION (HED) ---
        R_img_h    = 1 + 1.5 * real(alpha_H_fano) .* trig_h;
        F_img_h    = 1 + alpha_H_fano .* exp(-1i * 2 * kh_mat .* cos_t_mat);
        U_img_h    = abs(F_img_h).^2;
        Umax_img_h = max(U_img_h, [], 1);
        D_img_h    = (1.5 * Umax_img_h) ./ R_img_h;

        gamma_te    = (cos_t_mat - sqrt_term) ./ (cos_t_mat + sqrt_term);
        F_fresnel_h = 1 + gamma_te .* exp(-1i * 2 * kh_mat .* cos_t_mat);
        integrand_h = sin_t_mat .* real(F_fresnel_h);
        R_fresnel_h = trapz(theta, integrand_h, 1);
        U_fresnel_h = abs(F_fresnel_h).^2;
        Umax_fresnel_h = max(U_fresnel_h, [], 1);
        D_fresnel_h = (1.5 * Umax_fresnel_h) ./ R_fresnel_h;

        Err_mat_h(i, :) = abs((D_img_h - D_fresnel_h) ./ D_fresnel_h) * 100;
    end

    % Output values
    r.eps_vec = eps_vec;
    r.h_vec   = h_vec;
    r.err_v   = Err_mat_v;
    r.err_h   = Err_mat_h;

    %% =========================================================================
    % FIGURE 1: VERTICAL DIPOLE (VED)
    %% =========================================================================
    fig_name_v = 'Parametric_Map_2D_Directivity_Error_VED';
    fig_v = figure('Name', fig_name_v, 'Position', [100, 100, 720, 500], 'Color', 'w', 'Visible', 'off');

    contourf(H_mat, E_mat, Err_mat_v, 30, 'LineColor', 'none');
    colormap('jet');
    hold on;
    p_concrete_v = plot([0.01 2.5], [3.4 3.4], 'k--', 'LineWidth', 1.8, 'DisplayName', 'Concrete (\epsilon_r = 3.4)');
    grid on; box on;
    xlabel('Normalized Height (h / \lambda)', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Relative Permittivity (\epsilon_r)', 'FontSize', 11, 'FontWeight', 'bold');
    title('Relative Error E_D (%) - Vertical Dipole (VED)', 'FontSize', 11, 'FontWeight', 'bold');
    legend(p_concrete_v, 'Location', 'northeast', 'FontSize', 9);

    cb_v = colorbar;
    ylabel(cb_v, 'Relative Error E_D (%)', 'FontSize', 10, 'FontWeight', 'bold');

    file_path_v = fullfile(p.out_dir, [fig_name_v, '.png']);
    print(fig_v, file_path_v, '-dpng', '-r300');
    close(fig_v);

    %% =========================================================================
    % FIGURE 2: HORIZONTAL DIPOLE (HED)
    %% =========================================================================
    fig_name_h = 'Parametric_Map_2D_Directivity_Error_HED';
    fig_h = figure('Name', fig_name_h, 'Position', [150, 150, 720, 500], 'Color', 'w', 'Visible', 'off');

    contourf(H_mat, E_mat, Err_mat_h, 30, 'LineColor', 'none');
    colormap('jet');
    hold on;
    p_concrete_h = plot([0.01 2.5], [3.4 3.4], 'k--', 'LineWidth', 1.8, 'DisplayName', 'Concrete (\epsilon_r = 3.4)');
    grid on; box on;
    xlabel('Normalized Height (h / \lambda)', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Relative Permittivity (\epsilon_r)', 'FontSize', 11, 'FontWeight', 'bold');
    title('Relative Error E_D (%) - Horizontal Dipole (HED)', 'FontSize', 11, 'FontWeight', 'bold');
    legend(p_concrete_h, 'Location', 'northeast', 'FontSize', 9);

    cb_h = colorbar;
    ylabel(cb_h, 'Relative Error E_D (%)', 'FontSize', 10, 'FontWeight', 'bold');

    file_path_h = fullfile(p.out_dir, [fig_name_h, '.png']);
    print(fig_h, file_path_h, '-dpng', '-r300');
    close(fig_h);

end
