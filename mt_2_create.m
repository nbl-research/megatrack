%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Specify the directories containing the files required for normalization:
%
% STD_DIR         Location of normalized .trk files to be concatenated
%
% MGT_OUT_DIR     Location to place the Megatrack and log files
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Copyright (C) 2014-2026 Neuroimaging and Biophysics Lab - NBL
% Id: mt_2_create.m  MegaTrack 2017-08-04
% Authors: Flavio Dell'Acqua, Luis Lacerda, Pedro Luque Laguna


% Set the megatrack dir if it's not already specified
if ~exist('MGT_BASE_DIR', 'var') || isempty(MGT_BASE_DIR)
    MGT_BASE_DIR = pwd();
end

% NBLDIR = getenv('NBLDIR');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Set up script's file names and variables
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

MGT_NAME    = 'Megatrack';
TRK_IN_DIR  = [MGT_BASE_DIR, filesep, '0_TRK'];
STD_DIR     = [MGT_BASE_DIR, filesep, '2_MNI'];


% Check file structure
if ~isdir(STD_DIR)
    disp('MNI data folder ''2_MNI'' not found!');
    return
end

disp('Starting mt_2_create ...')

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Set up the ROI/NOTROI masks for prefiltering the Megatrack
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% % % AND_prefilt   = fullfile(NBLDIR,'data','REF','Template_T1_ero_mask.nii');
% % % NOT_prefilt   = fullfile(NBLDIR,'data','REF','Template_T1_ero_mask_NOT.nii');
% % % END_prefilt   = fullfile(NBLDIR,'data','REF','MNI_cerebral_WM_1mm_erox4gauss1.nii');

if ~exist('USEPREFILT', 'var') || isempty(USEPREFILT)
    USEPREFILT = 0;
end

if ~exist('COMPRESS', 'var') || isempty(COMPRESS)
    COMPRESS = 0;
end

if ~exist('GET_RESIDUAL', 'var') || isempty(GET_RESIDUAL)
    GET_RESIDUAL = 0;
end

if exist('PRESET_FILTER', 'var') && ~isempty(PRESET_FILTER)
    AND_prefilt = fullfile(MGT_BASE_DIR, '2_PRESET_FILTERS', PRESET_FILTER, [PRESET_FILTER, '_AND_FILTER.nii']);
    NOT_prefilt = fullfile(MGT_BASE_DIR, '2_PRESET_FILTERS', PRESET_FILTER, [PRESET_FILTER, '_NOT_FILTER.nii']);
    END_prefilt = fullfile(MGT_BASE_DIR, '2_PRESET_FILTERS', PRESET_FILTER, [PRESET_FILTER, '_END_FILTER.nii']);
    EITHER_END1_prefilt = fullfile(MGT_BASE_DIR, '2_PRESET_FILTERS', PRESET_FILTER, [PRESET_FILTER, '_EITHER_END1_FILTER.nii']);
    EITHER_END2_prefilt = fullfile(MGT_BASE_DIR, '2_PRESET_FILTERS', PRESET_FILTER, [PRESET_FILTER, '_EITHER_END2_FILTER.nii']);
    BOTH_ENDS_prefilt   = fullfile(MGT_BASE_DIR, '2_PRESET_FILTERS', PRESET_FILTER, [PRESET_FILTER, '_BOTH_ENDS_FILTER.nii']);
else
    AND_prefilt = [];
    NOT_prefilt = [];
    END_prefilt = [];
    EITHER_END1_prefilt = [];
    EITHER_END2_prefilt = [];
    BOTH_ENDS_prefilt = [];
end

if exist('PREFILT_MASK', 'var') && ~isempty(PREFILT_MASK)
    AND_prefilt = PREFILT_MASK;
end

if exist('SYMFLIP','var') && ~isempty(SYMFLIP) && SYMFLIP ~= 0
    SYMFLIP = true;
else
    SYMFLIP = false;
end

if exist('SYMPLANE', 'var') && ~isempty(SYMPLANE)
    if SYMPLANE == 'X'
        SYMPLANE = [0,0,0,1,0,0];
    elseif SYMPLANE == 'Y'
        SYMPLANE = [0,0,0,0,1,0];
    elseif SYMPLANE == 'Z'
        SYMPLANE = [0,0,0,0,0,1];
    else
        SYMPLANE = SYMPLANE; %#ok
    end
else
    SYMPLANE = [];
    CENTER = [];
end

[ANDROI] = [];
[NOTROI] = [];
[NEITHER_END_ROI] = [];
[EITHER_END1_ROI] = [];
[EITHER_END2_ROI] = [];
[BOTH_ENDS_ROI]   = [];

if USEPREFILT == 1  %include only a portion of all tractogram
    disp('Prefiltering Megatrack ...');
