function r = directividad()
% =========================================================================
% DIRECTIVIDAD MÁXIMA Y GANANCIA DE UN DIPOLO SOBRE UNA INTERFAZ
% Análisis comparativo: Espacio Libre, PEC, Concreto Ideal y Concreto Fano
% =========================================================================

    % Verificación de la carpeta de salida
    if ~exist('pics', 'dir')
        mkdir('pics');
    end

    % Malla angular para el semiespacio superior (z >= 0)
    Ntheta    = 1000;
    theta     = linspace(0, pi/2, Ntheta)';

    % Parámetros geométricos y dinámicos de simulación
    h_lambda  = linspace(1e-4, 2.5, 1000);  % Alturas normalizadas (h / lambda)
    bh        = 2 * pi * h_lambda;
    x         = 2 * bh;
    D_free_val= 1.5;

    theta_mat = repmat(theta, 1, length(bh));
    kh_mat    = repmat(bh, Ntheta, 1);
    sin_theta = sin(theta_mat);
    cos_theta = cos(theta_mat);

    % Propiedades dieléctricas del concreto
    er_real     = 3.4;               % Concreto ideal sin pérdidas
    er_perdidas = 3.4 - 1i * 0.041;  % Concreto complejo con pérdidas a 2 GHz

    % Factores de acoplamiento de imagen (alpha) según el modelo de Fano
    alpha_V_real = -1 / (er_real + 1);
    alpha_V_fano = -1 / (er_perdidas + 1);

    alpha_H_pec  = -1;
    alpha_H_real = -1 / (er_real - 1);
    alpha_H_fano = -1 / (er_perdidas - 1);

    %% =========================================================================
    % 1. POLARIZACIÓN VERTICAL (VED)
    %% =========================================================================
    % Funciones auxiliares de radiación e impedancia
    trig_v = sin(x)./(x.^3) - cos(x)./(x.^2);

    % Resistencias de radiación normalizadas (Rt / R11) por FEM
    R_real_v = 1 + 3 * real(alpha_V_real) .* trig_v;
    R_fano_v = 1 + 3 * real(alpha_V_fano) .* trig_v;

    % Directividad PEC oficial: D_PEC^V = 6 / [1 + 3*trig_v(2*beta*h)]
    D_pec_v  = 6 ./ (1 + 3 * trig_v);

    % Intensidad de radiación en el aire y Directividad/Ganancia dinámica
    U_real_v = sin_theta.^2 .* abs(1 + alpha_V_real .* exp(-1i*2*kh_mat.*cos_theta)).^2;
    U_fano_v = sin_theta.^2 .* abs(1 + alpha_V_fano .* exp(-1i*2*kh_mat.*cos_theta)).^2;

    D_real_v = (1.5 * max(U_real_v, [], 1)) ./ R_real_v;
    D_fano_v = (1.5 * max(U_fano_v, [], 1)) ./ R_fano_v;

    % Creación de la figura y exportación
    fig_name = 'Directividad_VED';
    fig_v = figure('Name', fig_name, 'Position', [100, 100, 800, 480], 'Color', 'w', 'Visible', 'off');
    hold on;
    col_free = [0.35 0.35 0.35];
    col_pec  = [0.00 0.30 0.70];
    col_real = [0.00 0.50 0.30];
    col_fano = [0.75 0.25 0.15];

    plot(h_lambda, D_free_val*ones(size(h_lambda)), '--', 'Color', col_free, 'LineWidth', 1.3, 'DisplayName', 'Espacio libre');
    plot(h_lambda, D_pec_v,  '-',  'Color', col_pec,  'LineWidth', 1.8, 'DisplayName', 'Plano PEC');
    plot(h_lambda, D_real_v, ':',  'Color', col_real, 'LineWidth', 1.8, 'DisplayName', 'Concreto Ideal (\epsilon_r)');
    plot(h_lambda, D_fano_v, '-.', 'Color', col_fano, 'LineWidth', 1.8, 'DisplayName', 'Concreto con Pérdidas (Fano)');
    grid on; box on; xlim([0 2.5]);
    title('Dipolo Vertical (VED)', 'FontSize', 12, 'FontWeight', 'bold');
    xlabel('Altura Normalizada (h / \lambda)', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Directividad Máxima (D_{max})', 'FontSize', 11, 'FontWeight', 'bold');
    legend('Location', 'northeast', 'FontSize', 9);

    ruta_archivo = fullfile('pics', [fig_name, '.png']);
    print(fig_v, ruta_archivo, '-dpng', '-r300');
    close(fig_v);

    %% =========================================================================
    % 2. POLARIZACIÓN HORIZONTAL (HED)
    %% =========================================================================
    % Funciones auxiliares de radiación e impedancia
    trig_h = sin(x)./x + cos(x)./(x.^2) - sin(x)./(x.^3);

    % Resistencias de radiación normalizadas (Rt / R11) por FEM
    R_pec_h  = 1 + 1.5 * real(alpha_H_pec) .* trig_h;
    R_real_h = 1 + 1.5 * real(alpha_H_real) .* trig_h;
    R_fano_h = 1 + 1.5 * real(alpha_H_fano) .* trig_h;

    % Directividad PEC (Balanis - Rastreo de envolvente pico)
    num_pec_h = 6 * ones(size(bh));
    num_pec_h(bh <= pi/2) = 6 * sin(bh(bh <= pi/2)).^2;
    D_pec_h = num_pec_h ./ R_pec_h;

    % Intensidad de radiación en el aire y Directividad/Ganancia dinámica
    U_real_h = abs(1 + alpha_H_real .* exp(-1i*2*kh_mat.*cos_theta)).^2;
    U_fano_h = abs(1 + alpha_H_fano .* exp(-1i*2*kh_mat.*cos_theta)).^2;

    D_real_h = (1.5 * max(U_real_h, [], 1)) ./ R_real_h;
    D_fano_h = (1.5 * max(U_fano_h, [], 1)) ./ R_fano_h;

    % Creación de la figura y exportación
    fig_name = 'Directividad_HED';
    fig_h = figure('Name', fig_name, 'Position', [150, 150, 800, 480], 'Color', 'w', 'Visible', 'off');
    hold on;
    plot(h_lambda, D_free_val*ones(size(h_lambda)), '--', 'Color', col_free, 'LineWidth', 1.3, 'DisplayName', 'Espacio libre');
    plot(h_lambda, D_pec_h,  '-',  'Color', col_pec,  'LineWidth', 1.8, 'DisplayName', 'Plano PEC');
    plot(h_lambda, D_real_h, ':',  'Color', col_real, 'LineWidth', 1.8, 'DisplayName', 'Concreto Ideal (\epsilon_r)');
    plot(h_lambda, D_fano_h, '-.', 'Color', col_fano, 'LineWidth', 1.8, 'DisplayName', 'Concreto con Pérdidas (Fano)');
    grid on; box on; xlim([0 2.5]);
    title('Dipolo Horizontal (HED)', 'FontSize', 12, 'FontWeight', 'bold');
    xlabel('Altura Normalizada (h / \lambda)', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Directividad Máxima (D_{max})', 'FontSize', 11, 'FontWeight', 'bold');
    legend('Location', 'northeast', 'FontSize', 9);

    ruta_archivo = fullfile('pics', [fig_name, '.png']);
    print(fig_h, ruta_archivo, '-dpng', '-r300');
    close(fig_h);

    % Valores calculados, para las pruebas automáticas (Pruebas/prueba_limites.m)
    r = struct('h_lambda', h_lambda, ...
               'D_pec_v', D_pec_v, 'D_real_v', D_real_v, 'D_fano_v', D_fano_v, ...
               'D_pec_h', D_pec_h, 'D_real_h', D_real_h, 'D_fano_h', D_fano_h);

end
