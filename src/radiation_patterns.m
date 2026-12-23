function radiation_patterns()
% =========================================================================
% POLAR RADIATION PATTERNS IN dB
% Normalized to the maximum value over the PEC plane
% Scenarios: Free Space, PEC Plane, Ideal Concrete, Lossy Concrete
% =========================================================================

    % Check that the output folder exists
    if ~exist('pics', 'dir')
        mkdir('pics');
    end

    % Angular grid for the upper half-space (z >= 0)
    theta = linspace(-pi/2, pi/2, 600);
    abs_theta = abs(theta);

    % Geometric and simulation parameters
    h_vec_V = [0.001, 0.5, 1.0];   % Normalized heights for the vertical dipole (VED)
    h_vec_H = [0.25, 0.5, 1.0];    % Normalized heights for the horizontal dipole (HED)
    dB_min = -30;                  % Lower dynamic threshold in dB

    % Dielectric properties of concrete
    er_real     = 3.4;             % Lossless ideal concrete
    er_lossy = 3.4 - 1i * 0.041;% Lossy complex concrete at 2 GHz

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
    % 1. POLAR dB FIGURES FOR THE VERTICAL DIPOLE (VED)
    %% =========================================================================
    for i = 1:length(h_vec_V)
        h_lam = h_vec_V(i);
        bh = 2 * pi * h_lam;

        % VED element factor: sin(theta)
        f_elem = sin(abs_theta);

        % Total far-field evaluation in the 4 scenarios
        E_free = f_elem .* abs(exp(1i*bh*cos(abs_theta)) + alpha_V_free * exp(-1i*bh*cos(abs_theta)));
        E_pec  = f_elem .* abs(exp(1i*bh*cos(abs_theta)) + alpha_V_pec  * exp(-1i*bh*cos(abs_theta)));
        E_real = f_elem .* abs(exp(1i*bh*cos(abs_theta)) + alpha_V_real * exp(-1i*bh*cos(abs_theta)));
        E_fano = f_elem .* abs(exp(1i*bh*cos(abs_theta)) + alpha_V_fano * exp(-1i*bh*cos(abs_theta)));

        % Normalization factor referenced to the PEC plane
        norm_factor = max(E_pec);
        if norm_factor < 1e-5, norm_factor = max([max(E_free), 1e-6]); end

        fig_title = sprintf('Vertical Dipole (VED) - h = %.3f \\lambda', h_lam);
        fig_name  = sprintf('VED_Polar_dB_h_%.3f', h_lam);

        % Create the hidden figure and export it to a file
        fig = figure('Name', fig_name, 'Position', [100, 100, 800, 440], 'Color', 'w', 'Visible', 'off');
        plot_polar_dB(theta, E_free/norm_factor, E_pec/norm_factor, ...
                             E_real/norm_factor, E_fano/norm_factor, fig_title, dB_min);

        file_path = fullfile('pics', [fig_name, '.png']);
        print(fig, file_path, '-dpng', '-r300');
        close(fig);
    end

    %% =========================================================================
    % 2. POLAR dB FIGURES FOR THE HORIZONTAL DIPOLE (HED)
    %% =========================================================================
    for i = 1:length(h_vec_H)
        h_lam = h_vec_H(i);
        bh = 2 * pi * h_lam;

        % HED element factor in the principal plane (phi = pi/2): unity
        f_elem = ones(size(abs_theta));

        % Total far-field evaluation in the 4 scenarios
        E_free = f_elem .* abs(exp(1i*bh*cos(abs_theta)) + alpha_H_free * exp(-1i*bh*cos(abs_theta)));
        E_pec  = f_elem .* abs(exp(1i*bh*cos(abs_theta)) + alpha_H_pec  * exp(-1i*bh*cos(abs_theta)));
        E_real = f_elem .* abs(exp(1i*bh*cos(abs_theta)) + alpha_H_real * exp(-1i*bh*cos(abs_theta)));
        E_fano = f_elem .* abs(exp(1i*bh*cos(abs_theta)) + alpha_H_fano * exp(-1i*bh*cos(abs_theta)));

        % Normalization factor referenced to the PEC plane
        norm_factor = max(E_pec);
        if norm_factor < 1e-5, norm_factor = max([max(E_free), 1e-6]); end

        fig_title = sprintf('Horizontal Dipole (HED) - h = %.3f \\lambda', h_lam);
        fig_name  = sprintf('HED_Polar_dB_h_%.3f', h_lam);

        % Create the hidden figure and export it to a file
        fig = figure('Name', fig_name, 'Position', [100, 100, 800, 440], 'Color', 'w', 'Visible', 'off');
        plot_polar_dB(theta, E_free/norm_factor, E_pec/norm_factor, ...
                             E_real/norm_factor, E_fano/norm_factor, fig_title, dB_min);

        file_path = fullfile('pics', [fig_name, '.png']);
        print(fig, file_path, '-dpng', '-r300');
        close(fig);
    end

end

% =========================================================================
% AUXILIARY PLOTTING AND POLAR FORMAT ROUTINES
% =========================================================================

