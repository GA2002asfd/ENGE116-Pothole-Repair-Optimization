%% FIGURE 1: REPAIR COST COMPARISON

figure;

b = bar([C' LCC']);

set(gca,'XTickLabel',names);

ylabel('Cost ($)');

legend('Initial Cost','Five-Year Cost', ...
    'Location','northwest');

title('Illustrative Repair Cost Comparison');

% Display dollar values above each bar

for j = 1:length(b)

    text(b(j).XEndPoints,b(j).YEndPoints, ...
        compose('$%.2f',b(j).YData), ...
        'HorizontalAlignment','center', ...
        'VerticalAlignment','bottom');

end

ylim([0 max(LCC)*1.20]);

grid on;
%% FIGURE 2: REPAIR CONDITION OVER TIME

figure;

plot(t,S,t,SI,'--');

hold on;

yline(Scrit,':');

xlabel('Time (Years)');

ylabel('Normalized Repair Condition');

title('Pothole Repair Condition Over Time');

legend('Patcher Explicit', ...
    'Cut-and-patch Explicit', ...
    'Patcher Implicit', ...
    'Cut-and-patch Implicit', ...
    'Replacement Threshold', ...
    'Location','best');

xlim([0 T]);

ylim([0 1]);

grid on;
%% FIGURE 3: ROAD CLOSURE DURATION

figure;

b = bar(closure*60);

set(gca,'XTickLabel',names);

ylabel('Closure Duration (Minutes)');

title('Assumed Road Closure Duration');

% Display closure duration above each bar

text(b.XEndPoints,b.YEndPoints, ...
    compose('%.0f min',b.YData), ...
    'HorizontalAlignment','center', ...
    'VerticalAlignment','bottom');

ylim([0 max(closure*60)*1.20]);

grid on;
%% FIGURE 4: ROAD LIFECYCLE COSTS

figure;

b = bar(roadCost);

set(gca,'XTickLabel',roads);

ylabel('Five-Year Lifecycle Cost ($)');

legend(names,'Location','northwest');

title('Illustrative Road Maintenance Costs');

% Display total cost above each bar

for j = 1:length(b)

    text(b(j).XEndPoints,b(j).YEndPoints, ...
        compose('$%.2f',b(j).YData), ...
        'HorizontalAlignment','center', ...
        'VerticalAlignment','bottom', ...
        'FontSize',9);

end

ylim([0 max(roadCost(:))*1.20]);

grid on;
%% FIGURE 5: SENSITIVITY ANALYSIS

figure('WindowStyle','docked');

barh([low(:,1)-LCC(1), ...
    high(:,1)-LCC(1), ...
    low(:,2)-LCC(2), ...
    high(:,2)-LCC(2)]);

set(gca,'YTickLabel', ...
    {'Material Price', ...
    'Hourly Labor Rate', ...
    'Active Repair Duration', ...
    'Repair Deterioration Rate'});

xlabel('Change in Five-Year Lifecycle Cost ($)');

legend('Patcher -20%', ...
    'Patcher +20%', ...
    'Cut-and-patch -20%', ...
    'Cut-and-patch +20%', ...
    'Location','best');

title('Sensitivity of Lifecycle Costs to Assumed Inputs');


grid on;

datacursormode(figure(1),'on');
datacursormode(figure(3),'on');
datacursormode(figure(4),'on');

%% FIGURE 6: POTHOLE REPAIR DETERIORATION RATE

figure;

% Calculate exact analytical deterioration rate

dS_exact = -exp(-t(2:end-1)'*k).*k;

% Plot numerical deterioration rates

plot(t(2:end-1),dS,'LineWidth',1.5);

hold on;

% Plot exact analytical deterioration rates

plot(t(2:end-1),dS_exact,'--','LineWidth',1.5);

xlabel('Time (Years)');

ylabel('Deterioration Rate (1/year)');

title('Pothole Repair Deterioration Rate');

legend('Patcher - CFD', ...
    'Cut-and-patch - CFD', ...
    'Patcher - Exact', ...
    'Cut-and-patch - Exact', ...
    'Location','best');

xlim([0 T]);

ylim([-0.4 0]);

grid on;

%% FIGURE 7: HISTORICAL PAVEMENT CONDITION

figure;
datacursormode(figure(7),'on');

% Compare historical pavement condition
% Column 1 = 2016
% Column 2 = 2023

b = bar([PCI2016' PCI2023']);

set(gca,'XTickLabel',roads);

xlabel('Study Roads');

ylabel('Pavement Condition Index (PCI)');

title('Historical Pavement Condition: 2016 vs. 2023');

legend('2016','2023','Location','best');

% Display actual PCI values above each bar

for j = 1:length(b)

    text(b(j).XEndPoints,b(j).YEndPoints, ...
        compose('%.2f',b(j).YData), ...
        'HorizontalAlignment','center', ...
        'VerticalAlignment','bottom');

end

ylim([0 100]);

grid on;

%% FIGURE 8: HISTORICAL PAVEMENT DETERIORATION

figure;

% Calculate modeled pavement condition
% using historical deterioration coefficients.

S_miramar = exp(-t(:)*k_miramar);

S_miramesa = exp(-t(:)*k_miramesa);

% GRAPH A: MIRAMAR ROAD

subplot(1,2,1);

plot(t,S_miramar,'LineWidth',1.5);

hold on;

yline(Scrit,'r--','LineWidth',1.5);

xlabel('Time (Years)');

ylabel('Normalized Pavement Condition');

title('Miramar Road');

legend('Slow','Typical','Rapid', ...
    '50% Threshold','Location','best');

xlim([0 T]);

ylim([0 1]);

grid on;

% GRAPH B: MIRA MESA BOULEVARD

subplot(1,2,2);

plot(t,S_miramesa,'LineWidth',1.5);

hold on;

yline(Scrit,'r--','LineWidth',1.5);

xlabel('Time (Years)');

ylabel('Normalized Pavement Condition');

title('Mira Mesa Boulevard');

legend('Slow','Typical','Rapid', ...
    '50% Threshold','Location','best');

xlim([0 T]);

ylim([0 1]);

grid on;

sgtitle('Historical Pavement Deterioration Scenarios');
% VALIDATION PENDING: compare independent field observations and published
% repair life, costs and duration. No claim of measured local durability.
% Remaining deliverable: actual road request/PCI figure after data cleaning.
