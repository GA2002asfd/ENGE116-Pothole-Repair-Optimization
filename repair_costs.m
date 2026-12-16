function [C,Cmat,Clabor,Cequip,Ctraffic] = repair_costs(Q,p,crew,r,active,equip,traffic)
Cmat = Q.*p;  % material cost
Clabor = crew .* r .* active % labor cost
Cequip = equip.*active; %equipment cost
Ctraffic = traffic.*active; %traffic control cost
C = Cmat+Clabor+Cequip+Ctraffic; %total initial repair cost
end
