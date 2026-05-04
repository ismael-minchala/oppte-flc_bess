% Dimensionamiento analitico de BESS basado en primeros principios
% segun el metodo de Probst (2024):
%   Probst, O. "Sizing of energy storage systems from first principles,"
%   preprint submitted to Electric Power Systems Research, June 2024.
%
% Se calculan:
%   Pp     - Potencia nominal minima del BESS  [kW]
%   Ep1    - Capacidad de energia minima [kWh]        
%   tau    - Duracion de almacenamiento efectiva [min]
%
% Caso de estudio: Parque eolico de 2400 kW con BESS bajo control
%   OPPTE y TLIC con BESS (240 kW) y OPPTE-FLC/BESS (120 kW).
%
% Autores: Brian Loza, Luis I. Minchala
%          Universidad de Cuenca, Ecuador, 2026

clear; clc;

%% =========================================================
%  1. PARAMETROS DEL SISTEMA
%% =========================================================
C_WF     = 2400;       % [kW]  Potencia nominal del parque eolico
p        = 0.99;       % [-]   Nivel de confianza (99%)
eta      = 0.85;       % [-]   Eficiencia round-trip del BESS
Dt       = 1/60;       % [h]   Paso de tiempo (1 minuto)

% Escala de potencia caracteristica de las fluctuaciones eolicas.
% Para un parque eolico operando en intervalos de 1 min, beta_inv es
% aproximadamente 5% de la potencia nominal (Probst 2024).
beta_inv = 0.05 * C_WF;   % [kW]   Escala caracteristica (5% de C_WF)
beta     = 1 / beta_inv;  % [kW^-1]

fprintf('=== PARAMETROS DEL SISTEMA ===\n');
fprintf('Parque eolico C_WF   : %g kW\n', C_WF);
fprintf('Escala beta^-1       : %g kW (%.0f%% de C_WF)\n', beta_inv, beta_inv/C_WF*100);
fprintf('Nivel de confianza p : %.2f\n', p);
fprintf('Paso de tiempo Dt    : %.4f h (1 min)\n\n', Dt);

%% =========================================================
%  2. FUNCIONES DE DIMENSIONAMIENTO (Probst 2024)
%% =========================================================

% Potencia nominal del BESS [kW] - Ecuacion (9) del articulo
% P_p = -a - (ln2 + ln(1-p)) / beta
calcPp = @(a) -a - (log(2) + log(1 - p)) / beta;

% Limite de rampa efectivo dado un objetivo de potencia [kW] - despejando Ec.(9)
% a_eff = -Pp_target - (ln2 + ln(1-p)) / beta
calcA  = @(Pp_target) -Pp_target - (log(2) + log(1 - p)) / beta;

% Capacidad de energia minima [kWh] - Ecuacion (10) del articulo
% E_p^(1) = (Dt/beta) / (1 - exp(-beta*a)/2) * ln(1/(1-p))
% calcEp = @(a) (Dt / beta) / (1 - exp(-beta * a) / 2) * log(1 / (1 - p));
calcEp = @(a) (1 / beta) * (1 / (1 - 0.5*exp(-beta * a))) * log(1 / (1 - p));

%% =========================================================
%  3. CASO 1: OPPTE/BESS - Potencia nominal 240 kW
%% =========================================================
a1   = 0.10 * C_WF;       % Limite de rampa: 10% de C_WF (Jiang 2024)
Pp1  = calcPp(a1);
Ep1  = calcEp(a1);
tau1 = Ep1 / Pp1 * 60;    % Duracion de almacenamiento [min]

fprintf('=== CASO 1: OPPTE/BESS ===\n');
fprintf('Limite de rampa a            : %.1f kW (%.0f%% C_WF)\n', a1, a1/C_WF*100);
fprintf('Potencia nominal BESS (Pp)   : %.1f kW\n', Pp1);
fprintf('Capacidad de energia (Ep1)   : %.2f kWh\n', Ep1);
fprintf('Duracion de almacenamiento   : %.2f min\n\n', tau1);

%% =========================================================
%  4. CASO 2: OPPTE-FLC/BESS - Potencia nominal 120 kW
%     Con OPPTE-FLC, la mayor contribucion inercial de la turbina
%     reduce la demanda efectiva sobre el BESS, equivalente a un
%     incremento del limite de rampa efectivo.
%% =========================================================
Pp_flc  = 120;             % Potencia BESS objetivo [kW]
a2      = calcA(Pp_flc);  % Limite de rampa efectivo [kW]
Ep2     = calcEp(a2);
tau2    = Ep2 / Pp_flc * 60;

fprintf('=== CASO 2: OPPTE-FLC/BESS ===\n');
fprintf('Potencia BESS objetivo (Pp)  : %.1f kW\n', Pp_flc);
fprintf('Limite de rampa efectivo a   : %.1f kW (%.0f%% C_WF)\n', a2, a2/C_WF*100);
fprintf('Capacidad de energia (Ep1)   : %.2f kWh\n', Ep2);
fprintf('Duracion de almacenamiento   : %.2f min\n\n', tau2);

