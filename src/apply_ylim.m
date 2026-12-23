function apply_ylim(p, limits)
% Fixes the vertical axis limits of the current axes, unless the user asked
% for automatic scaling (p.auto_ylim, see figure_params.m).
    if ~p.auto_ylim
        ylim(limits);
    end
end
