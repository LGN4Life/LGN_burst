function BurstData = explore_burst(file_name)

spike_data = load(file_name);

[BurstData] = UsBox.Spike.burst_filter(spike_data.spike_times, .1, .004); 

auto_corr_params.bin_size = .0005;
auto_corr_params.window_duration = .2;
auto_corr_params.normalize = false;
auto_corr_params.f = 8:100;
[auto_corr] = UsBox.Spike.autocorr(spike_data.spike_times, auto_corr_params);


figure(1), clf
subplot(1,3,1), UsBox.plot.init_plot
plot(auto_corr.x, auto_corr.y)
subplot(1,3,2), UsBox.plot.init_plot
plot(auto_corr.x, auto_corr.y)
set(gca,'XLim',[-.02 .02])

subplot(1,3,3), UsBox.plot.init_plot
plot(auto_corr.f, abs(auto_corr.fft))
set(gca,'XScale','log')
set(gca,'YScale','log')

s = log10(.002);
e = log10(0.3);
e2 = log10(1);
steps = 14;
isi_x = 10.^(s:(e-s)/steps:e);


isi = cat(1,0, diff(spike_data.spike_times));
[isi_hist,~,bins] = histcounts(isi, isi_x);
hf_spikes = cat(1,BurstData.HFSpikes_All(:), BurstData.BurstSpikes_All(:));
hf_spikes = sort(hf_spikes(hf_spikes>0));
hf_logical = false(length(spike_data.spike_times),1);
hf_logical(hf_spikes) = true;

hf_prob = nan(length(isi_x)-1,1);

for index = 1:length(isi_x)-1

    current = bins == index;
    hf_prob(index) = sum(hf_logical(current))/sum(current);


end

figure(1), clf
plot(isi_x(1:end-1), hf_prob,'-o')
xlabel('ISI (s)')
ylabel('HF proportion')

figure(2), clf
plot(isi_x(1:end-1),isi_hist)
xlabel('ISI (s)')
ylabel('ISI')

figure(3), clf
plot(auto_corr.x, auto_corr.y)
xlabel('time (s)')
ylabel('spike count')
title('auto corr')