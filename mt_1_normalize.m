%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Specify the directories containing the *.trk and *.nii.gz files required
% for normalization of tractography datasets
%
% TRK_IN_DIR     Input .trk tractography files and associated images.
%
% STD_DIR        Location where to save the new normalized .trk files
%
% T1_DIR         T1 images used by Native->T1->Template transformation
%
% TEMPLATE       Template image used by Native->T1->Template
%
% TMP_DIR        Folder with the affine2t1, affine2mni and warp files for
%                the Native->T1->Template transformation of the .trk
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Copyright (C) 2014-2026 Neuroimaging and Biophysics Lab - NBL
% Id: mt_1_normalize.m  MegaTrack 2020-03-24
% Authors: Flavio Dell'Acqua, Luis Lacerda, Pedro Luque Laguna, Ahmad Beyh


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Define running options and some other defaults.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%% Define base directory for MegaTrack.
if ~exist('MGT_BASE_DIR', 'var')
    MGT_BASE_DIR = pwd();
end

%%% Are we using git (not NBLTools installed module)?
useGit = 0;
NBLDIR = getenv('NBLDIR');
if isempty(NBLDIR)
    useGit  = 1;
    gitData = '~/git/nbl_git_data'; % REF data will be here.
end

%%% Define MegaTrack data directories. 
TRK_IN_DIR = fullfile(MGT_BASE_DIR, '0_TRK');
T1_DIR     = fullfile(MGT_BASE_DIR, '0_T1');
TMP_DIR    = fullfile(MGT_BASE_DIR, '1_TMP');
STD_DIR    = fullfile(MGT_BASE_DIR, '2_MNI');

disp('Starting mt_1_norm ...')

if ~exist( STD_DIR, 'dir'), mkdir(STD_DIR); end

%%% Which image are we using to define native space?
if ~exist('NATIVE_BRAIN_TAG', 'var')
    NATIVE_BRAIN_TAG = 'T1_rgst_brain';
end

if ~exist('T1_TAG', 'var')
    T1_TAG = [];
end

%%% Which template are we using?
if ~exist('TEMPLATE', 'var')
    TEMPLATE='Template_T1_brain.nii';
    if ~useGit
        TEMPLATE = fullfile(NBLDIR,'data','REF',TEMPLATE);
    else
        TEMPLATE = fullfile(gitData,'data','REF',TEMPLATE);
    end
else
    [TD,TN,TE] = NBL_nii_fileparts(TEMPLATE);
    TEMPLATE   = fullfile(TD, [TN TE]);
end

STD = 'MNI'; % used as suffix for files in template space.

%%% Are we applying transformations produced by ANTs/TORTOISE?
if ~exist('antsWarp', 'var') || isempty(antsWarp)
    antsWarp = 0;
else
    antsWarp = 1;
end

%%% If applying two-step reg via T1, are we doing affine only?
if ~exist('native2t1Method','var') || isempty(native2t1Method)
    native2t1Method = 'full';
end

%%% How many workers in parpool?
if ~exist('parNumWork','var') || isempty(parNumWork)
    parNumWork = 0; % i.e., use Matlab defaults.
end

%%% Fiber compression error tolerance.
if ~exist('compression_tolerance','var') || isempty(compression_tolerance)
    compression_tolerance = 0.4;
end

%%% Keep intermediate files produced while normalising? (E.g., we save a
%%% temporary trk without scalars to apply fibercompression).
if ~exist('keepDebugFiles','var') || isempty(keepDebugFiles) || ~keepDebugFiles
    keepDebugFiles = 0;
else
    keepDebugFiles = 1;
end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Build up a cell array of data structures containing file names required
% for the trk normalisation (image and transformation files).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%% The user can specify which file to use for demographic filtering. This
%%% section will be expanded in the future to include better filtering,
%%% such as specifying age or sex in the mgtk command.
%%% Use the trk files in the demographic subset if the demographic txt file
%%% exists. Otherwise, use all the subjects in the 0_TRK.

if ~exist('demographic_list','var') || isempty(demographic_list)
    demographic_list = [TRK_IN_DIR, filesep, 'demographic_list.txt'];
end

trk_count = 0;
if exist(demographic_list,'file')==2
    
    [~,subjects] = system(['awk ''/^.*\.trk$/'' ',demographic_list,' | awk ''''!''/^#.*/''']); % filter out lines starting with #
    % ^^^ This line is unneccasrily complicated and depends on OS. 
    %     Better read list first and easily filter out comments within Matlab.
    
    subjects = textscan(subjects,'%s');
    for i = 1:length(subjects{1})
        trk_count = trk_count+1;
        trkname = cell2mat(subjects{1}(i));
        data.trkname{trk_count} = trkname;
    end
else
    cd(TRK_IN_DIR);
    A = dir;
    dirlength = length(A);
    for i = 1:dirlength
        if ~A(i).isdir
            if strcmp(A(i).name(end-3:end),'.trk')
                trk_count = trk_count+1;
                data.trkname{trk_count} = A(i).name;
            end
        end
    end
end

