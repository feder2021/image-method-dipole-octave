function [D_v, D_h] = exact_directivity(er, h_lambda, R_v, R_h)
% =========================================================================
% EXACT MAXIMUM DIRECTIVITY OVER A DIELECTRIC HALF-SPACE
% Far-field pattern in air with the Fresnel coefficients (exact for the
% space wave) divided by the exact resistance R_v, R_h (normalized to R11,
% from sommerfeld_dipole.m). Same computation as sommerfeld_reference.m.
% =========================================================================

    theta = linspace(0, pi/2, 4001)';
    s = sin(theta);  sz = cos(theta);  sz2 = sqrt(er - s.^2);
    g_te = (sz - sz2) ./ (sz + sz2);
    g_tm = (er * sz - sz2) ./ (er * sz + sz2);
    [Umax_v, Umax_h] = deal(zeros(size(h_lambda)));
    for i = 1:numel(h_lambda)
        e = exp(-1i * 4 * pi * h_lambda(i) * sz);
        Umax_v(i) = max(s.^2 .* abs(1 + g_tm .* e).^2);
        Umax_h(i) = max([abs(1 + g_te .* e).^2; sz.^2 .* abs(1 - g_tm .* e).^2]);
    end
    D_v = 1.5 * Umax_v ./ R_v;
    D_h = 1.5 * Umax_h ./ R_h;

end
