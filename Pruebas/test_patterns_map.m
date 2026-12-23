function nfails = test_patterns_map()
% =========================================================================
% AUTOMATED TEST OF THE VALUES RETURNED BY radiation_patterns.m AND
% parametric_map_2d.m. Compares with:
%   1. The closed forms of the normalized fields of the four scenarios
%      (free space, PEC, ideal concrete, lossy concrete), for both dipoles.
%   2. The conversion to dB: peak of the PEC pattern at 0 dB and the -30 dB
%      floor.
%   3. The normalization fallback when the PEC pattern vanishes (h -> 0, HED).
%   4. The error map: grids, finite and non-negative values, and an
%      independent recomputation (integral, fine angular grid) of the
%      directivity error at nine points of the map, for both dipoles.
% The figures of this test are written to a temporary folder, not to 'pics'.
% Returns the number of failed cases.
% Usage, from the repository root:
%   addpath('src', 'Pruebas'); exit(test_patterns_map() > 0)
% =========================================================================

    c = [];

    fprintf('Test of the values returned by radiation_patterns and parametric_map_2d\n');
    fprintf('GNU Octave %s\n\n', version());
    fprintf('%-56s %12s %12s %10s %10s  %s\n', 'Case', 'Expected', 'Obtained', 'Error', 'Tolerance', 'Status');

    tmp = tempname();
    mkdir(tmp);
    cleanup = onCleanup(@() rmdir(tmp, 's'));

    er_lossy = 3.4 - 1i * 0.041;
    er_real  = real(er_lossy);

    %% ---------------------------------------------------------------------
    % 1. Normalized fields against the closed forms
    %    |exp(j x) + a exp(-j x)|^2 = 1 + |a|^2 + 2 Re(a exp(-2j x)), x = b h cos(theta)
    %% ---------------------------------------------------------------------
    r = radiation_patterns(struct('out_dir', tmp));
    th = r.theta;
    c(end+1) = check_case('Angular grid: number of points',      600,     numel(th), 0, 'abs');
    c(end+1) = check_case('Angular grid: first point (-pi/2)',   -pi/2,   th(1),     1e-12, 'abs');
    c(end+1) = check_case('Angular grid: last point (+pi/2)',    pi/2,    th(end),   1e-12, 'abs');
    c(end+1) = check_case('Heights VED: number of rows',         3,       size(r.ved.E_pec_n, 1), 0, 'abs');
    c(end+1) = check_case('Heights HED: number of rows',         3,       size(r.hed.E_pec_n, 1), 0, 'abs');

    a_ved = [0, +1, -1 / (er_real + 1), -1 / (er_lossy + 1)];
    a_hed = [0, -1, -1 / (er_real - 1), -1 / (er_lossy - 1)];
    names = {'free', 'PEC', 'ideal concrete', 'lossy concrete'};
    fields_ved = {r.ved.E_free_n, r.ved.E_pec_n, r.ved.E_real_n, r.ved.E_fano_n};
    fields_hed = {r.hed.E_free_n, r.hed.E_pec_n, r.hed.E_real_n, r.hed.E_fano_n};

    ih = 2;   % h = 0.5 lambda in both dipoles
    for k = 1:4
        exp_v = closed_field(th, r.ved.h(ih), a_ved, k, 'ved');
        exp_h = closed_field(th, r.hed.h(ih), a_hed, k, 'hed');
        c(end+1) = check_case(sprintf('VED h = 0.5, %s: max field difference', names{k}), 0, ...
                              max(abs(fields_ved{k}(ih, :) - exp_v)), 1e-12, 'abs');
        c(end+1) = check_case(sprintf('HED h = 0.5, %s: max field difference', names{k}), 0, ...
                              max(abs(fields_hed{k}(ih, :) - exp_h)), 1e-12, 'abs');
    end

    %% ---------------------------------------------------------------------
    % 2. dB values
    %% ---------------------------------------------------------------------
    for ih = 1:3
        c(end+1) = check_case(sprintf('VED h = %.3f: PEC peak (dB)', r.ved.h(ih)), 0, max(r.ved.dB_pec(ih, :)), 1e-9, 'abs');
        c(end+1) = check_case(sprintf('HED h = %.3f: PEC peak (dB)', r.hed.h(ih)), 0, max(r.hed.dB_pec(ih, :)), 1e-9, 'abs');
    end
    allv = [r.ved.dB_free(:); r.ved.dB_pec(:); r.ved.dB_real(:); r.ved.dB_fano(:); ...
            r.hed.dB_free(:); r.hed.dB_pec(:); r.hed.dB_real(:); r.hed.dB_fano(:)];
    c(end+1) = check_case('Lowest dB value of all patterns (floor -30)', r.dB_min, min(allv), 1e-12, 'abs');
    ih = 2;
    exp_db = max(20 * log10(max(closed_field(th, r.ved.h(ih), a_ved, 4, 'ved'), 1e-6)), r.dB_min);
    c(end+1) = check_case('VED h = 0.5, lossy concrete: dB, max difference', 0, max(abs(r.ved.dB_fano(ih, :) - exp_db)), 1e-9, 'abs');
    exp_db = max(20 * log10(max(closed_field(th, r.hed.h(ih), a_hed, 3, 'hed'), 1e-6)), r.dB_min);
    c(end+1) = check_case('HED h = 0.5, ideal concrete: dB, max difference', 0, max(abs(r.hed.dB_real(ih, :) - exp_db)), 1e-9, 'abs');

    %% ---------------------------------------------------------------------
    % 3. Normalization fallback: PEC pattern of the HED vanishes at h -> 0
    %% ---------------------------------------------------------------------
    r0 = radiation_patterns(struct('h_lambda', 1e-7, 'out_dir', tmp));
    c(end+1) = check_case('HED h = 1e-7: normalization factor (free space)', 1, r0.hed.norm_factor, 1e-9, 'abs');
    c(end+1) = check_case('HED h = 1e-7: free-space field is 1 at 0 dB', 0, max(abs(r0.hed.dB_free)), 1e-9, 'abs');
    c(end+1) = check_case('VED h = 1e-7: normalization factor is the PEC peak (2)', 2, r0.ved.norm_factor, 1e-6, 'rel');

    %% ---------------------------------------------------------------------
    % 4. Directivity error map
    %% ---------------------------------------------------------------------
    m = parametric_map_2d(struct('out_dir', tmp));
    c(end+1) = check_case('Map: permittivity rows',               70,   size(m.err_v, 1), 0, 'abs');
    c(end+1) = check_case('Map: height columns',                  120,  size(m.err_v, 2), 0, 'abs');
    c(end+1) = check_case('Map: first permittivity',              2,    m.eps_vec(1),   1e-12, 'abs');
    c(end+1) = check_case('Map: last permittivity',               10,   m.eps_vec(end), 1e-12, 'abs');
    c(end+1) = check_case('Map: first height',                    0.01, m.h_vec(1),     1e-12, 'abs');
    c(end+1) = check_case('Map: last height',                     2.5,  m.h_vec(end),   1e-12, 'abs');
    c(end+1) = check_case('Map: non-finite values (VED + HED)',   0,    sum(~isfinite([m.err_v(:); m.err_h(:)])), 0, 'abs');
    c(end+1) = check_case('Map: negative values (VED + HED)',     0,    sum([m.err_v(:); m.err_h(:)] < 0), 0, 'abs');

    pts_e = [1, 35, 70];
    pts_h = [1, 60, 120];
    for ie = pts_e
        for jh = pts_h
            er = m.eps_vec(ie);
            h  = m.h_vec(jh);
            [ev, eh] = independent_error(er, h);
            c(end+1) = check_case(sprintf('Map VED: er = %.2f, h = %.3f (%%)', er, h), ev, m.err_v(ie, jh), 0.05, 'abs');
            c(end+1) = check_case(sprintf('Map HED: er = %.2f, h = %.3f (%%)', er, h), eh, m.err_h(ie, jh), 0.05, 'abs');
        end
    end

    ncases = numel(c);
    nfails = sum(c == 0);
    fprintf('\n%d cases, %d failures\n', ncases, nfails);
    if nfails == 0
        fprintf('RESULT: OK\n');
    else
        fprintf('RESULT: FAIL\n');
    end

