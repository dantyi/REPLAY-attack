%% ========================================================================
%  LECTURA Y ANÁLISIS DE SEÑAL IQ DESDE ARCHIVO WAV
%  Archivo: captura_iq.wav
%  Canal 1 -> I, Canal 2 -> Q
% ========================================================================

clear; clc; close all;

%% 1. Leer archivo WAV
archivo = 'C:\Users\danis\Desktop\PlutoSDR-20251120_145229-433_978MHz-2_1MSps-2_1MHz.wav';

[stereoSignal, Fs] = audioread(archivo);   % stereoSignal: [N x 2]
I = stereoSignal(:,1);                     % Componente en fase
Q = stereoSignal(:,2);                     % Componente en cuadratura

iq = I + 1j*Q;                             % Señal compleja IQ
N  = length(iq);
t  = (0:N-1)'/Fs;                          % Eje de tiempo en segundos

disp(['Archivo cargado: ', archivo]);
disp(['Muestras totales: ', num2str(N)]);
disp(['Frecuencia de muestreo: ', num2str(Fs), ' Hz']);

%% 2. Visualizar una ventana de la señal en el dominio del tiempo
% (Por ejemplo, los primeros 50 ms para ver los pulsos)

ventana_tiempo = 0.05;             % 50 ms
num_muestras_ventana = round(ventana_tiempo * Fs);

figure;
subplot(3,1,1);
plot(t(1:num_muestras_ventana), I(1:num_muestras_ventana));
grid on;
xlabel('Tiempo [s]');
ylabel('I');
title('Componente I (primeros 50 ms)');

subplot(3,1,2);
plot(t(1:num_muestras_ventana), Q(1:num_muestras_ventana));
grid on;
xlabel('Tiempo [s]');
ylabel('Q');
title('Componente Q (primeros 50 ms)');

subplot(3,1,3);
plot(t(1:num_muestras_ventana), abs(iq(1:num_muestras_ventana)));
grid on;
xlabel('Tiempo [s]');
ylabel('|IQ|');
title('Magnitud de la señal (primeros 50 ms)');

%% 3. Espectrograma para ver la ocupación espectral
% Útil para confirmar la presencia de la portadora y la actividad del control

figure;
window   = 4096;
noverlap = 2048;
nfft     = 4096;

spectrogram(iq, window, noverlap, nfft, Fs, 'centered', 'yaxis');
title('Espectrograma de la señal IQ');
xlabel('Tiempo');
ylabel('Frecuencia [Hz]');
colorbar;

%% 4. Envolvente para analizar pulsos (ataque de replay)
% Calculamos la envolvente y aplicamos un suavizado para resaltar los pulsos

env_raw  = abs(iq);                     % Envolvente cruda
N_smooth = round(0.0005 * Fs);         % ventana de suavizado ~0.5 ms (ajústala)
env_smooth = movmean(env_raw, N_smooth);

figure;
plot(t(1:num_muestras_ventana), env_smooth(1:num_muestras_ventana));
grid on;
xlabel('Tiempo [s]');
ylabel('Amplitud');
title('Envolvente suavizada (primeros 50 ms)');

%% 5. Umbral simple para ver dónde hay pulsos (detección básica)
umbral = 0.3 * max(env_smooth);        % 30% del máximo (ajústalo según la señal)
pulsos = env_smooth > umbral;

figure;
plot(t(1:num_muestras_ventana), env_smooth(1:num_muestras_ventana)); hold on;
plot(t(1:num_muestras_ventana), umbral*ones(num_muestras_ventana,1), '--r');
stairs(t(1:num_muestras_ventana), double(pulsos(1:num_muestras_ventana)) * max(env_smooth), 'g');
grid on;
xlabel('Tiempo [s]');
ylabel('Amplitud / Detección');
title('Detección de pulsos mediante umbral (primeros 50 ms)');
legend('Envolvente', 'Umbral', 'Pulsos detectados');
