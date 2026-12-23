function out = power_balance(er, h_lambda)
% =========================================================================
% INDEPENDENT CHECK OF THE SOMMERFELD REFERENCE (lossless dielectric only).
% Adds the power crossing a plane above the dipole (into the air) and the
% power transmitted into the dielectric, each computed from |field|^2 of
% every spectral component. It does not use Re{field reflected at the dipole}
% as sommerfeld_dipole.m does, so agreement checks the normalization of both
% parts, in particular the evanescent one (1 < s < n).
% Powers are normalized to that of the dipole in free space.
% =========================================================================

    assert(imag(er) == 0, 'power_balance only accepts real er');
    n = sqrt(er);
    opts = {'AbsTol', 1e-12, 'RelTol', 1e-10};
    N = numel(h_lambda);
    [Uv, Dv, Uh, Dh] = deal(zeros(1, N));
    for i = 1:N
        bh = 2 * pi * h_lambda(i);
        Uv(i) = integral(@(th) up_v(th, bh, er), 0, pi/2, opts{:});
        Uh(i) = integral(@(th) up_h(th, bh, er), 0, pi/2, opts{:});
        fDv = @(s) down_v(s, bh, er);
        fDh = @(s) down_h(s, bh, er);
        Dv(i) = integral(fDv, 0, 1, opts{:}) + integral(fDv, 1, n, opts{:});
        Dh(i) = integral(fDh, 0, 1, opts{:}) + integral(fDh, 1, n, opts{:});
    end
    out.h_lambda = h_lambda;
    out.Pup_v = Uv;  out.Pdown_v = Dv;  out.P_v = Uv + Dv;
    out.Pup_h = Uh;  out.Pdown_h = Dh;  out.P_h = Uh + Dh;
end

function sz = kz_air(s)
    sz = sqrt(1 - s.^2);
    m = s > 1;
    sz(m) = -1j * sqrt(s(m).^2 - 1);
end

function f = up_v(th, bh, er)
% Direct plus reflected wave, into the air. s = sin(theta)
    s = sin(th);  sz = cos(th);  sz2 = sqrt(er - s.^2);
    rp = (er * sz - sz2) ./ (er * sz + sz2);
    f = 0.75 * s.^3 .* abs(1 + rp .* exp(-1j * 2 * bh * sz)).^2;
end

function f = up_h(th, bh, er)
    s = sin(th);  sz = cos(th);  sz2 = sqrt(er - s.^2);
    rs = (sz - sz2) ./ (sz + sz2);
    rp = (er * sz - sz2) ./ (er * sz + sz2);
    e  = exp(-1j * 2 * bh * sz);
    f = 0.375 * s .* abs(1 + rs .* e).^2 + 0.375 * s .* sz.^2 .* abs(1 - rp .* e).^2;
end

function f = down_v(s, bh, er)
% Wave transmitted into the dielectric; |t_p|^2 already simplified with 1/|sz|^2
    sz = kz_air(s);  sz2 = sqrt(er - s.^2);
    dec = abs(exp(-1j * bh * sz)).^2;       % 1 if s < 1; e^(-2*beta*h*sqrt(s^2-1)) if s > 1
    f = 0.75 * s.^3 .* real(sz2 / er) .* 4 * er^2 ./ abs(er * sz + sz2).^2 .* dec;
end

function f = down_h(s, bh, er)
    sz = kz_air(s);  sz2 = sqrt(er - s.^2);
    dec = abs(exp(-1j * bh * sz)).^2;
    fs = 0.375 * s .* real(sz2) .* 4 ./ abs(sz + sz2).^2;
    fp = 0.375 * s .* real(sz2 / er) .* 4 * er^2 .* abs(sz).^2 ./ abs(er * sz + sz2).^2;
    f = (fs + fp) .* dec;
end
