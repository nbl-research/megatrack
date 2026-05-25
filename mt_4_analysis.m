%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% MGT_OUT_DIR        Location for the concatenated Megatrack to be filtered 
%
% DISSECTED_TRACTS   List of tracts virtually dissected. For each tract,
%   there should be a corresponding subdirectory inside MGT_OUT_DIR with
%   AND,NOT and CUT subfolders containing the corresponding AND, NOT and
%   CUT ROIs from the virtual dissection. 
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Copyright (C) 2014-2026 Neuroimaging and Biophysics Lab - NBL
% Id: mt_4_analysis.m  MegaTrack 2017-08-04
% Authors: Flavio Dell'Acqua, Luis Lacerda, Pedro Luque Laguna

% Set the megatrack dir if it's not already specified
if ~exist('MGT_BASE_DIR', 'var')
    MGT_BASE_DIR = pwd();
end

disp('Starting mt_4_analysis ...')

TRK_IN_DIR = [MGT_BASE_DIR, filesep, '0_TRK'];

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
    isub = [d(:).isdir]; %# returns logical vector
    DISSECTED_TRACTS = {d(isub).name}';
    DISSECTED_TRACTS(ismember(DISSECTED_TRACTS,{'.','..','MNI_PREFILT'})) = [];
end
if isempty(DISSECTED_TRACTS)
    error('No dissections found or specified!')
end
emptyDissections = cellfun(@(x) isempty(x), DISSECTED_TRACTS);
DISSECTED_TRACTS(emptyDissections) = [];

if ~exist('SYMFLIP','var') || isempty(SYMFLIP) || SYMFLIP==0
    SYMFLIP = 0;
else
    SYMFLIP = 1;
end

if SYMFLIP
    combinedDirs = false(numel(DISSECTED_TRACTS),1);
    for d = 1:numel(DISSECTED_TRACTS)
        if ~strcmp(DISSECTED_TRACTS{d}(end-2:end),'_LH') && ~strcmp(DISSECTED_TRACTS{d}(end-2:end),'_RH')
            combinedDirs(d) = true;
        end
    end
    DISSECTED_TRACTS(combinedDirs) = [];
end
        

if ~exist('METRICS', 'var') || isempty(METRICS)
    METRICS = [];
else
    emptyMetrics = cellfun(@(x) isempty(x), METRICS);
    METRICS(emptyMetrics) = [];
end

if ~exist('NO_OUTLIERS', 'var')
    NO_OUTLIERS = 0;
end

disp(['METRICS: ',METRICS])
disp('DISSECTED_TRACTS: ')
disp(DISSECTED_TRACTS)

for i=1:numel(DISSECTED_TRACTS)
    dissection = DISSECTED_TRACTS{i};
%     tract_name = dissection{1};
    disp('*************************************************')
    disp(['------ ' dissection ' -------'])
    mt_analyse_dissected_tracks(TRK_IN_DIR, MGT_OUT_DIR, 'Megatrack', dissection, METRICS, NO_OUTLIERS);
end

cd (MGT_BASE_DIR);
