% ENGE 116 | Gabriel Armado
% Pothole Repair Cost Optimization
%
% Purpose:
% Automatically verify the mathematical,
% engineering and financial calculations
% used throughout the project.
%
% Numerical verification does not establish
% real-world repair performance.

disp('========================================');
disp('ENGINEERING MODEL VERIFICATION');
disp('========================================');

%% 1. PROJECT INPUT VERIFICATION

% Verify valid study parameters

assert(T > 0);

assert(h > 0);

assert(Scrit > 0 && Scrit < 1);

% Verify timeline

assert(abs(t(1)) < 1e-8);

assert(abs(t(end)-T) < 1e-8);

assert(all(abs(diff(t)-h) < 1e-8));

% Verify personnel cost calculation

r_check = annualPersonnelCost / ...
    (numberOfEmployees * annualWorkingHours);

assert(abs(r-r_check) < 1e-8);

% Verify active repair duration

active_check = (prepMinutes+repairMinutes)/60;

assert(all(abs(active-active_check) < 1e-8));

% Verify total closure duration

closure_check = ...
    (prepMinutes+repairMinutes+cureMinutes)/60;

assert(all(abs(closure-closure_check) < 1e-8));

% Verify deterioration coefficients

k_check = -log(Scrit)./L;

assert(all(abs(k-k_check) < 1e-8));

disp('[PASS] 1. Project input verification');

%% 2. INITIAL REPAIR COST VERIFICATION

% Independently calculate material costs

Cmat_check = Q .* p;

% Independently calculate labor costs

Clabor_check = crew .* r .* active;

% Independently calculate equipment costs

Cequip_check = equip .* active;

% Independently calculate traffic control costs

Ctraffic_check = traffic .* active;

% Calculate total initial repair costs

C_check = Cmat_check + Clabor_check + ...
    Cequip_check + Ctraffic_check;

% Compare independent calculations
% against repair_costs.m results

assert(all(abs(Cmat-Cmat_check) < 1e-8));

assert(all(abs(Clabor-Clabor_check) < 1e-8));

assert(all(abs(Cequip-Cequip_check) < 1e-8));

assert(all(abs(Ctraffic-Ctraffic_check) < 1e-8));

assert(all(abs(C-C_check) < 1e-8));

disp('[PASS] 2. Initial repair cost verification');

%% 3. EXPLICIT EULER VERIFICATION

% Calculate exact analytical repair condition

S_exact = exp(-t(:)*k);

% Verify matrix dimensions

assert(isequal(size(S),size(S_exact)));

% Calculate maximum numerical error

error_EE = max(abs(S-S_exact),[],1);

% Reduce time step by half

h_test = h/2;

t_test = 0:h_test:T;

% Recalculate numerical and analytical conditions

S_test = patch_explicit_euler(t_test,h_test,k);

S_exact_test = exp(-t_test(:)*k);

% Calculate reduced numerical error

error_EE_test = max(abs(S_test-S_exact_test),[],1);

% Calculate convergence ratio

ratio_EE = error_EE ./ error_EE_test;

% Verify numerical accuracy

assert(all(error_EE < 1e-3), ...
    'Explicit Euler accuracy failed');

% Verify convergence

assert(all(error_EE_test < error_EE));

% Verify first-order convergence

assert(all(abs(ratio_EE-2) < 0.05));

disp('Explicit Euler Maximum Error');
disp(error_EE);

disp('Explicit Euler Convergence Ratio');
disp(ratio_EE);

disp('[PASS] 3. Explicit Euler verification');

%% 4. IMPLICIT EULER VERIFICATION

% Verify matrix dimensions

assert(isequal(size(SI),size(S_exact)));

% Calculate maximum numerical error

error_IE = max(abs(SI-S_exact),[],1);

% Calculate condition using reduced time step

SI_test = patch_implicit_euler(t_test,h_test,k);

% Calculate reduced numerical error

error_IE_test = max(abs(SI_test-S_exact_test),[],1);

% Calculate convergence ratio

ratio_IE = error_IE ./ error_IE_test;

% Verify numerical accuracy