end

function E_n = closed_field(theta, h, a_all, k, dipole)
% Normalized field of scenario k (1 free, 2 PEC, 3 ideal, 4 lossy), computed
% with the closed form |exp(jx) + a exp(-jx)|^2 = 1 + |a|^2 + 2 Re(a exp(-2jx)).
% The normalization is the maximum of the PEC pattern, as in the script.
    t = abs(theta);
    if strcmp(dipole, 'ved'), f = sin(t); else, f = ones(size(t)); end
    x = 2 * pi * h * cos(t);
    fld = @(a) f .* sqrt(1 + abs(a)^2 + 2 * (real(a) * cos(2 * x) + imag(a) * sin(2 * x)));
    E = fld(a_all(k));
    nf = max(fld(a_all(2)));
    if nf < 1e-5, nf = max([max(fld(a_all(1))), 1e-6]); end
    E_n = E / nf;
end

function [err_v, err_h] = independent_error(er, h)
% Directivity error (%) of the Fano model against the Fresnel model for a real
% permittivity, with the resistances computed by integral and the maxima on a
% fine angular grid, independent of the trapz and closed forms of the script.
    opts = {'RelTol', 1e-10, 'AbsTol', 1e-12};
    b  = 2 * pi * h;
    tf = linspace(0, pi/2, 20001);
    ph = @(t) exp(-2i * b * cos(t));

    % Fano model: image coefficients -1/(er+1) (VED) and -1/(er-1) (HED)
    av = -1 / (er + 1);
    ah = -1 / (er - 1);
    Rv_i = 1.5 * integral(@(t) sin(t).^3 .* real(1 + av * ph(t)), 0, pi/2, opts{:});
    % HED: mutual resistance of two parallel dipoles, from the pattern averaged
    % over phi, (1 + cos(theta)^2) / 2, normalized so that the free value is 1
    Rh_i = 1 + ah * 0.75 * integral(@(t) sin(t) .* (1 + cos(t).^2) .* cos(2 * b * cos(t)), 0, pi/2, opts{:});
    Uv_i = max(sin(tf).^2 .* abs(1 + av * ph(tf)).^2);
    Uh_i = max(abs(1 + ah * ph(tf)).^2);
    Dv_i = 1.5 * Uv_i / Rv_i;
    Dh_i = 1.5 * Uh_i / Rh_i;

    % Fresnel model (HED: principal-plane pattern, TE coefficient only, as in the
    % scripts)
    sq   = @(t) sqrt(er - sin(t).^2);
    g_tm = @(t) (er * cos(t) - sq(t)) ./ (er * cos(t) + sq(t));
    g_te = @(t) (cos(t) - sq(t)) ./ (cos(t) + sq(t));
    Rv_f = 1.5 * integral(@(t) sin(t).^3 .* real(1 + g_tm(t) .* ph(t)), 0, pi/2, opts{:});
    Rh_f =       integral(@(t) sin(t)    .* real(1 + g_te(t) .* ph(t)), 0, pi/2, opts{:});
    Uv_f = max(sin(tf).^2 .* abs(1 + g_tm(tf) .* ph(tf)).^2);
    Uh_f = max(abs(1 + g_te(tf) .* ph(tf)).^2);
    Dv_f = 1.5 * Uv_f / Rv_f;
    Dh_f = 1.5 * Uh_f / Rh_f;

    err_v = abs(Dv_i - Dv_f) / Dv_f * 100;
    err_h = abs(Dh_i - Dh_f) / Dh_f * 100;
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
    fprintf('%-56s %12.6g %12.6g %10.2e %10.1e  %s (%s)\n', name, real(expected), real(obtained), ...
            err, tol, states{ok + 1}, kind);
end
