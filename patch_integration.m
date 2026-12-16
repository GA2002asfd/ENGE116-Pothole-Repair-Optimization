% TECHNIQUE 5 - patch_integration
% Calculate cumulative maintenance cost

function [annualized, rate] = patch_integration(C, x, t)

% Annual maintenance cost rate
rate = C ./ x;

% Establish cost rate over time
costRate = ones(numel(t), 1) * rate;

% Trapezoidal integration
cumulativeCost = trapz(t, costRate, 1);

% Total estimated cost
annualized = C + cumulativeCost;

end