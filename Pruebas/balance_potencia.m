function out = balance_potencia(er, h_lambda)
% =========================================================================
% VERIFICACIÓN INDEPENDIENTE DE LA REFERENCIA DE SOMMERFELD (solo dieléctrico
% sin pérdidas). Suma la potencia que atraviesa un plano por encima del
% dipolo (hacia el aire) y la transmitida al dieléctrico, calculadas con
% |campo|^2 de cada componente espectral. No usa Re{campo reflejado} como
% sommerfeld_dipolo.m, de modo que la coincidencia comprueba la
% normalización de ambos tramos, en particular el evanescente (1 < s < n).
% Potencias normalizadas a la del dipolo en espacio libre.
% =========================================================================

    assert(imag(er) == 0, 'balance_potencia solo admite er real');
    n = sqrt(er);
    opc = {'AbsTol', 1e-12, 'RelTol', 1e-10};
    N = numel(h_lambda);
    [Uv, Dv, Uh, Dh] = deal(zeros(1, N));
    for i = 1:N
        bh = 2 * pi * h_lambda(i);
        Uv(i) = integral(@(th) arriba_v(th, bh, er), 0, pi/2, opc{:});
        Uh(i) = integral(@(th) arriba_h(th, bh, er), 0, pi/2, opc{:});
        fDv = @(s) abajo_v(s, bh, er);
        fDh = @(s) abajo_h(s, bh, er);
        Dv(i) = integral(fDv, 0, 1, opc{:}) + integral(fDv, 1, n, opc{:});
        Dh(i) = integral(fDh, 0, 1, opc{:}) + integral(fDh, 1, n, opc{:});
    end
    out.h_lambda = h_lambda;
    out.Pup_v = Uv;  out.Pdown_v = Dv;  out.P_v = Uv + Dv;
    out.Pup_h = Uh;  out.Pdown_h = Dh;  out.P_h = Uh + Dh;
end

function sz = kz_aire(s)
    sz = sqrt(1 - s.^2);
    m = s > 1;
    sz(m) = -1j * sqrt(s(m).^2 - 1);
end

function f = arriba_v(th, bh, er)
% Onda directa más reflejada, hacia el aire. s = sin(θ)
    s = sin(th);  sz = cos(th);  sz2 = sqrt(er - s.^2);
    rp = (er * sz - sz2) ./ (er * sz + sz2);
    f = 0.75 * s.^3 .* abs(1 + rp .* exp(-1j * 2 * bh * sz)).^2;
end

function f = arriba_h(th, bh, er)
    s = sin(th);  sz = cos(th);  sz2 = sqrt(er - s.^2);
    rs = (sz - sz2) ./ (sz + sz2);
    rp = (er * sz - sz2) ./ (er * sz + sz2);
    e  = exp(-1j * 2 * bh * sz);
    f = 0.375 * s .* abs(1 + rs .* e).^2 + 0.375 * s .* sz.^2 .* abs(1 - rp .* e).^2;
end

function f = abajo_v(s, bh, er)
% Onda transmitida al dieléctrico; |t_p|^2 ya simplificado con 1/|sz|^2
    sz = kz_aire(s);  sz2 = sqrt(er - s.^2);
    dec = abs(exp(-1j * bh * sz)).^2;       % 1 si s < 1; e^(-2βh sqrt(s^2-1)) si s > 1
    f = 0.75 * s.^3 .* real(sz2 / er) .* 4 * er^2 ./ abs(er * sz + sz2).^2 .* dec;
end

function f = abajo_h(s, bh, er)
    sz = kz_aire(s);  sz2 = sqrt(er - s.^2);
    dec = abs(exp(-1j * bh * sz)).^2;
    fs = 0.375 * s .* real(sz2) .* 4 ./ abs(sz + sz2).^2;
    fp = 0.375 * s .* real(sz2 / er) .* 4 * er^2 .* abs(sz).^2 ./ abs(er * sz + sz2).^2;
    f = (fs + fp) .* dec;
end
