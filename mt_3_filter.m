%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Specify the directories containing the files required for normalization:
%
% MGT_OUT_DIR        Location for the concatenated Megatrack to be filtered
%
% DISSECTED_TRACTS   List of tracts virtually dissected. For each tract,
%   there should be a corresponding subdirectory inside MGT_OUT_DIR with
%   AND, NOT, CUT or EITHER_END subfolders containing the corresponding 
%   AND, NOT, CUT or EITHER_END ROIs from the virtual dissection.
%
% i.e.
%                                 3_OUT
%                                   |
%          ---------------------------------------------------
%          |                        |                        |
%    LEFT_ARCUATE             RIGHT_ARCUATE           CORPUS_CALLOSUM
%          |                        |                        |
%  ----------------         -----------------        -----------------
%  |   |   |      |         |   |   |       |        |   |   |       |
% AND NOT CUT EITHER_END   AND NOT CUT EITHER_END   AND NOT CUT EITHER_END
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Copyright (C) 2014-2026 Neuroimaging and Biophysics Lab - NBL
% Id: mt_3_filter.m  MegaTrack 2017-08-04
% Authors: Flavio Dell'Acqua, Luis Lacerda, Pedro Luque Laguna


% Set the megatrack dir if it's not already specified
if ~exist('MGT_BASE_DIR', 'var') || isempty(MGT_BASE_DIR)
    MGT_BASE_DIR = pwd();
end

disp('Starting mt_3_filter ...')


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Set up script's file names and variables
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

TRK_IN_DIR = [MGT_BASE_DIR, filesep, '0_TRK'];
MNI_DIR    = [MGT_BASE_DIR, filesep, '2_MNI'];

if exist('PRESET_FILTER', 'var') && ~isempty(PRESET_FILTER)
    if exist('MGT_OUT_DIR', 'var') && ~isempty(MGT_OUT_DIR)
        error('Cannot use both MGT_OUT_DIR and PRESET_FILTER.')
    end
    MGT_OUT_DIR = [MGT_BASE_DIR, filesep, '3_OUT_', PRESET_FILTER];
elseif ~exist('MGT_OUT_DIR', 'var') || isempty(MGT_OUT_DIR)
    MGT_OUT_DIR = [MGT_BASE_DIR, filesep, '3_OUT'];
else
    MGT_OUT_DIR = NBL_fullpath(MGT_OUT_DIR);
end

if ~exist('DISSECTED_TRACTS', 'var') || isempty(DISSECTED_TRACTS)
    d = dir(MGT_OUT_DIR);
    isub = [d(:).isdir]; % returns logical vector
    DISSECTED_TRACTS = {d(isub).name}';
    DISSECTED_TRACTS(ismember(DISSECTED_TRACTS,{'.','..','MNI_PREFILT'})) = [];
end

if ~exist('REMOVE_SUBJECT_OUTLIERS','var') || isempty(REMOVE_SUBJECT_OUTLIERS)
    REMOVE_SUBJECT_OUTLIERS = 0;
end

if ~exist('REMOVE_GROUP_OUTLIERS','var') || isempty(REMOVE_GROUP_OUTLIERS)
    REMOVE_GROUP_OUTLIERS = 0;
end

if ~exist('GET_RESIDUAL', 'var') || isempty(GET_RESIDUAL)
    GET_RESIDUAL = 0;
end

if ~exist('SYMSPLIT','var') || isempty(SYMSPLIT) || SYMSPLIT==0
    SYMSPLIT = 0;
else
    SYMSPLIT = 1;
end

if ~exist('parNumWork','var') || isempty(parNumWork)
    parNumWork = 0;
end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Finally, iterate through each dissection to produce a disssected
% MegaTrack by filtering it using the corresponding ROIs.
% If concatenation (step 2) was run using the symmetric flipping option,
% then we should take this into consideration when producing the output in
% native space. For each dissection, we will create a new directory to
% store the output for each hemisphere. 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

for i=1:numel(DISSECTED_TRACTS)
    dissection = DISSECTED_TRACTS{i};
    prefilter_mni_dir = [MGT_OUT_DIR, filesep, 'MNI_PREFILT'];
    
    dissectDirLH = [MGT_OUT_DIR, filesep, dissection, '_LH'];
    dissectDirRH = [MGT_OUT_DIR, filesep, dissection, '_RH'];
    
    % MNI.
    disp(['Dissecting ',dissection,' from MNI trk in ',MNI_DIR]);
    mt_dissect_mni_tracks(prefilter_mni_dir, MGT_OUT_DIR, dissection, GET_RESIDUAL, REMOVE_SUBJECT_OUTLIERS, parNumWork, SYMSPLIT, MNI_DIR);
    
    % Native.
    disp(['Dissecting ',dissection,' from native trk in ',MNI_DIR]);
    mt_dissect_native_tracks(TRK_IN_DIR, MGT_OUT_DIR, dissection, parNumWork, SYMSPLIT);
    
    % Megatrack.
    disp(['Dissecting ',dissection,' from ',MGT_OUT_DIR,filesep,'Megatrack.trk']);
    mt_filter_megatrack(MGT_OUT_DIR, 'Megatrack', dissection, GET_RESIDUAL);
    
    % Concatenate.
    mt_concat_megatrack_dissections(MGT_OUT_DIR, 'Megatrack', dissection, GET_RESIDUAL, REMOVE_SUBJECT_OUTLIERS);
    
    % Clean.
    if GET_RESIDUAL == 1
        mt_clean_megatrack_residual(MGT_OUT_DIR, dissection, GET_RESIDUAL)
    end
    
    if REMOVE_GROUP_OUTLIERS == 1
        mt_filter_megatrack_outliers(MGT_OUT_DIR, 'Megatrack', dissection)
    end
end

cd(MGT_BASE_DIR);
