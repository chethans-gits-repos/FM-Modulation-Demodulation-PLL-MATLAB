%% =======================================================================
% Project : FM Modulation and Demodulation using PLL in MATLAB
% Name    : Chetan Kumar Kenche
% College : IIT Guwahati
% Date    : 29 November 2026
% File    : test.m
% Purpose : Run FM/PLL simulation, plot signals and evaluate demodulation error.
% ========================================================================


% Main entry point. Keep fmod.m and spll.m in the same MATLAB folder.
% Run this script to generate five figures and print the error metrics.
% The butter function in spll.m requires Signal Processing Toolbox.
clear all;

% SIMULATION PARAMETERS: 5000 samples at 40 kHz (25 us sample period).
% The time vector runs from zero through (N-1)*Ts.
N  = 5000;                                       % total # of samples     
Fs = 40000;                                      % sampling rate          
Ts = 1/Fs;                                       % sampling interval      
fc = 10000;                                      % carrier frequency      
t = [0:Ts:(N*Ts)- Ts];                           % time index for samples 

% Initialize the variables.                                               
% PLL PARAMETERS: phase detector gain, loop filter gains, free-running
% oscillator frequency, oscillator sensitivity and output amplitude.
PD_GAIN  = 2.0;                                  % Phase detector gain    
LF_GAIN0 = 1.0;                                  % LPF gain               
LF_GAIN1 = 1.0;                                  % second loop filter gain (unity in this simulation)
VCO_FC   = fc;                                   % VCO center frequency   
VCO_GAIN = 50000;                                % (rad/sec)/volts        
VCO_AMP  = 1.0;                                  % VCO waveform amplitude
TestFreq = 500;                                  % Modulating frequency   
% Generate a unit-amplitude sinusoidal baseband message at 500 Hz.
msg = sin(2*pi*TestFreq*t);                      % generate the message samples
% FM modulation with a 10 kHz carrier and discrete sensitivity kf=0.05.
% With this implementation and a unit-amplitude message, the nominal
% peak frequency deviation is Fs*kf = 2000 Hz.
fmmsg = fmod(msg, fc, Fs, 1.0, 0.05);            % modulate the carrier   

% Recover the 500 Hz signal using PLL.                                
% spll returns detector output, diagnostic running sum, raw control
% signal (lf_out), VCO phase and VCO waveform, in that order.
% The control signal is used for demodulation because the VCO frequency
% correction is proportional to the instantaneous input frequency offset.
[pd_out,lfsum,lf_out,vco_phase,vco_out] = spll(fmmsg,Fs,PD_GAIN,LF_GAIN0,LF_GAIN1,VCO_FC,VCO_GAIN,VCO_AMP);

% PLOTS                                                                   
% Figures 1-4 display the first 300 samples, including initial transients.
startplot = 1;
endplot = 300;

% Figure 1: FM input to the PLL and raw loop filter/control output.
figure(1);
subplot(2,1,1);
plot(t(startplot:endplot), fmmsg(startplot:endplot));
title('FM 10 kHz carrier modulated with a 500 Hz message signal');
xlabel('Time (seconds)');
ylabel('Amplitude');
grid;

subplot(2,1,2);
plot(t(startplot:endplot), lf_out(startplot:endplot));
title('PLL Loop filter output');
xlabel('Time (seconds)');
ylabel('Amplitude');
grid;

% Figure 2: FM input and multiplier phase detector output.
figure(2)
subplot(2,1,1);
plot(t(startplot:endplot), fmmsg(startplot:endplot));
title('FM 10 kHz carrier modulated with a 500 Hz message signal');
xlabel('Time (seconds)');
ylabel('Amplitude');
grid;

subplot(2,1,2);
plot(t(startplot:endplot), pd_out(startplot:endplot));
title('PLL Phase Detector output');
xlabel('Time (seconds)');
ylabel('Amplitude');
grid;

% Figure 3: compare the input FM waveform with the VCO waveform.
figure(3)
subplot(2,1,1);
plot(t(startplot:endplot), fmmsg(startplot:endplot));
title('FM output');
xlabel('Time (seconds)');
ylabel('Amplitude');
grid;

subplot(2,1,2);
plot(t(startplot:endplot), vco_out(startplot:endplot), 'r');
title('VCO output (PLL tracking the input signal)');
xlabel('Time (seconds)');
ylabel('Amplitude');
grid;

