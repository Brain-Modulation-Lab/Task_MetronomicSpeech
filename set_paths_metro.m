function [paths, compname] = set_paths_metro(op,paths)

op.task = 'metro';
op.task_dir_name = 'Task_MetronomicSpeech'; 

% if a paths variable wasn't provided, create a new one
if ~exist('paths','var')
    paths = struct; 
end

compname = getenv('COMPUTERNAME'); % might not work on non-windows machines
%% determine which computer and set appropriate paths
if any([strcmp(compname,'BML-ALIENWARE2'), strcmp(compname,'677-GUE-WD-0013')])
   analysis_paths = {};

   switch compname 
       case 'BML-ALIENWARE2'
             % intraop/prep rig - task computer, no analysis to be done - add only minimal paths
            add_analysis_paths = 0; 
            paths.task       = fullfile('D:','Task',op.task_dir_name); 
            paths.data = 'D:\DBS'; 
            paths.sourcedata = 'D:\DBS\sourcedata';
            analayis_paths = {};
        case '677-GUE-WD-0013' % Guenther lab soundbooth computer
            paths.data = 'C:\Task_MetronomicSpeech_sourcedata';
            paths.task = fullfile('C:',op.task_dir_name); 
   end
else % analysis computers - need to add more paths
    switch compname
        case {'677-GUE-WL-0010','677-GUE-WL-0012','AMSMEIER'}  % AM Thinkpad X1 laptops, strix laptop
            paths.code = 'C:\docs\code'; 
            paths.data = 'Y:\DBS'; % mapped drive
            paths.task       = [paths.code, filesep, 'Task_MetronomicSpeech']; 
            paths.bml = [paths.code, filesep, 'bml']; % RM Richardson lab toolbox

        case    'NSSBML01' % Turbo - used via remote desktop protocol
            paths.code = 'Y:\Documents\Code'; 
            paths.task = [paths.code, filesep, 'Task_MetronomicSpeech']; 
            paths.data = 'Y:\DBS'; % mapped drive
            paths.bml = 'C:\Program Files\Brain-Modulation-Lab\bml'; 

        otherwise 
            error('unknown computer')
    end

    %% common paths for analysis
    paths.analysis_code = [paths.task, filesep, 'analysis']; % code for metro task analysis

    % data paths
    paths.der = [paths.data filesep 'derivatives'];
    paths.src = [paths.data filesep 'sourcedata'];
    paths.results = [paths.data, filesep, 'groupanalyses', filesep, 'task-',op.task];

    % external toolboxes
    paths.ieeg_ft_funcs_am = [paths.code filesep 'ieeg_ft_funcs_am']; % ieeg processing code shared across AM projects
    paths.fieldtrip_code = [paths.ieeg_ft_funcs_am, filesep, 'preprocessing', filesep, 'fieldtrip-master-rd'];  % modified version for optimized filter functions for preprocessing     
    paths.spm = [paths.code, filesep, 'spm12']; %%%% 

    % add these paths only if we are not on the intraop rig computer
    analysis_paths =  {paths.task;...
        paths.analysis_code;...
%         [paths.task, filesep, 'util'];...
        % paths.spm;... %%%% 
        paths.fieldtrip_code;... % needed for preproc step A04
        paths.ieeg_ft_funcs_am;...
        paths.bml
        };
    %%
end

paths.sourcedata = [paths.data, filesep, 'sourcedata']; 
paths.stim = [paths.task, filesep, 'stimuli'];
paths.code_exp_scripts = [paths.task, filesep, 'scripts'];
paths.code_analysis = [paths.task, filesep, 'analysis'];

% paths to add regardless of computer
paths_to_add = [analysis_paths;...
    paths.task;...
    paths.stim;...
    paths.code_exp_scripts;...
    paths.code_analysis;...
    [paths.code_analysis, filesep, 'preprocessing'];...
    ];

 addpath(paths_to_add{:});
 if exist('ieeg_am_defaults.m','file'); ieeg_am_defaults(); end

 if exist('bml_defaults.m','file')
     bml_defaults() % set bml path
 end


% % % if more details are provided, output relevant paths

