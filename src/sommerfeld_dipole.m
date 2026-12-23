function out = sommerfeld_dipole(er, h_lambda)
% =========================================================================
% EXACT RADIATION RESISTANCE OF A SHORT DIPOLE OVER A DIELECTRIC HALF-SPACE:
% SOMMERFELD INTEGRAL EVALUATED AT THE DIPOLE ITSELF (rho = 0)
%
%   R_V / R11 = 1 + 3/2 Re{ Int_0^inf  s^3/sz  r_p(s) e^(-j2*beta*h*sz) ds }
%   R_H / R11 = 1 + 3/4 Re{ Int_0^inf  s/sz [r_s(s) - sz^2 r_p(s)] e^(-j2*beta*h*sz) ds }
%
% s = k_rho/beta, sz = sqrt(1 - s^2) with Im(sz) <= 0 (e^{j*omega*t} convention).
% Propagating part (0 <= s <= 1): s = sin(theta), equal to (2.28) of the report.
% Evanescent part (s > 1): s = cosh(t), sz = -j sinh(t).
%
% Inputs: er (relative permittivity, real or complex with Im <= 0) and
% h_lambda (vector of normalized heights h/lambda).
% Output: struct with R_v and R_h (totals) and R_v_prop and R_h_prop (only
% the propagating part). With losses and h = 0 the resistance diverges (Inf).
% =========================================================================

    opts = {'AbsTol', 1e-12, 'RelTol', 1e-10};
    T_n  = acosh(sqrt(real(er)));      % s = sqrt(er): branch point of the dielectric
    lossless = (imag(er) == 0);
    N = numel(h_lambda);
    [Vp, Ve, Hp, He] = deal(zeros(1, N));

    for i = 1:N
        bh = 2 * pi * h_lambda(i);
        fVp = @(th) prop_v(th, bh, er);
        fHp = @(th) prop_h(th, bh, er);
        fVe = @(t)  evan_v(t, bh, er);
        fHe = @(t)  evan_h(t, bh, er);
        Vp(i) = real(integral(fVp, 0, pi/2, opts{:}));
        Hp(i) = real(integral(fHp, 0, pi/2, opts{:}));
        Ve(i) = real(integral(fVe, 0, T_n, opts{:}));
        He(i) = real(integral(fHe, 0, T_n, opts{:}));
        % Without losses, for s > sqrt(er) the integrand is purely imaginary
        if ~lossless
            if bh == 0
                Ve(i) = Inf;  He(i) = Inf;
            else
                T_max = max(T_n, asinh(40 / bh));   % e^(-2*beta*h*sinh t) < e^(-80) beyond
                Ve(i) = Ve(i) + real(integral(fVe, T_n, T_max, opts{:}));
                He(i) = He(i) + real(integral(fHe, T_n, T_max, opts{:}));
            end
        end
    end

    out.h_lambda = h_lambda;
    out.R_v_prop = 1 + 1.5  * Vp;   out.R_v = out.R_v_prop + 1.5  * Ve;
    out.R_h_prop = 1 + 0.75 * Hp;   out.R_h = out.R_h_prop + 0.75 * He;
end

function sz2 = branch(arg)
% sz2 = sqrt(er - s^2) with Im(sz2) <= 0: wave decaying toward z -> -inf.
% The argument is passed already written as (er - 1) + sz^2, which is exact
% for er = 1 near grazing incidence (avoids subtracting nearly equal numbers).
    sz2 = sqrt(arg);
    m = imag(sz2) > 0;
    sz2(m) = -sz2(m);
end

function [rs, rp] = coef(sz, sz2, er)
% Fresnel coefficients: r_s (E field, perpendicular polarization) and
% r_p (H field, parallel polarization)
    rs = (sz - sz2) ./ (sz + sz2);
    rp = (er .* sz - sz2) ./ (er .* sz + sz2);
    rs(sz + sz2 == 0) = 0;         % 0/0 only with er = 1 and s = 1: no interface
    rp(er .* sz + sz2 == 0) = 0;
end

function f = prop_v(th, bh, er)
    s = sin(th);  sz = cos(th);
    [~, rp] = coef(sz, branch((er - 1) + sz.^2), er);
    f = s.^3 .* rp .* exp(-1j * 2 * bh * sz);              % s^3/sz ds = sin^3 dtheta
end

function f = prop_h(th, bh, er)
    s = sin(th);  sz = cos(th);
    [rs, rp] = coef(sz, branch((er - 1) + sz.^2), er);
    f = s .* (rs - sz.^2 .* rp) .* exp(-1j * 2 * bh * sz); % s/sz ds = sin dtheta
end

function f = evan_v(t, bh, er)
    s = cosh(t);  sz = -1j * sinh(t);
    [~, rp] = coef(sz, branch((er - 1) - sinh(t).^2), er);
    f = 1j * s.^3 .* rp .* exp(-2 * bh * sinh(t));         % s^3/sz ds = j cosh^3 dt
end

function f = evan_h(t, bh, er)
    s = cosh(t);  sz = -1j * sinh(t);
    [rs, rp] = coef(sz, branch((er - 1) - sinh(t).^2), er);
    f = 1j * s .* (rs + sinh(t).^2 .* rp) .* exp(-2 * bh * sinh(t));
end
