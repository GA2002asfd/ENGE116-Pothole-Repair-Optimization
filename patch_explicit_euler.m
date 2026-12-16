% TECHNIQUE 2 - PREDICT DETERIORATION 
% How much useful service does the repair provide over time?

% How quickly the pothole repair lose it's condition
function S = patch_explicit_euler(t,h,k)
S = ones(numel(t),numel(k));
% TECHNIQUE 1: Explicit Euler
for j=1:numel(t)-1
    S(j+1,:) = S(j,:).*(1-h*k);
end
end


% NOTES
% patch_explicit_euler
% How long will cold-mix asphalt repair last
% Remember the explicit Euler equation
% y(i+1) = yi + h(fti,yi)
% rewrite it as 
%