if exist('op','var')
    if isfield(op,'sub') % if sub specified
        paths.src_sub = [paths.data, filesep,'sourcedata', filesep, 'sub-',op.sub]; 
        paths.der_sub = [paths.data, filesep, 'derivatives', filesep, 'sub-',op.sub]; 
        paths.annot = [paths.der_sub, filesep, 'annot']; 
        paths.runs_table = [paths.annot, filesep, 'sub-',op.sub, '_runs.tsv'];
        % paths.landmarks_file = [paths.annot filesep, ]; 
        paths.trial_audio = [paths.der_sub, filesep, 'trial-audio']; 
        paths.preproc = [paths.der_sub, filesep, 'preproc']; 
        paths.fieldtrip_data = [paths.der_sub, filesep, 'fieldtrip']; 
        paths.electrodes = [paths.annot, filesep, 'sub-',op.sub, '_electrodes.tsv']; 

        if isfield(op,'ses') % if session specified
            paths.src_ses = [paths.src_sub, filesep,'ses-',op.ses]; 
            paths.src_task = [paths.src_ses, filesep, 'task'];
            paths.src_audio = [paths.src_ses, filesep, 'audio'];
            paths.der_annot_trials = [paths.annot, filesep, 'sub-',op.sub, '_ses-',op.ses, '_task-',op.task, '_annot-trials.tsv']; 
            paths.trials_beh = [paths.annot, filesep, 'sub-',op.sub, '_ses-',op.ses, '_task-',op.task, '_trials-beh.tsv']; % behavioral annotations; .mat and not tsv because of complex data types
            paths.speech_events = [paths.annot, filesep, 'sub-',op.sub, '_ses-',op.ses, '_task-',op.task, '_speech-events.tsv']; % each row of this is an event, not a trial; contains all manual annotations
            paths.landmarks_file = [paths.annot filesep 'sub-' op.sub, '_ses-', op.ses,  '_sync-landmarks.tsv']; 
            paths.sync_ses = [paths.annot, filesep, 'sub-',op.sub, '_ses-',op.ses, '_sync.tsv']; 
            paths.artifact_manual = [paths.annot, filesep, 'sub-',op.sub, '_ses-',op.ses, '_task-',op.task, '_artifact-manual.tsv'];  
            paths.ft_file_prefix = [paths.fieldtrip_data, filesep, 'sub-', op.sub, '_ses-' op.ses '_task-' op.task, '_ft-']; % string (including filepath) at beginning of all fieldtrip filenames for this subject

                if isfield(op,'run') % if run specified
                    if ischar(op.run)
                        op.runstr = op.run;
                        op.run = str2double(op.runstr); 
                    elseif isnumeric(op.run)
                        op.runstr = sprintf('%02.0f', op.run); % expect run string as 2 digits; zero pad
                    else
                        error('unrecognized run label format - should be string or number')
                    end

                    %%%% the following string gets used in a variety of files associated with this run
                    paths.filestr = ['sub-',op.sub, '_ses-',op.ses, '_task-',op.task, '_run-',num2str(op.runstr), '_']; 

                    paths.src_trials = [paths.src_task, filesep, paths.filestr 'trials.xlsx'];   % trials file generated by experimental task script
                    paths.src_events = [paths.src_task, filesep, paths.filestr 'events.xlsx'];  % events file generated by experimental task script

                    % folder holding trialwise audio for this run and trial table file for keeping track of these audiofiles 
                    %%% we need to append to these if there are multiple such folders - one per mic channel
                    paths.trial_audio_run = [paths.trial_audio, filesep, 'ses-',op.ses, '_task-',op.task,'_run-',num2str(op.run)]; 
                    paths.trials_audiofiles = [paths.trial_audio, paths.filestr, 'audiofiles.xlsx'];

                    % trial boundary adjustments - gets created during create_sync_landmark_tables.m
                    % .... gets used during audio/video trial cutting
                    %%% note that these adjustments will not change any subsequent statistical analyses....
                    %%% ... they change where the trial-wise audio/video files will be cut to make it easier to do annotations
                    %%% generally this will be useful for when the sub answers early and you want the file to start earlier
                    paths.trialfile_boundary_adjustments = [paths.trial_audio, filesep, paths.filestr, 'boundary_adjustments.tsv'];

                end
        end
    end
end