%     if ~exist(AND_prefilt, 'file')  && ~exist(NOT_prefilt, 'file') && ~exist(END_prefilt, 'file') && ~ (exist(EITHER_END1_prefilt, 'file') && exist(EITHER_END2_prefilt, 'file'))
    if ~isequal(NBL_load_nii(AND_prefilt,'exist'),1)  ...
    && ~isequal(NBL_load_nii(NOT_prefilt,'exist'),1) ...
    && ~isequal(NBL_load_nii(END_prefilt,'exist'),1) ...
    && ~isequal(NBL_load_nii(EITHER_END1_prefilt,'exist'),1) ...
    && ~isequal(NBL_load_nii(EITHER_END2_prefilt,'exist'),1) ...
    && ~isequal(NBL_load_nii(BOTH_ENDS_prefilt,'exist'),1)
        disp('Prefilter ROIs not found (at least one ROI required)');
        disp(['Not found: ', AND_prefilt]);
        disp(['Not found: ', NOT_prefilt]);
        disp(['Not found: ', NOT_prefilt]);
        disp(['Not found: ', EITHER_END1_prefilt]);
        disp(['Not found: ', EITHER_END2_prefilt]);
        disp(['Not found: ', BOTH_ENDS_prefilt]);
        return;
    end
    if isequal(NBL_load_nii(AND_prefilt,'exist'),1)
        [ANDROI] = NBL_load_roi(AND_prefilt,0);
        disp(['Prefilter using AND ROI: ', AND_prefilt]);
    end
    if isequal(NBL_load_nii(NOT_prefilt,'exist'),1)
        [NOTROI] = NBL_load_roi(NOT_prefilt,0);
        disp(['Prefilter using NOT ROI: ', NOT_prefilt]);
    end
    if isequal(NBL_load_nii(END_prefilt,'exist'),1)
        [NEITHER_END_ROI] = NBL_load_roi(END_prefilt,0);
        disp(['Prefilter using END ROI: ', END_prefilt]);
    end
    if isequal(NBL_load_nii(EITHER_END1_prefilt,'exist'),1)
        [EITHER_END1_ROI] = NBL_load_roi(EITHER_END1_prefilt,0);
        disp(['Prefilter using EITHER_END1 ROI: ', EITHER_END1_prefilt]);
    end
    if isequal(NBL_load_nii(EITHER_END2_prefilt,'exist'),1)
        [EITHER_END2_ROI] = NBL_load_roi(EITHER_END2_prefilt,0);
        disp(['Prefilter using EITHER_END2 ROI: ', EITHER_END2_prefilt]);
    end
    if isequal(NBL_load_nii(BOTH_ENDS_prefilt,'exist'),1)
        [BOTH_ENDS_ROI] = NBL_load_roi(BOTH_ENDS_prefilt,0);
        disp(['Prefilter using BOTH_ENDS ROI: ', BOTH_ENDS_prefilt]);
    end

end


% Set ouput dir
if exist('MGT_OUT_DIR', 'var') && ~isempty(MGT_OUT_DIR)
    MGT_OUT_DIR = NBL_fullpath(MGT_OUT_DIR);
elseif exist('PRESET_FILTER', 'var') && ~isempty(PRESET_FILTER)
    MGT_OUT_DIR = [MGT_BASE_DIR, filesep, '3_OUT_', PRESET_FILTER];
else
    MGT_OUT_DIR = [MGT_BASE_DIR, filesep, '3_OUT'];
end

if ~isdir(MGT_OUT_DIR)
    mkdir(MGT_OUT_DIR);
end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Build up a cell array of data structures containing the trk file names
% to concatenate in the Megatrack
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if ~exist('demographic_list','var') || isempty(demographic_list)
    demographic_list = [TRK_IN_DIR, filesep, 'demographic_list.txt'];
end

trk_count = 0;

% Use the trk files in the demographic subset if the demographic txt file
% exists. Otherwise, use all the subjects in the 0_TRK
if exist(demographic_list,'file') == 2
    [~,subjects] = system(['awk ''/^.*\.trk$/'' ', ... % lines ending in trk
        demographic_list,' | awk ''''!''/^#.*/''']); % filter out lines starting with #
    subjects = textscan(subjects,'%s');
    for i=1:length(subjects{1})
        trk_count = trk_count+1;
        trkname   = cell2mat(subjects{1}(i));
        data.trkname{trk_count} = trkname;
    end
else
    cd(TRK_IN_DIR);
    A = dir;
    dirlength = length(A);
%     ix = randperm(dirlength);
%     A = A(ix);
    for i=1:dirlength
        if ~A(i).isdir
            if strcmp(A(i).name(end-3:end),'.trk')
                trk_count = trk_count+1;
                data.trkname{trk_count} = A(i).name;
            end
        end
    end
end

for trk_count = 1:length(data.trkname)
    trkname = data.trkname{trk_count} %#ok
    subjectname = trkname(1:end-4);
    data.subj_no{trk_count}   = trk_count;
    data.subj_name{trk_count} = subjectname;
    data.trk_name{trk_count}  = fullfile(STD_DIR,[subjectname, '_MNI.trk']);
    data.trk_name_compressed{trk_count} = fullfile(STD_DIR,[subjectname,'_MNI_Compressed.trk']);
end


% cd(TRK_IN_DIR)
% A=dir;
% dirlength=length(A);
% trk_count=0;
% for i=1:dirlength
%     if ~A(i).isdir
%         if strcmp(A(i).name(end-3:end),'.trk')
%             trk_count     = trk_count+1;
%             trk_name       = A(i).name;
%             subjectname   = trk_name(1:end-4);
%             data.subj_no{trk_count}      =trk_count;
%             data.subj_name{trk_count}    =subjectname;
%             data.trk_name{trk_count}     =fullfile(STD_DIR,[subjectname, '_MNI.trk']);
%             data.trk_name_compressed{trk_count} =fullfile(STD_DIR,[subjectname,'_MNI_Compressed.trk']);
%         end
%     end
% end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Finally, concatenate the normalized .trk files included in data into a
% big Megatrack using the ROI/NOTROI as filters. The mt_create_megatrack
% function will save the final Megatrack.trk file and Megatrack.nii density
% map, save the concatenated info into .txt and .mat log files in the
% target directory.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

mt_create_megatrack(data, MGT_OUT_DIR, MGT_NAME, ANDROI, NOTROI, EITHER_END1_ROI, EITHER_END2_ROI, NEITHER_END_ROI, BOTH_ENDS_ROI, SYMPLANE, COMPRESS, GET_RESIDUAL, SYMFLIP);

cd(MGT_BASE_DIR);





