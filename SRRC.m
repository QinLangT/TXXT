function Hd = SRRC

%FIR滤波器SRRC，根升余弦滤波器

Fs = 64000*2*15;  % 采样频率

N    = 40;         % 滤波器阶数
Fc   = 20000;      % 截止频率
TM   = 'Rolloff';  % 滚降
R    = 0.25;       % 滚降系数
DT   = 'sqrt';     % 设计类型
Beta = 1.1;        % 窗系数

% Create the window vector for the design algorithm.
win = kaiser(N+1, Beta);%使用凯塞窗

% Calculate the coefficients using the FIR1 function.
b  = firrcos(N, Fc/(Fs/2), R, 2, TM, DT, [], win); %设计滤波器
Hd = dfilt.dffir(b);

% [EOF]
