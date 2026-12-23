function nfails = test_sommerfeld()
% =========================================================================
% AUTOMATED TEST OF THE EXACT REFERENCE (src/sommerfeld_dipole.m and
% src/sommerfeld_reference.m). Compares with:
%   1. Free space (er = 1): R = R11 exactly.
%   2. The PEC limit (er -> inf at fixed height), equations (2.13) and
%      (2.15), and the 1/sqrt(er) order of convergence.
%   3. The air + dielectric power balance (power_balance.m), lossless,
%      including h = 0.
%   4. The propagating part against (2.28) computed by dielectric_analysis.m.
%   5. The quasi-static dissipation of lossy concrete for h -> 0.
%   6. The tendency to R11 for large h.
% Returns the number of failed cases.
% Usage, from the repository root:
%   addpath('src', 'Pruebas'); exit(test_sommerfeld() > 0)
% =========================================================================

    c = [];

    fprintf('Test of the exact Sommerfeld reference\n');
    fprintf('GNU Octave %s\n\n', version());
    fprintf('%-56s %12s %12s %10s %10s  %s\n', 'Case', 'Expected', 'Obtained', 'Error', 'Tolerance', 'Status');

    er_real  = 3.4;
    er_lossy = 3.4 - 1i * 0.041;
    pec_v = @(x) 1 + 3   * (sin(x) ./ x.^3 - cos(x) ./ x.^2);
    pec_h = @(x) 1 - 1.5 * (sin(x) ./ x + cos(x) ./ x.^2 - sin(x) ./ x.^3);

    %% 1. Free space
    e1 = sommerfeld_dipole(1, [0 0.1 0.5]);
    c(end+1) = check_case('max |R_VED - 1|, er = 1, h = 0; 0.1; 0.5', 0, max(abs(e1.R_v - 1)), 1e-9, 'abs');
    c(end+1) = check_case('max |R_HED - 1|, er = 1, h = 0; 0.1; 0.5', 0, max(abs(e1.R_h - 1)), 1e-9, 'abs');

    %% 2. PEC limit at fixed height
    hp = [0.05 0.1 0.25 0.5 1.0];
    x  = 4 * pi * hp;
    p4 = sommerfeld_dipole(1e4, hp);
    p6 = sommerfeld_dipole(1e6, hp);
    ev4 = max(abs(p4.R_v - pec_v(x)));  eh4 = max(abs(p4.R_h - pec_h(x)));
    ev6 = max(abs(p6.R_v - pec_v(x)));  eh6 = max(abs(p6.R_h - pec_h(x)));
    c(end+1) = check_case('max |R_VED - (2.13)|, er = 1e6, 0.05 <= h <= 1', 0, ev6, 1.5e-2, 'abs');
    c(end+1) = check_case('max |R_HED - (2.15)|, er = 1e6, 0.05 <= h <= 1', 0, eh6, 1.5e-2, 'abs');
    c(end+1) = check_case('VED convergence: error(1e4) / error(1e6)', 10, ev4 / ev6, 1, 'abs');
    c(end+1) = check_case('HED convergence: error(1e4) / error(1e6)', 10, eh4 / eh6, 1, 'abs');

    %% 3. Power balance, lossless concrete
    hb = [0 0.01 0.05 0.1 0.2 0.35 0.5 1 2.5];
    sb = sommerfeld_dipole(er_real, hb);
    b  = power_balance(er_real, hb);
    c(end+1) = check_case('max |R_VED - (P_air + P_diel)| / R, er = 3.4', 0, max(abs(sb.R_v - b.P_v) ./ b.P_v), 1e-8, 'abs');
    c(end+1) = check_case('max |R_HED - (P_air + P_diel)| / R, er = 3.4', 0, max(abs(sb.R_h - b.P_h) ./ b.P_h), 1e-8, 'abs');

    %% 4. Propagating part against (2.28) of the repository (trapz, 600 points)
    r = sommerfeld_reference();
    c(end+1) = check_case('max |R_VED propagating - (2.28)|, 0.01 <= h <= 2.5', 0, max(abs(r.R_ex_prop_v - r.R_fresnel_v)), 1e-4, 'abs');

    %% 5. Quasi-static dissipation for h -> 0 (lossy minus lossless)
    %    VED: 3 |Im{D}| / (2*beta*h)^3,  HED: 3/2 |Im{D}| / (2*beta*h)^3,  D = (er-1)/(er+1)
    h0  = 0.01;
    dlt = abs(imag((er_lossy - 1) / (er_lossy + 1)));
    sp  = sommerfeld_dipole(er_lossy, h0);
    s0  = sommerfeld_dipole(er_real, h0);
    c(end+1) = check_case('VED dissipation, h = 0.01 (quasi-static)', 3   * dlt / (4*pi*h0)^3, sp.R_v - s0.R_v, 5e-2, 'rel');
    c(end+1) = check_case('HED dissipation, h = 0.01 (quasi-static)', 1.5 * dlt / (4*pi*h0)^3, sp.R_h - s0.R_h, 5e-2, 'rel');

    %% 6. Tendency to R11
    c(end+1) = check_case('Exact R_VED / R11, h = 2.5', 1, r.R_ex_v(end), 1e-2, 'abs');
    c(end+1) = check_case('Exact R_HED / R11, h = 2.5', 1, r.R_ex_h(end), 1e-2, 'abs');

    %% 7. Informative values (no acceptance criterion)
    fprintf('\nInformative values:\n');
    fprintf('  Lossless concrete, h = 0: R_VED / R11 = %.4f, R_HED / R11 = %.4f\n', sb.R_v(1), sb.R_h(1));
    fprintf('  Fraction of the power that enters the dielectric, h = 0: VED %.3f, HED %.3f\n', ...
            b.Pdown_v(1) / b.P_v(1), b.Pdown_h(1) / b.P_h(1));
    fprintf('  Maximum difference between the exact propagating part of the HED and (2.29): %.4f\n', ...
            max(abs(r.R_ex_prop_h - r.R_fresnel_h)));
    fprintf('\n  Lossy concrete (3.4 - j0.041):\n');
    fprintf('   h/lambda | R_VED exact  images  Fresnel | R_HED exact  images  Fresnel\n');
    for hh = [0.01 0.05 0.1 0.2 0.3 0.5 1 2.5]
        [~, i] = min(abs(r.h_lambda - hh));
        fprintf('   %8.2f |   %8.4f  %8.4f  %8.4f |   %8.4f  %8.4f  %8.4f\n', r.h_lambda(i), ...
                r.R_ex_v(i), r.R_img_v(i), r.R_fresnel_v(i), r.R_ex_h(i), r.R_img_h(i), r.R_fresnel_h(i));
    end
    fprintf('   h/lambda | D_VED exact  images  Fresnel | D_HED exact  images  Fresnel\n');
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
    fprintf('\n  Relative error against the exact reference (%%):\n');
    fprintf('   Quantity | max h>=0.05: images  Fresnel | max h>=0.5: images  Fresnel | h from which < 5 %%: images  Fresnel\n');
    m05 = r.h_lambda >= 0.05 - 1e-9;
    m5  = r.h_lambda >= 0.5 - 1e-9;
    for k = 1:4
        fprintf('   %-8s |              %7.1f  %7.1f |             %7.1f  %7.1f |                         %7.2f  %7.2f\n', E{k,1}, ...
                max(E{k,2}(m05)), max(E{k,3}(m05)), max(E{k,2}(m5)), max(E{k,3}(m5)), ...
                height_below(r.h_lambda, E{k,2}, 5), height_below(r.h_lambda, E{k,3}, 5));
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

function h0 = height_below(h, err, threshold)
% First height from which the error stays below the threshold for the
% rest of the computed range (NaN if it never happens).
    last = find(err >= threshold, 1, 'last');
    if isempty(last)
        h0 = h(1);
    elseif last == numel(h)
        h0 = NaN;
    else
        h0 = h(last + 1);
    end
end
