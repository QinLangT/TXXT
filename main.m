%%27组：载波频率为2倍基带频率，采样频率为24倍载波频率
%要求1：编写m代码实现数字频带传输DBPSK系统
%要求2：用基本DBPSK系统与推荐的PCM编译码系统互联，实现模拟信号数字传输
%要求3：输入模拟信号由幅度各异三个频率正弦信号叠加生成
%要求4：观测各典型数字信号时域波形、输入输出模拟信号时域波形、接收眼图
%要求5：计算并观测关键数字信号频谱、输入输出模拟信号频谱
clc
clear
close all
%% 输入模拟信号
Rb=64000;       %符号速率
Fc=Rb*2;        %载波频率
Fs=Fc*24;       %采样频率
%数字源码速率、载波频率以及采样频率关系
fcnt=1;
figure(fcnt),fcnt=fcnt+1;
subplot(211)
dt=1/Fs;%时间间隔
len_sequence=50000;%序列长度
length_of_ych1=len_sequence;
t=0:dt:(length_of_ych1-1)*dt;
[f1,f2,f3]=deal(200,700,800);%三个频率分别是200Hz、700Hz、800Hz
In1 = 0.2*sin(f1*pi*2*t)+0.3*sin(f2*pi*2*t)+0.4*sin(f3*pi*2*t);%构建输入信号
plot(t,In1);
title('输入信号波形');

subplot(212)
f=linspace(-Fs/2,Fs/2-1,length_of_ych1);
freq_ych1=fftshift(abs(fft(In1)));%对输入信号做傅里叶变换，零频分量移到序列中间，求输入信号频谱
plot(f,freq_ych1);
axis([-1000 1000 -100 20000]);
line([f1,f1],[0,5000],'linestyle','--','Color','black');%看看对应的频谱跟输入符不符合
line([-f1,-f1],[0,5000],'linestyle','--','Color','black');%看看对应的频谱跟输入符不符合
line([f2,f2],[0,5000],'linestyle','--','Color','black');%看看对应的频谱跟输入符不符合
line([-f2,-f2],[0,5000],'linestyle','--','Color','black');%看看对应的频谱跟输入符不符合
line([f3,f3],[0,5000],'linestyle','--','Color','black');%看看对应的频谱跟输入符不符合
line([-f3,-f3],[0,5000],'linestyle','--','Color','black');%看看对应的频谱跟输入符不符合

title('输入信号频谱');


%% pcm13折线编码/A律
sampleVal=8000;%8k抽样率 main_a13.m 文件里也是给的这个
%调用PCM_13Encode函数对输入信号ych1进行pcm编码
[sampleData,a13_moddata]=PCM_13Encode(In1,Fs,sampleVal);
%% 抽样后波形
figure(fcnt),fcnt=fcnt+1;
subplot(211)
dt1=1/sampleVal;
t1=0:dt1:(length(sampleData)-1)*dt1;
plot(t1,sampleData);
title('输入信号抽样后的波形');
subplot(212)
fs=Fs*length(sampleData)/len_sequence;
% f=linspace(-fs/2,fs/2-1,261);
freq_sampleData=fftshift(abs(fft(sampleData)));%对抽样信号进行傅里叶变换求抽样信号的频谱
LEN = length(freq_sampleData);
f=linspace(-fs/2,fs/2-1,LEN);
plot(f,freq_sampleData);
axis([-1000 1000 -5 25]);
line([f1,f1],[0,20],'linestyle','--','Color','black');%看看对应的频谱跟输入符不符合
line([-f1,-f1],[0,20],'linestyle','--','Color','black');%看看对应的频谱跟输入符不符合
line([f2,f2],[0,20],'linestyle','--','Color','black');%看看对应的频谱跟输入符不符合
line([-f2,-f2],[0,20],'linestyle','--','Color','black');%看看对应的频谱跟输入符不符合
line([f3,f3],[0,20],'linestyle','--','Color','black');%看看对应的频谱跟输入符不符合
line([-f3,-f3],[0,20],'linestyle','--','Color','black');%看看对应的频谱跟输入符不符合

%xline(200,'--',{num2str(f1)});%看看对应的频谱跟输入符不符合
%xline(-200,'--',{num2str(-f1)});
%xline(700,'--',{num2str(f2)});
%xline(-700,'--',{num2str(-f2)});
%xline(800,'--',{num2str(f3)});
%xline(-800,'--',{num2str(-f3)});
title('输入信号抽样后的频谱');


%% Bit展示 将pcm编码之后得到的数据展示出来（以60为周期）
figure(fcnt),fcnt=fcnt+1;
M=length(a13_moddata);
a13_moddata_show=[];
for i=1:M
    for j=1:60
        if a13_moddata(i)==1;
            a13_moddata_show(60*(i-1)+j)=1;
        else
            a13_moddata_show(60*(i-1)+j)=0;
        end
    end
