% patch_newton_raphson
% to calculate threshold to when it needs to be repaired

function x = patch_newton_raphson(k,Scrit)
% TECHNIQUE 4: Newton-Raphson threshold crossing
x = ones(size(k)); % initial guess
for j=1:10
    f = exp(-k.*x)-Scrit; df = -k.*exp(-k.*x); 
    x = x-f./df;
end
end

% Notes
% S(t) = e*^-kt - where the repair reaches critical condition of (%50)
% predicted. x = time; k = deter coefficient; scrit = threshold;
