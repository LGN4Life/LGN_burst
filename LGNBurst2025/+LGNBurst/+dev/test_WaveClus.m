%clear
reload_data = true;

fn = 'D:\AwakeData\Matlab\bet_160930_dark_006\continuous_channel_hp_3.mat';
spike_file = 'D:\AwakeData\Matlab\bet_160930_dark_006\spike_channel_6_2.mat' ;

if reload_data


hp = load(fn);

spike_data = load(spike_file);

% save data fro wave clus
data = hp.continuous_recording.Y;
spike_index = hp.continuous_recording.X;
sr = hp.continuous_recording.Fs;
formated_data =  'C:\Henry\My Publications\In Progress\LGN Burst\Spike2\test_wave_clus.mat';
save(formated_data,'data','spike_index','sr')


end
temp_hp =  hp.continuous_recording.Y;

%% set parameters
window_size = size(spike_data.SpikeWaveForms.wave_forms,2);
bin_size = hp.continuous_recording.interval;
pre_thresold_time = spike_data.SpikeWaveForms.pre_threshold_bins*bin_size;

waveform_bins =  (0:size(spike_data.SpikeWaveForms.wave_forms,2)-1)-spike_data.SpikeWaveForms.pre_threshold_bins;

waveform_x = bin_size*(waveform_bins); % time window for waveforms 


%% extract original waveforms from Spike2 spike times

[signal_waveforms, signal_spike_bins, signal_spike_bins_all] = UsBox.Spike.extract_spike_waveforms(hp.continuous_recording, spike_data.spike_times, window_size);

average_signal_wave_mark = mean(signal_waveforms);




fprintf('spike count  = %d\n', length(spike_data.spike_times))






%% remove signal spike bins from HP data

temp_hp(signal_spike_bins_all(:)) = 0;

figure(2),clf
subplot(2,1,1)
plot(hp.continuous_recording.X(signal_spike_bins+spike_data.SpikeWaveForms.pre_threshold_bins),hp.continuous_recording.Y(signal_spike_bins+spike_data.SpikeWaveForms.pre_threshold_bins),'r.','MarkerSize',24)
hold on
plot(hp.continuous_recording.X,hp.continuous_recording.Y,'k')
hold off
set(gca,'YLim',[-.2 .2])
set(gca,'xlim',[10 20])

subplot(2,1,2)


plot(hp.continuous_recording.X,temp_hp,'k')
hold off
set(gca,'YLim',[-.2 .2])
set(gca,'xlim',[10 20])


%% extract nonsignal waveforms using wave_clus

% set parameters
handles.par = set_parameters();
handles.par.stdmin = 2.5; 

handles.par.filename = formated_data;

data_handler = readInData(handles.par);

handles.par.fname_in = 'tmp_data_wc';                       % temporary filename used as input for SPC
handles.par.fname = ['data_' data_handler.nick_name];
handles.par.nick_name = data_handler.nick_name;
handles.par.fnamesave = handles.par.fname;                  %filename if "save clusters" button is pressed
handles.par.fnamespc = 'data_wc';
handles.par.spikes_file = data_handler.spikes_file;
handles.par = data_handler.update_par(handles.par);
check_WC_params(handles.par)


fprintf('Detecting spikes ...\n')
tic

[nonsignal_spikes, temp_aux_th, nonsignal_index]  = LGNBurst.threshold.amp_detect(temp_hp, handles.par);

fprintf('%d spikes detected, time = %.2f\n', length(nonsignal_index), toc)




nonsignal_spike_bins = nonsignal_index'+waveform_bins;
nonsignal_spike_times = hp.continuous_recording.Y(nonsignal_index);
nonsignal_waveforms = hp.continuous_recording.Y(nonsignal_spike_bins) ;


figure(3), clf
plot(waveform_x,mean(signal_waveforms),'r')
hold on
plot(waveform_x,mean(nonsignal_waveforms),'b')
hold off


figure(4),subplot(1,2,1), axis square, box off
plot(waveform_x, signal_waveforms(1:1000,:))
subplot(1,2,2), axis square, box off
plot(waveform_x, nonsignal_waveforms(1:1000,:))


%% combine signal and nonsignal data

all_waveforms = cat(1, signal_waveforms, nonsignal_waveforms);

all_spike_times = cat(1, spike_data.spike_times,nonsignal_spike_times);

all_index = cat(1, signal_spike_bins, nonsignal_index');

signal_class = nan(1,size(all_waveforms,1));
signal_class(1:size(signal_waveforms,1)) = ones;
signal_class(size(signal_waveforms,1)+1:end) = zeros;


%% calculate energy as is done in Schmitzer-Torbert 2004
all_energy = sum(all_waveforms.^2,2)/size(all_waveforms,2);
norm_waveforms = all_waveforms./all_energy;
%% PCA

[coeff,score,latent,tsquared,explained,mu] = pca(all_waveforms);

%% mahalanobis distance for signal vs nonsignal spikes
D_M = LGNBurst.threshold.mahalanobis_distance(score(:,1:2), signal_class);


figure(5), clf
hold on
plot(score(signal_class == 1,1),score(signal_class == 1,2),'.r')
plot(score(signal_class == 0,1),score(signal_class == 0,2),'.b')
hold off
title('PCA')


[cluster_index,C,sumd,D] = kmeans(score(:,:),2);


% signal spikes = signal_class == 1, idx == 1;
mislabel = signal_class == 0 & cluster_index' == 1;


figure(6), clf
hold on
plot(score(cluster_index == 1,1),score(cluster_index == 1,2),'.r')
plot(score(cluster_index == 2,1),score(cluster_index == 2,2),'.b')
hold off
title('k-means cluster')


figure(7),subplot(1,2,1), axis square,plot(waveform_x, all_waveforms(mislabel,:),'b')
set(gca,'ylim',[-.15 .3])
title('mislabled')
figure(7),subplot(1,2,2),plot(waveform_x, signal_waveforms(1:1000,:),'r')
set(gca,'ylim',[-.15 .3])
title('signal')



figure(8),clf
subplot(2,1,1)
plot(hp.continuous_recording.X(signal_spike_bins+spike_data.SpikeWaveForms.pre_threshold_bins),hp.continuous_recording.Y(signal_spike_bins+spike_data.SpikeWaveForms.pre_threshold_bins),'r.','MarkerSize',12)
hold on
plot(hp.continuous_recording.X,hp.continuous_recording.Y,'k')
hold off
set(gca,'YLim',[-.4 .4])
set(gca,'xlim',[10 20])

subplot(2,1,2)
plot(hp.continuous_recording.X(all_index(mislabel)),hp.continuous_recording.Y(all_index(mislabel)),'r.','MarkerSize',12)
hold on
plot(hp.continuous_recording.X,hp.continuous_recording.Y,'k')
hold off
set(gca,'YLim',[-.4 .4])

tic