end
dt_mod=1/(60*64000);
a=length(a13_moddata_show);%M*60
t_mod=linspace(0,dt_mod*a,a);
plot(t_mod,a13_moddata_show)
axis([0 (0.01*dt_mod*a) -0.2 1.2])
title('编码后的bit数据');


%% 差分编码
aftershift=[];
aftershift(1)=1;
M=length(a13_moddata);
for i=1:M
    aftershift(i+1)=xor(aftershift(i),a13_moddata(i));
end              %对pcm编码得到的数据进行差分编码
aftershifted=aftershift*2-1;%双极性
before_modulation=[];%%调制部分乘法器准备，把每个编码扩充到60个点
M=length(aftershifted);
for i=1:M
    for j=1:60
        if aftershifted(i)==1
            before_modulation(60*(i-1)+j)=1;
        else
            before_modulation(60*(i-1)+j)=-1;
        end
    end
end
dt_mod=1/(60*Rb);
a=length(before_modulation);
t_bmod=linspace(0,dt_mod*a,a);
figure(fcnt),fcnt=fcnt+1;
subplot(211)
plot(t_bmod,before_modulation)
axis([0 (0.01*dt_mod*a) -1.2 1.2])
title('差分编码');
f=linspace(-Rb*60/2,Rb*60/2,M*60);
freq_before_modulation=fftshift(abs(fft(before_modulation)));
subplot(212);
plot(f,freq_before_modulation);
axis([-128000 128000 -inf inf]);
title('差分编码频谱');
%% 滤波器
% figure(4)
% subplot(211)
% before_mod=before_modulation;
% before_modulation=filter(SRRC,before_mod);%调用SRRC进行滤波
% plot(t_bmod,before_modulation),axis([0 (0.01*dt_mod*a) -1.5 1.5])
% title('差分编码滤波');
% xlabel('时间/s');
% ylabel('电压/v');
% subplot(212)
% f=linspace(-64000*60/2,64000*60/2-1,M*60);
% %对滤波后波形进行傅里叶变换求差分编码滤波之后的频谱
% freq_modulation=fftshift(abs(fft(before_modulation)));
% plot(f,freq_modulation);
% axis([-400000 400000 -100 8000])
% title('差分编码滤波频谱');
% xlabel('频率/Hz');
% ylabel('幅值/dB');

%% DBPSK调制
figure(fcnt),fcnt=fcnt+1;
subplot(211)
%t2=linspace(0,1/128000,60);
t2=t_bmod;
carrier=sin(2*128000*pi*t2); 
carrierc=sin(2*128000*pi*t2+pi);  %载波准备，频率为64000*2=128000Hz    128k
for i=1:M
    for j=1:60
        if before_modulation(60*(i-1)+j)>0.5
        encode(60*(i-1)+j)=carrier(j);
        else
            encode(60*(i-1)+j)=carrierc(j);
        end
    end
end
%载波调制
dt_encode=1/(60*64000);
a=length(encode);
t_encode=linspace(0,dt_encode*a,a);
plot(t_encode,encode),axis([0 (0.01*dt_encode*a) -1.2 1.2]);
title('DBPSK')
subplot(212)
f=linspace(-Rb/2*60,Rb/2*60-1,M*60);
freq_encode=fftshift(abs(fft(encode)));  %对调制后的信号进行傅里叶变换求已调信号频谱
plot(f,freq_encode);
axis([-200000 200000 -100 4000])
line([128000,128000],[0,2500],'linestyle','--','Color','black');%看看对应的频谱跟输入符不符合
title('dbpsk频谱');


%% 加噪声
figure(fcnt),fcnt=fcnt+1;
subplot(211)
Snr=10;
encode_1=encode;
encode=awgn(encode,Snr);  %添加信噪比为10的高斯噪声
dt_encode=1/(60*64000);
a=length(encode);
t_encode=linspace(0,dt_encode*a,a);
plot(t_encode,encode),axis([0 (0.01*dt_encode*a) -1.2 1.2]),title('加噪声');
subplot(212)
f=linspace(-Fs/2*60,Fs/2*60-1,M*60);
freq_encode=fftshift(abs(fft(encode)));%对加噪声之后的信号进行傅里叶变换求加噪声之后的频谱
plot(f,freq_encode);
axis([-20000000 20000000 -100 2900])
title('加噪声后频谱');


%% DBPSK解调
figure(fcnt),fcnt=fcnt+1;
subplot(211)
demod=[];
for i=1:M
    for j=1:60
        demod(60*(i-1)+j)=encode(60*(i-1)+j)*carrier(j);%与载波相乘进行相干解调
    end
end
dt_demod=1/(60*64000);
a=length(demod);
t_demod=linspace(0,dt_demod*a,a);
plot(t_demod,demod),axis([0 (0.01*dt_demod*a) -1.2 1.2]),title('相干解调');
subplot(212)
f=linspace(-Fs/2*60,Fs/2*60-1,M*60);
freq_demod=fftshift(abs(fft(demod)));
plot(f,freq_demod);
axis([-20000000 20000000 -100 2900])
title('相干解调频谱');


