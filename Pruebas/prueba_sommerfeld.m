function nfallas = prueba_sommerfeld()
% =========================================================================
% PRUEBA AUTOMÁTICA DE LA REFERENCIA EXACTA (src/sommerfeld_dipolo.m y
% src/referencia_sommerfeld.m). Compara con:
%   1. El espacio libre (er = 1): R = R11 exacto.
%   2. El límite PEC (er -> inf a altura fija), ecuaciones (2.13) y (2.15),
%      y el orden de convergencia 1/sqrt(er).
%   3. El balance de potencia aire + dieléctrico (balance_potencia.m), sin
%      pérdidas, incluida h = 0.
%   4. El tramo propagante frente a (2.28) calculada por analisis_dielectrico.m.
%   5. La disipación cuasiestática del concreto con pérdidas para h -> 0.
%   6. La tendencia a R11 para h grande.
% Devuelve la cantidad de casos que fallaron.
% Uso, desde la raíz del repositorio:
%   addpath('src', 'Pruebas'); exit(prueba_sommerfeld() > 0)
% =========================================================================

    c = [];

    fprintf('Prueba de la referencia exacta de Sommerfeld\n');
    fprintf('GNU Octave %s\n\n', version());
    fprintf('%-56s %12s %12s %10s %10s  %s\n', 'Caso', 'Esperado', 'Obtenido', 'Error', 'Tolerancia', 'Estado');

    er_real     = 3.4;
    er_perdidas = 3.4 - 1i * 0.041;
    pec_v = @(x) 1 + 3   * (sin(x) ./ x.^3 - cos(x) ./ x.^2);
    pec_h = @(x) 1 - 1.5 * (sin(x) ./ x + cos(x) ./ x.^2 - sin(x) ./ x.^3);

    %% 1. Espacio libre
    e1 = sommerfeld_dipolo(1, [0 0.1 0.5]);
    c(end+1) = caso('max |R_VED - 1|, er = 1, h = 0; 0,1; 0,5', 0, max(abs(e1.R_v - 1)), 1e-9, 'abs');
    c(end+1) = caso('max |R_HED - 1|, er = 1, h = 0; 0,1; 0,5', 0, max(abs(e1.R_h - 1)), 1e-9, 'abs');

    %% 2. Límite PEC a altura fija
    hp = [0.05 0.1 0.25 0.5 1.0];
    x  = 4 * pi * hp;
    p4 = sommerfeld_dipolo(1e4, hp);
    p6 = sommerfeld_dipolo(1e6, hp);
    ev4 = max(abs(p4.R_v - pec_v(x)));  eh4 = max(abs(p4.R_h - pec_h(x)));
    ev6 = max(abs(p6.R_v - pec_v(x)));  eh6 = max(abs(p6.R_h - pec_h(x)));
    c(end+1) = caso('max |R_VED - (2.13)|, er = 1e6, 0,05 <= h <= 1', 0, ev6, 1.5e-2, 'abs');
    c(end+1) = caso('max |R_HED - (2.15)|, er = 1e6, 0,05 <= h <= 1', 0, eh6, 1.5e-2, 'abs');
    c(end+1) = caso('Convergencia VED: error(1e4) / error(1e6)', 10, ev4 / ev6, 1, 'abs');
    c(end+1) = caso('Convergencia HED: error(1e4) / error(1e6)', 10, eh4 / eh6, 1, 'abs');

    %% 3. Balance de potencia, concreto sin pérdidas
    hb = [0 0.01 0.05 0.1 0.2 0.35 0.5 1 2.5];
    sb = sommerfeld_dipolo(er_real, hb);
    b  = balance_potencia(er_real, hb);
    c(end+1) = caso('max |R_VED - (P_aire + P_diel)| / R, er = 3,4', 0, max(abs(sb.R_v - b.P_v) ./ b.P_v), 1e-8, 'abs');
    c(end+1) = caso('max |R_HED - (P_aire + P_diel)| / R, er = 3,4', 0, max(abs(sb.R_h - b.P_h) ./ b.P_h), 1e-8, 'abs');

    %% 4. Tramo propagante frente a (2.28) del repositorio (trapz, 600 puntos)
    r = referencia_sommerfeld();
    c(end+1) = caso('max |R_VED propagante - (2.28)|, 0,01 <= h <= 2,5', 0, max(abs(r.R_ex_prop_v - r.R_fresnel_v)), 1e-4, 'abs');

    %% 5. Disipación cuasiestática para h -> 0 (con pérdidas menos sin pérdidas)
    %    VED: 3 |Im{Δ}| / (2βh)^3,  HED: 3/2 |Im{Δ}| / (2βh)^3,  Δ = (er-1)/(er+1)
    h0  = 0.01;
    dlt = abs(imag((er_perdidas - 1) / (er_perdidas + 1)));
    sp  = sommerfeld_dipolo(er_perdidas, h0);
    s0  = sommerfeld_dipolo(er_real, h0);
    c(end+1) = caso('Disipacion VED, h = 0,01 (cuasiestatica)', 3   * dlt / (4*pi*h0)^3, sp.R_v - s0.R_v, 5e-2, 'rel');
    c(end+1) = caso('Disipacion HED, h = 0,01 (cuasiestatica)', 1.5 * dlt / (4*pi*h0)^3, sp.R_h - s0.R_h, 5e-2, 'rel');

    %% 6. Tendencia a R11
    c(end+1) = caso('R_VED / R11 exacta, h = 2,5', 1, r.R_ex_v(end), 1e-2, 'abs');
    c(end+1) = caso('R_HED / R11 exacta, h = 2,5', 1, r.R_ex_h(end), 1e-2, 'abs');

    %% 7. Valores informativos (sin criterio de aceptación)
    fprintf('\nValores informativos:\n');
    fprintf('  Concreto sin perdidas, h = 0: R_VED / R11 = %.4f, R_HED / R11 = %.4f\n', sb.R_v(1), sb.R_h(1));
    fprintf('  Fraccion de la potencia que entra al dielectrico, h = 0: VED %.3f, HED %.3f\n', ...
            b.Pdown_v(1) / b.P_v(1), b.Pdown_h(1) / b.P_h(1));
    fprintf('  Diferencia maxima entre el tramo propagante exacto del HED y (2.29): %.4f\n', ...
            max(abs(r.R_ex_prop_h - r.R_fresnel_h)));
    fprintf('\n  Concreto con perdidas (3,4 - j0,041):\n');
    fprintf('   h/lambda | R_VED exacta  imagenes  Fresnel | R_HED exacta  imagenes  Fresnel\n');
    for hh = [0.01 0.05 0.1 0.2 0.3 0.5 1 2.5]
        [~, i] = min(abs(r.h_lambda - hh));
        fprintf('   %8.2f |   %8.4f  %8.4f  %8.4f |   %8.4f  %8.4f  %8.4f\n', r.h_lambda(i), ...
                r.R_ex_v(i), r.R_img_v(i), r.R_fresnel_v(i), r.R_ex_h(i), r.R_img_h(i), r.R_fresnel_h(i));
    end
    fprintf('   h/lambda | D_VED exacta  imagenes  Fresnel | D_HED exacta  imagenes  Fresnel\n');
    for hh = [0.01 0.05 0.1 0.2 0.3 0.5 1 2.5]
        [~, i] = min(abs(r.h_lambda - hh));
        fprintf('   %8.2f |   %8.4f  %8.4f  %8.4f |   %8.4f  %8.4f  %8.4f\n', r.h_lambda(i), ...
                r.D_ex_v(i), r.D_img_v(i), r.D_fresnel_v(i), r.D_ex_h(i), r.D_img_h(i), r.D_fresnel_h(i));
    end
    err = @(y, ref) 100 * abs(y - ref) ./ ref;
    E = {'R_VED', err(r.R_img_v, r.R_ex_v), err(r.R_fresnel_v, r.R_ex_v); ...
         'R_HED', err(r.R_img_h, r.R_ex_h), err(r.R_fresnel_h, r.R_ex_h); ...
         'D_VED', err(r.D_img_v, r.D_ex_v), err(r.D_fresnel_v, r.D_ex_v); ...
         'D_HED', err(r.D_img_h, r.D_ex_h), err(r.D_fresnel_h, r.D_ex_h)};
    fprintf('\n  Error relativo frente a la referencia exacta (%%):\n');
    fprintf('   Magnitud | max h>=0,05: imagenes  Fresnel | max h>=0,5: imagenes  Fresnel | h desde la cual < 5 %%: imagenes  Fresnel\n');
    m05 = r.h_lambda >= 0.05 - 1e-9;
    m5  = r.h_lambda >= 0.5 - 1e-9;
    for k = 1:4
        fprintf('   %-8s |              %7.1f  %7.1f |             %7.1f  %7.1f |                         %7.2f  %7.2f\n', E{k,1}, ...
                max(E{k,2}(m05)), max(E{k,3}(m05)), max(E{k,2}(m5)), max(E{k,3}(m5)), ...
                altura_bajo(r.h_lambda, E{k,2}, 5), altura_bajo(r.h_lambda, E{k,3}, 5));
    end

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
    fprintf('%-56s %12.6g %12.6g %10.2e %10.1e  %s (%s)\n', nombre, real(esperado), real(obtenido), ...
            err, tol, estados{ok + 1}, tipo);
end

function h0 = altura_bajo(h, err, umbral)
% Primera altura a partir de la cual el error queda por debajo del umbral
% en todo el resto del rango calculado (NaN si no ocurre).
    ultimo = find(err >= umbral, 1, 'last');
    if isempty(ultimo)
        h0 = h(1);
    elseif ultimo == numel(h)
        h0 = NaN;
    else
        h0 = h(ultimo + 1);
    end
end
