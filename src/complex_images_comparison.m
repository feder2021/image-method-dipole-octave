function r = complex_images_comparison(p)
% =========================================================================
% COMPLEX IMAGE MODEL AGAINST THE EXACT REFERENCE, THE FANO IMAGE MODEL AND
% THE FRESNEL MODEL, OVER LOSSY CONCRETE AT 2 GHz
% Same quantities and layout as sommerfeld_reference.m, with the model of
% N = 9 complex images added (complex_images_fit.m, complex_images_model.m).
% Optional argument p: struct with er, h_lambda, material, freq_label, out_dir and
% auto_ylim (see figure_params.m). Without arguments: lossy concrete at 2 GHz.
% =========================================================================

    if nargin < 1, p = struct(); end
    p = figure_params(p, linspace(0.01, 2.5, 250));
    if ~exist(p.out_dir, 'dir')
        mkdir(p.out_dir);
    end

    er_lossy = p.er;
    N = 9;

    % Exact reference, Fano and Fresnel models on the same height grid
    s = sommerfeld_reference(p);
    h_lambda = s.h_lambda;

    % Complex image model
    img = complex_images_fit(er_lossy, N);
    c   = complex_images_model(img, h_lambda);

    r = struct('h_lambda', h_lambda, 'N', N, ...
               'R_ex_v', s.R_ex_v, 'R_ex_h', s.R_ex_h, 'D_ex_v', s.D_ex_v, 'D_ex_h', s.D_ex_h, ...
               'R_img_v', s.R_img_v, 'R_img_h', s.R_img_h, 'D_img_v', s.D_img_v, 'D_img_h', s.D_img_h, ...
               'R_fresnel_v', s.R_fresnel_v, 'R_fresnel_h', s.R_fresnel_h, ...
               'D_fresnel_v', s.D_fresnel_v, 'D_fresnel_h', s.D_fresnel_h, ...
               'R_dcim_v', c.R_v, 'R_dcim_h', c.R_h, 'D_dcim_v', c.D_v, 'D_dcim_h', c.D_h);

    %% Plot: four models (4 subplots)
    col_ex      = [0.00 0.00 0.00];
    col_img     = [0.85 0.20 0.10];
    col_fresnel = [0.00 0.45 0.85];
    col_dcim    = [0.10 0.60 0.20];

    fig_name = 'Complex_Images_Comparison';
    fig = figure('Name', fig_name, 'Position', [50, 50, 1000, 700], 'Color', 'w', 'Visible', 'off');

    titles = {'a) Radiation resistance - VED', 'b) Radiation resistance - HED', ...
              'c) Directivity - VED', 'd) Directivity - HED'};
    Y = {r.R_ex_v, r.R_img_v, r.R_fresnel_v, r.R_dcim_v; ...
         r.R_ex_h, r.R_img_h, r.R_fresnel_h, r.R_dcim_h; ...
         r.D_ex_v, r.D_img_v, r.D_fresnel_v, r.D_dcim_v; ...
         r.D_ex_h, r.D_img_h, r.D_fresnel_h, r.D_dcim_h};
    ylims = {[0 3.5], [0 2], [0 6.5], [0 6.5]};
    ylabels = {'Normalized Resistance (R_t / R_{11})', 'Normalized Resistance (R_t / R_{11})', ...
               'Maximum Directivity (D_{max})', 'Maximum Directivity (D_{max})'};

    for k = 1:4
        subplot(2, 2, k);
        plot(h_lambda, Y{k,1}, '-',  'Color', col_ex,      'LineWidth', 2.6, 'DisplayName', 'Sommerfeld (exact)'); hold on;
        plot(h_lambda, Y{k,2}, '-',  'Color', col_img,     'LineWidth', 1.4, 'DisplayName', 'Images (Fano)');
        plot(h_lambda, Y{k,3}, '--', 'Color', col_fresnel, 'LineWidth', 1.4, 'DisplayName', 'Fresnel');
        plot(h_lambda, Y{k,4}, '--', 'Color', col_dcim,    'LineWidth', 1.8, 'DisplayName', sprintf('Complex images (N = %d)', N));
        grid on; box on; xlim([0 max(h_lambda)]); apply_ylim(p, ylims{k});
        xlabel('Normalized Height (h / \lambda)', 'FontSize', 10, 'FontWeight', 'bold');
        ylabel(ylabels{k}, 'FontSize', 10, 'FontWeight', 'bold');
        title(titles{k}, 'FontSize', 11, 'FontWeight', 'bold');
        if k <= 2
            legend('Location', 'northeast', 'FontSize', 8);
        else
            legend('Location', 'southeast', 'FontSize', 8);
        end
    end

    file_path = fullfile(p.out_dir, [fig_name, '.png']);
    print(fig, file_path, '-dpng', '-r300');
    close(fig);

end
