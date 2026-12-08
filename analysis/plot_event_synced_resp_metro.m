 %%%% average event-synced responses of electrodes and plot; combine elcs within a region

  %%% load resp_all_subjects first
  % loaded data must include resp, subs, and op (which includes epoch table that was used for time warping)
% 
paths = set_paths_metro(); load([paths.results, filesep, 'resp_all_subjects_beta.mat']) % load data
% paths = set_paths_metro(); load([paths.results, filesep, 'resp_all_subjects_hg.mat']) 
%
% close all

op.newfig = 1; 

% inclusion params
op.analyze_responsive_elcs_only = 1; 
op.analyze_tuned_elcs_only = 0;

op.min_events_per_elc = 1;  % Minimum number of occurrences of a specific event type required for an electrode's average trace to be included in regional aggregation
op.min_elcs_per_region = 1; 


%% parameter for filtering out which electrodes to plot
% op.tuning_param = 'p_min_stim_prep_prod';

% op.tuning_param = 'p_stim'; 
% op.tuning_param = 'p_delay'; 
op.tuning_param = 'p_speech'; 

% op.tuning_param = 'p_stim_metro';
% op.tuning_param = 'p_delay_metro';
% op.tuning_param = 'p_speech_metro';

%% choose sync-events to plot traces for
% evspec = {...
%     {},                    {{'type','word'},{'metro_speech',0}},  {};...
%     {},                    {{'type','word'},{'metro_speech',1}},  {};...
%     };

evspec = {...
    {},                    {{'type','syl'},{'metro_speech',0}},  {};...
    {},                    {{'type','syl'},{'metro_speech',1}},  {};...
    };

op.trace_spec = table(evspec(:,1), evspec(:,2), evspec(:,3),'Variablename',{'name','spec','color'}); 


% op.regions_to_plot  = {'SMC','IFG/IFS','Thal'};
op.regions_to_plot = {}; % plot all regions

% display params
op.sync_window_sec = []; % if empty, use the full window saved in resp table
op.smooth_windowsize_sec = 0.5; op.smooth_method = 'gaussian'; % Smoothing algorithm passed to MATLAB's smoothdata (e.g., 'gaussian', 'moving', 'lowess', 'sgolay').
op.trace_colors = 'lines'; % default colormap (e.g., 'lines', 'parula', 'turbo') or RGB matrix for custom event trace colors.... overridden by evspec.color
op.errorbar_alpha = 0.2; % Controls the transparency (FaceAlpha) of the shaded SEM error bar polygons.


%% ============ CALL MAIN FUNCTION ============
op.resptab_varname = 'speech'; % event-synced responses are in resp.disf and timing is in subs.disf
[synced_resp, op_out] = plot_event_synced_resp(resp, subs, op);