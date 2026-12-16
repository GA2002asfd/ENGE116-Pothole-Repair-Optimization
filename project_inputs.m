% ENGE 116 | Gabriel Armado | 
% Original proposal: November 19, 2026. Revised two-method scope pending approval.
% REFERENCES (budget and FHWA links carried forward; verify before submission):
% City Pavement Management Plan (Jan 2024), Appendix B:
% https://www.sandiego.gov/sites/default/files/2024-01/pavement-management-plan-report.pdf
% City adopted budgets: https://www.sandiego.gov/finance/annual
% FY2027 budget: https://www.sandiego.gov/sites/default/files/2026-08/fy27ab_full.pdf
% FHWA pothole repair manual: https://rosap.ntl.bts.gov/view/dot/14190
% City Open Data: https://data.sandiego.gov/
% https://www.sandiego.gov/sites/default/files/2024-04/24-11-2024-high-risk-re-review-performance-audit-of-the-citys-pothole-repair-operations.pdf
% Purpose:
% Establish the engineering and financial parameters
% used to compare two pothole repair methods


% declared in strings
names = {'Pothole patcher','Cut-and-patch'};
roads = {'Miramar Road','Mira Mesa Blvd'}; 

% Column 1 = Pothole Patcher
% Column 2 = Cut-and-patch

T     = 5;       % Study duration (years)
Scrit = 0.50;    % % Assumed normalized repair condition threshold (PCI)
h     = 0.01;    % Numerical time step (years)


t = (0:h:T);     % timeline


N = [100, 100];  % Number of repair locations per road (Placeholder)

% ALL remaining inputs below are illustrative, not measured City values.
numberOfEmployees = 68; % Employees
annualWorkingHours = 2080; %full time hours no OT
annualPersonnelCost = 8374273; %(Dollars per year)

r = annualPersonnelCost / (numberOfEmployees * annualWorkingHours); % rate of salary

% Combined equipment/traffic hourly assumptions split for proposal accounting.

% [patcher, cut-and-patch]; these are the specific parameters for 
crew = [2, 4]; % per worker
mat_quant = [0.05, 0.05]; % Tons/patch
mat_price = [150, 100]; %Dollars/ton

Q = mat_quant; % variable name for mat_quant
p = mat_price; % variable name for mat_price


%% 5. REPAIR TIME PARAMETERS

%               Patcher    Cut-and-patch
% All initial time values are in minutes.

prepMinutes   = [5, 15]; % estimated
repairMinutes = [10, 30]; % to be done
cureMinutes   = [0, 10]; % to be harden

% Convert minutes into hours

prep   = prepMinutes / 60; 
repair = repairMinutes / 60;
cure   = cureMinutes / 60;

% Total active working time (hours)

active = prep + repair; 

% Total road closure time (hours)

closure = active + cure;

%% 6. EQUIPMENT AND TRAFFIC CONTROL COSTS

%                Patcher    Cut-and-patch

equip         = [ 120, 60]; % Dollars/hour
traffic       = [  30, 20]; % Dollars/hour


%% 7. PAVEMENT PATCH DETERIORATION

% Assumed service life of each repair (years)

L = [2, 3];

% Calculate the deterioration constant
% using the assumed exponential decay model.

k = -log(Scrit) ./ L; 

%% 8. parameters / Historical Pavement Research

% Source: City of San Diego
% Pavement Condition Assessments (2016 and 2023)
% https://data.sandiego.gov/datasets/pavement-condition-assessment/
%
% Historical Comparison worksheet
% 46 verified road segments
%
%                 Miramar Rd    Mira Mesa Blvd

roadSegments =    [20,           26];

PCI2016 =         [86.4225,      89.22192308];

PCI2023 =         [58.173,       53.415];

assessmentYears = 2023 - 2016;

% Calculate total pavement condition loss

PCILoss = PCI2016 - PCI2023;

% Calculate average annual PCI loss

annualPCILoss = PCILoss / assessmentYears;

%% 9. HISTORICAL DETERIORATION COEFFICIENTS

% Source: Historical Comparison worksheet
% Excel cells N24:O26
%
% Units: 1/year
%
%             Slow         Typical       Rapid

k_miramar =  [0.01582921,  0.06024432,   0.13200171];

k_miramesa = [0.013836918, 0.083725797,  0.411732451];

% Historical pavement deterioration coefficients
% are used for sensitivity analysis.
%
% These are not measured pothole repair
% deterioration coefficients.
