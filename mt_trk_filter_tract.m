% Copyright (C) 2014-2026 Neuroimaging and Biophysics Lab - NBL
% Id: mt_trk_filter_tract.m  MegaTrack 2017-08-04
% Authors: Flavio Dell'Acqua, Luis Lacerda, Pedro Luque Laguna

function [INFO,TRACTSmm,SSID] = mt_trk_filter_tract(INFO, TRACTSmm, dissect_dir, SSID, AND_ONLY, EITHER_END_ONLY, BOTH_ENDS_ONLY)

if ~exist('AND_ONLY', 'var') || isempty(AND_ONLY)
    AND_ONLY = 0;
end

if ~exist('EITHER_END_ONLY', 'var') || isempty(EITHER_END_ONLY)
    EITHER_END_ONLY = 0;
end

if ~exist('BOTH_ENDS_ONLY', 'var') || isempty(BOTH_ENDS_ONLY)
    BOTH_ENDS_ONLY = 0;
end

%=============================
% Performing LENGTH filtering
%=============================
LENGTHdir = [dissect_dir,filesep,'LENGTH'];

if ~exist(LENGTHdir,'dir')
    disp(['Directory ' LENGTHdir ' not found. Skipping LENGTH filtering.']);
else
    cd(LENGTHdir)
    A = dir;
    dirlength = length(A);
    lengthNames = [];
    t = 0;
    
    for i=1:dirlength
        if ~A(i).isdir
            if length(A(i).name)>7 && strcmp(A(i).name(end-6:end),'.length')
                t = t +1;
                lengthNames{t} = A(i).name;
            end
        end
    end
    
    if t > 1
        warning('Too many length filter files! Only 1 length filter is allowed. SKIPPING LENGTH FILTERING.')
    else
        lengthFile = lengthNames{1};
        disp(['Filtering LENGTH: ', lengthFile]);
        if INFO.n_count ~= 0
            [INFO, TRACTSmm, SSID] = NBL_trk_filter_length(INFO, TRACTSmm, lengthFile, SSID);
        end
    end
end


%=======================================
% Loading and filtering BOTH_ENDS ROIs
%=======================================
BOTH_ENDSdir = [dissect_dir,filesep,'BOTH_ENDS'];

if ~exist(BOTH_ENDSdir,'dir')
    disp(['Directory ' BOTH_ENDSdir ' not found. Skipping BOTH_ENDS filtering.']);
else
    cd(BOTH_ENDSdir)
    A = dir;
    dirlength = length(A);
    for i=1:dirlength
        if ~A(i).isdir
            if (length(A(i).name)>4 && strcmp(A(i).name(end-3:end),'.nii')) || (length(A(i).name)>7 && strcmp(A(i).name(end-6:end),'.nii.gz'))
                [ROI] = NBL_load_roi(A(i).name,0);
                disp(['Filtering BOTH_ENDS ROI: ', A(i).name]);
                if INFO.n_count == 0
                    continue
                end
%                 [INFO,TRACTSmm,SSID] = NBL_filterTract_both_ends(INFO,TRACTSmm,ROI.img,SSID);
                [INFO, TRACTSmm, SSID] = NBL_trk_filter(INFO, TRACTSmm, ROI, 'nii', 'both_ends', 'and', SSID);
            end
            
            % Filter sphere ROIs.
            if length(A(i).name)>7 && strcmp(A(i).name(end-6:end),'.sphere')
                sphereInfo = NBL_read_sphere_info(A(i).name);
                sphereROI  = NBL_sphere_trackvis_to_RAS(sphereInfo, INFO);
                disp(['Filtering BOTH_ENDS SPHERE ROI: ', A(i).name]);
                if INFO.n_count == 0
                    continue
                end
%                 [INFO,TRACTSmm,SSID] = NBL_filterTract_both_ends_sphere(INFO, TRACTSmm, sphereROI, SSID);
                [INFO, TRACTSmm, SSID] = NBL_trk_filter(INFO, TRACTSmm, sphereROI, 'sphere', 'both_ends', 'and', SSID);
            end
            
        end
    end
end

if BOTH_ENDS_ONLY == 1
    return
end

%=======================================
% Loading and filtering EITHER_END ROIs
%=======================================
EITHER_ENDdir = [dissect_dir,filesep,'EITHER_END'];

if ~exist(EITHER_ENDdir,'dir')
    disp(['Directory ' EITHER_ENDdir ' not found. Skipping EITHER_END filtering.']);
