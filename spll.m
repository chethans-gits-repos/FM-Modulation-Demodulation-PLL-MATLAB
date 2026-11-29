%% =======================================================================
% Project : FM Modulation and Demodulation using PLL in MATLAB
% Name    : Chetan Kumar Kenche
% College : IIT Guwahati
% Date    : 29 November 2026
% File    : spll.m
% Purpose : Recover the message using a sampled multiplier-based PLL.
% ========================================================================

function [pd_out,lfvect,uf,vco_phase, vco_out] = spll(sigin, Fs, PD_GAIN,lf_Gain0,lf_Gain1,vco_fc,VCO_GAIN,VCO_AMP)
% INPUTS: sigin = FM waveform, Fs = sampling rate (Hz), PD_GAIN =
% multiplier phase detector gain, lf_Gain0/lf_Gain1 = loop filter gains,
% vco_fc = free-running VCO frequency (Hz), VCO_GAIN = rad/(s*V),
% and VCO_AMP = VCO waveform amplitude.
% OUTPUTS: pd_out = detector samples, lfvect = running sum of uf,
% uf = loop filter/control signal, vco_phase = oscillator phase (rad),
% vco_out = oscillator waveform.
%
% Allocate the sample vectors and initialize the oscillator phase to zero.
Ts = 1/Fs;                                     % sampling period          
N = length(sigin);                             % number of samples        
t = [0:Ts:(N*Ts)-Ts];                          % time index for samples   
pd_out = zeros(N,1);                           % phase detector output    
vco_phase = zeros(N,1);                        % VCO phase in radians
% uf is the VCO control signal and the raw demodulated message.
% lfvect is a separate running-sum output used for observation only.
uf =  zeros(1,N);
lfvect = zeros(1,N);

% The coefficients are:  Fs = 40 kHz, Fcutoff = 1000 Hz. Pole = a1

% Design a first-order digital Butterworth low-pass filter to attenuate
% the high-frequency product of the phase detector while retaining the
% lower-frequency tracking signal.
filter_order = 1;
f_cutoff = 1000;

% butter expects cutoff normalized to the Nyquist frequency (Fs/2).
Wn = f_cutoff/(Fs/2);

[b,a] = butter(filter_order,Wn,'low');

% Extract the numerator and denominator coefficients for the recursive
% sample-by-sample implementation (a(1) is normalized to one).
b0 = b(1);
b1 = b(2);
a1 = a(2);


% MAIN LOOP                                                               
% Initialize the oscillator, detector and filter at the first sample.
% Previous detector/filter samples are taken as zero for this step.
vco_out(1) = VCO_AMP * cos(vco_phase(1));        % initial VCO output     
pd_out(1)  = PD_GAIN * sigin(1) * vco_out(1);    % initial phase det out  
uf(1)      = lf_Gain0*(b0*pd_out(1) + b1*0 - a1*0);
% Initialize the diagnostic running sum; it does not drive the VCO.
lfsum = 0;

% Process each remaining sample: update VCO, multiply with input,
% low-pass filter the detector output, then accumulate the filter output.
for n = 2:N                                                  
   % Euler phase update: nominal carrier phase step plus a correction
   % proportional to the previous sample's control signal uf(n-1).
   vco_phase_change = (2*pi*vco_fc*Ts) + VCO_GAIN*uf(n-1)*Ts;  
   vco_phase(n)     = vco_phase(n-1) + vco_phase_change;

   % Original wrap rule: subtract one full revolution if phase exceeds 2*pi.
   % This is a single-step wrap, not a general modulo operation.
   if(vco_phase(n) > 2*pi)
      vco_phase(n) = vco_phase(n) - 2*pi;
   end
   % Generate the current VCO sample from its updated phase.
   vco_out(n) = VCO_AMP * cos(vco_phase(n));
   
   % PHASE DETECTOR                                                       
   % Multiplying two cosines produces sum- and difference-phase terms.
   % The low-pass filter suppresses the fast sum-frequency component.
   pd_out(n) = PD_GAIN * (sigin(n) * vco_out(n));

   % LOW PASS FILTER DIFFERENCE EQ:  y(n) = b0*x(n)+b1*x(n-1) - a1*y(n-1) 
   % Use the current and previous detector samples and the previous
   % control sample. The gains remain in their original positions.
   uf(n) = lf_Gain0*(b0*pd_out(n) + b1*pd_out(n-1) - a1*uf(n-1));
   % Apply the second gain; both loop filter gains equal one in test.m.
   uf(n) = uf(n) * lf_Gain1;
   
   % INTEGRATOR. This keeps a running summation of the ouput of the LPF.  
   % Accumulate control samples without Ts scaling. This is a discrete
   % running sum for the integrator plot, not part of the feedback path.
   lfsum = lfsum + uf(n);

   % Save the accumulated value for this sample.
   lfvect(n) = lfsum;
   
end    

