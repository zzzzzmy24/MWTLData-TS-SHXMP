function FreView(x, fs, fftLen, color, linewidth)
% pwelch绘制功率谱
% 输入:
% x          输入序列
% fs         信号采样率
% fftLen     fft点数，默认为信号长度
% color      绘图颜色
% linewidth  线条粗细

if nargin < 3
    fftLen = length(x);
end
if nargin < 4
%     color = [0.4940 0.1840 0.5560];
        color = [0.1 0.4 0.7];
end
if nargin < 5
    linewidth = 1;
end


if isreal(x)
    freRange = 'onesided';
else
    freRange = 'twosided';
%     freRange = 'centered';
end

[P, F] = pwelch(x, hann(fftLen)', fftLen/2, fftLen, fs, freRange, 'power');
plot(F./1e6, 10*log10(P), 'Color', color, 'LineWidth', linewidth);%axis([0 40 -140 0]);
xlabel('MHz');