assert(all(error_IE < 1e-3), ...
    'Implicit Euler accuracy failed');

% Verify convergence

assert(all(error_IE_test < error_IE));

% Verify first-order convergence

assert(all(abs(ratio_IE-2) < 0.05));

disp('Implicit Euler Maximum Error');
disp(error_IE);

disp('Implicit Euler Convergence Ratio');
disp(ratio_IE);

disp('[PASS] 4. Implicit Euler verification');

%% 5. CENTERED FINITE DIFFERENCE VERIFICATION

% TEST A: Known polynomial

S_poly = 1 - 0.02*t.^2;

dS_poly = patch_centered_difference(S_poly,h);

dS_poly_exact = -0.04*t(2:end-1)';

error_CFD_poly = max(abs(dS_poly-dS_poly_exact));

assert(error_CFD_poly < 1e-8);

disp('[PASS] CFD polynomial test');


% TEST B: Analytical deterioration rate

dS_CFD = ...
    [patch_centered_difference(S_exact(:,1),h), ...
    patch_centered_difference(S_exact(:,2),h)];

dS_exact = -exp(-t(2:end-1)'*k).*k;

error_CFD = max(abs(dS_CFD-dS_exact),[],1);

assert(all(error_CFD < 1e-6));

disp('[PASS] CFD analytical accuracy test');


% TEST C: Second-order convergence

dS_CFD_test = ...
    [patch_centered_difference(S_exact_test(:,1),h_test), ...
    patch_centered_difference(S_exact_test(:,2),h_test)];

dS_exact_test = ...
    -exp(-t_test(2:end-1)'*k).*k;

error_CFD_test = ...
    max(abs(dS_CFD_test-dS_exact_test),[],1);

ratio_CFD = error_CFD ./ error_CFD_test;

assert(all(error_CFD_test < error_CFD));

assert(all(abs(ratio_CFD-4) < 0.05));

disp('CFD Maximum Error');
disp(error_CFD);

disp('CFD Convergence Ratio');
disp(ratio_CFD);

disp('[PASS] CFD second-order convergence test');


% TEST D: Combined Euler and CFD verification

dS_E = ...
    [patch_centered_difference(S(:,1),h), ...
    patch_centered_difference(S(:,2),h)];

dS_I = ...
    [patch_centered_difference(SI(:,1),h), ...
    patch_centered_difference(SI(:,2),h)];

assert(isequal(size(dS_E),size(dS_exact)));

assert(isequal(size(dS_I),size(dS_exact)));

error_E_CFD = max(abs(dS_E-dS_exact),[],1);

error_I_CFD = max(abs(dS_I-dS_exact),[],1);

assert(all(error_E_CFD < 1e-3));

assert(all(error_I_CFD < 1e-3));

disp('[PASS] Combined Euler and CFD test');

disp('[PASS] 5. Centered Finite Difference verification');

%% 6. NEWTON-RAPHSON VERIFICATION

% Calculate exact replacement time analytically

x_exact = -log(Scrit)./k;

% Calculate numerical error

error_NR = abs(x-x_exact);

% Calculate repair condition at replacement time

S_replacement = exp(-k.*x);

% Calculate replacement threshold error

error_threshold = abs(S_replacement-Scrit);

% Verify replacement time

assert(all(x > 0));

assert(all(error_NR < 1e-6), ...
    'Newton-Raphson replacement time failed');

% Verify replacement condition

assert(all(error_threshold < 1e-6), ...
    'Newton-Raphson threshold failed');

disp('Newton-Raphson Replacement Time (Years)');
disp(x);

disp('Exact Replacement Time (Years)');
disp(x_exact);

disp('Newton-Raphson Numerical Error');
disp(error_NR);

disp('Condition at Replacement');
disp(S_replacement);

disp('[PASS] 6. Newton-Raphson verification');

%% 7. TRAPEZOIDAL INTEGRATION VERIFICATION

% Independently calculate annual maintenance rate

rate_check = C ./ x;

% Calculate exact continuous cumulative cost

cost_exact = C + rate_check*T;

% Calculate numerical errors

error_rate = abs(rate-rate_check);

error_INT = abs(annualized-cost_exact);

% Verify annual maintenance rate

assert(all(error_rate < 1e-8), ...
    'Maintenance rate verification failed');

% Verify cumulative maintenance cost

assert(all(error_INT < 1e-8), ...
    'Integration verification failed');

disp('Annual Maintenance Rate ($/year)');
disp(rate);

disp('Numerical Continuous Cost ($)');
disp(annualized);

disp('Exact Continuous Cost ($)');
disp(cost_exact);

disp('Integration Numerical Error');
disp(error_INT);

disp('[PASS] 7. Trapezoidal Integration verification');


%% 8. LIFECYCLE COST VERIFICATION

% Original proposal benchmark tests
% $93 is a benchmark, not the current labor rate.

assert(abs(3*93*4-1116) < 1e-6);

assert(abs(0.30*93-27.90) < 1e-6);

assert(1+floor(5/2.5) == 3);


% Independently count repair applications

applications_check = zeros(size(x));

for j = 1:numel(x)

    % Include initial repair at year zero

    repairTimes = 0:x(j):T+1e-8;

    applications_check(j) = numel(repairTimes);

end

% Verify number of applications

assert(isequal(applications,applications_check), ...
    'Repair application count failed');


% Independently calculate lifecycle costs

LCC_check = C .* applications_check;

assert(all(abs(LCC-LCC_check) < 1e-8), ...
    'Lifecycle cost verification failed');


% Independently calculate road-level costs

roadCost_check = zeros(numel(N),numel(C));

for i = 1:numel(N)

    for j = 1:numel(C)

        roadCost_check(i,j) = N(i)*LCC_check(j);

    end

end

assert(isequal(size(roadCost),size(roadCost_check)));

assert(all(all(abs(roadCost-roadCost_check) < 1e-8)), ...
    'Road cost verification failed');


% Verify lowest-cost repair method

[best_check,idx_check] = min(LCC_check);

assert(abs(best-best_check) < 1e-8);

assert(idx == idx_check);


% Calculate potential savings

savings = LCC(2)-LCC(1);

savingsPercent = savings/LCC(2)*100;

disp('Number of Repair Applications');
disp(applications);

disp('Five-Year Lifecycle Cost ($)');
disp(LCC);

disp('Road-Level Lifecycle Costs ($)');
disp(roadCost);

fprintf('Lowest-Cost Method: %s\n',names{idx});

fprintf('Modeled Savings: $%.2f\n',savings);

fprintf('Modeled Cost Reduction: %.2f%%\n', ...
    savingsPercent);

disp('[PASS] 8. Lifecycle cost verification');

%% 9. SENSITIVITY ANALYSIS VERIFICATION

% Create independent verification matrices

low_check = zeros(4,2);

high_check = zeros(4,2);


% TEST A: Material price

low_check(1,:) = ...
    (0.8*Cmat + Clabor + Cequip + Ctraffic) ...
    .* applications;

high_check(1,:) = ...
    (1.2*Cmat + Clabor + Cequip + Ctraffic) ...
    .* applications;


% TEST B: Labor rate

low_check(2,:) = ...
    (Cmat + 0.8*Clabor + Cequip + Ctraffic) ...
    .* applications;

high_check(2,:) = ...
    (Cmat + 1.2*Clabor + Cequip + Ctraffic) ...
    .* applications;


% TEST C: Active repair duration

low_check(3,:) = ...
    (Cmat + 0.8*(Clabor+Cequip+Ctraffic)) ...
    .* applications;

high_check(3,:) = ...
    (Cmat + 1.2*(Clabor+Cequip+Ctraffic)) ...
    .* applications;


% TEST D: Repair deterioration rate

life_slow = -log(Scrit)./(0.8*k);

life_fast = -log(Scrit)./(1.2*k);

applications_slow = ...
    1+floor(T./life_slow+1e-9);

applications_fast = ...
    1+floor(T./life_fast+1e-9);

low_check(4,:) = C .* applications_slow;

high_check(4,:) = C .* applications_fast;


% Calculate numerical errors

error_low = abs(low-low_check);

error_high = abs(high-high_check);


% Verify matrix dimensions

assert(isequal(size(low),[4,2]));

assert(isequal(size(high),[4,2]));


% Verify all 16 sensitivity calculations

assert(all(error_low(:) < 1e-8), ...
    'Low sensitivity verification failed');

assert(all(error_high(:) < 1e-8), ...
    'High sensitivity verification failed');


% Verify direction of cost changes

assert(all(all(low <= LCC+1e-8)));

assert(all(all(high >= LCC-1e-8)));


% Display verification results

disp('Sensitivity Analysis: Low Cost (-20%)');
disp(low);

disp('Sensitivity Analysis: High Cost (+20%)');
disp(high);

disp('Low Sensitivity Numerical Error');
disp(error_low);

disp('High Sensitivity Numerical Error');
disp(error_high);

disp('Slower Deterioration: Repair Life');
disp(life_slow);

disp('Faster Deterioration: Repair Life');
disp(life_fast);

disp('[PASS] 9. Sensitivity analysis verification');

%% 10. HISTORICAL PAVEMENT VERIFICATION

% TEST A: Historical road segment count

assert(sum(roadSegments) == 46);

assert(isequal(roadSegments,[20,26]));


% TEST B: Historical PCI calculations

assert(all(PCI2016 >= 0 & PCI2016 <= 100));

assert(all(PCI2023 >= 0 & PCI2023 <= 100));

years_check = 2023-2016;

PCILoss_check = PCI2016-PCI2023;

annualPCILoss_check = PCILoss_check/years_check;

assert(assessmentYears == years_check);

assert(all(abs(PCILoss-PCILoss_check) < 1e-8));

assert(all(abs(annualPCILoss-annualPCILoss_check) ...
    < 1e-8));

disp('[PASS] Historical PCI calculations');


% TEST C: Historical deterioration coefficients

k_history_check = [k_miramar;
                   k_miramesa];

assert(isequal(size(k_history),[2,3]));

assert(all(k_history(:) > 0));

assert(all(all(abs(k_history-k_history_check) ...
    < 1e-8)));

% Verify slow, typical and rapid ordering

assert(all(all(diff(k_history,1,2) > 0)));

disp('[PASS] Historical deterioration coefficients');


% TEST D: Historical condition threshold

S_history = exp(-k_history.*life_history);

error_history = abs(S_history-Scrit);

assert(all(life_history(:) > 0));

assert(all(error_history(:) < 1e-8));

disp('[PASS] Historical condition threshold');


% TEST E: Historical pavement condition curves

S_miramar_check = exp(-t(:)*k_miramar);

S_miramesa_check = exp(-t(:)*k_miramesa);

assert(isequal(size(S_miramar_check), ...
    [numel(t),3]));

assert(isequal(size(S_miramesa_check), ...
    [numel(t),3]));

% Verify initial normalized condition

assert(all(S_miramar_check(1,:) == 1));

assert(all(S_miramesa_check(1,:) == 1));

% Verify condition decreases over time

assert(all(all(diff(S_miramar_check) <= 0)));

assert(all(all(diff(S_miramesa_check) <= 0)));

% Verify condition remains between zero and one

assert(all(S_miramar_check(:) >= 0 & ...
           S_miramar_check(:) <= 1));

assert(all(S_miramesa_check(:) >= 0 & ...
           S_miramesa_check(:) <= 1));

disp('[PASS] Historical pavement condition curves');


% Display historical verification results

disp('Annual Historical PCI Loss');
disp(annualPCILoss);

disp('Historical Deterioration Coefficients');
disp(k_history);

disp('Historical Time to Condition Threshold');
disp(life_history);

disp('Historical Threshold Numerical Error');
disp(error_history);

disp('Miramar Road: Condition at Final Year');
disp(S_miramar_check(end,:));

disp('Mira Mesa Blvd: Condition at Final Year');
disp(S_miramesa_check(end,:));

disp('[PASS] 10. Historical pavement verification');


%% FINAL VERIFICATION SUMMARY

disp('========================================');
disp('ALL 10 VERIFICATION SECTIONS PASSED');
disp('========================================');