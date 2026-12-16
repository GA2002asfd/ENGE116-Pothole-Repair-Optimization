% ENGE 116 = Final Project
% Pothole Repair Cost Optimization
% 
% Study Areas:
% Miramar Road
% Mira Mesa Boulevard
%
% to compare pothole repair lifecycle costs
% and analyze pavement deterioration, and estimate maintance
%
%
% Initialization


%% 1. INITIALIZATION

clear;
clc;
close all;


%% 2. PROJECT INPUTS AND PARAMETERS

project_inputs;


%% 3. INITIAL REPAIR COST CALCULATION

[C, Cmat, Clabor, Cequip, Ctraffic] = ...
    repair_costs(Q, p, crew, r, active, equip, traffic);


%% 4. ENGINEERING NUMERICAL METHODS

% Technique 1: Explicit Euler
% Predict condition over time.

S = patch_explicit_euler(t, h, k);


% Technique 2: Implicit Euler
% Predict condition using an implicit numerical approach.

SI = patch_implicit_euler(t, h, k);


% Technique 3: Centered Finite Difference
% Calculate the rate of condition change.

dS(:,1) = patch_centered_difference(S(:,1),h);

dS(:,2) = patch_centered_difference(S(:,2),h);


% Technique 4: Newton-Raphson
% Determine when condition reaches the maintenance threshold.

x = patch_newton_raphson(k, Scrit);


% Technique 5: Trapezoidal Integration
% Estimate cumulative maintenance costs.

[annualized, rate] = patch_integration(C, x, t);


%% 5. LIFECYCLE COST CALCULATION

% Calculate the number of repair applications.
% Include repairs occurring exactly at the planning horizon.

applications = 1 + floor(T ./ x + 1e-9);


% Calculate lifecycle cost for each repair method.

LCC = C .* applications;


% Identify the repair method with the lowest cost.

[best, idx] = min(LCC);


% Estimate lifecycle costs for both repair methods
% on each study road.

roadCost = N(:) * LCC;


%% 6. ORGANIZE RESULTS

results = table( ...
    names', ...
    Cmat', ...
    Clabor', ...
    Cequip', ...
    Ctraffic', ...
    C', ...
    closure', ...
    x', ...
    applications', ...
    LCC', ...
    annualized', ...
    'VariableNames', { ...
        'Method', ...
        'Material', ...
        'Labor', ...
        'Equipment', ...
        'Traffic', ...
        'InitialCost', ...
        'ClosureHours', ...
        'LifeYears', ...
        'Applications', ...
        'LCC', ...
        'ContinuousCost' ...
    });


%% 7. DISPLAY RESULTS

disp('========================================');
disp('POTHOLE REPAIR COST ANALYSIS');
disp('========================================');

disp(results);

fprintf('Estimated personnel cost: $%.2f/hr\n', r);

fprintf('Lowest illustrative LCC: %s ($%.2f)\n', ...
    names{idx}, best);


%% 8. SENSITIVITY ANALYSIS

project_sensitivity;

%% 9. MODEL VERIFICATION

project_verification;

%% 10. DATA VISUALIZATION

project_plots;

