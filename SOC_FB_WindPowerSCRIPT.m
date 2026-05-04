%% Script para iniciar el modelo de Simulink de SOC_FB_WindPower
% Autores: Brian Loza, Luis I. Minchala
%          Universidad de Cuenca, Ecuador, 2026

clear; clc;
%% =========================================================
%  1. Cargar datos de potencia del modelo de aerogenerador para el cálculo
%  de los parámetros de controlador SOC-FB
%% =========================================================
% load("Datos_FLC.mat")
% Pt = P_FLC*2.4e3;
% time = time_FLC;

% load("Datos_OPPTE.mat")
% Pt = P_OPPTE*2.4e3;
% time = time_OPPTE;

% load("Datos_TLIC_BESS_240kW.mat");
% Pt = P_activa_TLIC_240kW*2.4e3;
% time = time_TLIC_240kW;

E = 0.230e6;                                   % Capacidad de baterías [Wh]
C_B = 0.230e6;                                 % Capacidad de baterías [W]
C_WF  = 2.4e6;                                 % Capacidad de granja eólica [W]

T = round((E*3600/C_WF)) - 1;                  % Constante de tiempo [s]
M = 0.1;                                       % Margen de offset (0 < M <= 0.5)
alpha = (E*3600)*(1 - 2*M)/(T*C_WF);           % Coeficiente de mitigación
ts = 1;                                        % Tiempo de muestreo [s]
time = 0 : ts : ts*(length(Pt)-1);             % Vector para lectura de datos de potencia (lookTable)
N = time(end);                                 % Tiempo de simulación [min]
A = 1/T;                                       % Ganancia de retroalimentación [1/s]
B = alpha*T;                                   % Ganancia de salida objetivo [s]