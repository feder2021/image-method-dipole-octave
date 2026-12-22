function out = sommerfeld_dipolo(er, h_lambda)
% =========================================================================
% RESISTENCIA DE RADIACIÓN EXACTA DE UN DIPOLO CORTO SOBRE UN SEMIESPACIO
% DIELÉCTRICO: INTEGRAL DE SOMMERFELD EVALUADA EN EL PROPIO DIPOLO (rho = 0)
%
%   R_V / R11 = 1 + 3/2 Re{ Int_0^inf  s^3/sz  r_p(s) e^(-j2βh sz) ds }
%   R_H / R11 = 1 + 3/4 Re{ Int_0^inf  s/sz [r_s(s) - sz^2 r_p(s)] e^(-j2βh sz) ds }
%
% s = k_rho/β, sz = sqrt(1 - s^2) con Im(sz) <= 0 (convención e^{jωt}).
% Tramo propagante (0 <= s <= 1): s = sin(θ), coincide con (2.28).
% Tramo evanescente (s > 1): s = cosh(t), sz = -j sinh(t).
%
% Entradas: er (permitividad relativa, real o compleja con Im <= 0) y
% h_lambda (vector de alturas normalizadas h/λ).
% Salida: struct con R_v y R_h (totales) y R_v_prop y R_h_prop (solo el
% tramo propagante). Con pérdidas y h = 0 la resistencia diverge (Inf).
% =========================================================================

    opc  = {'AbsTol', 1e-12, 'RelTol', 1e-10};
    T_n  = acosh(sqrt(real(er)));      % s = sqrt(er): punto de rama del dieléctrico
    sin_perdidas = (imag(er) == 0);
    N = numel(h_lambda);
    [Vp, Ve, Hp, He] = deal(zeros(1, N));

    for i = 1:N
        bh = 2 * pi * h_lambda(i);
        fVp = @(th) prop_v(th, bh, er);
        fHp = @(th) prop_h(th, bh, er);
        fVe = @(t)  evan_v(t, bh, er);
        fHe = @(t)  evan_h(t, bh, er);
        Vp(i) = real(integral(fVp, 0, pi/2, opc{:}));
        Hp(i) = real(integral(fHp, 0, pi/2, opc{:}));
        Ve(i) = real(integral(fVe, 0, T_n, opc{:}));
        He(i) = real(integral(fHe, 0, T_n, opc{:}));
        % Sin pérdidas, para s > sqrt(er) el integrando es imaginario puro
        if ~sin_perdidas
            if bh == 0
                Ve(i) = Inf;  He(i) = Inf;
            else
                T_max = max(T_n, asinh(40 / bh));   % e^(-2βh sinh t) < e^(-80) más allá
                Ve(i) = Ve(i) + real(integral(fVe, T_n, T_max, opc{:}));
                He(i) = He(i) + real(integral(fHe, T_n, T_max, opc{:}));
            end
        end
    end

    out.h_lambda = h_lambda;
    out.R_v_prop = 1 + 1.5  * Vp;   out.R_v = out.R_v_prop + 1.5  * Ve;
    out.R_h_prop = 1 + 0.75 * Hp;   out.R_h = out.R_h_prop + 0.75 * He;
end

function sz2 = rama(arg)
% sz2 = sqrt(er - s^2) con Im(sz2) <= 0: onda que decae hacia z -> -inf.
% El argumento se pasa ya escrito como (er - 1) + sz^2, que es exacto para
% er = 1 cerca de la incidencia rasante (evita restar números casi iguales).
    sz2 = sqrt(arg);
    m = imag(sz2) > 0;
    sz2(m) = -sz2(m);
end

function [rs, rp] = coef(sz, sz2, er)
% Coeficientes de Fresnel: r_s (campo E, polarización perpendicular) y
% r_p (campo H, polarización paralela)
    rs = (sz - sz2) ./ (sz + sz2);
    rp = (er .* sz - sz2) ./ (er .* sz + sz2);
    rs(sz + sz2 == 0) = 0;         % 0/0 solo con er = 1 y s = 1: sin interfaz
    rp(er .* sz + sz2 == 0) = 0;
end

function f = prop_v(th, bh, er)
    s = sin(th);  sz = cos(th);
    [~, rp] = coef(sz, rama((er - 1) + sz.^2), er);
    f = s.^3 .* rp .* exp(-1j * 2 * bh * sz);              % s^3/sz ds = sin^3 dθ
end

function f = prop_h(th, bh, er)
    s = sin(th);  sz = cos(th);
    [rs, rp] = coef(sz, rama((er - 1) + sz.^2), er);
    f = s .* (rs - sz.^2 .* rp) .* exp(-1j * 2 * bh * sz); % s/sz ds = sin dθ
end

function f = evan_v(t, bh, er)
    s = cosh(t);  sz = -1j * sinh(t);
    [~, rp] = coef(sz, rama((er - 1) - sinh(t).^2), er);
    f = 1j * s.^3 .* rp .* exp(-2 * bh * sinh(t));         % s^3/sz ds = j cosh^3 dt
end

function f = evan_h(t, bh, er)
    s = cosh(t);  sz = -1j * sinh(t);
    [rs, rp] = coef(sz, rama((er - 1) - sinh(t).^2), er);
    f = 1j * s .* (rs + sinh(t).^2 .* rp) .* exp(-2 * bh * sinh(t));
end
