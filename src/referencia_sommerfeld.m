function r = referencia_sommerfeld()
% =========================================================================
% REFERENCIA EXACTA (INTEGRAL DE SOMMERFELD) FRENTE A LOS MODELOS DE
% IMÁGENES (FANO) Y DE FRESNEL, SOBRE CONCRETO CON PÉRDIDAS A 2 GHz
% Resistencia: integral de Sommerfeld en el dipolo (sommerfeld_dipolo.m).
% Directividad: diagrama de campo lejano en el aire (Fresnel, exacto para
% la onda espacial) dividido por la potencia total exacta, que incluye la
% potencia que entra al dieléctrico.
% =========================================================================

    if ~exist('pics', 'dir')
        mkdir('pics');
    end

    er_perdidas = 3.4 - 1i * 0.041;
    er_real     = 3.4;
    h_lambda = linspace(0.01, 2.5, 250);

    % Referencia exacta
    ex  = sommerfeld_dipolo(er_perdidas, h_lambda);
    ex0 = sommerfeld_dipolo(er_real, [0 h_lambda]);   % sin pérdidas, incluye h = 0

    % Directividad con la potencia exacta: máximo en el hemisferio superior
    theta = linspace(0, pi/2, 4001)';
    s = sin(theta);  sz = cos(theta);  sz2 = sqrt(er_perdidas - s.^2);
    g_te = (sz - sz2) ./ (sz + sz2);
    g_tm = (er_perdidas * sz - sz2) ./ (er_perdidas * sz + sz2);
    [Umax_v, Umax_h] = deal(zeros(size(h_lambda)));
    for i = 1:numel(h_lambda)
        e = exp(-1i * 4 * pi * h_lambda(i) * sz);
        Umax_v(i) = max(s.^2 .* abs(1 + g_tm .* e).^2);
        % HED: plano H (solo Γ⊥) y plano E (solo Γ∥); el máximo está en uno de los dos
        Umax_h(i) = max([abs(1 + g_te .* e).^2; sz.^2 .* abs(1 - g_tm .* e).^2]);
    end
    D_ex_v = 1.5 * Umax_v ./ ex.R_v;
    D_ex_h = 1.5 * Umax_h ./ ex.R_h;

    % Modelos de imágenes y de Fresnel del repositorio, en la misma malla
    a = analisis_dielectrico();
    q = @(y) interp1(a.h_lambda, y, h_lambda);

    r = struct('h_lambda', h_lambda, ...
               'R_ex_v', ex.R_v, 'R_ex_h', ex.R_h, ...
               'R_ex_prop_v', ex.R_v_prop, 'R_ex_prop_h', ex.R_h_prop, ...
               'R_ex0_v', ex0.R_v, 'R_ex0_h', ex0.R_h, 'h_lambda0', [0 h_lambda], ...
               'D_ex_v', D_ex_v, 'D_ex_h', D_ex_h, ...
               'R_img_v', q(a.R_img_v), 'R_img_h', q(a.R_img_h), ...
               'R_fresnel_v', q(a.R_fresnel_v), 'R_fresnel_h', q(a.R_fresnel_h), ...
               'D_img_v', q(a.D_img_v), 'D_img_h', q(a.D_img_h), ...
               'D_fresnel_v', q(a.D_fresnel_v), 'D_fresnel_h', q(a.D_fresnel_h));

    %% Gráfica: tres modelos (4 subplots)
    col_ex      = [0.00 0.00 0.00];
    col_img     = [0.85 0.20 0.10];
    col_fresnel = [0.00 0.45 0.85];
    col_sinp    = [0.55 0.55 0.55];

    fig_name = 'Referencia_Sommerfeld_Tres_Modelos';
    fig = figure('Name', fig_name, 'Position', [50, 50, 1000, 700], 'Color', 'w', 'Visible', 'off');

    titulos = {'a) Resistencia de radiación - VED', 'b) Resistencia de radiación - HED', ...
               'c) Directividad - VED', 'd) Directividad - HED'};
    Y = {r.R_ex_v, r.R_img_v, r.R_fresnel_v, r.R_ex0_v; ...
         r.R_ex_h, r.R_img_h, r.R_fresnel_h, r.R_ex0_h; ...
         r.D_ex_v, r.D_img_v, r.D_fresnel_v, []; ...
         r.D_ex_h, r.D_img_h, r.D_fresnel_h, []};
    ylims = {[0 3.5], [0 2], [0 6.5], [0 6.5]};
    ylabels = {'Resistencia Normalizada (R_t / R_{11})', 'Resistencia Normalizada (R_t / R_{11})', ...
               'Directividad Máxima (D_{max})', 'Directividad Máxima (D_{max})'};

    for k = 1:4
        subplot(2, 2, k);
        plot(h_lambda, Y{k,1}, '-', 'Color', col_ex, 'LineWidth', 2.0, 'DisplayName', 'Sommerfeld (exacto)'); hold on;
        if ~isempty(Y{k,4})
            plot(r.h_lambda0, Y{k,4}, ':', 'Color', col_sinp, 'LineWidth', 1.6, 'DisplayName', 'Sommerfeld sin pérdidas');
        end
        plot(h_lambda, Y{k,2}, '-',  'Color', col_img,     'LineWidth', 1.4, 'DisplayName', 'Imágenes');
        plot(h_lambda, Y{k,3}, '--', 'Color', col_fresnel, 'LineWidth', 1.4, 'DisplayName', 'Fresnel');
        grid on; box on; xlim([0 2.5]); ylim(ylims{k});
        xlabel('Altura Normalizada (h / \lambda)', 'FontSize', 10, 'FontWeight', 'bold');
        ylabel(ylabels{k}, 'FontSize', 10, 'FontWeight', 'bold');
        title(titulos{k}, 'FontSize', 11, 'FontWeight', 'bold');
        if k <= 2
            legend('Location', 'northeast', 'FontSize', 8);
        else
            legend('Location', 'southeast', 'FontSize', 8);
        end
    end

    ruta_archivo = fullfile('pics', [fig_name, '.png']);
    print(fig, ruta_archivo, '-dpng', '-r300');
    close(fig);

end
