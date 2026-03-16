%Matthew Tisbe
%Receiver Correlation and Detection
%
%This MATLAB script demonstrates the process of signal correlation and detection
%for tone signals under ideal conditions (i.e. no doppler shift or fading)
%The main purpose is to teach and model a simple correlator and deciding on the
%threshold value for signal detection based on the reference signal and expected
%received signal under different conditions.
%Detection and Estimation techniques will come later.

close all; clearvars; clc
format shortg

pkg load communications %Iinclude this line if using GNU Octave instead of MATLAB

fs = 8000;
fref = 400;
samples_per_period = fs/fref;

%% Generate reference signal for 5 cycles (100 samples)
nref = 0:(5*samples_per_period)-1;
ref_signal = sin(2*pi * nref*(fref/fs) );

figure(1)
stem(nref, ref_signal);
xlabel("Sample")
ylabel("Amplitude")
title("Reference Signal")
grid


%% Generate input signal for 1 cycle longer than the reference (120 samples)
% We want 1 cycle longer so we can perform virtual shifting to get a circular buffer effect
% instead of truncating our signal
n = 0:(6*samples_per_period)-1;
rx_signal = sin(2*pi * n*(fref/fs) );

%Optional: Add noise to our input signal)
SNR = 10; %dB
rx_signal = awgn(rx_signal, SNR);

figure(2)
stem(n, rx_signal);
xlabel("Sample")
ylabel("Amplitude")
title("Received Signal")
grid
hold on
plot(nref, ref_signal)


%% Calculate the correlation result at different phase shifts of our received signal

temp = zeros(1, (5*samples_per_period)-1);
corr = zeros(1, samples_per_period);

for offset = 0:(samples_per_period-1)
  %Virtually shift/slide or received signal
  temp = rx_signal( (1+offset):(5*samples_per_period + offset) );

  %Calculate correlation via dot product and sum
  corr(offset+1) = sum(temp .* ref_signal);
end


%Can also calculate signal power by dividing the max correlation output by the signal length
max_rx_signal_pwr = max(corr) / (5*samples_per_period);

figure(3)
plot(0:(samples_per_period-1), corr)
xlabel("Sample Offset")
ylabel("Correlation")
title("Correlation vs Sample Offset")
grid

%% Calculate energy of our received wavefor normalize it
% NOTE: The average of the energy becomes power (divide energy by the signal length)
% We need to normalize our correlation as it allows us to scale the amplitude of the signal and make amplitude agnostic when the rx and ref frequencies match
% It also makes it more robust as a high amplitude signal with a different frequency may produce an "impulse" correlation plot and cause a false trigger

temp = zeros(1, (5*samples_per_period)-1);
rx_signal_energy = zeros(1, samples_per_period);
rx_signal_pwr = zeros(1, samples_per_period);

ref_signal_energy = zeros(1, samples_per_period);
ref_signal_pwr = zeros(1, samples_per_period);

for offset = 0:(samples_per_period-1)
  %Virtually shift/slide or received signal
  temp = rx_signal( (1+offset):(5*samples_per_period + offset) );

  %Calculate sum-squared result, then average to get signal power
  %NOTE: If rx is perfectly cylical, then power does not change with the phase offset
  rx_signal_energy(offset+1) = sum(temp.^2);
  rx_signal_pwr(offset+1) = sum(temp.^2) ./ (5*samples_per_period);  %Take average of energy to get power

  ref_signal_energy(offset+1) = sum(ref_signal.^2);
  ref_signal_pwr(offset+1) = sum(ref_signal.^2) ./ (5*samples_per_period);  %Take average of energy to get power
end

max_rx_signal_energy = max(rx_signal_energy)
ref_rx_signal_energy = max(ref_signal_energy)

figure(4)
plot(0:(samples_per_period-1), rx_signal_energy)
xlabel("Sample Offset")
ylabel("RX Signal Energy")
title("Signal Energy vs Sample Offset")
grid

%% Perform normalization
norm = sqrt(rx_signal_energy .* ref_signal_energy);
corr = corr ./ norm;

max_corr = max(corr)

figure(5)
plot(0:(samples_per_period-1), corr)
xlabel("Sample Offset")
ylabel("Correlation")
title("Correlation vs Sample Offset")
grid