% Get rid of DC and normalize                                             
% Remove the full-record mean and calculate the original normalized
% variable yn. Figure 5 uses a separate normalization of lf_out below.
lf_out = lf_out - mean(lf_out);                 % Remove any DC bias  
yn = lf_out/max(lf_out);                        % legacy normalization by positive maximum (not used by Figure 5)


% Figure 4: plot the accumulated control samples for observation.
% This running sum is not the recovered message used for error analysis.
figure(4)
plot(t(startplot:endplot), lfsum(startplot:endplot), 'r');
title('PLL Integrator output');
xlabel('Time (seconds)');
ylabel('Amplitude');
grid;


%% Figure 5: FM Demodulation and Error Analysis

% Original message signal
% Convert to a row vector so both signals have a consistent shape.
original_msg = msg(:).';

% Recovered signal from PLL loop filter
recovered = lf_out(:).';
% The raw control signal has already had its full-record mean removed.

% Ignore initial PLL settling period
% Use samples from 20 ms onward for steady-state normalization and
% error metrics; this is a chosen analysis window, not a measured lock time.
steady_idx = t >= 0.02;

% Remove DC offset using steady-state samples
% Remove any remaining offset based on the selected steady-state interval.
recovered = recovered - mean(recovered(steady_idx));

% Normalize the recovered signal amplitude
% Scale by the maximum absolute steady-state value, so its peak is one.
% This assumes the selected control signal has a nonzero peak.
amplitude = max(abs(recovered(steady_idx)));
recovered = recovered / amplitude;

% Calculate error between original and recovered signal
% Direct sample-by-sample subtraction; no delay or phase compensation
% is performed, so the error includes any tracking lag or ripple.
error_signal = original_msg - recovered;

%% Plotting

% Show signals between 30 ms and 50 ms
% Restrict the displayed comparison to 30-50 ms, after the chosen
% initial transient exclusion interval.
plot_idx = (t >= 0.03) & (t <= 0.05);

figure(5);

% 1. Original message signal
subplot(3,1,1);
plot(t(plot_idx), original_msg(plot_idx), ...
    'b', 'LineWidth', 1.5);
grid on;
title('Original Message Signal (500 Hz)');
xlabel('Time (s)');
ylabel('Amplitude');
ylim([-1.2 1.2]);

% 2. Demodulated signal
% Overlay the original message on the normalized recovered waveform
% to make differences in amplitude, phase and waveform shape visible.
subplot(3,1,2);
plot(t(plot_idx), recovered(plot_idx), ...
    'r', 'LineWidth', 1.5);
hold on;
plot(t(plot_idx), original_msg(plot_idx), ...
    'b--', 'LineWidth', 1);
grid on;
title('Recovered Message from PLL');
xlabel('Time (s)');
ylabel('Amplitude');
legend('Demodulated Signal','Original Message');
ylim([-1.2 1.2]);
hold off;

% 3. Error signal
subplot(3,1,3);
plot(t(plot_idx), error_signal(plot_idx), ...
    'm', 'LineWidth', 1.5);
grid on;
title('Demodulation Error');
xlabel('Time (s)');
ylabel('Error Amplitude');
yline(0,'k--');

sgtitle('FM Demodulation - Original vs Recovered Signal');

%% Numerical Error Analysis

% Calculate error only after PLL settling
steady_error = error_signal(steady_idx);

% MSE: average squared error; RMSE: square root of MSE;
% MAE: average absolute error over the steady-state interval.
MSE = mean(steady_error.^2);
RMSE = sqrt(MSE);
MAE = mean(abs(steady_error));

% Correlation between original and recovered messages
R = corrcoef(original_msg(steady_idx), ...
    recovered(steady_idx));

% Pearson correlation coefficient (1 indicates perfect positive linear
% correlation; correlation alone does not establish zero error).
correlation = R(1,2);

% Print the numerical results to the MATLAB Command Window.
fprintf('\n====================================\n');
fprintf('       FM DEMODULATION RESULTS      \n');
fprintf('====================================\n');
fprintf('Message Frequency : %.2f Hz\n', TestFreq);
fprintf('Mean Square Error : %.6f\n', MSE);
fprintf('Root Mean Sq Error: %.6f\n', RMSE);
fprintf('Mean Absolute Error: %.6f\n', MAE);
fprintf('Correlation       : %.6f\n', correlation);
fprintf('====================================\n');
