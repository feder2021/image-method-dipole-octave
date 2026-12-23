function nfails = test_complex_images()
% =========================================================================
% AUTOMATED TEST OF THE COMPLEX IMAGE MODEL (src/complex_images_fit.m,
% src/complex_images_model.m and src/complex_images_study.m). Compares with:
%   1. The PEC (one real image of amplitude +-1): equations (2.13), (2.15)
%      and the directivity of directivity.m.
%   2. Free space (er = 1): no images, R = R11 and D = 1.5.
%   3. A numerical quadrature of the Sommerfeld integrals (2.32) and (2.33)
%      with the fitted coefficients, which checks the closed forms.
%   4. The exact reference (sommerfeld_dipole.m) over lossy and lossless
%      concrete with N = 9 images, and the decrease of the error with N.
%   5. The standard fit (only the complex path), whose directivity error
%      stays large: a finding of the study, recorded as a case.
% Returns the number of failed cases.
% Usage, from the repository root:
%   addpath('src', 'Pruebas'); exit(test_complex_images() > 0)
% =========================================================================

    c = [];

    fprintf('Test of the complex image model\n');
    fprintf('GNU Octave %s\n\n', version());
    fprintf('%-56s %12s %12s %10s %10s  %s\n', 'Case', 'Expected', 'Obtained', 'Error', 'Tolerance', 'Status');

    er_real  = 3.4;
    er_lossy = 3.4 - 1i * 0.041;
    N = 9;
    pec_v = @(x) 1 + 3   * (sin(x) ./ x.^3 - cos(x) ./ x.^2);
    pec_h = @(x) 1 - 1.5 * (sin(x) ./ x + cos(x) ./ x.^2 - sin(x) ./ x.^3);

    %% 1. PEC: one image in phase (VED, r_p = 1) and in antiphase (HED, r_s = -1)
    d   = directivity();
    idx = find(d.h_lambda >= 0.05, 1):50:numel(d.h_lambda);
    hp  = d.h_lambda(idx);
    pec = complex_images_model(struct('Ap', 1, 'Cp', 0, 'As', -1, 'Cs', 0), hp);
    c(end+1) = check_case('max |R_VED - (2.13)|, one PEC image, 0.05 <= h <= 2.5', 0, max(abs(pec.R_v - pec_v(4*pi*hp))), 1e-12, 'abs');
    c(end+1) = check_case('max |R_HED - (2.15)|, one PEC image, 0.05 <= h <= 2.5', 0, max(abs(pec.R_h - pec_h(4*pi*hp))), 1e-12, 'abs');
    c(end+1) = check_case('max |D_VED / D_VED(directivity.m) - 1|, PEC', 0, max(abs(pec.D_v ./ d.D_pec_v(idx) - 1)), 1e-3, 'abs');
    c(end+1) = check_case('max |D_HED / D_HED(directivity.m) - 1|, PEC', 0, max(abs(pec.D_h ./ d.D_pec_h(idx) - 1)), 1e-3, 'abs');

    %% 2. Free space
    i1 = complex_images_fit(1, N);
    o1 = complex_images_model(i1, [0.05 0.5 2.5]);
    c(end+1) = check_case('sum |amplitudes|, er = 1', 0, sum(abs([i1.Ap; i1.As])), 1e-15, 'abs');
    c(end+1) = check_case('max |R - 1|, VED and HED, er = 1', 0, max(abs([o1.R_v o1.R_h] - 1)), 1e-15, 'abs');
    c(end+1) = check_case('max |D - 1.5|, VED and HED, er = 1', 0, max(abs([o1.D_v o1.D_h] - 1.5)), 1e-12, 'abs');

    %% 3. Closed forms against a numerical quadrature of the same images
    img = complex_images_fit(er_lossy, N);
    hq  = [0.05 0.1 0.5];
    oq  = complex_images_model(img, hq);
    [qv, qh] = quadrature(img, hq);
    c(end+1) = check_case('max |R_VED closed form - quadrature|, h = 0.05; 0.1; 0.5', 0, max(abs(oq.R_v - qv)), 1e-8, 'abs');
    c(end+1) = check_case('max |R_HED closed form - quadrature|, h = 0.05; 0.1; 0.5', 0, max(abs(oq.R_h - qh)), 1e-8, 'abs');
    c(end+1) = check_case('Complex images below the interface: min Im(c) > 0', 1, ...
                          double(min(imag([img.Cp(2:end); img.Cs])) > 0), 0, 'abs');

    %% 4. Exact reference
    s = complex_images_study();
    n9 = find(s.N == N);
    q = {'R_VED', 'R_HED', 'D_VED', 'D_HED'};
    for k = 1:4
        c(end+1) = check_case(sprintf('max error %s (%%), lossy concrete, N = %d', q{k}, N), 0, s.err_real(n9, k), 0.5, 'abs');
    end
    h  = s.h_lambda;
    e0 = sommerfeld_dipole(er_real, h);
    [Dv0, Dh0] = exact_directivity(er_real, h, e0.R_v, e0.R_h);
    o0 = complex_images_model(complex_images_fit(er_real, N), h);
    E0 = 100 * [max(abs(o0.R_v ./ e0.R_v - 1)), max(abs(o0.R_h ./ e0.R_h - 1)), ...
                max(abs(o0.D_v ./ Dv0 - 1)),   max(abs(o0.D_h ./ Dh0 - 1))];
    for k = 1:4
        c(end+1) = check_case(sprintf('max error %s (%%), lossless concrete, N = %d', q{k}, N), 0, E0(k), 0.5, 'abs');
    end
    e3 = s.err_real(s.N == 3, :);  e5 = s.err_real(s.N == 5, :);  e9 = s.err_real(n9, :);
    c(end+1) = check_case('Error decreases N = 3 > 5 > 9, all four quantities', 1, double(all(e3 > e5 & e5 > e9)), 0, 'abs');

    %% 5. Standard DCIM: directivity does not converge
    c(end+1) = check_case(sprintf('Standard DCIM, N = %d: max D error >= 5 %%', N), 1, ...
                          double(max(s.err_std(n9, 3:4)) >= 5), 0, 'abs');

    %% 6. Informative values (no acceptance criterion)
    fprintf('\nInformative values (lossy concrete, maximum error over 0.01 <= h <= 2.5, %%):\n');
    fprintf('    N | real angles: R_VED   R_HED   D_VED   D_HED | standard DCIM: R_VED   R_HED   D_VED   D_HED\n');
    for n = 1:numel(s.N)
        fprintf('   %2d |          %8.3f %7.3f %7.3f %7.3f |            %8.3f %7.3f %7.3f %7.3f\n', s.N(n), ...
                s.err_real(n, :), s.err_std(n, :));
    end
    fprintf('\n  Other permittivities, N = %d, maximum error over 100 heights in [0.01, 2.5] (%%):\n', N);
    fprintf('   er           |   R_VED   R_HED   D_VED   D_HED\n');
    hx = linspace(0.01, 2.5, 100);
    for er = [10 - 0.5i, 25]
        ex = sommerfeld_dipole(er, hx);
        [Dvx, Dhx] = exact_directivity(er, hx, ex.R_v, ex.R_h);
        ox = complex_images_model(complex_images_fit(er, N), hx);
        fprintf('   %4.1f %+5.1fj   | %7.3f %7.3f %7.3f %7.3f\n', real(er), imag(er), ...
                100 * max(abs(ox.R_v ./ ex.R_v - 1)), 100 * max(abs(ox.R_h ./ ex.R_h - 1)), ...
                100 * max(abs(ox.D_v ./ Dvx - 1)),   100 * max(abs(ox.D_h ./ Dhx - 1)));
    end

    fprintf('\n  Fit with N = %d: path residual r_p %.1e, r_s %.1e; maximum error at real angles r_p %.1e, r_s %.1e\n', ...
            N, img.resid_p, img.resid_s, img.err_rp_real, img.err_rs_real);
    istd = complex_images_fit(er_lossy, N, 0);
    fprintf('  Standard fit with N = %d: path residual r_p %.1e, r_s %.1e; maximum error at real angles r_p %.1e, r_s %.1e\n', ...
            N, istd.resid_p, istd.resid_s, istd.err_rp_real, istd.err_rs_real);
    fprintf('\n  Images of r_p, N = %d (amplitude, exponent c; depth below the interface h - j c / beta):\n', N);
    for i = 1:numel(img.Ap)
        fprintf('   %2d  a = %9.5f %+9.5fj   c = %9.5f %+9.5fj\n', i - 1, real(img.Ap(i)), imag(img.Ap(i)), ...
                real(img.Cp(i)), imag(img.Cp(i)));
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

