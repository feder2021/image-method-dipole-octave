function r = analisis_dielectrico()
% =========================================================================
% ANÁLISIS COMPARATIVO: MODELO DE FANO VS. FORMULACIÓN DE FRESNEL
% Comparativa entre el modelo de imágenes dinámicas y el modelo espectral continuo
% =========================================================================

    % Verificación de la carpeta de salida
    if ~exist('pics', 'dir')
        mkdir('pics');
    end

    % Malla angular para el semiespacio superior (z >= 0)
    theta = linspace(0, pi/2, 600)';

    % Parámetros geométricos y dinámicos de simulación
    h_lambda = linspace(1e-4, 2.5, 1000);  % Alturas normalizadas para dipolos (h / lambda)
    bh       = 2 * pi * h_lambda;
    x        = 2 * bh;
    D_free_val = 1.5;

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
    % 1. POLARIZACIÓN VERTICAL (VED)
    %% =========================================================================
    % 1.1 Modelo de Imágenes Dinámicas (Fano)
    trig_v = sin(x)./(x.^3) - cos(x)./(x.^2);
    R_img_v    = 1 + 3 * real(alpha_V_fano) .* trig_v;
    F_img_v    = 1 + alpha_V_fano .* exp(-1i * 2 * kh_mat .* cos_theta);
    U_img_v    = (sin_theta.^2) .* abs(F_img_v).^2;
    Umax_img_v = max(U_img_v, [], 1);
    D_img_v    = (1.5 * Umax_img_v) ./ R_img_v;

    % 1.2 Formulación Espectral Continua (Fresnel)
    sqrt_term   = sqrt(er_perdidas - sin_theta.^2);
    gamma_tm    = (er_perdidas .* cos_theta - sqrt_term) ./ (er_perdidas .* cos_theta + sqrt_term);
    F_fresnel_v = 1 + gamma_tm .* exp(-1i * 2 * kh_mat .* cos_theta);
    integrand_v = (sin_theta.^3) .* real(F_fresnel_v);
    R_fresnel_v = 1.5 * trapz(theta, integrand_v, 1);
    U_fresnel_v = (sin_theta.^2) .* abs(F_fresnel_v).^2;
    Umax_fresnel_v = max(U_fresnel_v, [], 1);
    D_fresnel_v = (1.5 * Umax_fresnel_v) ./ R_fresnel_v;

    %% =========================================================================
    % 2. POLARIZACIÓN HORIZONTAL (HED)
    %% =========================================================================
    % 2.1 Modelo de Imágenes Dinámicas (Fano)
    trig_h = sin(x)./x + cos(x)./(x.^2) - sin(x)./(x.^3);
    R_img_h    = 1 + 1.5 * real(alpha_H_fano) .* trig_h;
    F_img_h    = 1 + alpha_H_fano .* exp(-1i * 2 * kh_mat .* cos_theta);
    U_img_h    = abs(F_img_h).^2;
    Umax_img_h = max(U_img_h, [], 1);
    D_img_h    = (1.5 * Umax_img_h) ./ R_img_h;

    % 2.2 Formulación Espectral Continua (Fresnel)
    gamma_te    = (cos_theta - sqrt_term) ./ (cos_theta + sqrt_term);
    F_fresnel_h = 1 + gamma_te .* exp(-1i * 2 * kh_mat .* cos_theta);
    integrand_h = sin_theta .* real(F_fresnel_h);
    R_fresnel_h = trapz(theta, integrand_h, 1);
    U_fresnel_h = abs(F_fresnel_h).^2;
    Umax_fresnel_h = max(U_fresnel_h, [], 1);
    D_fresnel_h = (D_free_val * Umax_fresnel_h) ./ R_fresnel_h;

    %% =========================================================================
    % 3. GRÁFICA COMPARATIVA COMBINADA (4 SUBPLOTS)
    %% =========================================================================
    col_img     = [0.85 0.20 0.10];
    col_fresnel = [0.00 0.45 0.85];

    fig_name = 'Analisis_Dielectrico_Fano_vs_Fresnel';
    fig = figure('Name', fig_name, 'Position', [50, 50, 1000, 700], 'Color', 'w', 'Visible', 'off');

    % Subplot a: Resistencia VED
    subplot(2,2,1);
    plot(h_lambda, R_img_v, '-', 'Color', col_img, 'LineWidth', 1.8, 'DisplayName', 'Imágenes'); hold on;
    plot(h_lambda, R_fresnel_v, '--', 'Color', col_fresnel, 'LineWidth', 1.6, 'DisplayName', 'Fresnel');
    grid on; box on; xlim([0 2.5]); ylim([0.7 1.1]);
    xlabel('Altura Normalizada (h / \lambda)', 'FontSize', 10, 'FontWeight', 'bold');
    ylabel('Resistencia Normalizada (R_t / R_{11})', 'FontSize', 10, 'FontWeight', 'bold');
    title('a) Resistencia de radiación - VED', 'FontSize', 11, 'FontWeight', 'bold');
    legend('Location', 'southeast', 'FontSize', 9);

    % Subplot b: Resistencia HED
    subplot(2,2,2);
    plot(h_lambda, R_img_h, '-', 'Color', col_img, 'LineWidth', 1.8, 'DisplayName', 'Imágenes'); hold on;
    plot(h_lambda, R_fresnel_h, '--', 'Color', col_fresnel, 'LineWidth', 1.6, 'DisplayName', 'Fresnel');
    grid on; box on; xlim([0 2.5]); ylim([0.2 1.4]);
    xlabel('Altura Normalizada (h / \lambda)', 'FontSize', 10, 'FontWeight', 'bold');
    ylabel('Resistencia Normalizada (R_t / R_{11})', 'FontSize', 10, 'FontWeight', 'bold');
    title('b) Resistencia de radiación - HED', 'FontSize', 11, 'FontWeight', 'bold');
    legend('Location', 'northeast', 'FontSize', 9);

    % Subplot c: Directividad VED
    subplot(2,2,3);
    plot(h_lambda, D_img_v, '-', 'Color', col_img, 'LineWidth', 1.8, 'DisplayName', 'Imágenes'); hold on;
    plot(h_lambda, D_fresnel_v, '--', 'Color', col_fresnel, 'LineWidth', 1.6, 'DisplayName', 'Fresnel');
    grid on; box on; xlim([0 2.5]); ylim([0.8 6.5]);
    xlabel('Altura Normalizada (h / \lambda)', 'FontSize', 10, 'FontWeight', 'bold');
    ylabel('Directividad Máxima (D_{max})', 'FontSize', 10, 'FontWeight', 'bold');
    title('c) Directividad - VED', 'FontSize', 11, 'FontWeight', 'bold');
    legend('Location', 'southeast', 'FontSize', 9);

    % Subplot d: Directividad HED
    subplot(2,2,4);
    plot(h_lambda, D_img_h, '-', 'Color', col_img, 'LineWidth', 1.8, 'DisplayName', 'Imágenes'); hold on;
    plot(h_lambda, D_fresnel_h, '--', 'Color', col_fresnel, 'LineWidth', 1.6, 'DisplayName', 'Fresnel');
    grid on; box on; xlim([0 2.5]); ylim([0.5 6.5]);
    xlabel('Altura Normalizada (h / \lambda)', 'FontSize', 10, 'FontWeight', 'bold');
    ylabel('Directividad Máxima (D_{max})', 'FontSize', 10, 'FontWeight', 'bold');
    title('d) Directividad - HED', 'FontSize', 11, 'FontWeight', 'bold');
    legend('Location', 'northeast', 'FontSize', 9);

    % Exportación silenciosa
    ruta_archivo = fullfile('pics', [fig_name, '.png']);
    print(fig, ruta_archivo, '-dpng', '-r300');
    close(fig);

    % Valores calculados, para las pruebas automáticas (Pruebas/prueba_limites.m)
    r = struct('h_lambda', h_lambda, ...
               'R_img_v', R_img_v, 'R_fresnel_v', R_fresnel_v, ...
               'D_img_v', D_img_v, 'D_fresnel_v', D_fresnel_v, ...
               'R_img_h', R_img_h, 'R_fresnel_h', R_fresnel_h, ...
               'D_img_h', D_img_h, 'D_fresnel_h', D_fresnel_h);

end
