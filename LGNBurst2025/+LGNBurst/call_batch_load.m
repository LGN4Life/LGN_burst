

all_alert_monkey_lgn = LGNBurst.SQL.get_all_lgn(conn);

params.filter = struct;
params.filter_hp = struct;

params.batchload.start_index = n;
params.batchload.end_index= n;%size(all_alert_monkey_lgn,1);
params.batchload.test_mode = false;
params.tuning.pre_window = -1;
params.tuning.bin_size =  0.020;
params.tuning.smooth_flag = true; 
params.tuning.fig_num = 1;
params.tuning.fig_num = 1;
params.batchload.load_spike_waveform = true;
%params.reload_spikes_only = true;
missing_files = UsBox.ProjectManagement.Load.BatchLoad(all_alert_monkey_lgn,database_info,params);