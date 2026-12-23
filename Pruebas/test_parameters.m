function nfails = test_parameters()
% =========================================================================
% AUTOMATED TEST OF THE PARAMETERS OF THE SCRIPTS (src/figure_params.m and
% the optional struct that the scripts receive). Compares with:
%   1. The default values (the scenario of the report).
%   2. The closed-form expressions of the Fano model evaluated with another
%      permittivity (radiation_resistance.m).
%   3. The exact solution (sommerfeld_dipole.m) with another permittivity
%      and another height range (sommerfeld_reference.m).
%   4. The output folder and the heights given by the user.
%   5. The rejection of invalid parameters.
% The figures of this test are written to a temporary folder, not to 'pics'.
% Returns the number of failed cases.
% Usage, from the repository root:
%   addpath('src', 'Pruebas'); exit(test_parameters() > 0)
% =========================================================================

    c = [];

    fprintf('Test of the parameters of the scripts\n');
    fprintf('GNU Octave %s\n\n', version());
    fprintf('%-56s %12s %12s %10s %10s  %s\n', 'Case', 'Expected', 'Obtained', 'Error', 'Tolerance', 'Status');

    tmp = tempname();
    mkdir(tmp);
    cleanup = onCleanup(@() rmdir(tmp, 's'));

    er_new = 6 - 0.1i;
    h_new  = linspace(0.05, 1, 20);

    %% 1. Default values
    d = figure_params([], 1);
    c(end+1) = check_case('|er - (3.4 - j0.041)|, default', 0, abs(d.er - (3.4 - 1i * 0.041)), 0, 'abs');
    c(end+1) = check_case('Output folder is pics, default', 1, double(strcmp(d.out_dir, 'pics')), 0, 'abs');
    d = figure_params(struct('er', er_new), 1);
    c(end+1) = check_case('er given by the user is kept', 0, abs(d.er - er_new), 0, 'abs');
    c(end+1) = check_case('Fields not given keep their default (material)', 1, double(strcmp(d.material, 'Concrete')), 0, 'abs');

    %% 2. Fano model with another permittivity, against the closed forms
    r  = radiation_resistance(struct('er', er_new, 'out_dir', tmp));
    x  = 4 * pi * r.h_lambda;
    aV = -1 / (er_new + 1);
    aH = -1 / (er_new - 1);
    Rv = 1 + real(aV) * 3   * (sin(x) ./ x.^3 - cos(x) ./ x.^2);
    Rh = 1 + real(aH) * 1.5 * (sin(x) ./ x + cos(x) ./ x.^2 - sin(x) ./ x.^3);
    c(end+1) = check_case('max |R_VED - closed form|, er = 6 - j0.1', 0, max(abs(r.R_fano_v - Rv)), 1e-10, 'abs');
    c(end+1) = check_case('max |R_HED - closed form|, er = 6 - j0.1', 0, max(abs(r.R_fano_h - Rh)), 1e-10, 'abs');
    c(end+1) = check_case('Free space and PEC do not depend on er (R_VED PEC, h -> 0)', 2, r.R_pec_v(1), 1e-3, 'rel');
    r0 = radiation_resistance(struct('out_dir', tmp));
    c(end+1) = check_case('The permittivity changes the result: max |dR_VED| > 0.01', 1, ...
                          double(max(abs(r.R_fano_v - r0.R_fano_v)) > 0.01), 0, 'abs');

    %% 3. Exact solution with another permittivity and height range
    s  = sommerfeld_reference(struct('er', er_new, 'h_lambda', h_new, 'out_dir', tmp));
    ex = sommerfeld_dipole(er_new, h_new);
    c(end+1) = check_case('max |R_VED exact - sommerfeld_dipole|, er = 6 - j0.1', 0, max(abs(s.R_ex_v - ex.R_v)), 1e-12, 'abs');
    c(end+1) = check_case('max |R_HED exact - sommerfeld_dipole|, er = 6 - j0.1', 0, max(abs(s.R_ex_h - ex.R_h)), 1e-12, 'abs');
    c(end+1) = check_case('Heights of the result equal those given', 0, max(abs(s.h_lambda - h_new)), 0, 'abs');
    ok = all(isfinite([s.R_img_v s.R_img_h s.D_img_v s.D_img_h s.R_fresnel_v s.R_fresnel_h s.D_fresnel_v s.D_fresnel_h]));
    c(end+1) = check_case('Fano and Fresnel results finite over the given range', 1, double(ok), 0, 'abs');

    %% 4. Output folder and heights of the polar patterns
    radiation_patterns(struct('er', er_new, 'h_lambda', 0.3, 'out_dir', tmp));
    c(end+1) = check_case('Figures written to the folder given (resistance)', 1, ...
                          double(exist(fullfile(tmp, 'Radiation_Resistance_VED.png'), 'file') == 2), 0, 'abs');
    c(end+1) = check_case('Polar pattern with the height given (VED, h = 0.3)', 1, ...
                          double(exist(fullfile(tmp, 'VED_Polar_dB_h_0.300.png'), 'file') == 2), 0, 'abs');
    c(end+1) = check_case('Polar pattern with the height given (HED, h = 0.3)', 1, ...
                          double(exist(fullfile(tmp, 'HED_Polar_dB_h_0.300.png'), 'file') == 2), 0, 'abs');

    %% 5. Invalid parameters
    c(end+1) = check_case('Rejects Im(er) > 0', 1, raises('figure_params:badPermittivity', struct('er', 3.4 + 0.1i)), 0, 'abs');
    c(end+1) = check_case('Rejects Re(er) < 1', 1, raises('figure_params:badPermittivity', struct('er', 0.5)), 0, 'abs');
    c(end+1) = check_case('Rejects heights <= 0', 1, raises('figure_params:badHeights', struct('h_lambda', [0 1])), 0, 'abs');
    c(end+1) = check_case('Rejects an unknown parameter', 1, raises('figure_params:unknownField', struct('frequency', 2e9)), 0, 'abs');
    c(end+1) = check_case('Rejects parameters that are not a struct', 1, raises('figure_params:notStruct', 3.4), 0, 'abs');

    ncases = numel(c);
    nfails = sum(c == 0);
    fprintf('\n%d cases, %d failures\n', ncases, nfails);
    if nfails == 0
        fprintf('RESULT: OK\n');
    else
        fprintf('RESULT: FAIL\n');
    end

end

function ok = raises(identifier, user)
% 1 if figure_params raises the error with that identifier.
    ok = 0;
    try
        figure_params(user, 1);
    catch err
        ok = double(strcmp(err.identifier, identifier));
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
