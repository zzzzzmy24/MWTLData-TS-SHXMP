function res = digFreCon(sig, fs, fc, flag)
% 变频
% 输入:
% sig        输入序列
% fs         信号采样率
% fc         变频载频
% flag      双边标志位， 为1使用cos双边搬移
%
% 输出:
% res        变频输出
if nargin < 4
    flag = 0;
end

t = (0:length(sig) - 1) / fs;
if iscolumn(sig)
    t = t';
end
if ~flag
    res = sig .* exp(1j * 2 * pi * fc * t);
else
    res = sig .* cos(2 * pi * fc * t);
end