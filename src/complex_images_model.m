function out = complex_images_model(img, h_lambda)
% =========================================================================
% RADIATION RESISTANCE AND DIRECTIVITY WITH COMPLEX IMAGES
% Each term a*exp(-c*u) of the coefficients integrates in closed form in
% the Sommerfeld integrals (2.32) and (2.33): it is the PEC result with the
% distance X = 2*beta*h - j*c (Re X > 0):
%
%   VED:            3/2 Int s^3/sz e^(-jX sz) ds = 3 e^(-jX) (-1/X^2 + j/X^3)
%   HED, r_s term:  3/4 Int s/sz   e^(-jX sz) ds = 3/4 j e^(-jX) / X
%   HED, r_p term: -3/4 Int s sz   e^(-jX sz) ds = -3/4 e^(-jX) (j/X + 2/X^2 - 2j/X^3)
%
% With a = 1, c = 0 (r_p) and b = -1, d = 0 (r_s) they reduce to (2.13) and
% (2.15). Directivity: pattern of the array dipole + images at real angles,
% divided by the resistance; the maximum of the HED is searched in the H
% and E planes, as in sommerfeld_reference.m.
%
% Inputs: img (struct from complex_images_fit.m, or any struct with Ap, Cp,
% As, Cs) and h_lambda (heights h/lambda > 0).
% Output: struct with R_v, R_h (normalized to R11), D_v, D_h.
% =========================================================================

    bh2 = 4 * pi * h_lambda(:).';
    fV = @(X) 3 * exp(-1i * X) .* (-1 ./ X.^2 + 1i ./ X.^3);
    fS = @(X) 1i * exp(-1i * X) ./ X;
    fP = @(X) exp(-1i * X) .* (1i ./ X + 2 ./ X.^2 - 2i ./ X.^3);

    R_v = ones(size(bh2));
    R_h = ones(size(bh2));
    for i = 1:numel(img.Ap)
        X = bh2 - 1i * img.Cp(i);
        R_v = R_v + real(img.Ap(i) * fV(X));
        R_h = R_h - 0.75 * real(img.Ap(i) * fP(X));
    end
    for i = 1:numel(img.As)
        X = bh2 - 1i * img.Cs(i);
        R_h = R_h + 0.75 * real(img.As(i) * fS(X));
    end

    % Pattern at real angles: coefficients of the images at u = cos(theta)
    theta = linspace(0, pi/2, 4001)';
    u = cos(theta);  s = sin(theta);
    rpA = zeros(size(u));  rsA = zeros(size(u));
    for i = 1:numel(img.Ap), rpA = rpA + img.Ap(i) * exp(-img.Cp(i) * u); end
    for i = 1:numel(img.As), rsA = rsA + img.As(i) * exp(-img.Cs(i) * u); end
    [Umax_v, Umax_h] = deal(zeros(size(bh2)));
    for k = 1:numel(bh2)
        e = exp(-1i * bh2(k) * u);
        Umax_v(k) = max(s.^2 .* abs(1 + rpA .* e).^2);
        Umax_h(k) = max([abs(1 + rsA .* e).^2; u.^2 .* abs(1 - rpA .* e).^2]);
    end

    out = struct('h_lambda', h_lambda(:).', 'R_v', R_v, 'R_h', R_h, ...
                 'D_v', 1.5 * Umax_v ./ R_v, 'D_h', 1.5 * Umax_h ./ R_h);

end
