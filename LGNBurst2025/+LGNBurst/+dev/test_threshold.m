% 
% 
% fn = 'D:\AwakeData\Matlab\bet_160930_dark_006\continuous_channel_hp_3.mat';
% spike_file = 'D:\AwakeData\Matlab\bet_160930_dark_006\spike_channel_2_2.mat' ;
% hp = load(fn);
% 
% spike_data = load(spike_file);
window_size = size(spike_data.SpikeWaveForms.wave_forms,2);

bin_size = hp.continuous_recording.interval;
pre_thresold_time = spike_data.SpikeWaveForms.pre_threshold_bins*bin_size;


%% instead of using the wavemarks from the spike channel, we will use wavemarks recreated from the matlab HP filtered data
% this will allow us properly set the threshold for generating a sufficent
% number of non-signal wavemarks
waveform_bins =  0:size(spike_data.SpikeWaveForms.wave_forms,2)-1;
waveform_x = bin_size*(waveform_bins)-pre_thresold_time;

[original_wave_forms, original_spike_bins, original_spike_bins_all] = UsBox.Spike.extract_spike_waveforms(hp.continuous_recording, spike_data.spike_times, window_size);
fprintf('spike count  = %d\n', length(spike_data.spike_times))

average_wave_mark = mean(original_wave_forms);

% the original spike2 clustering was done off of either a positive or
% negative threshold. FOrce the new wavemarks to be created based on the
% same sign threshold

original_z_value = average_wave_mark(waveform_x == 0);

original_z_value = max(abs(average_wave_mark));

if original_z_value > 0
    peak_values = max(original_wave_forms,[],2);
    threshold = .75*min(peak_values);
    tic
else
    peak_values = min(original_wave_forms,[],2);
    threshold = .75*max(peak_values);


end




% xl = [20 22];
% z = hp.continuous_recording.X> xl(1) & hp.continuous_recording.X < xl(2);
% figure(2), clf
% plot(hp.continuous_recording.X(z),hp.continuous_recording.Y(z))
% hold on
% plot(hp.continuous_recording.X(spike_bins+spike_data.SpikeWaveForms.pre_threshold_bins),hp.continuous_recording.Y(spike_bins+spike_data.SpikeWaveForms.pre_threshold_bins),'.')
% hold off
% set(gca,'xlim',[xl(1) xl(2)])



min_distance = floor(size(spike_data.SpikeWaveForms.wave_forms,2)/2);



spike_idx = UsBox.Spike.spike_threshold(hp.continuous_recording.Y, hp.continuous_recording.X, threshold, min_distance);
spike_idx = spike_idx(spike_idx< length(hp.continuous_recording.X) - hp.continuous_recording.Fs/10);

waveform_bins =  (0:size(spike_data.SpikeWaveForms.wave_forms,2)-1)-spike_data.SpikeWaveForms.pre_threshold_bins;
new_spike_bins = spike_idx'+waveform_bins;

new_waveforms = hp.continuous_recording.Y(new_spike_bins) ;

% define time 0 for each new wavemark
new_z = new_spike_bins(:, waveform_bins ==0);


%% determine which of the new wavemarks are signal and which are nonsignal

% new_waveforms that fall within the time window of the original signal
% waveforms, are signal waveforms
original_z = find(waveform_x == 0);
%original_spike_bins_all = original_spike_bins_all(:,original_z-3:original_z+3);
spike_class = ismember(new_z, original_spike_bins_all(:));

fprintf('signal spike count = %d\n', sum(spike_class))

figure(10), clf
plot(waveform_x,mean(original_wave_forms),'k')
hold on
plot(waveform_x,mean(new_waveforms(spike_class,:)),'r')
plot(waveform_x,mean(new_waveforms(~spike_class,:)),'b')
hold off

figure(11),clf
plot(hp.continuous_recording.X,hp.continuous_recording.Y)
hold on

plot(hp.continuous_recording.X(original_spike_bins),hp.continuous_recording.Y(original_spike_bins),'.k','MarkerSize',12)
plot(hp.continuous_recording.X(spike_idx(spike_class)),hp.continuous_recording.Y(spike_idx(spike_class)),'.r','MarkerSize',12)
plot(hp.continuous_recording.X(spike_idx(~spike_class)),hp.continuous_recording.Y(spike_idx(~spike_class)),'.g')
hold off

set(gca,'xlim',[0 .2])
m = abs(min(min(spike_data.SpikeWaveForms.wave_forms,[],2)));
m = [-m m];
set(gca,'YLim',m)

tic