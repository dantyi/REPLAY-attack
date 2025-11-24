ruta = "C:\Users\Estudiante 2\Downloads\PlutoSDR-20251120_145229-433_978MHz-2_1MSps-2_1MHz.wav";
% Leer WAV
[wavData, Fs] = audioread(ruta);
% Verificar canales
if size(wavData,2) ~= 2
    error('El archivo WAV debe tener canales I (izq) y Q (der).');
end
% Reconstruir IQ
iq = wavData(:,1) + 1i*wavData(:,2);
% Normalizar amplitud
iq = iq * 0.8;
% Configurar transmisor
tx = sdrtx('Pluto', ...
    'CenterFrequency', 433.978e6, ...
    'BasebandSampleRate', Fs, ...
    'Gain', -10);
pause(0.2);
disp('>>> TRANSMITIENDO EN BUCLE (Ctrl+C para detener)');
%% Parámetros de transmisión
blockSize = 250000;   % 250k muestras por bloque (seguro)
numSamples = length(iq);
numBlocks  = ceil(numSamples / blockSize);
%% Bucle infinito de transmisión
while true
    for k = 1:numBlocks
        ini = (k-1)*blockSize + 1;
        fin = min(k*blockSize, numSamples);
        bloque = iq(ini:fin);
        % Si el último bloque es corto → rellena con ceros
        if length(bloque) < blockSize
            bloque(end+1:blockSize) = 0;
        end
        tx(bloque);
    end
end