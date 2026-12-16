% Patch_Ce

function dS = patch_centered_difference(S,h)

dS = zeros(length(S)-2,1);

for i = 2:length(S)-1
    dS(i-1) = (S(i+1)-S(i-1))/(2*h);
end

end
% NOTES
% Centered difference numerical differentiation
%
% Purpose:
% Measure the rate of pothole repair deterioration.
%
% Equation:
% Q'(t) = (Q(t+h)-Q(t-h))/(2*h)
%
% Parameters:
% S = Vector of repair conditions
% h = Time increment in years
% dS = Rate of repair deterioration







