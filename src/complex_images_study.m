function r = complex_images_study(p)
% =========================================================================
% CONVERGENCE OF THE COMPLEX IMAGE MODEL (DCIM) AGAINST THE EXACT
% REFERENCE (SOMMERFELD), OVER LOSSY CONCRETE AT 2 GHz
% For N = 0 ... 10 complex images per coefficient, maximum relative error
% of the resistance and the directivity over 0.01 <= h/lambda <= 2.5, with
% the standard fit (only the complex path) and with the amplitudes fitted
% also at real angles (complex_images_fit.m).
% Optional argument p: struct with er, h_lambda, material, freq_label, out_dir and
% auto_ylim (see figure_params.m). Without arguments: lossy concrete at 2 GHz.
% =========================================================================

    if nargin < 1, p = struct(); end
    p = figure_params(p, linspace(0.01, 2.5, 250));
    if ~exist(p.out_dir, 'dir')
        mkdir(p.out_dir);
    end

    er_lossy = p.er;
    h_lambda = p.h_lambda;
    N_list   = 0:10;
    N_shown  = [5 9];

    % Exact reference
    ex = sommerfeld_dipole(er_lossy, h_lambda);
    [D_ex_v, D_ex_h] = exact_directivity(er_lossy, h_lambda, ex.R_v, ex.R_h);
    ref = {ex.R_v, ex.R_h, D_ex_v, D_ex_h};
    rel = @(y, k) 100 * abs(y - ref{k}) ./ abs(ref{k});

    % Maximum errors (%) for each N: columns R_VED, R_HED, D_VED, D_HED
    [err_std, err_real] = deal(zeros(numel(N_list), 4));
    curves = struct();
    for n = 1:numel(N_list)
        N = N_list(n);
        o0 = complex_images_model(complex_images_fit(er_lossy, N, 0), h_lambda);
        img = complex_images_fit(er_lossy, N, 1);
        o1 = complex_images_model(img, h_lambda);
        Y0 = {o0.R_v, o0.R_h, o0.D_v, o0.D_h};
        Y1 = {o1.R_v, o1.R_h, o1.D_v, o1.D_h};
        for k = 1:4
            err_std(n, k)  = max(rel(Y0{k}, k));
            err_real(n, k) = max(rel(Y1{k}, k));
        end
        if any(N == N_shown)
            curves.(sprintf('N%d', N)) = cell2mat(cellfun(@(y, k) rel(y, k), Y1, {1, 2, 3, 4}, 'UniformOutput', false)');
            curves.(sprintf('img%d', N)) = img;
        end
    end

    r = struct('h_lambda', h_lambda, 'N', N_list, 'N_shown', N_shown, ...
               'err_std', err_std, 'err_real', err_real, 'curves', curves, ...
               'R_ex_v', ex.R_v, 'R_ex_h', ex.R_h, 'D_ex_v', D_ex_v, 'D_ex_h', D_ex_h);

    %% Plot (4 subplots)
    col_v = [0.85 0.20 0.10];
    col_h = [0.00 0.45 0.85];
    floor_err = 1e-3;                     % lower limit of the logarithmic axes (a, b)
    fig_name = 'Complex_Images_Convergence';
    fig = figure('Name', fig_name, 'Position', [50, 50, 1000, 700], 'Color', 'w', 'Visible', 'off');

    titles = {'a) Radiation resistance: maximum error', 'b) Directivity: maximum error'};
    names  = {'R_t', 'D_{max}'};
    for pn = 1:2
        subplot(2, 2, pn);
        kv = 2*pn - 1;  kh = 2*pn;
        semilogy(N_list, max(err_real(:, kv), floor_err), '-o', 'Color', col_v, 'LineWidth', 1.6, 'MarkerSize', 4, ...
                 'DisplayName', 'VED, real angles'); hold on;
        semilogy(N_list, max(err_real(:, kh), floor_err), '-o', 'Color', col_h, 'LineWidth', 1.6, 'MarkerSize', 4, ...
                 'DisplayName', 'HED, real angles');
        semilogy(N_list, max(err_std(:, kv), floor_err), '--s', 'Color', col_v, 'LineWidth', 1.2, 'MarkerSize', 4, ...
                 'DisplayName', 'VED, standard DCIM');
        semilogy(N_list, max(err_std(:, kh), floor_err), '--s', 'Color', col_h, 'LineWidth', 1.2, 'MarkerSize', 4, ...
                 'DisplayName', 'HED, standard DCIM');
        grid on; box on; xlim([0 N_list(end)]); apply_ylim(p, [floor_err 1e4]);
        xlabel('Number of complex images (N)', 'FontSize', 10, 'FontWeight', 'bold');
        ylabel(['Maximum error of ' names{pn} ' (%)'], 'FontSize', 10, 'FontWeight', 'bold');
        title(titles{pn}, 'FontSize', 11, 'FontWeight', 'bold');
        legend('Location', 'southwest', 'FontSize', 8);
    end

    floor_err = 1e-4;
    titles = {'c) Radiation resistance: error vs. height', 'd) Directivity: error vs. height'};
    styles = {'--', '-'};
    for pn = 1:2
        subplot(2, 2, 2 + pn);
        kv = 2*pn - 1;  kh = 2*pn;
        for j = 1:numel(N_shown)
            E = curves.(sprintf('N%d', N_shown(j)));
            semilogy(h_lambda, max(E(kv, :), floor_err), styles{j}, 'Color', col_v, 'LineWidth', 1.4, ...
                     'DisplayName', sprintf('VED, N = %d', N_shown(j))); hold on;
            semilogy(h_lambda, max(E(kh, :), floor_err), styles{j}, 'Color', col_h, 'LineWidth', 1.4, ...
                     'DisplayName', sprintf('HED, N = %d', N_shown(j)));
        end
        grid on; box on; xlim([0 max(h_lambda)]); apply_ylim(p, [floor_err 100]);
        xlabel('Normalized Height (h / \lambda)', 'FontSize', 10, 'FontWeight', 'bold');
        ylabel(['Error of ' names{pn} ' (%)'], 'FontSize', 10, 'FontWeight', 'bold');
        title(titles{pn}, 'FontSize', 11, 'FontWeight', 'bold');
        legend('Location', 'northeast', 'FontSize', 8);
    end

    file_path = fullfile(p.out_dir, [fig_name, '.png']);
    print(fig, file_path, '-dpng', '-r300');
    close(fig);

end
