% SENSITIVITY: vary each input independently by +/-20 percent.
% Output is LCC per location; decay changes replacement interval.
%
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


%% HISTORICAL PAVEMENT DETERIORATION

% Historical PCI data: 2016-2023
% Row 1: Miramar Road
% Row 2: Mira Mesa Boulevard
% Columns: Slow, Typical, Rapid

k_history = [k_miramar;
    k_miramesa];

% Calculate time to reach 50% of starting condition.
% This measures modeled pavement deterioration,
% not individual pothole repair lifespan.

life_history = -log(Scrit) ./ k_history;
% METHOD:
% One-at-a-time sensitivity analysis.
% Each parameter is adjusted by -20% and +20%
% while all other parameters remain constant.
%
% PARAMETERS TESTED:
% 1. Material price
% 2. Labor rate
% 3. Active repair duration
% 4. Repair deterioration rate
%
% MODELING ASSUMPTIONS:
% The +/-20% range is an assumed testing range.
% Repair deterioration follows exponential decay.
% Repair occurs when condition reaches Scrit.
% Replacement costs remain constant over time.
% Time-dependent expenses change proportionally
% with active repair duration.
%
% OUTPUT:
% low  = Lifecycle cost with a 20% decrease.
% high = Lifecycle cost with a 20% increase.
%
% Each row represents a sensitivity parameter.
% Each column represents a repair method.

k_miramar = [0.01582921, ...
    0.06024432, ...
    0.13200171];

k_miramesa = [0.013836918, ...
    0.083725797, ...
    0.411732451];

k_history = [k_miramar; k_miramesa];

life_history = -log(Scrit)./k_history;