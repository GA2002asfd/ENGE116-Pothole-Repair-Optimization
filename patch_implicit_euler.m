% Implicit Euler
% repair condition overtime
function SI = patch_implicit_euler(t,h,k)
SI = ones(numel(t),numel(k));
% TECHNIQUE 2: Implicit Euler
for j=1:numel(t)-1
    SI(j+1,:) = SI(j,:)./(1+h*k);
end
end

% NOTES
% Predict deter
% patch_implicit_euler
% Parameters 
% S = current repair condition
% t = elapsed time
% k = deterioration rate constant
% dS/dt = rate of which repair condition changes
% j = index


% S(j+1) = S(j) + h(-kS(j+1))
% S(j+1) = S(j) / (1 + h*k)




