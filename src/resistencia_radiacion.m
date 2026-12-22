function r = resistencia_radiacion()
% =========================================================================
% RESISTENCIA DE RADIACIÓN NORMALIZADA (Rr / R11)
% Comparativa: Espacio Libre, PEC, Concreto Ideal y Concreto con Pérdidas
% =========================================================================

    % Verificación de la carpeta de salida
    if ~exist('pics', 'dir')
        mkdir('pics');
    end

    % Parámetros geométricos y dinámicos de simulación
    h_lambda = linspace(1e-4, 2.5, 1000);  % Alturas normalizadas para dipolos (h / lambda)
    x        = 4 * pi * h_lambda;          % Parámetro espacial 2*beta*h

    % Propiedades dieléctricas del concreto
    er_real     = 3.4;             % Concreto ideal sin pérdidas
    er_perdidas = 3.4 - 1i * 0.041;% Concreto complejo con pérdidas a 2 GHz

    % Factores de acoplamiento de imagen (alpha) según el modelo de Fano
    alpha_V_free = 0;
    alpha_V_pec  = +1;
    alpha_V_real = -1 / (er_real + 1);
    alpha_V_fano = -1 / (er_perdidas + 1);

    alpha_H_free = 0;
    alpha_H_pec  = -1;
    alpha_H_real = -1 / (er_real - 1);
    alpha_H_fano = -1 / (er_perdidas - 1);

    %% =========================================================================
    % 1. POLARIZACIÓN VERTICAL (VED)
    %% =========================================================================
    trig_v = (sin(x) ./ (x.^3)) - (cos(x) ./ (x.^2));

    % Evaluación de resistencia normalizada por FEM inducida
    R_free_v = ones(size(h_lambda));
    R_pec_v  = 1 + 3 * trig_v;
    R_real_v = 1 + 3 * real(alpha_V_real) .* trig_v;
    R_fano_v = 1 + 3 * real(alpha_V_fano) .* trig_v;

    % Creación de la figura oculta y exportación a archivo
    fig_name = 'Resistencia_Radiacion_VED';
    fig_v = figure('Name', fig_name, 'Position', [100, 100, 800, 480], 'Color', 'w', 'Visible', 'off');
    hold on;
    col_free = [0.35 0.35 0.35];
    col_pec  = [0.00 0.30 0.70];
    col_real = [0.00 0.50 0.30];
    col_fano = [0.75 0.25 0.15];

    plot(h_lambda, R_free_v, '--', 'Color', col_free, 'LineWidth', 1.3, 'DisplayName', 'Espacio libre');
    plot(h_lambda, R_pec_v,  '-',  'Color', col_pec,  'LineWidth', 1.8, 'DisplayName', 'Plano PEC');
    plot(h_lambda, R_real_v, ':',  'Color', col_real, 'LineWidth', 1.6, 'DisplayName', 'Concreto Ideal (\epsilon_r)');
    plot(h_lambda, R_fano_v, '-.', 'Color', col_fano, 'LineWidth', 1.6, 'DisplayName', 'Concreto con Pérdidas (\epsilon_r^*)');
    grid on; box on; xlim([0 2.5]);
    xlabel('Altura Normalizada (h / \lambda)', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Resistencia Normalizada (R_t / R_{11})', 'FontSize', 11, 'FontWeight', 'bold');
    title('Dipolo Vertical (VED)', 'FontSize', 12, 'FontWeight', 'bold');
    legend('Location', 'northeast', 'FontSize', 9);

    ruta_archivo = fullfile('pics', [fig_name, '.png']);
    print(fig_v, ruta_archivo, '-dpng', '-r300');
    close(fig_v);

    %% =========================================================================
    % 2. POLARIZACIÓN HORIZONTAL (HED)
    %% =========================================================================
    trig_h = (sin(x) ./ x) + (cos(x) ./ (x.^2)) - (sin(x) ./ (x.^3));

    % Evaluación de resistencia normalizada por FEM inducida
    R_free_h = ones(size(h_lambda));
    R_pec_h  = 1 + 1.5 * real(alpha_H_pec) .* trig_h;
    R_real_h = 1 + 1.5 * real(alpha_H_real) .* trig_h;
    R_fano_h = 1 + 1.5 * real(alpha_H_fano) .* trig_h;

    % Creación de la figura oculta y exportación a archivo
    fig_name = 'Resistencia_Radiacion_HED';
    fig_h = figure('Name', fig_name, 'Position', [150, 150, 800, 480], 'Color', 'w', 'Visible', 'off');
    hold on;
    plot(h_lambda, R_free_h, '--', 'Color', col_free, 'LineWidth', 1.3, 'DisplayName', 'Espacio libre');
    plot(h_lambda, R_pec_h,  '-',  'Color', col_pec,  'LineWidth', 1.8, 'DisplayName', 'Plano PEC');
    plot(h_lambda, R_real_h, ':',  'Color', col_real, 'LineWidth', 1.6, 'DisplayName', 'Concreto Ideal (\epsilon_r)');
    plot(h_lambda, R_fano_h, '-.', 'Color', col_fano, 'LineWidth', 1.6, 'DisplayName', 'Concreto con Pérdidas (\epsilon_r^*)');
    grid on; box on; xlim([0 2.5]);
    xlabel('Altura Normalizada (h / \lambda)', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Resistencia Normalizada (R_t / R_{11})', 'FontSize', 11, 'FontWeight', 'bold');
    title('Dipolo Horizontal (HED)', 'FontSize', 12, 'FontWeight', 'bold');
    legend('Location', 'southeast', 'FontSize', 9);

    ruta_archivo = fullfile('pics', [fig_name, '.png']);
    print(fig_h, ruta_archivo, '-dpng', '-r300');
    close(fig_h);

    % Valores calculados, para las pruebas automáticas (Pruebas/prueba_limites.m)
    r = struct('h_lambda', h_lambda, ...
               'R_pec_v', R_pec_v, 'R_real_v', R_real_v, 'R_fano_v', R_fano_v, ...
               'R_pec_h', R_pec_h, 'R_real_h', R_real_h, 'R_fano_h', R_fano_h);

end