%% =========================================================
%  5. RESUMEN COMPARATIVO
%% =========================================================
fprintf('=== RESUMEN COMPARATIVO ===\n');
fprintf('%-30s %12s %12s\n', 'Parametro', 'OPPTE/BESS', 'OPPTE-FLC/BESS');
fprintf('%-30s %12s %12s\n', repmat('-',1,30), repmat('-',1,12), repmat('-',1,12));
fprintf('%-30s %12.1f %12.1f\n', 'Pot. nominal BESS [kW]', Pp1, Pp_flc);
fprintf('%-30s %12.2f %12.2f\n', 'Cap. energia [kWh]', Ep1, Ep2);
fprintf('%-30s %12.2f %12.2f\n', 'Duracion almac. [min]', tau1, tau2);
fprintf('%-30s %12.1f %12.1f\n', 'Limite de rampa [kW]', a1, a2);
fprintf('%-30s %12.1f%%  %12.1f%%\n', 'Limite de rampa [%% C_WF]', a1/C_WF*100, a2/C_WF*100);
fprintf('\nReduccion potencia BESS: %.1f%%\n', (1 - Pp_flc/Pp1)*100);

%% =========================================================
%  6. ESTIMACION DE beta A PARTIR DE DATOS (si se dispone de ellos)
%% =========================================================
% Si se cuenta con una serie temporal de potencia eolica P_wind [kW],
% el parametro beta puede estimarse usando la distribucion de Laplace:
%
  % dP = diff(P_OPPTE);          % Cambios de potencia entre pasos de tiempo
  % beta_est = sqrt(2) / std(dP);   % MLE para distribucion Laplace
  % beta_inv_est = 1 / beta_est;
% Verificar que dP siga aproximadamente una distribucion de Laplace:
  % histfit(dP, 50, 'laplace');
  % histfitlaplace(dP);
  % legend('Distribution of the signal', 'PDF of the Laplace distribution')
%
% Nota: el metodo asume que los cambios consecutivos son no correlacionados,
% condicion generalmente valida para intervalos de 1 min (Probst 2024).

%% =========================================================
%  7. FIGURA: Potencia nominal vs limite de rampa
%% =========================================================
a_range  = linspace(0.01*C_WF, 0.20*C_WF, 200);
Pp_range = arrayfun(calcPp, a_range);
Ep_range = arrayfun(calcEp, a_range);

figure('Name','Dimensionamiento BESS - Probst 2024','NumberTitle','off');

subplot(2,1,1);
plot(a_range/C_WF*100, Pp_range, 'b-', 'LineWidth', 2); hold on;
plot(a1/C_WF*100, Pp1, 'rs', 'MarkerSize', 10, 'MarkerFaceColor','r', ...
     'DisplayName', sprintf('OPPTE/BESS (%.0f kW)', Pp1));
plot(a2/C_WF*100, Pp_flc, 'g^', 'MarkerSize', 10, 'MarkerFaceColor','g', ...
     'DisplayName', sprintf('OPPTE-FLC/BESS (%.0f kW)', Pp_flc));
xlabel('Limite de rampa a  [% de C_{WF}]');
ylabel('Potencia nominal P_p  [kW]');
title(sprintf('Potencia nominal del BESS (p = %.2f)', p));
legend('Curva analitica','OPPTE/BESS','OPPTE-FLC/BESS','Location','northeast');
grid on; ylim([0, max(Pp_range)*1.1]);

subplot(2,1,2);
Ep_range_kWh = arrayfun(calcEp, a_range);
plot(a_range/C_WF*100, Ep_range_kWh, 'r-', 'LineWidth', 2); hold on;
plot(a1/C_WF*100, Ep1, 'rs', 'MarkerSize', 10, 'MarkerFaceColor','r', ...
     'DisplayName', sprintf('OPPTE/BESS (%.1f kWh)', Ep1));
plot(a2/C_WF*100, Ep2, 'g^', 'MarkerSize', 10, 'MarkerFaceColor','g', ...
     'DisplayName', sprintf('OPPTE-FLC/BESS (%.1f kWh)', Ep2));
xlabel('Limite de rampa a  [% de C_{WF}]');
ylabel('Capacidad de energia E_p^{(1)}  [kWh]');
title('Capacidad de energia minima del BESS');
legend('Curva analitica','OPPTE/BESS','OPPTE-FLC/BESS','Location','northeast');
grid on; ylim([0, max(Ep_range_kWh)*1.1]);

sgtitle(sprintf('Dimensionamiento analitico del BESS — C_{WF} = %g kW, \\beta^{-1} = %g kW', C_WF, beta_inv));
