function radiacion()
% =========================================================================
% PATRONES DE RADIACIÓN POLARES EN dB
% Normalizados respecto al valor máximo del Plano PEC
% Escenarios: Espacio Libre, Plano PEC, Concreto Ideal, Concreto con Pérdidas
% =========================================================================

    % Verificación de la carpeta de salida
    if ~exist('pics', 'dir')
        mkdir('pics');
    end

    % Malla angular para el semiespacio superior (z >= 0)
    theta = linspace(-pi/2, pi/2, 600);
    abs_theta = abs(theta);

    % Parámetros geométricos y dinámicos de simulación
    h_vec_V = [0.001, 0.5, 1.0];   % Alturas normalizadas para dipolo vertical (VED)
    h_vec_H = [0.25, 0.5, 1.0];    % Alturas normalizadas para dipolo horizontal (HED)
    dB_min = -30;                  % Umbral dinámico inferior en dB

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
    % 1. FIGURAS POLARES EN dB PARA DIPOLO VERTICAL (VED)
    %% =========================================================================
    for i = 1:length(h_vec_V)
        h_lam = h_vec_V(i);
        bh = 2 * pi * h_lam;

        % Factor de elemento VED: sin(theta)
        f_elem = sin(abs_theta);

        % Evaluación del campo lejano total en los 4 escenarios
        E_free = f_elem .* abs(exp(1i*bh*cos(abs_theta)) + alpha_V_free * exp(-1i*bh*cos(abs_theta)));
        E_pec  = f_elem .* abs(exp(1i*bh*cos(abs_theta)) + alpha_V_pec  * exp(-1i*bh*cos(abs_theta)));
        E_real = f_elem .* abs(exp(1i*bh*cos(abs_theta)) + alpha_V_real * exp(-1i*bh*cos(abs_theta)));
        E_fano = f_elem .* abs(exp(1i*bh*cos(abs_theta)) + alpha_V_fano * exp(-1i*bh*cos(abs_theta)));

        % Factor de normalización referenciado al plano PEC
        norm_factor = max(E_pec);
        if norm_factor < 1e-5, norm_factor = max([max(E_free), 1e-6]); end

        fig_title = sprintf('Dipolo Vertical (VED) - h = %.3f \\lambda', h_lam);
        fig_name  = sprintf('VED_Polar_dB_h_%.3f', h_lam);

        % Creación de la figura oculta y exportación a archivo
        fig = figure('Name', fig_name, 'Position', [100, 100, 800, 440], 'Color', 'w', 'Visible', 'off');
        graficar_polar_dB(theta, E_free/norm_factor, E_pec/norm_factor, ...
                             E_real/norm_factor, E_fano/norm_factor, fig_title, dB_min);

        ruta_archivo = fullfile('pics', [fig_name, '.png']);
        print(fig, ruta_archivo, '-dpng', '-r300');
        close(fig);
    end

    %% =========================================================================
    % 2. FIGURAS POLARES EN dB PARA DIPOLO HORIZONTAL (HED)
    %% =========================================================================
    for i = 1:length(h_vec_H)
        h_lam = h_vec_H(i);
        bh = 2 * pi * h_lam;

        % Factor de elemento HED en el plano principal (phi = pi/2): unitario
        f_elem = ones(size(abs_theta));

        % Evaluación del campo lejano total en los 4 escenarios
        E_free = f_elem .* abs(exp(1i*bh*cos(abs_theta)) + alpha_H_free * exp(-1i*bh*cos(abs_theta)));
        E_pec  = f_elem .* abs(exp(1i*bh*cos(abs_theta)) + alpha_H_pec  * exp(-1i*bh*cos(abs_theta)));
        E_real = f_elem .* abs(exp(1i*bh*cos(abs_theta)) + alpha_H_real * exp(-1i*bh*cos(abs_theta)));
        E_fano = f_elem .* abs(exp(1i*bh*cos(abs_theta)) + alpha_H_fano * exp(-1i*bh*cos(abs_theta)));

        % Factor de normalización referenciado al plano PEC
        norm_factor = max(E_pec);
        if norm_factor < 1e-5, norm_factor = max([max(E_free), 1e-6]); end

        fig_title = sprintf('Dipolo Horizontal (HED) - h = %.3f \\lambda', h_lam);
        fig_name  = sprintf('HED_Polar_dB_h_%.3f', h_lam);

        % Creación de la figura oculta y exportación a archivo
        fig = figure('Name', fig_name, 'Position', [100, 100, 800, 440], 'Color', 'w', 'Visible', 'off');
        graficar_polar_dB(theta, E_free/norm_factor, E_pec/norm_factor, ...
                             E_real/norm_factor, E_fano/norm_factor, fig_title, dB_min);

        ruta_archivo = fullfile('pics', [fig_name, '.png']);
        print(fig, ruta_archivo, '-dpng', '-r300');
        close(fig);
    end

end

% =========================================================================
% RUTINAS AUXILIARES DE GRAFICACIÓN Y FORMATO POLAR
% =========================================================================

function graficar_polar_dB(theta, E_free_n, E_pec_n, E_real_n, E_fano_n, titulo_str, dB_min)
    hold on;
    dibujar_grilla_polar_dB(dB_min);

    % Mapeo de magnitud relativa a radio logarítmico
    r_free = campo_a_radio_dB(E_free_n, dB_min);
    r_pec  = campo_a_radio_dB(E_pec_n,  dB_min);
    r_real = campo_a_radio_dB(E_real_n, dB_min);
    r_fano = campo_a_radio_dB(E_fano_n, dB_min);

    % Paleta de colores para contraste en impresión
    col_free = [0.35 0.35 0.35];
    col_pec  = [0.00 0.30 0.70];
    col_real = [0.00 0.50 0.30];
    col_fano = [0.75 0.25 0.15];

    % Trazado de diagramas polares
    p1 = plot(r_free .* sin(theta), r_free .* cos(theta), '--', 'Color', col_free, 'LineWidth', 1.3, 'DisplayName', 'Espacio libre');
    p2 = plot(r_pec  .* sin(theta), r_pec  .* cos(theta), '-',  'Color', col_pec,  'LineWidth', 1.8, 'DisplayName', 'Plano PEC');
    p3 = plot(r_real .* sin(theta), r_real .* cos(theta), ':',  'Color', col_real, 'LineWidth', 1.6, 'DisplayName', 'Concreto Ideal (\epsilon_r)');
    p4 = plot(r_fano .* sin(theta), r_fano .* cos(theta), '-.', 'Color', col_fano, 'LineWidth', 1.6, 'DisplayName', 'Concreto con Pérdidas (\epsilon_r^*)');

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

    title(titulo_str, 'FontSize', 11, 'FontWeight', 'bold');
end

function r = campo_a_radio_dB(E_norm, dB_min)
    % Conversión de magnitud lineal normalizada a escala lineal radial de dB
    E_db = 20 * log10(max(E_norm, 1e-6));
    E_db(E_db < dB_min) = dB_min;
    r = (E_db - dB_min) / (-dB_min);
end

function dibujar_grilla_polar_dB(dB_min)
    % Renderizado de la grilla de referencia angular y de amplitud en dB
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

    % Trazado de la superficie del suelo (interfaz)
    line([-1.25, 1.25], [0, 0], 'Color', 'k', 'LineWidth', 1.2, 'HandleVisibility', 'off');
    x_hatch = linspace(-1.20, 1.20, 40);
    for x_h = x_hatch
        line([x_h, x_h - 0.03], [0, -0.04], 'Color', 'k', 'LineWidth', 0.6, 'HandleVisibility', 'off');
    end
end