function [Rv, Rh] = quadrature(img, h_lambda)
% Numerical integration of (2.32) and (2.33) with the image coefficients:
% propagating part s = sin(theta), evanescent part s = cosh(t), sz = -j sinh(t).
    rp = @(u) sum_exp(img.Ap, img.Cp, u);
    rs = @(u) sum_exp(img.As, img.Cs, u);
    opts = {'AbsTol', 1e-13, 'RelTol', 1e-11};
    [Rv, Rh] = deal(zeros(size(h_lambda)));
    for i = 1:numel(h_lambda)
        x = 4 * pi * h_lambda(i);
        pv = @(th) sin(th).^3 .* rp(cos(th)) .* exp(-1i * x * cos(th));
        ph = @(th) sin(th) .* (rs(cos(th)) - cos(th).^2 .* rp(cos(th))) .* exp(-1i * x * cos(th));
        ev = @(t) 1i * cosh(t).^3 .* rp(-1i * sinh(t)) .* exp(-x * sinh(t));
        eh = @(t) 1i * cosh(t) .* (rs(-1i * sinh(t)) + sinh(t).^2 .* rp(-1i * sinh(t))) .* exp(-x * sinh(t));
        T = asinh(60 / (x + min(imag([img.Cp; img.Cs]))));
        Rv(i) = 1 + 1.5  * real(integral(pv, 0, pi/2, opts{:}) + integral(ev, 0, T, opts{:}));
        Rh(i) = 1 + 0.75 * real(integral(ph, 0, pi/2, opts{:}) + integral(eh, 0, T, opts{:}));
    end
end

function y = sum_exp(a, c, u)
    y = zeros(size(u));
    for i = 1:numel(a)
        y = y + a(i) * exp(-c(i) * u);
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
    fprintf('%-56s %12.6g %12.6g %10.2e %10.1e  %s (%s)\n', name, real(expected), real(obtained), ...
            err, tol, states{ok + 1}, kind);
end
