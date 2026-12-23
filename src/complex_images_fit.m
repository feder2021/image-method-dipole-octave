function img = complex_images_fit(er, N, real_weight, T0, M)
% =========================================================================
% COMPLEX IMAGES (DCIM) OF A DIELECTRIC HALF-SPACE
% Approximates the Fresnel coefficients as functions of u = sz:
%
%   r_p(u) ~ Delta + sum_i a_i exp(-c_i u),   Delta = (er - 1)/(er + 1)
%   r_s(u) ~         sum_i b_i exp(-d_i u)
%
% Each term is an image of amplitude a_i at the complex depth h - j*c_i/beta:
% the electrical distance to the image, 2*beta*h, becomes 2*beta*h - j*c_i.
% Delta is the quasi-static image (limit of r_p for s -> inf).
%
% Step 1 (exponents): matrix pencil (Hua and Sarkar) on samples taken along
%   the path u(t) = (1 - t/T0) - j t, 0 <= t <= T0 (Aksun), which avoids the
%   branch points of the coefficients.
% Step 2 (amplitudes, only if real_weight > 0): least squares with the
%   exponents fixed, on the samples of the path plus samples of the real
%   angles (u in [0, 1]), with relative weight real_weight. Without this
%   step (real_weight = 0, standard DCIM) the fit does not control the
%   coefficients at real angles and the directivity does not converge.
%
% Inputs: er (relative permittivity, Im <= 0), N (number of complex images
% per coefficient), real_weight (default 1), T0 (default 20), M (samples per
% segment, default 200).
% Output: struct with Ap, Cp (r_p, Delta included as first term with c = 0),
% As, Cs (r_s), and the fit errors on the path (resid_p, resid_s, relative
% 2-norm) and at real angles (err_rp_real, err_rs_real, maximum absolute).
% The images do not depend on the height: one fit per material.
% =========================================================================

    if nargin < 3, real_weight = 1; end
    if nargin < 4, T0 = 20;         end
    if nargin < 5, M  = 200;        end

    rp = @(u) (er * u - branch((er - 1) + u.^2)) ./ (er * u + branch((er - 1) + u.^2));
    rs = @(u) (u - branch((er - 1) + u.^2)) ./ (u + branch((er - 1) + u.^2));
    Dp = (er - 1) / (er + 1);

    t  = linspace(0, T0, M).';
    uc = (1 - t / T0) - 1i * t;          % complex path
    ur = linspace(0, 1, M).';            % real angles, u = cos(theta)

    [cp, cs] = deal(zeros(0, 1));
    if N > 0 && er ~= 1                  % er = 1: no interface, no images
        cp = matrix_pencil(rp(uc) - Dp, t, T0, N);
        cs = matrix_pencil(rs(uc), t, T0, N);
    end

    % Amplitudes: least squares with the exponents fixed
    if real_weight > 0
        uu = [uc; ur];
        w  = [ones(M, 1); real_weight * ones(M, 1)];
    else
        uu = uc;
        w  = ones(M, 1);
    end
    if er == 1
        [ap, as] = deal(zeros(0, 1));
    else
        ap = amplitudes(cp, uu, w, rp(uu) - Dp);
        as = amplitudes(cs, uu, w, rs(uu));
    end

    img.Ap = [Dp; ap];  img.Cp = [0; cp];
    img.As = as;        img.Cs = cs;

    % Fit errors
    if er == 1
        [img.resid_p, img.resid_s, img.err_rp_real, img.err_rs_real] = deal(0);
        return;
    end
    img.resid_p = rel_norm(sum_exp(img.Ap, img.Cp, uc), rp(uc));
    img.resid_s = rel_norm(sum_exp(img.As, img.Cs, uc), rs(uc));
    ug = cos(linspace(0, pi/2, 4001)).';
    img.err_rp_real = max(abs(sum_exp(img.Ap, img.Cp, ug) - rp(ug)));
    img.err_rs_real = max(abs(sum_exp(img.As, img.Cs, ug) - rs(ug)));

end

function c = matrix_pencil(y, t, T0, N)
% Exponents c of y(u) ~ sum a exp(-c u) from uniform samples along the path.
    c = zeros(0, 1);
    if norm(y) == 0
        return;                           % nothing to fit (er = 1)
    end
    M  = numel(y);
    L  = floor(M / 2);
    Y  = zeros(M - L, L + 1);
    for k = 1:(L + 1)
        Y(:, k) = y(k:(k + M - L - 1));
    end
    [~, ~, V] = svd(Y, 'econ');
    Vn = V(:, 1:N);
    z  = eig(Vn(2:L+1, :)' * pinv(Vn(1:L, :)'));   % poles exp(s*dt)
    dt = t(2) - t(1);
    alpha = -1i - 1 / T0;                  % u = 1 + alpha t
    c  = -(log(z) / dt) / alpha;           % exp(s t) = exp(-c u) exp(c)
end

function a = amplitudes(c, uu, w, y)
    if isempty(c)
        a = zeros(0, 1);
    else
        a = (w .* exp(-uu * c.')) \ (w .* y);
    end
end

function y = sum_exp(a, c, u)
    y = zeros(size(u));
    for i = 1:numel(a)
        y = y + a(i) * exp(-c(i) * u);
    end
end

function e = rel_norm(y, ref)
    if norm(ref) == 0
        e = norm(y);
    else
        e = norm(y - ref) / norm(ref);
    end
end

function sz2 = branch(arg)
% Square root with Im <= 0 (fields that decay in the dielectric)
    sz2 = sqrt(arg);
    m = imag(sz2) > 0;
    sz2(m) = -sz2(m);
end
