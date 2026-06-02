clc;clear;
close all;

fc_target = 11.6e6;
fs = 40e6;
fft_len = 2^16;

load('woCorrection.mat')
load('Correct_HTBP.mat')
load('Correct_HXMP.mat')
load('Correct_SHXMP.mat')
load('Correct_TS_SHXMP.mat')
load('TargetSig.mat')

TargetSig = digFreCon(TargetSig, fs, -fc_target);

%% Plot Spectrum
figure(101);
FreView(woCorrection, fs, fft_len, [0.8 0.2 0.1], 1.5); hold on;
FreView(Correct_TS_SHXMP, fs, fft_len,  [85/255 85/255 85/255], 1.8);hold on;
FreView(Correct_HTBP, fs, fft_len,  [140/255 200/255 135/255], 1.8);hold on;
FreView(Correct_HXMP, fs, fft_len,  [0/255 114/255 178/255], 1.8);hold on;
FreView(Correct_SHXMP, fs, fft_len,  [252/255 185/255 62/255], 1.8);
xlabel('Frequency (MHz)')
ylabel('Power Spectral Density (dBm/600Hz)')
axis([0 32 -150 -20]);
grid on;
legend('w/o Correction', 'with TS-SHXMP', 'with HTBP', 'with HXMP', 'with SHXMP');


%% Target Signal Demodulation
d = designfilt('lowpassfir', ...   % Response type
'FilterOrder',600, ...            % Filter order
'PassbandFrequency',1e6, ...       % Frequency constraints
'StopbandFrequency',1.5e6, ...
'DesignMethod','ls', ...           % Design method
'PassbandWeight',1, ...            % Design method options
'StopbandWeight',1, ...
'SampleRate',fs );


%%%% Demodulation of the Corrected Signal
RxBB = digFreCon(Correct_TS_SHXMP , fs, -fc_target);
S1BB = conv(d.Coefficients, RxBB);
S1BB = S1BB(d.FilterOrder/2 + 1:end - d.FilterOrder/2);

M = 16;
BBDataRate1 = 80e3;  % baseband data rate
RollSpan = 50;    
RollOff = 0.25;
RRCUp = fs/BBDataRate1;
rrcFilter = rcosdesign(RollOff, RollSpan, RRCUp);% Design a RRC filter for oversampling
s1_De = upfirdn(TargetSig, rrcFilter, 1, RRCUp);
s1_De = s1_De(27:end-26);
s1_De = s1_De/max(abs(s1_De));
S1BB_De = upfirdn(S1BB, rrcFilter, 1, RRCUp);
S1BB_De = S1BB_De(27:end-26);
S1BB_De = S1BB_De/max(abs(S1BB_De));

w = S1BB_De\s1_De;
S1BB_De_E = w*S1BB_De;

%%%% Demodulation of the Signal without Correction
RxBB2 = digFreCon(woCorrection , fs, -fc_target);
S1BB2 = conv(d.Coefficients, RxBB2);
S1BB2 = S1BB2(d.FilterOrder/2 + 1:end - d.FilterOrder/2);
S1BB_De2 = upfirdn(S1BB2, rrcFilter, 1, RRCUp);
S1BB_De2 = S1BB_De2(27:end-26);
S1BB_De2 = S1BB_De2/max(abs(S1BB_De2));
w2 = S1BB_De2\s1_De;
S1BB_De_E2 = w2*S1BB_De2;

%%%% EVM Calculation
EVM_after = 20*log10(mean(abs(s1_De-S1BB_De_E))/mean(abs(s1_De))) %%校正后
EVM_before = 20*log10(mean(abs(s1_De-S1BB_De_E2))/mean(abs(s1_De))) %%校正前



%%%% Nomalization and Reference Generation
s = 0:M-1;
S = qammod(s,M);
S = S/sqrt((M-1)*2/3);
S1BB_De_E = S1BB_De_E./sqrt(GetPower(S1BB_De_E));
S1BB_De_E2 = S1BB_De_E2./sqrt(GetPower(S1BB_De_E2));


%%%% Plot Constellation Diagram
figure;
plot(real(S1BB_De_E2),imag(S1BB_De_E2),'x','color',[0.1 0.6 0.8],'LineWidth',1.5);hold on;
plot(real(S1BB_De_E),imag(S1BB_De_E),'x','color',[0.95 0.78 0.3],'LineWidth',1.5);hold on;
plot(real(S),imag(S),'rx','LineWidth',1.5);hold on;
grid on;
axis([-1.8 1.8 -1.8 1.8])
legend('Target Signal without Correction', 'Target Signal Corrected by Proposed Method', 'Reference');


%% BER Calculation
bit_ref = qamdemod(s1_De,M);
bit_rx = qamdemod(S1BB_De_E2,M);
bit_can = qamdemod(S1BB_De_E,M);

data_ref = de2bi(bit_ref, log2(M));
data_ref = data_ref(:);
data_rx = de2bi(bit_rx, log2(M));
data_rx = data_rx(:);
data_can = de2bi(bit_can, log2(M));
data_can = data_can(:);

[number_rx, ber_rx] = biterr(data_ref, data_rx);
[number_can, ber_can] = biterr(data_ref, data_can);
ber_rx
ber_can