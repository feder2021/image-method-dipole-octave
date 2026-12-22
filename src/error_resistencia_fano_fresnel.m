function r = error_resistencia_fano_fresnel()
% =========================================================================
% ERROR RELATIVO PORCENTUAL EN RESISTENCIA DE RADIACIÓN: FANO VS. FRESNEL
% Comparativa entre el modelo de imágenes dinámicas y la formulación espectral
% =========================================================================

    % Verificación de la carpeta de salida
    if ~exist('pics', 'dir')
        mkdir('pics');
    end

    % Malla angular para el semiespacio superior (z >= 0)
    theta = linspace(0, pi/2, 300)';

    % Parámetros geométricos y dinámicos de simulación
    h_lambda = linspace(0.01, 2.5, 800);   % Alturas normalizadas para dipolos (h / lambda)
    bh       = 2 * pi * h_lambda;
    x        = 2 * bh;

    theta_mat = repmat(theta, 1, length(bh));
    kh_mat    = repmat(bh, length(theta), 1);
    sin_theta = sin(theta_mat);
    cos_theta = cos(theta_mat);

    % Propiedades dieléctricas del concreto
    er_perdidas = 3.4 - 1i * 0.041; % Concreto complejo con pérdidas a 2 GHz

    % Factores de acoplamiento de imagen (alpha) según el modelo de Fano
    alpha_V_fano = -1 / (er_perdidas + 1);
    alpha_H_fano = -1 / (er_perdidas - 1);

    %% =========================================================================
    % 1. CÁLCULO DE RESISTENCIAS (FANO VS. FRESNEL) Y EVALUACIÓN DEL ERROR
    %% =========================================================================
    % Resistencia según el modelo de imágenes dinámicas (Fano)
    trig_v = (sin(x) ./ (x.^3)) - (cos(x) ./ (x.^2));
    trig_h = (sin(x) ./ x) + (cos(x) ./ (x.^2)) - (sin(x) ./ (x.^3));

    R_fano_v = 1 + 3 * real(alpha_V_fano) .* trig_v;
    R_fano_h = 1 + 1.5 * real(alpha_H_fano) .* trig_h;

    % Resistencia según la formulación espectral continua (Fresnel)
    sqrt_term   = sqrt(er_perdidas - sin_theta.^2);
    gamma_tm    = (er_perdidas .* cos_theta - sqrt_term) ./ (er_perdidas .* cos_theta + sqrt_term);
    gamma_te    = (cos_theta - sqrt_term) ./ (cos_theta + sqrt_term);

    integrand_v = sin_theta.^3 .* real(1 + gamma_tm .* exp(-1i * 2 * kh_mat .* cos_theta));
    R_fres_v    = 1.5 * trapz(theta, integrand_v, 1);

    integrand_h = sin_theta .* real(1 + gamma_te .* exp(-1i * 2 * kh_mat .* cos_theta));
    R_fres_h    = trapz(theta, integrand_h, 1);

    % Cálculo del error relativo porcentual
    err_R_v = abs((R_fano_v - R_fres_v) ./ R_fres_v) * 100;
    err_R_h = abs((R_fano_h - R_fres_h) ./ R_fres_h) * 100;

    %% =========================================================================
    % 2. GRAFICACIÓN Y EXPORTACIÓN SILENCIOSA
    %% =========================================================================
    fig_name = 'Error_Resistencia_Fano_vs_Fresnel';
    fig = figure('Name', fig_name, 'Position', [100, 100, 800, 480], 'Color', 'w', 'Visible', 'off');
    hold on;

    plot(h_lambda, err_R_v, '-', 'Color', [0.00 0.45 0.85], 'LineWidth', 1.8, 'DisplayName', 'Error Resistencia VED');
    plot(h_lambda, err_R_h, '--', 'Color', [0.85 0.20 0.10], 'LineWidth', 1.8, 'DisplayName', 'Error Resistencia HED');

    grid on; box on;
    xlim([0 2.5]); ylim([0 40]);
    plot([0 2.5], [5 5], 'k:', 'LineWidth', 1.2, 'HandleVisibility', 'off');
    text(1.8, 6.5, 'Umbral de referencia (5%)', 'FontSize', 9, 'FontWeight', 'bold');

    xlabel('Altura Normalizada (h / \lambda)', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Error Relativo Porcentual E_R (%)', 'FontSize', 11, 'FontWeight', 'bold');
    title('Error Relativo en Resistencia: Fano frente a Espectro de Fresnel', 'FontSize', 11, 'FontWeight', 'bold');
    legend('Location', 'northeast', 'FontSize', 9);

    % Exportación silenciosa
    ruta_archivo = fullfile('pics', [fig_name, '.png']);
    print(fig, ruta_archivo, '-dpng', '-r300');
    close(fig);

    % Valores calculados, para las pruebas automáticas (Pruebas/prueba_limites.m)
    r = struct('h_lambda', h_lambda, 'err_R_v', err_R_v, 'err_R_h', err_R_h);

end
