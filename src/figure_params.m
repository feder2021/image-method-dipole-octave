function p = figure_params(user, h_default)
% =========================================================================
% PARAMETERS OF THE SCRIPTS: MATERIAL, HEIGHT RANGE AND OUTPUT
% Merges the optional struct passed by the user with the default values.
% Without arguments, the scenario of the report is used (lossy concrete,
% 3.4 - j0.041 at 2 GHz) and the figures go to 'pics'.
%
% Fields of the user struct (all optional):
%   er          Complex relative permittivity of the lower medium, with
%               Im(er) <= 0 (exp(j*omega*t) convention) and Re(er) >= 1. It
%               already includes the losses at the operating frequency.
%   h_lambda    Vector of normalized heights h/lambda (> 0).
%   material    Name of the material, for legends and titles ('Concrete').
%   freq_label  Frequency as text, for titles only ('' = not shown).
%   out_dir     Folder where the figures are written ('pics').
%   auto_ylim   If true, the vertical axes are scaled automatically; by
%               default they are fixed to the limits chosen for concrete.
% Only the material (er) and the heights change the results; the other
% fields change the text or the destination of the figures.
% =========================================================================

    p = struct('er', 3.4 - 1i * 0.041, 'h_lambda', h_default, 'material', 'Concrete', ...
               'freq_label', '', 'out_dir', 'pics', 'auto_ylim', false);

    if nargin < 1 || isempty(user)
        return;
    end
    if ~isstruct(user)
        error('figure_params:notStruct', 'The parameters must be given as a struct.');
    end

    names = fieldnames(user);
    for i = 1:numel(names)
        if ~isfield(p, names{i})
            error('figure_params:unknownField', 'Unknown parameter "%s".', names{i});
        end
        p.(names{i}) = user.(names{i});
    end

    if ~isnumeric(p.er) || ~isscalar(p.er) || ~isfinite(p.er)
        error('figure_params:badPermittivity', 'er must be a finite numeric scalar.');
    end
    if imag(p.er) > 0
        error('figure_params:badPermittivity', 'Im(er) must be <= 0 (exp(j*omega*t) convention).');
    end
    if real(p.er) < 1
        error('figure_params:badPermittivity', 'Re(er) must be >= 1.');
    end
    if ~isempty(p.h_lambda) && (~isnumeric(p.h_lambda) || ~isvector(p.h_lambda) || any(~isfinite(p.h_lambda)) || any(p.h_lambda <= 0))
        error('figure_params:badHeights', 'h_lambda must be a numeric vector of heights > 0.');
    end
    if ~ischar(p.material) || ~ischar(p.freq_label) || ~ischar(p.out_dir)
        error('figure_params:badText', 'material, freq_label and out_dir must be text.');
    end

end
