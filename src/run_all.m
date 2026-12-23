function run_all(p)
% =========================================================================
% MASTER SCRIPT - AUTOMATIC REPRODUCTION OF ALL SIMULATIONS
% Runtime environment: GNU Octave (version 8.2.0 or later)
% Optional argument p: struct with the material, heights and output folder that
% every script receives (see figure_params.m). Without arguments: the report.
% =========================================================================
    if nargin < 1, p = struct(); end
    clc; clear -x p; close all;

    disp('=====================================================');
    disp('  STARTING SIMULATION AND FIGURE GENERATION          ');
    disp('=====================================================');

    % Create the 'pics' folder if it does not exist in the working directory
    figs_folder = 'pics';
    if isfield(p, 'out_dir'), figs_folder = p.out_dir; end
    if ~exist(figs_folder, 'dir')
        mkdir(figs_folder);
        fprintf('Folder "%s" created successfully.\n', figs_folder);
    end

    disp('1. Running polar radiation patterns in dB...');
    radiation_patterns(p);

    disp('2. Running radiation resistance calculation...');
    radiation_resistance(p);

    disp('3. Running maximum directivity analysis...');
    directivity(p);

    disp('4. Running comparative analysis with the Fresnel model...');
    dielectric_analysis(p);

    disp('5. Running angular spectrum of Fresnel coefficients...');
    fresnel_coefficients(p);

    disp('6. Running relative radiation resistance error curve Fano vs. Fresnel...');
    resistance_error_fano_fresnel(p);

    disp('7. Running parametric 2-D directivity map...');
    parametric_map_2d(p);

    disp('8. Running exact Sommerfeld reference against the two models...');
    sommerfeld_reference(p);

    disp('9. Running convergence study of the complex image model (DCIM)...');
    complex_images_study(p);

    disp('10. Running comparison of the complex image model with the other models...');
    complex_images_comparison(p);

    disp('=====================================================');
    disp('  PROCESS COMPLETE! ALL FIGURES GENERATED.           ');
    disp('=====================================================');
end
