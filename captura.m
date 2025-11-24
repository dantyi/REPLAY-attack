archivoWav   = 'captura_iq.wav';   % nombre del .wav de salida
Fc           = 433e6;              % frecuencia central de recepción
Fs           = 2e6;                % sample rate (debe coincidir con el Pluto)
gananciaRX   = 30;                 % ganancia RX (ajusta según tu entorno)
blockSize    = 1e6;                % tamaño de bloque (SamplesPerFrame)
tiempoCaptura = 5;                 % segundos totales de captura

%% CONFIGURAR PLUTO SDR COMO RECEPTOR
rx = sdrrx('Pluto');
rx.CenterFrequency    = Fc;
rx.BasebandSampleRate = Fs;
rx.SamplesPerFrame    = blockSize;
rx.OutputDataType     = 'single';
rx.GainSource         = 'Manual';      % o 'AGC Fast Attack'
rx.Gain               = gananciaRX;    % solo si GainSource = 'Manual'

pause(0.5); % pequeño tiempo para que el hardware quede listo

%% CAPTURAR IQ EN BLOQUES
numSamplesTotal = round(Fs * tiempoCaptura);
numBlocks       = ceil(numSamplesTotal / blockSize);

iq = complex(zeros(numBlocks*blockSize,1,'single')); % preasignar

disp('Recibiendo IQ desde el Pluto...');

idx = 1;
for k = 1:numBlocks
    [muestras, valido, ~] = rx();
    if ~valido
        warning('Bloque %d no válido, se omite.', k);
        continue;
    end

    n = length(muestras);
    iq(idx:idx+n-1) = muestras;
    idx = idx + n;

    if idx > numSamplesTotal
        break;
    end
end

% recortar exactamente al número de muestras deseado
iq = iq(1:numSamplesTotal);

%% NORMALIZAR Y PREPARAR PARA WAV
% normalizar a [-1,1] para no saturar
maxVal = max(abs(iq));
if maxVal > 0
    iq = iq / maxVal;
end

% crear señal estéreo: I en canal izquierdo, Q en canal derecho
iqStereo = [real(iq), imag(iq)];

%% GUARDAR EN ARCHIVO WAV
% Se guarda a Fs = 2 MHz; es IQ crudo, no audio demodulado
audiowrite(archivoWav, iqStereo, Fs, 'BitsPerSample', 16);

disp(['Captura finalizada. Archivo guardado como: ', archivoWav]);