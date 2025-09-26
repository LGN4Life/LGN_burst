

spike_data =  load('D:\AwakeData\matlab\rub_250409_tun_000\spike_channel_3_1.mat');
s_pot_data = load('D:\AwakeData\matlab\rub_250409_tun_000\spike_channel_3_2.mat');

s_pot_times = sort(cat(1,spike_data.spike_times, s_pot_data.spike_times));

isi = cat(1, 0, diff(s_pot_times));


efficacy = ismember(s_pot_times, spike_data.spike_times);
s = log10(.002);
e = log10(0.3);
e2 = log10(1);
steps = 10;
steps2 = 24;
isi_x = 10.^(s:(e-s)/steps:e);
isi_x2 = 10.^(s:(e2-s)/steps2:e2);
isi_efficacy = nan(length(isi_x)-1,1);
isi_efficacy_e = nan(length(isi_x)-1,1);

[~,~, isi_bins]  = histcounts(isi, isi_x);

params.bs_count = 1000;


for index = 1:length(isi_x)-1
    current_isi = isi_bins == index;
    bs = UsBox.stats.binary_bootstrap(efficacy(current_isi), params);
    isi_efficacy(index) = mean(bs(:));
    isi_efficacy_e(index) = std(mean(bs));
    

end

[~,~, isi_bins]  = histcounts(isi, isi_x2);
isi_hist = nan(length(isi_x2)-1,1);
for index = 1:length(isi_x2)-1
    current_isi = isi_bins == index;
    isi_hist(index)= sum(current_isi);


end

figure(1), clf
plot(isi_x(1:end-1), isi_efficacy,'-o')
UsBox.plot.CreateErrorPatch(isi_x(1:end-1), isi_efficacy,isi_efficacy_e,'b',.3);
xlabel('ISI (s)')
ylabel('Efficacy')
%set(gca,'ylim',[0 1])

figure(2),plot(isi_x2(1:end-1),isi_hist)

%   params - structure of parameters. Must include:
%       X: vector of times (defines xcorr window)
%       MP: monosynaptic peak (MP = [], the scripts will find this peak
%           value.
%       MP_halfwidth: halfwidth of MP used to determine efficacy values for
%           each TriggerSpike 

xcorr_params.X = -.02:.00025:.02;
xcorr_params.MP = [];
xcorr_params.MP_half_width = 2;


[MeanEventPSTH, SpikeEffVec, params, FullEventHist] = UsBox.Spike.FastEventCorrelation(s_pot_data.spike_times,spike_data.spike_times,xcorr_params);

figure(3),plot(xcorr_params.X, MeanEventPSTH)
hold on
figure(3),plot(xcorr_params.X(params.MP), MeanEventPSTH(params.MP),'x')
hold off
xlabel('time (s)')
ylabel('norm lgn firing rate')

isi = cat(1, 0, diff(s_pot_data.spike_times));

efficacy = SpikeEffVec;
s = log10(.002);
e = log10(0.3);
e2 = log10(1);
steps = 10;
steps2 = 24;
isi_x = 10.^(s:(e-s)/steps:e);
isi_x2 = 10.^(s:(e2-s)/steps2:e2);
isi_efficacy = nan(length(isi_x)-1,1);
isi_efficacy_e = nan(length(isi_x)-1,1);

[~,~, isi_bins]  = histcounts(isi, isi_x);

params.bs_count = 1000;


for index = 1:length(isi_x)-1
    current_isi = isi_bins == index;
    bs = UsBox.stats.binary_bootstrap(efficacy(current_isi), params);
    isi_efficacy(index) = mean(bs(:));
    isi_efficacy_e(index) = std(mean(bs));
    

end

[~,~, isi_bins]  = histcounts(isi, isi_x2);
isi_hist = nan(length(isi_x2)-1,1);
for index = 1:length(isi_x2)-1
    current_isi = isi_bins == index;
    isi_hist(index)= sum(current_isi);


end

figure(4), clf
plot(isi_x(1:end-1), isi_efficacy,'-o')
UsBox.plot.CreateErrorPatch(isi_x(1:end-1), isi_efficacy,isi_efficacy_e,'b',.3);
xlabel('ISI (s)')
ylabel('Efficacy')
%set(gca,'ylim',[0 1])


tic