%%% Define file names for each subject.
for trk_count = 1:length(data.trkname)
    
    trkname = data.trkname{trk_count};
    subjectname = trkname(1:end-4);
    data.input_trk{trk_count}           = fullfile(TRK_IN_DIR,trkname);
    data.mni_affine_trk{trk_count}      = fullfile(STD_DIR,[subjectname,'_',STD,'_affine.trk']);
    data.output_trk{trk_count}          = fullfile(STD_DIR,[subjectname,'_',STD,'.trk']);
    data.t1_trk{trk_count}              = fullfile(TMP_DIR,[subjectname,'_T1.trk']);
    data.t1_affine_trk{trk_count}       = fullfile(TMP_DIR,[subjectname,'_affine_T1.trk']);
    data.comp_input_trk{trk_count}      = fullfile(TMP_DIR,[subjectname,'_Compressed.trk']);
    data.comp_mni_affine_trk{trk_count} = fullfile(STD_DIR,[subjectname,'_',STD,'_affine_Compressed.trk']);
    data.comp_output_trk{trk_count}     = fullfile(STD_DIR,[subjectname,'_',STD,'_Compressed.trk']);
    data.comp_t1_trk{trk_count}         = fullfile(TMP_DIR,[subjectname,'_T1_Compressed.trk']);
    data.comp_t1_affine_trk{trk_count}  = fullfile(TMP_DIR,[subjectname,'_affine_T1_Compressed.trk']);
    data.native_nii{trk_count}          = fullfile(TRK_IN_DIR,[subjectname,'_', NATIVE_BRAIN_TAG,'.nii.gz']);
    data.affine2mni{trk_count}          = fullfile(TMP_DIR,[subjectname,'_affine2mni.mat']);
    data.warp2mni{trk_count}            = fullfile(TMP_DIR,[subjectname,'_warp2mni.nii.gz']);
    
    if isempty(T1_TAG)
        data.struct_nii{trk_count} = [];
        data.affine2t1{trk_count}  = [];
        data.warp2t1{trk_count}    = [];
    else
        data.struct_nii{trk_count} = fullfile(T1_DIR,[subjectname,'_', T1_TAG,'.nii.gz']);
        data.affine2t1{trk_count}  = fullfile(TMP_DIR,[subjectname,'_affine2t1.mat']);
        if strcmp(native2t1Method,'full')
            data.warp2t1{trk_count} = fullfile(TMP_DIR,[subjectname,'_warp2t1.nii.gz']);
        else
            data.warp2t1{trk_count}     = [];
            data.t1_trk{trk_count}      = data.t1_affine_trk{trk_count};
            data.comp_t1_trk{trk_count} = data.comp_t1_affine_trk{trk_count};
        end
    end
    
end

%%% Go to the base directory and do next steps from there.
cd(MGT_BASE_DIR);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Iterate through the selected trk files to apply  affine transformations 
%%% (affine2mni) followed by a final warp transformation (warp2mni).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%% Enable scalar removal because we need it to run fibercompression.
remove_scalar = 1;

%%% Start parpool with desired number of workers.
NBL_parpool(parNumWork);

%%% Start normalising...
parfor k = 1:trk_count
% for k = 1:trk_count
    
    %%% Normalise native trk. The normalised trk is written to file and
    %%% also passed into variables here for the next step.
    [NORM_INFO, NORM_TRACTS] = mt_normalize_track(data.input_trk{k}, ...
                                                  data.mni_affine_trk{k}, ...
                                                  data.output_trk{k}, ...
                                                  data.t1_affine_trk{k}, ...
                                                  data.t1_trk{k}, ...
                                                  data.native_nii{k}, ...
                                                  data.struct_nii{k}, ...
                                                  TEMPLATE, ...
                                                  data.affine2t1{k}, ...
                                                  data.affine2mni{k}, ...
                                                  data.warp2t1{k}, ...
                                                  data.warp2mni{k}, ...
                                                  remove_scalar, ...
                                                  antsWarp);
    
    %%% Compress normalised trk.
    if COMPRESS == 1 
        
        if exist(data.comp_output_trk{k},'file') == 2
            disp(['Compressed trk file ', data.comp_output_trk{k}, ' already generated.'])
        else
            
            if isempty(NORM_INFO)
                NBL_compress_trk(data.output_trk{k}, data.comp_output_trk{k}, compression_tolerance);
            else
                NBL_compress_trk_noFile(NORM_INFO, NORM_TRACTS, data.output_trk{k}, data.comp_output_trk{k}, compression_tolerance);
            end
            
        end
    end
    
    %%% Remove intermediate files if no debugging is required.
    if ~keepDebugFiles
        debugFiles    = cell(4,1);
        debugFiles{1} = data.mni_affine_trk{k};
        debugFiles{2} = data.t1_affine_trk{k};
        debugFiles{3} = data.comp_mni_affine_trk{k};
        debugFiles{4} = data.comp_t1_affine_trk{k};
        debugFiles{5} = data.t1_trk{k};
        for rmIndex = 1:numel(debugFiles)
            if exist(debugFiles{rmIndex}, 'file') == 2
                delete(debugFiles{rmIndex})
            end
        end
    end
    
end

%%% END OF SCRIPT %%%
