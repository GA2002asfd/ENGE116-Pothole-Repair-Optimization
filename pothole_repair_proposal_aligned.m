% ENGE 116 | Gabriel Armado | Original Prototype
% Original proposal: November 19, 2026. Revised two-method scope pending approval.
% REFERENCES (budget and FHWA links carried forward; verify before submission):
% City Pavement Management Plan (Jan 2024), Appendix B:
% https://www.sandiego.gov/sites/default/files/2024-01/pavement-management-plan-report.pdf
% City adopted budgets: https://www.sandiego.gov/finance/annual
% FY2027 budget: https://www.sandiego.gov/sites/default/files/2026-08/fy27ab_full.pdf
% FHWA pothole repair manual: https://rosap.ntl.bts.gov/view/dot/14190
% City Open Data: https://data.sandiego.gov/
% Local inputs: get_it_done_pothole_requests_datasd and sd_paving_segs_datasd.
% Future data task: join iamfloc, filter rd20full, summarize requests and PCI.
% Request counts are not verified unique potholes or completed repairs.
%
%
% This file is retained for development history.
%
% It represents the original standalone MATLAB
% implementation before modular development,
% historical pavement analysis, expanded
% verification, and improved visualization.
%
clear; 
clc; 
close all;

names = {'Pothole patcher','Cut-and-patch'};
roads = {'Miramar Road','Mira Mesa Blvd'};
T = 5; Scrit = 0.5; % assumed threshold; proposal also gives 0.30 as example
% Budget-derived estimate, not actual wage; verify budget figures.
r = 8374273/(68*2080);
% ALL remaining inputs below are illustrative, not measured City values.
crew = [2 4]; Q = [.05 .05]; p = [150 100]; % tons, dollars/ton
prep = [5 15]/60; repair = [10 30]/60; cure = [0 10]/60;
active = prep+repair; closure = active+cure; % hours; cure excluded from paid active time
% Combined equipment/traffic hourly assumptions split for proposal accounting.
equip = [120 60]; traffic = [30 20];
Cmat = Q.*p; Clabor = crew.*r.*active;
Cequip = equip.*active; Ctraffic = traffic.*active;
C = Cmat+Clabor+Cequip+Ctraffic;
L = [2 3]; k = -log(Scrit)./L; % calibrated to assumed replacement intervals
h = .01; t = (0:h:T)'; S = ones(numel(t),2); SI = S;
% TECHNIQUE 1: Explicit Euler
for j=1:numel(t)-1
    S(j+1,:) = S(j,:).*(1-h*k);
end
% TECHNIQUE 2: Implicit Euler
for j=1:numel(t)-1
    SI(j+1,:) = SI(j,:)./(1+h*k);
end
% TECHNIQUE 3: Centered difference numerical differentiation
dS = (S(3:end,:)-S(1:end-2,:))/(2*h);
% TECHNIQUE 4: Newton-Raphson threshold crossing
x = [1 1];
for j=1:10
    f = exp(-k.*x)-Scrit; df = -k.*exp(-k.*x);
    x = x-f./df;
end
% TECHNIQUE 5: Trapezoidal integration of annualized repeat cost
rate = C./x;
annualized = C+trapz(t,ones(numel(t),1)*rate,1);
% Proposal lifecycle equation: include repair exactly at year 5.
applications = 1+floor(T./x+1e-9);
LCC = C.*applications;
[best,idx] = min(LCC);
N = [100;100]; % placeholder repair locations, NOT observed counts
roadCost = N*LCC;
disp(table(names',Cmat',Clabor',Cequip',Ctraffic',C',closure',x',applications',LCC',annualized','VariableNames',{'Method','Material','Labor','Equipment','Traffic','InitialCost','ClosureHours','LifeYears','Applications','LCC','Annualized'}));
fprintf('Estimated personnel cost: $%.2f/hr\n',r);
fprintf('Lowest illustrative LCC: %s ($%.2f)\n',names{idx},best);
% VERIFICATION: original proposal hand checks (93 is benchmark test only).
assert(abs(3*93*4-1116)<1e-6);
assert(abs(.30*93-27.90)<1e-6);
assert(1+floor(5/2.5)==3);
assert(max(abs(exp(-k.*x)-Scrit))<1e-6);
assert(max(abs(annualized-(C+T*rate)))<1e-6);
exact = exp(-t*k);
fprintf('Euler max errors: explicit %.6f, implicit %.6f\n',max(abs(S(:)-exact(:))),max(abs(SI(:)-exact(:))));
% Step-size convergence at year five
steps = [.1 .05 .01]; errors = zeros(3,2);
for j=1:3
    dt=steps(j); numerical=(1-dt*k).^round(T/dt);
    errors(j,:)=abs(numerical-exp(-T*k));
end
disp(table(steps',errors(:,1),errors(:,2),'VariableNames',{'Step','PatcherError','CutPatchError'}));
% SENSITIVITY: vary each input independently by +/-20 percent.
% Output is LCC per location; decay changes replacement interval.
labels={'Material price','Labor rate','Active duration','Decay rate'};
low=zeros(4,2); high=low;
for j=1:4
    for factor=[.8 1.2]
        cs=C; ks=k;
        switch j
            case 1, cs=C+(factor-1)*Cmat;
            case 2, cs=C+(factor-1)*Clabor;
            case 3, cs=C+(factor-1)*(Clabor+Cequip+Ctraffic);
            case 4, ks=k*factor;
        end
        life=-log(Scrit)./ks;
        result=cs.*(1+floor(T./life+1e-9));
        if factor<1, low(j,:)=result; else, high(j,:)=result; end
    end
end
figure; bar([C' LCC']); set(gca,'XTickLabel',names); ylabel('Cost ($)'); legend('Initial','Five-year'); title('Illustrative cost comparison'); grid on;
figure; plot(t,S,t,SI,'--'); hold on; yline(Scrit,':'); xlabel('Years'); ylabel('Normalized condition'); legend('Patcher explicit','Cut-patch explicit','Patcher implicit','Cut-patch implicit','Threshold'); grid on;
figure; bar(closure*60); set(gca,'XTickLabel',names); ylabel('Closure minutes'); title('Assumed closure duration'); grid on;
figure; bar(roadCost); set(gca,'XTickLabel',roads); ylabel('Five-year cost ($)'); legend(names); title('Placeholder road scenarios'); grid on;
figure; barh([low(:,1)-LCC(1),high(:,1)-LCC(1),low(:,2)-LCC(2),high(:,2)-LCC(2)]); set(gca,'YTickLabel',labels); xlabel('Change in LCC ($)'); legend('Patcher -20%','Patcher +20%','Cut-patch -20%','Cut-patch +20%'); title('Sensitivity to assumed inputs'); grid on;
% VALIDATION PENDING: compare independent field observations and published
% repair life, costs and duration. No claim of measured local durability.
% Remaining deliverable: actual road request/PCI figure after data cleaning.