function plot_polar_dB(theta, E_free_n, E_pec_n, E_real_n, E_fano_n, title_str, dB_min)
    hold on;
    draw_polar_dB_grid(dB_min);

    % Map relative magnitude to logarithmic radius
    r_free = field_to_radius_dB(E_free_n, dB_min);
    r_pec  = field_to_radius_dB(E_pec_n,  dB_min);
    r_real = field_to_radius_dB(E_real_n, dB_min);
    r_fano = field_to_radius_dB(E_fano_n, dB_min);

    % Color palette for print contrast
    col_free = [0.35 0.35 0.35];
    col_pec  = [0.00 0.30 0.70];
    col_real = [0.00 0.50 0.30];
    col_fano = [0.75 0.25 0.15];

    % Plot the polar patterns
    p1 = plot(r_free .* sin(theta), r_free .* cos(theta), '--', 'Color', col_free, 'LineWidth', 1.3, 'DisplayName', 'Free space');
    p2 = plot(r_pec  .* sin(theta), r_pec  .* cos(theta), '-',  'Color', col_pec,  'LineWidth', 1.8, 'DisplayName', 'PEC plane');
    p3 = plot(r_real .* sin(theta), r_real .* cos(theta), ':',  'Color', col_real, 'LineWidth', 1.6, 'DisplayName', 'Ideal Concrete (\epsilon_r)');
    p4 = plot(r_fano .* sin(theta), r_fano .* cos(theta), '-.', 'Color', col_fano, 'LineWidth', 1.6, 'DisplayName', 'Lossy Concrete (\epsilon_r^*)');

    legend([p1, p2, p3, p4], 'Position', [0.66, 0.68, 0.29, 0.22], ...
                            'Orientation', 'vertical', ...
                            'Box', 'on', ...
                            'EdgeColor', [0.7 0.7 0.7], ...
                            'Color', [1 1 1], ...
                            'FontSize', 8);

    axis equal;
    xlim([-1.40, 1.40]);
    ylim([-0.20, 1.32]);
    axis off;

    title(title_str, 'FontSize', 11, 'FontWeight', 'bold');
end

function r = field_to_radius_dB(E_norm, dB_min)
    % Convert normalized linear magnitude to a radial linear dB scale
    E_db = 20 * log10(max(E_norm, 1e-6));
    E_db(E_db < dB_min) = dB_min;
    r = (E_db - dB_min) / (-dB_min);
end

function draw_polar_dB_grid(dB_min)
    % Render the angular and dB amplitude reference grid
    t_grid = linspace(-pi/2, pi/2, 300);

    r_0  = 1.0;
    r_10 = (20) / 30;
    r_20 = (10) / 30;

    plot(r_0*sin(t_grid),  r_0*cos(t_grid),  'k-', 'LineWidth', 0.8, 'HandleVisibility', 'off');
    plot(r_10*sin(t_grid), r_10*cos(t_grid), 'k:', 'LineWidth', 0.5, 'HandleVisibility', 'off');
    plot(r_20*sin(t_grid), r_20*cos(t_grid), 'k:', 'LineWidth', 0.5, 'HandleVisibility', 'off');

    angles_deg = [-90, -60, -30, 0, 30, 60, 90];
    for a_deg = angles_deg
        a_rad = a_deg * pi / 180;
        line([0, r_0*sin(a_rad)], [0, r_0*cos(a_rad)], ...
             'Color', [0.6 0.6 0.6], 'LineStyle', ':', 'LineWidth', 0.5, 'HandleVisibility', 'off');
    end

    text(1.08*sin(pi/6),  1.08*cos(pi/6),  '30°', 'HorizontalAlignment', 'center', 'FontSize', 9);
    text(-1.08*sin(pi/6), 1.08*cos(pi/6),  '30°', 'HorizontalAlignment', 'center', 'FontSize', 9);
    text(1.08*sin(pi/3),  1.08*cos(pi/3),  '60°', 'HorizontalAlignment', 'center', 'FontSize', 9);
    text(-1.08*sin(pi/3), 1.08*cos(pi/3),  '60°', 'HorizontalAlignment', 'center', 'FontSize', 9);
    text(1.12, 0, '90°', 'HorizontalAlignment', 'left', 'FontSize', 9);
    text(-1.12, 0, '90°', 'HorizontalAlignment', 'right', 'FontSize', 9);

    text(0, 1.20, '0° (\theta)', 'HorizontalAlignment', 'center', 'FontSize', 9);
    text(0, 1.04, 'Radiation Pattern (dB)', 'HorizontalAlignment', 'center', 'FontSize', 8);

    text(0, r_10, '-10 dB', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
         'FontSize', 12, 'BackgroundColor', 'w', 'Margin', 1);
    text(0, r_20, '-20 dB', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
         'FontSize', 12, 'BackgroundColor', 'w', 'Margin', 1);
    text(0, 0.05, '-30 dB', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
         'FontSize', 12, 'BackgroundColor', 'w', 'Margin', 1);

    % Draw the ground surface (interface)
    line([-1.25, 1.25], [0, 0], 'Color', 'k', 'LineWidth', 1.2, 'HandleVisibility', 'off');
    x_hatch = linspace(-1.20, 1.20, 40);
    for x_h = x_hatch
        line([x_h, x_h - 0.03], [0, -0.04], 'Color', 'k', 'LineWidth', 0.6, 'HandleVisibility', 'off');
    end
end
