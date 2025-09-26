function batch_spike_threshold(data_set)

matlab_directory = 'D:\AwakeData\Matlab\';

for file_index = 1:length(data_set.FileName)
    tic

    fprintf('%d\n',file_index)
    current_folder = [matlab_directory data_set.FileName{file_index} '\'];
    fprintf('File: %s:\n',char(data_set.FileName{file_index}))

    fprintf('Iso quality: %d:\n',data_set.WaveMarkGrade(file_index))
    
    %% load current file
    load([current_folder 'parameters'])
    continuous_file = ['continuous_channel_hp_' num2str(data_set.ContinuousChannel(file_index))];
    spike_file = sprintf('spike_channel_%d_%d', data_set.SpikeChannel(file_index),data_set.WaveMark(file_index));

    load([current_folder continuous_file],'continuous_recording');
    spike_data = load([current_folder spike_file]);

    %% restrict to valid time range
    spike_data = UsBox.Spike.valid_spike_times(spike_data, data_set.TimeRange{file_index});


    mahalanobis_distance = LGNBurst.threshold.spike_cluster_quant(spike_data, continuous_recording);
    


end