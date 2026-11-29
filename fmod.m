%% =======================================================================
% Project : FM Modulation and Demodulation using PLL in MATLAB
% Name    : Chetan Kumar Kenche
% College : IIT Guwahati
% Date    : 29 November 2026
% File    : fmod.m
% Purpose : Generate a frequency-modulated carrier from a sampled message.
% ========================================================================

function [outfm] = fmod(msg, fc, fs, Ac, kf)
% INPUTS: msg = message samples (row vector in this project),
% fc = carrier frequency (Hz), fs = sampling frequency (Hz),
% Ac = carrier amplitude, kf = discrete frequency sensitivity.
% OUTPUT: outfm = frequency-modulated waveform.
% Construct one time instant for every message sample.
t = 0:1/fs:(length(msg)-1)/fs;                 % time vector for the message samples

% If the fifth argument is omitted, use the original default sensitivity
% rule. This branch is not used by test.m, which explicitly supplies kf.
% The default expression requires a nonzero message peak.
if( nargin < 5)
   kf = (fc/fs) * (2*pi)/(max(max(abs(msg))));          % default discrete frequency sensitivity
end

% FM phase = carrier phase + accumulated message-dependent phase.
% cumsum(msg) is the running sum of the message (discrete integration).
% Because there is no explicit 1/fs in this expression, kf is a
% per-sample sensitivity: frequency deviation = fs*kf*msg (Hz).
% The cosine converts the accumulated phase into a constant-amplitude FM signal.
outfm = Ac * cos(2*pi*fc*t + 2*pi*kf * cumsum(msg));

