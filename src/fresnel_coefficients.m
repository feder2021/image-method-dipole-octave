function r = fresnel_coefficients(p)
% =========================================================================
% ANGULAR SPECTRUM OF THE FRESNEL REFLECTION COEFFICIENTS
% Magnitude and phase for TM (VED) and TE (HED) polarization
% Optional argument p: struct with er, h_lambda, material, freq_label, out_dir and
% auto_ylim (see figure_params.m). Without arguments: lossy concrete at 2 GHz.
% =========================================================================

    % Parameters and output folder
    if nargin < 1, p = struct(); end
    p = figure_params(p, []);
    if ~exist(p.out_dir, 'dir')
        mkdir(p.out_dir);
    end

    % Angular grid for the continuous incidence spectrum (0 to 90 degrees)
    theta_deg = linspace(0.01, 89.99, 1500);
    theta     = theta_deg * pi / 180;

    % Dielectric properties of concrete
    er_lossy = p.er; % Lossy complex concrete at 2 GHz

    %% =========================================================================
    % 1. FRESNEL COEFFICIENTS (TM / PARALLEL AND TE / PERPENDICULAR)
    %% =========================================================================
    eta_t = 1 / sqrt(er_lossy);
    sin_theta = sin(theta);
    cos_theta = cos(theta);

    sin_theta_t = sin_theta .* eta_t;
    cos_theta_t = sqrt(1 - sin_theta_t.^2);

    % Parallel reflection coefficient (TM / VED)
    Gamma_par  = (cos_theta - eta_t .* cos_theta_t) ./ (cos_theta + eta_t .* cos_theta_t);

    % Perpendicular reflection coefficient (TE / HED)
    Gamma_perp = (eta_t .* cos_theta - cos_theta_t) ./ (eta_t .* cos_theta + cos_theta_t);

    % Equivalent Brewster angle for the real part of the permittivity
    theta_B_deg = atan(sqrt(real(er_lossy))) * 180 / pi;

    %% =========================================================================
    % 2. PLOTTING AND SILENT EXPORT
    %% =========================================================================
    fig_name = 'Fresnel_Angular_Coefficients';
    fig = figure('Name', fig_name, 'Color', 'w', 'Position', [100, 100, 750, 600], 'Visible', 'off');

    % Subplot 1: Magnitude of the reflection coefficient
    subplot(2, 1, 1);
    p1 = plot(theta_deg, abs(Gamma_par), 'b-', 'LineWidth', 1.8); hold on;
    p2 = plot(theta_deg, abs(Gamma_perp), 'r--', 'LineWidth', 1.8);

    plot([theta_B_deg, theta_B_deg], [0, 1.05], 'k:', 'LineWidth', 1.4);
    text(theta_B_deg + 1.5, 0.4, sprintf('Brewster angle \\approx %.1f^{\\circ}', theta_B_deg), ...
         'FontSize', 9, 'FontWeight', 'bold');

    grid on; box on;
    ylabel('Magnitude |\Gamma|', 'FontSize', 11, 'FontWeight', 'bold');
    legend([p1, p2], {'Parallel (\Gamma_{||}) - VED', 'Perpendicular (\Gamma_{\perp}) - HED'}, ...
           'Location', 'southwest', 'FontSize', 10);
    if isempty(p.freq_label)
        at_freq = '';
    else
        at_freq = [' at ', p.freq_label];
    end
    title(sprintf('Fresnel Reflection Coefficients (%s%s: \\epsilon_r^* = %.2f - j%.3f)', ...
          p.material, at_freq, real(er_lossy), -imag(er_lossy)), 'FontSize', 12, 'FontWeight', 'bold');
    xlim([0 90]);
    apply_ylim(p, [0 1.05]);

    % Subplot 2: Phase of the reflection coefficient
    subplot(2, 1, 2);
    plot(theta_deg, angle(Gamma_par) * 180 / pi, 'b-', 'LineWidth', 1.8); hold on;
    plot(theta_deg, angle(Gamma_perp) * 180 / pi, 'r--', 'LineWidth', 1.8);
    grid on; box on;
    xlabel('Incidence Angle \theta (degrees)', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Phase \angle\Gamma (degrees)', 'FontSize', 11, 'FontWeight', 'bold');
    legend({'Parallel (\Gamma_{||}) - VED', 'Perpendicular (\Gamma_{\perp}) - HED'}, ...
           'Location', 'southwest', 'FontSize', 10);
    xlim([0 90]);
    apply_ylim(p, [-200 200]);
    yticks(-180:90:180);

    % Silent export
    file_path = fullfile(p.out_dir, [fig_name, '.png']);
    print(fig, file_path, '-dpng', '-r300');
    close(fig);

    % Computed values, for the automated tests (Pruebas/test_limits.m)
    r = struct('theta_deg', theta_deg, 'Gamma_par', Gamma_par, ...
               'Gamma_perp', Gamma_perp, 'theta_B_deg', theta_B_deg);

end