else
    cd(EITHER_ENDdir)
    A = dir;
    dirlength = length(A);
    for i=1:dirlength
        if ~A(i).isdir
            if (length(A(i).name)>4 && strcmp(A(i).name(end-3:end),'.nii')) || (length(A(i).name)>7 && strcmp(A(i).name(end-6:end),'.nii.gz'))
                [ROI] = NBL_load_roi(A(i).name,0);
                disp(['Filtering EITHER_END ROI: ', A(i).name]);
                if INFO.n_count == 0
                    continue
                end
%                 [INFO,TRACTSmm,SSID] = NBL_filterTract_either_end(INFO,TRACTSmm,ROI.img,SSID);
                [INFO, TRACTSmm, SSID] = NBL_trk_filter(INFO, TRACTSmm, ROI, 'nii', 'either_end', 'and', SSID);
            end
            
            % Filter sphere ROIs.
            if length(A(i).name)>7 && strcmp(A(i).name(end-6:end),'.sphere')
                sphereInfo = NBL_read_sphere_info(A(i).name);
                sphereROI  = NBL_sphere_trackvis_to_RAS(sphereInfo, INFO);
                disp(['Filtering EITHER_END SPHERE ROI: ', A(i).name]);
                if INFO.n_count == 0
                    continue
                end
%                 [INFO,TRACTSmm,SSID] = NBL_filterTract_either_end_sphere(INFO, TRACTSmm, sphereROI, SSID);
                [INFO, TRACTSmm, SSID] = NBL_trk_filter(INFO, TRACTSmm, sphereROI, 'sphere', 'either_end', 'and', SSID);
            end
        end
    end
end

if EITHER_END_ONLY == 1
    return
end

%================================
% Loading and filtering AND ROIs
%================================
ANDdir=[dissect_dir,filesep,'AND'];

if ~exist(ANDdir,'dir')
    disp(['Directory ' ANDdir ' not found. Skipping AND filtering.']);
else
    cd(ANDdir)
    A = dir;
    dirlength = length(A);
    for i=1:dirlength
        if ~A(i).isdir
            if (length(A(i).name)>4 && strcmp(A(i).name(end-3:end),'.nii')) || (length(A(i).name)>7 && strcmp(A(i).name(end-6:end),'.nii.gz'))
                [ROI] = NBL_load_roi(A(i).name,0);
                disp(['Filtering AND ROI: ', A(i).name]);
                if INFO.n_count == 0
                    continue
                end
%                 [INFO,TRACTSmm,SSID] = NBL_trk_filterAND(INFO,TRACTSmm,ROI.img,SSID);
                [INFO, TRACTSmm, SSID] = NBL_trk_filter(INFO, TRACTSmm, ROI, 'nii', 'any_part', 'and', SSID);
            end
            
            % Filter sphere ROIs.
            if length(A(i).name)>7 && strcmp(A(i).name(end-6:end),'.sphere')
                sphereInfo = NBL_read_sphere_info(A(i).name);
                sphereROI  = NBL_sphere_trackvis_to_RAS(sphereInfo, INFO);
                disp(['Filtering AND SPHERE ROI: ', A(i).name]);
                if INFO.n_count == 0
                    continue
                end
%                 [INFO,TRACTSmm,SSID] = NBL_trk_filterAND_sphere(INFO, TRACTSmm, sphereROI, SSID);
                [INFO, TRACTSmm, SSID] = NBL_trk_filter(INFO, TRACTSmm, sphereROI, 'sphere', 'any_part', 'and', SSID);
            end
        end
    end
end

if AND_ONLY == 1
    return
end

%================================
% Loading and filtering NOT ROIs
%================================
NOTdir = [dissect_dir,filesep,'NOT'];
if ~exist(NOTdir,'dir')
    disp(['Directory ' NOTdir ' not found. Skipping NOT filtering.']);
else
    cd(NOTdir)
    N = dir;
    dirlength = length(N);
    NROI  = [];
    tmpROI= []; %#ok
    for i=1:dirlength
        if ~N(i).isdir
            if (length(N(i).name)>4 && strcmp(N(i).name(end-3:end),'.nii')) || (length(N(i).name)>7 && strcmp(N(i).name(end-6:end),'.nii.gz'))
                [tmpROI] = NBL_load_roi(N(i).name,0);
                if isempty(NROI)
                    NROI = tmpROI.img;
                    NOT_names = N(i).name;
                else
                    NROI = NROI+tmpROI.img;
                    NOT_names = [NOT_names,',',N(i).name]; %#ok
                end
            end
        end
    end
    if ~isempty(NROI) && INFO.n_count > 0
        disp(['Filtering NOT ROI: ', NOT_names]);
        ROI = [];
        ROI.img = NROI;
        if INFO.n_count == 0
            return
        end