%% 滤波
figure(fcnt),fcnt=fcnt+1;
subplot(211)
srrc=SRRC;%同样适用SRRC滤波器进行滤波
LEN=length(srrc.Numerator);
for i=1:a
    demod1(i)=demod(i);
end
for i=(a+1):(a+LEN)
    demod1(i)=0;
end
fil=filter(SRRC,demod1);%滤波部分
a=length(fil);
t_fil=linspace(0,dt_demod*a,a);
plot(t_fil,fil),axis([0 (0.01*dt_demod*a) -0.6 0.6]),title('滤波后波形');
subplot(212)
f=linspace(-Fs/2*60,Fs/2*60-1,length(fil));
freq_fil=fftshift(abs(fft(fil)));
plot(f,freq_fil);
axis([-20000000 20000000 -100 2900])
title('滤波后频谱');


%% 画眼图
yantu = eyediagram(fil,120),fcnt=fcnt+1;%调用函数画眼图

%% 抽样判决器
judge=[];
judge1=[];
judged=[];
for i=1:a
    if fil(i)>0
        judge(i)=1;
    else
        judge(i)=0;
    end
end            %抽样部分
LEN=fix(LEN/2);
for i=1:(a-LEN)
    judge1(i)=judge(i+LEN);
end
for i=1:M
    judged(i)=judge1((i-1)*60+30);
end
figure(fcnt),fcnt=fcnt+1;
M=length(judged);
judged_show=[];
for i=1:M
    for j=1:60
        if judged(i)==1;
            judged_show(60*(i-1)+j)=1;
        else
            judged_show(60*(i-1)+j)=0;
        end
    end
end              %判决部分
dt_mod=1/(60*64000);
a=length(judged_show);
t_mod=linspace(0,dt_mod*a,a);
plot(t_mod,judged_show),axis([0 (0.01*dt_mod*a) -0.2 1.2]),title('抽样判决器');


%% 差分解码|码反变换
received=[];
for i=1:(length(judged)-1)
    if judged(i)==judged(i+1)
        received(i)=0;
    else
        received(i)=1;
    end
end
figure(fcnt),fcnt=fcnt+1;
M=length(received);
received_show=[];%用同样的方法，展示出抽样判决直接的波形
for i=1:M
    for j=1:60
        if received(i)==1;
            received_show(60*(i-1)+j)=1;
        else
            received_show(60*(i-1)+j)=0;
        end
    end
end
dt_mod=1/(60*64000);
a=length(received_show);
t_mod=linspace(0,dt_mod*a,a);
plot(t_mod,received_show),axis([0 (0.01*dt_mod*a) -0.2 1.2]),title('差分解码');


%% PCM 13折线解码/A律
[outData] = PCM_13Decode( received );%调用函数PCM_13Decode对抽样判决得到的数据进行解码还原
figure(fcnt),fcnt=fcnt+1;
subplot(211)
dt1=1/sampleVal;
t1=0:dt1:(length(sampleData)-1)*dt1;
plot(t1,outData);
title('解码还原后的信号波形');
subplot(212)
freq_outData=fftshift(abs(fft(outData)));
LEN = length(freq_outData);
f=linspace(-fs/2,fs/2-1,LEN);
plot(f,freq_outData);
axis([-1000 1000 -5 50])
line([f1,f1],[0,20],'linestyle','--','Color','black');%看看对应的频谱跟输入符不符合
line([-f1,-f1],[0,20],'linestyle','--','Color','black');%看看对应的频谱跟输入符不符合
line([f2,f2],[0,20],'linestyle','--','Color','black');%看看对应的频谱跟输入符不符合
line([-f2,-f2],[0,20],'linestyle','--','Color','black');%看看对应的频谱跟输入符不符合
line([f3,f3],[0,20],'linestyle','--','Color','black');%看看对应的频谱跟输入符不符合
line([-f3,-f3],[0,20],'linestyle','--','Color','black');%看看对应的频谱跟输入符不符合
title('解码还原后的信号频谱');
outDatashow=[];
for i = 1:length(outData)
    for j=0:384
        outDatashow(i*384+j)=outData(i);
    end
end
%% 调用DA输出函数
fs=Fs;
%CH1_data=In1;%模拟信号输入
%CH2_data=outDatashow;%模拟信号输出
CH1_data=a13_moddata_show ;   %通道1输入已调信号 pcm编码数据，即数字源码
CH2_data=encode_1;   % 通道2输入已调信号，即dpsk
isGain=1;
N=length(CH1_data);        
divFreq=30720000/fs-1;%分频值
isGain=1;
%%DA_OUT(CH1_data,CH2_data,divFreq,N,isGain);%调用此函数之前，确保XSRP开启及线连接正常