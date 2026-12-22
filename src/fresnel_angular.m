function r = fresnel_angular()
% =========================================================================
% ESPECTRO ANGULAR DE COEFICIENTES DE REFLEXIÓN DE FRESNEL
% Evaluación de módulo y fase para polarización TM (VED) y TE (HED)
% =========================================================================

    % Verificación de la carpeta de salida
    if ~exist('pics', 'dir')
        mkdir('pics');
    end

    % Malla angular para el espectro continuo de incidencia (0 a 90 grados)
    theta_deg = linspace(0.01, 89.99, 1500);
    theta     = theta_deg * pi / 180;

    % Propiedades dieléctricas del concreto
    er_perdidas = 3.4 - 1i * 0.041; % Concreto complejo con pérdidas a 2 GHz

    %% =========================================================================
    % 1. CÁLCULO DE COEFICIENTES DE FRESNEL (TM / PARALELO Y TE / PERPENDICULAR)
    %% =========================================================================
    eta_t = 1 / sqrt(er_perdidas);
    sin_theta = sin(theta);
    cos_theta = cos(theta);

    sin_theta_t = sin_theta .* eta_t;
    cos_theta_t = sqrt(1 - sin_theta_t.^2);

    % Coeficiente de reflexión paralelo (TM / VED)
    Gamma_par  = (cos_theta - eta_t .* cos_theta_t) ./ (cos_theta + eta_t .* cos_theta_t);

    % Coeficiente de reflexión perpendicular (TE / HED)
    Gamma_perp = (eta_t .* cos_theta - cos_theta_t) ./ (eta_t .* cos_theta + cos_theta_t);

    % Ángulo de Brewster equivalente para la parte real de la permitividad
    theta_B_deg = atan(sqrt(real(er_perdidas))) * 180 / pi;

    %% =========================================================================
    % 2. GRAFICACIÓN Y EXPORTACIÓN SILENCIOSA
    %% =========================================================================
    fig_name = 'Fresnel_Coeficientes_Angulares';
    fig = figure('Name', fig_name, 'Color', 'w', 'Position', [100, 100, 750, 600], 'Visible', 'off');

    % Subplot 1: Módulo del coeficiente de reflexión
    subplot(2, 1, 1);
    p1 = plot(theta_deg, abs(Gamma_par), 'b-', 'LineWidth', 1.8); hold on;
    p2 = plot(theta_deg, abs(Gamma_perp), 'r--', 'LineWidth', 1.8);

    plot([theta_B_deg, theta_B_deg], [0, 1.05], 'k:', 'LineWidth', 1.4);
    text(theta_B_deg + 1.5, 0.4, sprintf('Ángulo de Brewster \\approx %.1f^{\\circ}', theta_B_deg), ...
         'FontSize', 9, 'FontWeight', 'bold');

    grid on; box on;
    ylabel('Módulo |\Gamma|', 'FontSize', 11, 'FontWeight', 'bold');
    legend([p1, p2], {'Paralela (\Gamma_{||}) - VED', 'Perpendicular (\Gamma_{\perp}) - HED'}, ...
           'Location', 'southwest', 'FontSize', 10);
    title(sprintf('Coeficientes de Reflexión de Fresnel (Concreto: \\epsilon_r^* = %.2f - j%.3f)', ...
          real(er_perdidas), -imag(er_perdidas)), 'FontSize', 12, 'FontWeight', 'bold');
    xlim([0 90]);
    ylim([0 1.05]);

    % Subplot 2: Fase del coeficiente de reflexión
    subplot(2, 1, 2);
    plot(theta_deg, angle(Gamma_par) * 180 / pi, 'b-', 'LineWidth', 1.8); hold on;
    plot(theta_deg, angle(Gamma_perp) * 180 / pi, 'r--', 'LineWidth', 1.8);
    grid on; box on;
    xlabel('Ángulo de Incidencia \theta (grados)', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Fase \angle\Gamma (grados)', 'FontSize', 11, 'FontWeight', 'bold');
    legend({'Paralela (\Gamma_{||}) - VED', 'Perpendicular (\Gamma_{\perp}) - HED'}, ...
           'Location', 'southwest', 'FontSize', 10);
    xlim([0 90]);
    ylim([-200 200]);
    yticks(-180:90:180);

    % Exportación silenciosa
    ruta_archivo = fullfile('pics', [fig_name, '.png']);
    print(fig, ruta_archivo, '-dpng', '-r300');
    close(fig);

    % Valores calculados, para las pruebas automáticas (Pruebas/prueba_limites.m)
    r = struct('theta_deg', theta_deg, 'Gamma_par', Gamma_par, ...
               'Gamma_perp', Gamma_perp, 'theta_B_deg', theta_B_deg);

end
