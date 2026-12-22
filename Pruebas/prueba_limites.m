function nfallas = prueba_limites()
% =========================================================================
% PRUEBA AUTOMÁTICA DE LOS SCRIPTS DE src/
% Compara los valores calculados con:
%   1. Los límites analíticos de la Tabla 2.3 del informe (h -> 0).
%   2. Una integral numérica independiente del vector de Poynting sobre el
%      semiespacio superior, para el dipolo sobre un plano PEC.
%   3. Los coeficientes de Fresnel en incidencia normal y rasante, y el
%      ángulo de Brewster.
%   4. Una integración independiente (integral) de las expresiones espectrales
%      de Fresnel, para comprobar la integración con trapz de los scripts.
% Devuelve la cantidad de casos que fallaron.
% Uso, desde la raíz del repositorio:
%   addpath('src', 'Pruebas'); exit(prueba_limites() > 0)
% =========================================================================

    c = [];   % resultado de cada caso: 1 = OK, 0 = FALLA

    fprintf('Prueba de limites analiticos y verificacion independiente\n');
    fprintf('GNU Octave %s\n\n', version());
    fprintf('%-52s %12s %12s %10s %10s  %s\n', 'Caso', 'Esperado', 'Obtenido', 'Error', 'Tolerancia', 'Estado');

    % Valores del escenario (los mismos que usan los scripts)
    er_real     = 3.4;
    er_perdidas = 3.4 - 1i * 0.041;
    aV_real = -1 / (er_real + 1);      aH_real = -1 / (er_real - 1);
    aV_per  = -1 / (er_perdidas + 1);  aH_per  = -1 / (er_perdidas - 1);

    %% ---------------------------------------------------------------------
    % 1. Resistencia de radiación en h -> 0 (h/lambda = 1e-4)
    %% ---------------------------------------------------------------------
    r = resistencia_radiacion();
    c(end+1) = caso('R_VED / R11, PEC, h -> 0',                   2,               r.R_pec_v(1),  1e-3, 'rel');
    c(end+1) = caso('R_HED / R11, PEC, h -> 0',                   0,               r.R_pec_h(1),  1e-3, 'abs');
    c(end+1) = caso('R_VED / R11, concreto ideal, h -> 0',        1 + aV_real,     r.R_real_v(1), 1e-3, 'rel');
    c(end+1) = caso('R_HED / R11, concreto ideal, h -> 0',        1 + aH_real,     r.R_real_h(1), 1e-3, 'rel');
    c(end+1) = caso('R_VED / R11, concreto con perdidas, h -> 0', 1 + real(aV_per), r.R_fano_v(1), 1e-3, 'rel');
    c(end+1) = caso('R_HED / R11, concreto con perdidas, h -> 0', 1 + real(aH_per), r.R_fano_h(1), 1e-3, 'rel');

    %% ---------------------------------------------------------------------
    % 2. Resistencia sobre PEC frente a la integral de Poynting
    %    VED: R/R11 = 3   * int_0^1 (1 - u^2) cos^2(beta h u) du
    %    HED: R/R11 = 3/2 * int_0^1 (1 + u^2) sin^2(beta h u) du
    %    (u = cos(theta); para el HED ya se integró en phi)
    %% ---------------------------------------------------------------------
    bh = 2 * pi * r.h_lambda;
    opc = {'AbsTol', 1e-12, 'RelTol', 1e-10};
    Rv_num = arrayfun(@(b) 3   * integral(@(u) (1 - u.^2) .* cos(b * u).^2, 0, 1, opc{:}), bh);
    Rh_num = arrayfun(@(b) 1.5 * integral(@(u) (1 + u.^2) .* sin(b * u).^2, 0, 1, opc{:}), bh);
    c(end+1) = caso('max |R_VED PEC script - Poynting|, 0 < h <= 2,5',  0, max(abs(r.R_pec_v - Rv_num)), 1e-6, 'abs');
    c(end+1) = caso('max |R_HED PEC script - Poynting|, 0 < h <= 2,5',  0, max(abs(r.R_pec_h - Rh_num)), 1e-6, 'abs');

    %% ---------------------------------------------------------------------
    % 3. Directividad máxima en h -> 0
    %% ---------------------------------------------------------------------
    d = directividad();
    c(end+1) = caso('D_VED, PEC, h -> 0',                   3,   d.D_pec_v(1),  1e-3, 'rel');
    c(end+1) = caso('D_HED, PEC, h -> 0',                   7.5, d.D_pec_h(1),  1e-3, 'rel');
    c(end+1) = caso('D_VED, concreto ideal, h -> 0',        1.5 * abs(1 + aV_real)^2 / (1 + aV_real), d.D_real_v(1), 1e-3, 'rel');
    c(end+1) = caso('D_HED, concreto ideal, h -> 0',        1.5 * abs(1 + aH_real)^2 / (1 + aH_real), d.D_real_h(1), 1e-3, 'rel');
    c(end+1) = caso('D_VED, concreto con perdidas, h -> 0', 1.5 * abs(1 + aV_per)^2 / (1 + real(aV_per)), d.D_fano_v(1), 1e-3, 'rel');
    c(end+1) = caso('D_HED, concreto con perdidas, h -> 0', 1.5 * abs(1 + aH_per)^2 / (1 + real(aH_per)), d.D_fano_h(1), 1e-3, 'rel');

    %% ---------------------------------------------------------------------
    % 4. Coeficientes de Fresnel del concreto con pérdidas
    %% ---------------------------------------------------------------------
    f = fresnel_angular();
    g0 = (sqrt(er_perdidas) - 1) / (sqrt(er_perdidas) + 1);
    c(end+1) = caso('|Gamma_par| en incidencia normal',   abs(g0), abs(f.Gamma_par(1)),  1e-4, 'abs');
    c(end+1) = caso('|Gamma_perp| en incidencia normal',  abs(g0), abs(f.Gamma_perp(1)), 1e-4, 'abs');
    c(end+1) = caso('Gamma_par en incidencia rasante (89,99 grados)',  -1, real(f.Gamma_par(end)),  1e-2, 'abs');
    c(end+1) = caso('Gamma_perp en incidencia rasante (89,99 grados)', -1, real(f.Gamma_perp(end)), 1e-2, 'abs');
    [~, imin] = min(abs(f.Gamma_par));
    c(end+1) = caso('Angulo del minimo de |Gamma_par| (grados)', atan(sqrt(er_real)) * 180 / pi, f.theta_deg(imin), 0.5, 'abs');

    %% ---------------------------------------------------------------------
    % 5. Integración espectral de Fresnel: trapz de los scripts frente a integral
    %% ---------------------------------------------------------------------
    a = analisis_dielectrico();
    sq   = @(t) sqrt(er_perdidas - sin(t).^2);
    g_tm = @(t) (er_perdidas .* cos(t) - sq(t)) ./ (er_perdidas .* cos(t) + sq(t));
    g_te = @(t) (cos(t) - sq(t)) ./ (cos(t) + sq(t));
    Rv_fr = @(b) 1.5 * integral(@(t) sin(t).^3 .* real(1 + g_tm(t) .* exp(-2i * b * cos(t))), 0, pi/2, opc{:});
    Rh_fr = @(b)       integral(@(t) sin(t)    .* real(1 + g_te(t) .* exp(-2i * b * cos(t))), 0, pi/2, opc{:});
    b0 = 2 * pi * a.h_lambda(1);
    b1 = 2 * pi * a.h_lambda(end);
    c(end+1) = caso('R_VED / R11 Fresnel, h -> 0 (trapz frente a integral)',  Rv_fr(b0), a.R_fresnel_v(1),   1e-3, 'rel');
    c(end+1) = caso('R_HED / R11 Fresnel, h -> 0 (trapz frente a integral)',  Rh_fr(b0), a.R_fresnel_h(1),   1e-3, 'rel');
    c(end+1) = caso('R_VED / R11 Fresnel, h = 2,5 (trapz frente a integral)', Rv_fr(b1), a.R_fresnel_v(end), 1e-3, 'rel');
    c(end+1) = caso('R_HED / R11 Fresnel, h = 2,5 (trapz frente a integral)', Rh_fr(b1), a.R_fresnel_h(end), 1e-3, 'rel');

    %% ---------------------------------------------------------------------
    % 6. Valores informativos (sin criterio de aceptación)
    %% ---------------------------------------------------------------------
    e = error_resistencia_fano_fresnel();
    fprintf('\nValores informativos, concreto con perdidas (3,4 - j0,041):\n');
    fprintf('  R_VED / R11 en h -> 0:  imagenes %.4f, Fresnel %.4f\n', a.R_img_v(1), a.R_fresnel_v(1));
    fprintf('  R_HED / R11 en h -> 0:  imagenes %.4f, Fresnel %.4f\n', a.R_img_h(1), a.R_fresnel_h(1));
    fprintf('  D_VED en h = %.2f:      imagenes %.4f, Fresnel %.4f, error %.1f %%\n', a.h_lambda(end), ...
            a.D_img_v(end), a.D_fresnel_v(end), 100 * abs(a.D_img_v(end) - a.D_fresnel_v(end)) / a.D_fresnel_v(end));
    fprintf('  D_HED en h = %.2f:      imagenes %.4f, Fresnel %.4f, error %.1f %%\n', a.h_lambda(end), ...
            a.D_img_h(end), a.D_fresnel_h(end), 100 * abs(a.D_img_h(end) - a.D_fresnel_h(end)) / a.D_fresnel_h(end));
    [ev, iv] = max(e.err_R_v);
    [eh, ih] = max(e.err_R_h);
    fprintf('  Error maximo de R_VED:  %.1f %% en h = %.3f\n', ev, e.h_lambda(iv));
    fprintf('  Error maximo de R_HED:  %.1f %% en h = %.3f\n', eh, e.h_lambda(ih));
    fprintf('  Altura desde la cual el error de R es menor al 5 %%: VED h = %.3f, HED h = %.3f\n', ...
            altura_bajo(e.h_lambda, e.err_R_v, 5), altura_bajo(e.h_lambda, e.err_R_h, 5));

    ncasos  = numel(c);
    nfallas = sum(c == 0);
    fprintf('\n%d casos, %d fallas\n', ncasos, nfallas);
    if nfallas == 0
        fprintf('RESULTADO: OK\n');
    else
        fprintf('RESULTADO: FALLA\n');
    end

end

function ok = caso(nombre, esperado, obtenido, tol, tipo)
% Compara un valor obtenido con el esperado e imprime una línea del registro.
    if strcmp(tipo, 'rel')
        err = abs(obtenido - esperado) / abs(esperado);
    else
        err = abs(obtenido - esperado);
    end
    ok = double(err <= tol);
    estados = {'FALLA', 'OK'};
    fprintf('%-52s %12.6g %12.6g %10.2e %10.1e  %s (%s)\n', nombre, real(esperado), real(obtenido), ...
            err, tol, estados{ok + 1}, tipo);
end

function h0 = altura_bajo(h, err, umbral)
% Primera altura a partir de la cual el error queda por debajo del umbral
% en todo el resto del rango calculado.
    ultimo = find(err >= umbral, 1, 'last');
    if isempty(ultimo)
        h0 = h(1);
    elseif ultimo == numel(h)
        h0 = NaN;
    else
        h0 = h(ultimo + 1);
    end
end