%         [INFO,TRACTSmm,SSID] = NBL_trk_filterNOT(INFO,TRACTSmm,NROI,SSID);
        [INFO, TRACTSmm, SSID] = NBL_trk_filter(INFO, TRACTSmm, ROI, 'nii', 'any_part', 'not', SSID);
    end
    
    % Filter sphere ROIs.
    for i=1:dirlength
        if ~N(i).isdir
            if length(N(i).name)>7 && strcmp(N(i).name(end-6:end),'.sphere')
                sphereInfo = NBL_read_sphere_info(N(i).name);
                sphereROI  = NBL_sphere_trackvis_to_RAS(sphereInfo, INFO);
                disp(['Filtering NOT SPHERE ROI: ', N(i).name]);
                if INFO.n_count == 0
                    continue
                end
%                 [INFO,TRACTSmm,SSID] = NBL_trk_filterNOT_sphere(INFO, TRACTSmm, sphereROI, SSID);
                [INFO, TRACTSmm, SSID] = NBL_trk_filter(INFO, TRACTSmm, sphereROI, 'sphere', 'any_part', 'not', SSID);
            end
        end
    end
    
end


%=======================================
% Loading and filtering NEITHER_END ROIs
%=======================================
NEITHER_ENDdir = [dissect_dir,filesep,'NEITHER_END'];

if ~exist(NEITHER_ENDdir,'dir')
    disp(['Directory ' NEITHER_ENDdir ' not found. Skipping NEITHER_END filtering.']);
else
    cd(NEITHER_ENDdir)
    A = dir;
    dirlength = length(A);
    for i=1:dirlength
        if ~A(i).isdir
            if (length(A(i).name)>4 && strcmp(A(i).name(end-3:end),'.nii')) || (length(A(i).name)>7 && strcmp(A(i).name(end-6:end),'.nii.gz'))
                [ROI] = NBL_load_roi(A(i).name,0);
                disp(['Filtering NEITHER_END ROI: ', A(i).name]);
                if INFO.n_count == 0
                    continue
                end
                [INFO, TRACTSmm, SSID] = NBL_trk_filter(INFO, TRACTSmm, ROI, 'nii', 'either_end', 'not', SSID);
            end
            
            % Filter sphere ROIs.
            if length(A(i).name)>7 && strcmp(A(i).name(end-6:end),'.sphere')
                sphereInfo = NBL_read_sphere_info(A(i).name);
                sphereROI  = NBL_sphere_trackvis_to_RAS(sphereInfo, INFO);
                disp(['Filtering NEITHER_END SPHERE ROI: ', A(i).name]);
                if INFO.n_count == 0
                    continue
                end
                [INFO, TRACTSmm, SSID] = NBL_trk_filter(INFO, TRACTSmm, sphereROI, 'sphere', 'either_end', 'not', SSID);
            end
        end
    end
end


%==================================================
% Loading and applying CUTs (only two ROIs Assumed)
%==================================================
CUTdir = [dissect_dir,filesep,'CUT'];
if ~exist(CUTdir,'dir')
    disp(['Directory ' CUTdir ' not found. Skipping CUT filtering.']);
else
    cd(CUTdir)
    C = dir;
    dirlength = length(C);
    CROIs = [];
    t = 0;
    for i=1:dirlength
        if ~C(i).isdir
            if (length(C(i).name)>4 && strcmp(C(i).name(end-3:end),'.nii')) || (length(C(i).name)>7 && strcmp(C(i).name(end-6:end),'.nii.gz'))
                [tmpROI] = NBL_load_roi(C(i).name,0);
                t = t+1;
                CROIs{t} = tmpROI.img; %#ok
            end
        end
    end
    
    if t~=2
        disp('More or less than 2 CUT rois found! Skipping CUT.')
    else
        disp(['Filtering cut ROIs: ', C(i).name]);
        if INFO.n_count == 0
            return
        end
        [INFO, TRACTSmm,SSID] = NBL_trk_filter_CUT2(INFO,TRACTSmm,CROIs,SSID);
    end
end

return
