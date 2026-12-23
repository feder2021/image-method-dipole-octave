function run_all()
% =========================================================================
% MASTER SCRIPT - AUTOMATIC REPRODUCTION OF ALL SIMULATIONS
% Runtime environment: GNU Octave (version 8.2.0 or later)
% =========================================================================
    clc; clear; close all;

    disp('=====================================================');
    disp('  STARTING SIMULATION AND FIGURE GENERATION          ');
    disp('=====================================================');

    % Create the 'pics' folder if it does not exist in the working directory
    figs_folder = 'pics';
    if ~exist(figs_folder, 'dir')
        mkdir(figs_folder);
        fprintf('Folder "%s" created successfully.\n', figs_folder);
    end

    disp('1. Running polar radiation patterns in dB...');
    radiation_patterns();

    disp('2. Running radiation resistance calculation...');
    radiation_resistance();

    disp('3. Running maximum directivity analysis...');
    directivity();

    disp('4. Running comparative analysis with the Fresnel model...');
    dielectric_analysis();

    disp('5. Running angular spectrum of Fresnel coefficients...');
    fresnel_coefficients();

    disp('6. Running relative radiation resistance error curve Fano vs. Fresnel...');
    resistance_error_fano_fresnel();

    disp('7. Running parametric 2-D directivity map...');
    parametric_map_2d();

    disp('8. Running exact Sommerfeld reference against the two models...');
    sommerfeld_reference();

    disp('9. Running convergence study of the complex image model (DCIM)...');
    complex_images_study();

    disp('10. Running comparison of the complex image model with the other models...');
    complex_images_comparison();

    disp('=====================================================');
    disp('  PROCESS COMPLETE! ALL FIGURES GENERATED.           ');
    disp('=====================================================');
end
