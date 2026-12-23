function nfails = test_limits()
% =========================================================================
% AUTOMATED TEST OF THE SCRIPTS IN src/
% Compares the computed values with:
%   1. The analytical limits of Table 2.2 of the report (h -> 0).
%   2. An independent numerical integral of the Poynting vector over the
%      upper half-space, for the dipole over a PEC plane.
%   3. The Fresnel coefficients at normal and grazing incidence, and the
%      Brewster angle.
%   4. An independent integration (integral) of the Fresnel spectral
%      expressions, to check the trapz integration of the scripts.
% Returns the number of failed cases.
% Usage, from the repository root:
%   addpath('src', 'Pruebas'); exit(test_limits() > 0)
% =========================================================================

    c = [];   % result of each case: 1 = OK, 0 = FAIL

    fprintf('Analytical limits and independent verification test\n');
    fprintf('GNU Octave %s\n\n', version());
    fprintf('%-52s %12s %12s %10s %10s  %s\n', 'Case', 'Expected', 'Obtained', 'Error', 'Tolerance', 'Status');

    % Scenario values (the same ones the scripts use)
    er_real  = 3.4;
    er_lossy = 3.4 - 1i * 0.041;
    aV_real = -1 / (er_real + 1);      aH_real = -1 / (er_real - 1);
    aV_lossy = -1 / (er_lossy + 1);    aH_lossy = -1 / (er_lossy - 1);

    %% ---------------------------------------------------------------------
    % 1. Radiation resistance for h -> 0 (h/lambda = 1e-4)
    %% ---------------------------------------------------------------------
    r = radiation_resistance();
    c(end+1) = check_case('R_VED / R11, PEC, h -> 0',                 2,                 r.R_pec_v(1),  1e-3, 'rel');
    c(end+1) = check_case('R_HED / R11, PEC, h -> 0',                 0,                 r.R_pec_h(1),  1e-3, 'abs');
    c(end+1) = check_case('R_VED / R11, ideal concrete, h -> 0',      1 + aV_real,       r.R_real_v(1), 1e-3, 'rel');
    c(end+1) = check_case('R_HED / R11, ideal concrete, h -> 0',      1 + aH_real,       r.R_real_h(1), 1e-3, 'rel');
    c(end+1) = check_case('R_VED / R11, lossy concrete, h -> 0',      1 + real(aV_lossy), r.R_fano_v(1), 1e-3, 'rel');
    c(end+1) = check_case('R_HED / R11, lossy concrete, h -> 0',      1 + real(aH_lossy), r.R_fano_h(1), 1e-3, 'rel');

    %% ---------------------------------------------------------------------
    % 2. Resistance over a PEC against the Poynting integral
    %    VED: R/R11 = 3   * int_0^1 (1 - u^2) cos^2(beta h u) du
    %    HED: R/R11 = 3/2 * int_0^1 (1 + u^2) sin^2(beta h u) du
    %    (u = cos(theta); for the HED it is already integrated over phi)
    %% ---------------------------------------------------------------------
    bh = 2 * pi * r.h_lambda;
    opts = {'AbsTol', 1e-12, 'RelTol', 1e-10};
    Rv_num = arrayfun(@(b) 3   * integral(@(u) (1 - u.^2) .* cos(b * u).^2, 0, 1, opts{:}), bh);
    Rh_num = arrayfun(@(b) 1.5 * integral(@(u) (1 + u.^2) .* sin(b * u).^2, 0, 1, opts{:}), bh);
    c(end+1) = check_case('max |R_VED PEC script - Poynting|, 0 < h <= 2.5',  0, max(abs(r.R_pec_v - Rv_num)), 1e-6, 'abs');
    c(end+1) = check_case('max |R_HED PEC script - Poynting|, 0 < h <= 2.5',  0, max(abs(r.R_pec_h - Rh_num)), 1e-6, 'abs');

    %% ---------------------------------------------------------------------
    % 3. Maximum directivity for h -> 0
    %% ---------------------------------------------------------------------
    d = directivity();
    c(end+1) = check_case('D_VED, PEC, h -> 0',                 3,   d.D_pec_v(1),  1e-3, 'rel');
    c(end+1) = check_case('D_HED, PEC, h -> 0',                 7.5, d.D_pec_h(1),  1e-3, 'rel');
    c(end+1) = check_case('D_VED, ideal concrete, h -> 0',      1.5 * abs(1 + aV_real)^2 / (1 + aV_real), d.D_real_v(1), 1e-3, 'rel');
    c(end+1) = check_case('D_HED, ideal concrete, h -> 0',      1.5 * abs(1 + aH_real)^2 / (1 + aH_real), d.D_real_h(1), 1e-3, 'rel');
    c(end+1) = check_case('D_VED, lossy concrete, h -> 0',      1.5 * abs(1 + aV_lossy)^2 / (1 + real(aV_lossy)), d.D_fano_v(1), 1e-3, 'rel');
    c(end+1) = check_case('D_HED, lossy concrete, h -> 0',      1.5 * abs(1 + aH_lossy)^2 / (1 + real(aH_lossy)), d.D_fano_h(1), 1e-3, 'rel');

    %% ---------------------------------------------------------------------
    % 4. Fresnel coefficients of lossy concrete
    %% ---------------------------------------------------------------------
    f = fresnel_coefficients();
    g0 = (sqrt(er_lossy) - 1) / (sqrt(er_lossy) + 1);
    c(end+1) = check_case('|Gamma_par| at normal incidence',   abs(g0), abs(f.Gamma_par(1)),  1e-4, 'abs');
    c(end+1) = check_case('|Gamma_perp| at normal incidence',  abs(g0), abs(f.Gamma_perp(1)), 1e-4, 'abs');
    c(end+1) = check_case('Gamma_par at grazing incidence (89.99 degrees)',  -1, real(f.Gamma_par(end)),  1e-2, 'abs');
    c(end+1) = check_case('Gamma_perp at grazing incidence (89.99 degrees)', -1, real(f.Gamma_perp(end)), 1e-2, 'abs');
    [~, imin] = min(abs(f.Gamma_par));
    c(end+1) = check_case('Angle of the minimum of |Gamma_par| (degrees)', atan(sqrt(er_real)) * 180 / pi, f.theta_deg(imin), 0.5, 'abs');

    %% ---------------------------------------------------------------------
    % 5. Fresnel spectral integration: scripts' trapz against integral
    %% ---------------------------------------------------------------------
    a = dielectric_analysis();
    sq   = @(t) sqrt(er_lossy - sin(t).^2);
    g_tm = @(t) (er_lossy .* cos(t) - sq(t)) ./ (er_lossy .* cos(t) + sq(t));
    g_te = @(t) (cos(t) - sq(t)) ./ (cos(t) + sq(t));
    Rv_fr = @(b) 1.5 * integral(@(t) sin(t).^3 .* real(1 + g_tm(t) .* exp(-2i * b * cos(t))), 0, pi/2, opts{:});
    Rh_fr = @(b)       integral(@(t) sin(t)    .* real(1 + g_te(t) .* exp(-2i * b * cos(t))), 0, pi/2, opts{:});
    b0 = 2 * pi * a.h_lambda(1);
    b1 = 2 * pi * a.h_lambda(end);
    c(end+1) = check_case('R_VED / R11 Fresnel, h -> 0 (trapz vs integral)',  Rv_fr(b0), a.R_fresnel_v(1),   1e-3, 'rel');
    c(end+1) = check_case('R_HED / R11 Fresnel, h -> 0 (trapz vs integral)',  Rh_fr(b0), a.R_fresnel_h(1),   1e-3, 'rel');
    c(end+1) = check_case('R_VED / R11 Fresnel, h = 2.5 (trapz vs integral)', Rv_fr(b1), a.R_fresnel_v(end), 1e-3, 'rel');
    c(end+1) = check_case('R_HED / R11 Fresnel, h = 2.5 (trapz vs integral)', Rh_fr(b1), a.R_fresnel_h(end), 1e-3, 'rel');

    %% ---------------------------------------------------------------------
    % 6. Informative values (no acceptance criterion)
    %% ---------------------------------------------------------------------
    e = resistance_error_fano_fresnel();
    fprintf('\nInformative values, lossy concrete (3.4 - j0.041):\n');
    fprintf('  R_VED / R11 at h -> 0:  images %.4f, Fresnel %.4f\n', a.R_img_v(1), a.R_fresnel_v(1));
    fprintf('  R_HED / R11 at h -> 0:  images %.4f, Fresnel %.4f\n', a.R_img_h(1), a.R_fresnel_h(1));
    fprintf('  D_VED at h = %.2f:      images %.4f, Fresnel %.4f, error %.1f %%\n', a.h_lambda(end), ...
            a.D_img_v(end), a.D_fresnel_v(end), 100 * abs(a.D_img_v(end) - a.D_fresnel_v(end)) / a.D_fresnel_v(end));
    fprintf('  D_HED at h = %.2f:      images %.4f, Fresnel %.4f, error %.1f %%\n', a.h_lambda(end), ...
            a.D_img_h(end), a.D_fresnel_h(end), 100 * abs(a.D_img_h(end) - a.D_fresnel_h(end)) / a.D_fresnel_h(end));
    [ev, iv] = max(e.err_R_v);
    [eh, ih] = max(e.err_R_h);
    fprintf('  Maximum R_VED error:  %.1f %% at h = %.3f\n', ev, e.h_lambda(iv));
    fprintf('  Maximum R_HED error:  %.1f %% at h = %.3f\n', eh, e.h_lambda(ih));
    fprintf('  Height from which the R error is below 5 %%: VED h = %.3f, HED h = %.3f\n', ...
            height_below(e.h_lambda, e.err_R_v, 5), height_below(e.h_lambda, e.err_R_h, 5));

    ncases = numel(c);
    nfails = sum(c == 0);
    fprintf('\n%d cases, %d failures\n', ncases, nfails);
    if nfails == 0
        fprintf('RESULT: OK\n');
    else
        fprintf('RESULT: FAIL\n');
    end

end

function ok = check_case(name, expected, obtained, tol, kind)
% Compares an obtained value with the expected one and prints a log line.
    if strcmp(kind, 'rel')
        err = abs(obtained - expected) / abs(expected);
    else
        err = abs(obtained - expected);
    end
    ok = double(err <= tol);
    states = {'FAIL', 'OK'};
    fprintf('%-52s %12.6g %12.6g %10.2e %10.1e  %s (%s)\n', name, real(expected), real(obtained), ...
            err, tol, states{ok + 1}, kind);
end

function h0 = height_below(h, err, threshold)
% First height from which the error stays below the threshold for the
% rest of the computed range.
    last = find(err >= threshold, 1, 'last');
    if isempty(last)
        h0 = h(1);
    elseif last == numel(h)
        h0 = NaN;
    else
        h0 = h(last + 1);
    end
end
