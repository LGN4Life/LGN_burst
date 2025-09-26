function mahalanobis_distance = spike_cluster_quant(spike_data, continuous_recording);
figure(1),plot(continuous_recording.X, continuous_recording.Y)

figure(2),plot(mean(spike_data.SpikeWaveForms.wave_forms),'r')
hold on
figure(2),plot(mean(spike_data.SpikeWaveForms.non_signal_wave_forms),'b')
hold off

all_waveforms = cat(1,spike_data.SpikeWaveForms.wave_forms, spike_data.SpikeWaveForms.non_signal_wave_forms);

signal_class = nan(1,size(all_waveforms,1));
signal_class(1:size(spike_data.SpikeWaveForms.wave_forms,1)) = ones;
signal_class(size(spike_data.SpikeWaveForms.wave_forms,1)+1:end) = zeros;

[coeff,score,latent,tsquared,explained,mu] = pca(all_waveforms,'Algorithm','svd');

fprintf('signal spike count  = %d\n', length(spike_data.spike_times))
fprintf('nonsignal spike count  = %d\n', length(spike_data.non_signal_spike_times))

if ~isempty(spike_data.SpikeWaveForms.non_signal_wave_forms)
    mahalanobis_distance = LGNBurst.threshold.mahalanobis_distance(score(:,1:2), signal_class);
    fprintf('cluster distance  %.2f\n', mahalanobis_distance)
else
    mahalanobis_distance = nan;
    fprintf('no nonsignal spikes!\n')
end




figure(5), clf
hold on
plot(score(signal_class == 1,1),score(signal_class == 1,2),'.r')
plot(score(signal_class == 0,1),score(signal_class == 0,2),'.b')
hold off
title('PCA')

ever = 'not ever';

tic
if strcmp(ever,'ever')
    %% set parameters
    window_size = size(spike_data.SpikeWaveForms.wave_forms,2);
    bin_size = continuous_recording.interval;
    pre_thresold_time = spike_data.SpikeWaveForms.pre_threshold_bins*bin_size;

    waveform_bins =  (0:size(spike_data.SpikeWaveForms.wave_forms,2)-1)-spike_data.SpikeWaveForms.pre_threshold_bins;

    waveform_x = bin_size*(waveform_bins); % time window for waveforms


    %% extract original waveforms from Spike2 spike times
    spike_data.spike_times = spike_data.spike_times(spike_data.spike_times<continuous_recording.X(end)-.1);

    [signal_waveforms, signal_spike_bins, signal_spike_bins_all] = UsBox.Spike.extract_spike_waveforms(continuous_recording, spike_data.spike_times, window_size);

    average_signal_wave_mark = mean(signal_waveforms);


    %% remove signal spike bins from HP data

    continuous_recording.Y(signal_spike_bins_all(:)) = 0;


    %% extract nonsignal waveforms using wave_clus

    % set parameters
    par = set_parameters();
    par.stdmin = 2.5;


    z = waveform_x ==0;

    if average_signal_wave_mark(z) > 0
        par.detection = 'pos';

    else
        par.detection = 'neg';

    end

    fprintf('Detecting spikes ...\n')
    tic

    [nonsignal_spikes, temp_aux_th, nonsignal_index]  = LGNBurst.threshold.amp_detect(continuous_recording.Y, par);

    fprintf('%d non signal spikes detected, time = %.2f\n', length(nonsignal_index), toc)




    nonsignal_spike_bins = nonsignal_index'+waveform_bins;
    nonsignal_spike_times = continuous_recording.Y(nonsignal_index);
    nonsignal_waveforms = continuous_recording.Y(nonsignal_spike_bins) ;

    figure(2),plot(waveform_x, mean(nonsignal_waveforms))
    hold on
    figure(2),plot(waveform_x, mean(signal_waveforms))
    hold off

    %% combine signal and nonsignal data

    all_waveforms = cat(1, signal_waveforms, nonsignal_waveforms);

    all_spike_times = cat(1, spike_data.spike_times,nonsignal_spike_times);

    all_index = cat(1, signal_spike_bins, nonsignal_index');

    signal_class = nan(1,size(all_waveforms,1));
    signal_class(1:size(signal_waveforms,1)) = ones;
    signal_class(size(signal_waveforms,1)+1:end) = zeros;

    %% PCA

    [coeff,score,latent,tsquared,explained,mu] = pca(all_waveforms);


    %% mahalanobis distance for signal vs nonsignal spikes
    mahalanobis_distance = LGNBurst.threshold.mahalanobis_distance(score(:,1:2), signal_class);
    fprintf('cluster distance  %.2f\n', mahalanobis_distance)

end



tic