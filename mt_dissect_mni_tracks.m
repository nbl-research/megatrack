% Copyright (C) 2014-2026 Neuroimaging and Biophysics Lab - NBL
% Id: mt_dissect_mni_tracks.m  MegaTrack 2017-08-04
% Authors: Flavio Dell'Acqua, Luis Lacerda, Pedro Luque Laguna

function [] = mt_dissect_mni_tracks(prefilt_mni_dir, mgt_out_dir, dissection, GET_RESIDUAL, REMOVE_SUBJECT_OUTLIERS, parNumWork, SYMSPLIT, MNI_DIR)

dissect_dir = [mgt_out_dir, filesep, dissection];
if ~exist(dissect_dir,'dir')
    disp(['Expected directory with ROIs for dissection ',  dissect_dir , ' does not exit.']);
    return;
end

dissect_mni_dir = [dissect_dir,filesep,'MNI'];
txt_info = [mgt_out_dir,filesep,'Megatrack_Concat_log.txt'];
if ~exist( dissect_mni_dir, 'dir')
    mkdir(dissect_mni_dir)
end

if exist ('SYMSPLIT','var') && ~isempty(SYMSPLIT) && SYMSPLIT==1
    for hemisphere = {'LH' 'RH'}
        hemi = char(hemisphere);
        dissect_dir_hemi        = [mgt_out_dir, filesep, dissection, '_', hemi];
        dissect_dir_hemi_mni    = [ dissect_dir_hemi, filesep, 'MNI'];
        for directory = {dissect_dir_hemi, dissect_dir_hemi_mni}
            if ~exist(directory{:},'dir')
                mkdir(directory{:});
            end
        end
    end
else
    SYMSPLIT = 0;
end

if ~exist('REMOVE_SUBJECT_OUTLIERS','var') || isempty(REMOVE_SUBJECT_OUTLIERS)
    REMOVE_SUBJECT_OUTLIERS = 0;
end

maxgaussdist = 7;

fid = fopen(txt_info);
numSubj = 0;

% Prepare for parfor.
allInfo = [];
allInfo.ids     = cell(1);
allInfo.mniTrk  = cell(1);
allInfo.origTrk = cell(1);
allInfo.dissTrk = cell(1);
allInfo.resTrk  = cell(1);
allInfo.ssid    = cell(1);

while ~feof(fid)
    lin = fgetl(fid);
    if isempty(lin)
        continue
    elseif strcmp(lin(1),'S')
        numSubj = numSubj+1;
        z3 = strfind(lin,sprintf('\t'));
        allInfo.ids{numSubj}     = str2num(lin(2:z3(1)-1)); %subjct_id
        allInfo.mniTrk{numSubj}  = lin(z3(end)+1:end); %mni_trk
        allInfo.mniTrk{numSubj}  = strrep(allInfo.mniTrk{numSubj}, '_Compressed', ''); %mni_trk without compression
        allInfo.origTrk{numSubj} = fullfile(prefilt_mni_dir, allInfo.mniTrk{numSubj});
        allInfo.dissTrk{numSubj} = fullfile(dissect_dir,'MNI',[allInfo.mniTrk{numSubj}(1:end-4),'_',dissection,'.trk']);
        allInfo.resTrk{numSubj}  = fullfile(dissect_dir,'MNI',[allInfo.mniTrk{numSubj}(1:end-4),'_',dissection,'_Residual.trk']);
        allInfo.ssid{numSubj}    = [allInfo.origTrk{numSubj}(1:end-4),'_SSID_log.mat'];
    end
end

NBL_parpool(parNumWork);
poolobj = gcp;
addAttachedFiles(poolobj, allInfo.ssid);

parfor subj=1:numel(allInfo.ids)
    subjct_id     = allInfo.ids{subj};
    mni_trk       = allInfo.mniTrk{subj};
    orig_trk      = allInfo.origTrk{subj};
    dissected_trk = allInfo.dissTrk{subj};
    residual_trk  = allInfo.resTrk{subj};
    ssidFile      = allInfo.ssid{subj};
    mni_trk_full_no_flip  = fullfile(MNI_DIR, mni_trk);
    mni_ssid_full_no_flip = [mni_trk_full_no_flip(1:end-4)  ''];
    
    disp(mni_trk);
    
    if  exist(dissected_trk,'file')
        disp(['Skipping ' dissected_trk ' already generated.']);
        continue
    end
    
    disp(['Dissecting ',dissection,' from MNI trk in ',orig_trk]);
    
    % Load MNI trk and SSID.
    [mni_info, mni_tracks] = NBL_readtrk(fullfile(prefilt_mni_dir, mni_trk));
    SSID = load_in_parfor(ssidFile);
    orig_SSID = SSID;
    
    % If trk is empty (nothing survived pre-filter).
    if mni_info.n_count == 0
        disp(['Trk empty, nothing to do. File: ' mni_trk])
        save_in_parfor([dissected_trk(1:end-4),'_SSID_log.mat'],SSID);
        copyfile(fullfile(prefilt_mni_dir, mni_trk), dissected_trk);
        tmpImg = zeros(mni_info.dim(1), mni_info.dim(2), mni_info.dim(3));
        tmpNii = make_nii(tmpImg, mni_info.voxel_size);
        save_nii(tmpNii, [dissected_trk(1:end-4),'.nii']);
        continue
    end
    
    % Upsample streamlines using a step size of 0.3 mm to avoid points
    % being missed by ROIs when filtering.
    disp('Upsampling streamlines...')
    tracts_up     = NBL_trk_upsample(mni_tracks, 0.3);
%     tracks_up_fix = NBL_trk_FOV2MTX(mni_info, tracts_up); % fix upsampled trks.
    
    % Filter upsampled MNI trk.
%     [info_sub_tmp, ~, dissected_SSID] = mt_trk_filter_tract(mni_info, tracks_up_fix, dissect_dir, orig_SSID); % get dissected info and SSID.
    [info_sub_tmp, ~, dissected_SSID] = mt_trk_filter_tract(mni_info, tracts_up, dissect_dir, orig_SSID); % get dissected info and SSID.
    
    % Use new SSID to find dissected MNI streamlines in the trk without upsampling.
    [~,~,streamToKeep] = intersect(dissected_SSID(:,2), orig_SSID(:,2));
    tracks_sub_tmp     = mni_tracks(streamToKeep);
    tracks_fix_sub_tmp = NBL_trk_FOV2MTX(info_sub_tmp, tracks_sub_tmp);
    
    % Save output trk and density map. 
    NBL_writetrk(info_sub_tmp, tracks_fix_sub_tmp, dissected_trk);
    NBL_densitymap(info_sub_tmp, tracks_fix_sub_tmp, [dissected_trk(1:end-4),'.nii']);
    
    % Save new SSID. 
    SSID = dissected_SSID;
    save_in_parfor([dissected_trk(1:end-4),'_SSID_log.mat'],SSID);
    
    % Remove subject outliers.
    if REMOVE_SUBJECT_OUTLIERS == 1
        no_outliers_SSID = dissected_SSID;
        d = 0.9;
        N = 5;
        n = 5;
        s = 0.1;
        min_ksize = 2;
        max_k_out = 100;
        conn_type = 'strong';
        dissected_trk_no_outliers = [dissected_trk(1:end-4),'_no_outliers.trk'];
        [no_outliers_info,no_outliers_tracks,no_outliers_SSID] = tbca_clean_trk(dissected_trk,d,N,n,s,min_ksize,max_k_out,conn_type,no_outliers_SSID,dissected_trk_no_outliers);
        info_sub_tmp = no_outliers_info;
        SSID = no_outliers_SSID;
        save_in_parfor([dissected_trk_no_outliers(1:end-4),'_SSID_log.mat'],SSID);
    end
    
    % If symmetric flipping is used, then use new SSID to determine which
    % dissected streamlines belong to each hemisphere, and save this in a
    % new output folder for each hemisphere.
    if SYMSPLIT==1
        disp('Separating hemisphere tracts...')
        
        [mni_info_full_no_flip, mni_tracts_full_no_flip] = NBL_readtrk(mni_trk_full_no_flip);
        
        SSID_mixed = SSID;
        midLine    = mni_info_full_no_flip.dim(1) * mni_info_full_no_flip.voxel_size(1) / 2;
        whichHemi  = zeros(size(SSID_mixed,1),1);
%         tractsFromMNIFullNoFlip = intersect(SSID(:,2); 
        
        for str = 1:numel(whichHemi)
            xCoords = mni_tracts_full_no_flip{SSID_mixed(str,2)}(:,1);
            if sum(xCoords < midLine) > 2
                whichHemi(str) = 1; % Streamline is in LH.
            else
                whichHemi(str) = 2; % Streamline is in RH.
            end
        end
        
        for hemisphere = {'LH' 'RH'}
            hemi = char(hemisphere);
            
            if strcmp(hemi,'LH')
                hemiCode = 1;
            else
                hemiCode = 2;
            end
            
            hemiTracts = whichHemi==hemiCode;
            
            dissect_dir_hemi        = [mgt_out_dir, filesep, dissection, '_', hemi];
            dissect_dir_hemi_mni    = [dissect_dir_hemi, filesep, 'MNI'];
            
            SSID        = SSID_mixed(hemiTracts,:);
            tracts_hemi = mni_tracts_full_no_flip(SSID(:,2));
            info_hemi   = mni_info_full_no_flip;
            info_hemi.n_count = sum(hemiTracts);
            tracts_hemi = NBL_trk_FOV2MTX(info_hemi, tracts_hemi);
            
            dissected_trk_hemi = fullfile(dissect_dir_hemi_mni, [mni_trk(1:end-4) '_' dissection '_' hemi]);
            
            save_in_parfor([dissected_trk_hemi,'_SSID_log.mat'], SSID);
            NBL_writetrk(info_hemi, tracts_hemi, [dissected_trk_hemi '.trk']);
        end
    end
    
%     %%%% <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<< WHAT IS THIS SECTION FOR?
%     % Generate maps from tract specific metrics
%     %         max_scalars=info_sub_tmp.n_scalar;
%     max_scalars = 1;
%     for i=1:max_scalars
%         continue;
%         scalar_name = strtrim(mni_info.scalar_name(:,2*i - 1)');
%         scalar_name = scalar_name(scalar_name~=0);
%         disp(['Computing ',  scalar_name , ' along ' dissection ' dissected tracts for ' mni_trk]);
%         NBL_trk_scalar_map(info_sub_tmp,tracks_fx_sub_tmp,[dissected_trk(1:end-4),'_',scalar_name,'.nii'],i);
%     end
%     %%%%%% <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
    
    if GET_RESIDUAL == 1
        residual_indxs = find(~ismember(orig_SSID(:,2),dissected_SSID(:,2)));
        dissected_indxs = ismember(orig_SSID(:,2),dissected_SSID(:,2));
        residual_TRACTSmtx = mni_tracks(residual_indxs);
        INFO_residuals = info_sub_tmp;
        INFO_residuals.n_count = length(residual_indxs);
        NBL_writetrk(INFO_residuals,residual_TRACTSmtx,residual_trk);
        %NBL_densitymap(INFO_residuals,residual_TRACTSmtx,[residual_trk(1:end-4),'.nii']);
        residual_ssid = orig_SSID;
        residual_ssid(dissected_indxs,:) = [];
        SSID = residual_ssid;
        save_in_parfor([residual_trk(1:end-4),'_SSID_log.mat'],SSID);
    end
    
end

fclose(fid);

end

%--------------------------------------------------------------------------

function save_in_parfor(varargin)
savefile = varargin{1};
for i = 2:nargin
    savevar.(inputname(i)) = varargin{i};
end
save(savefile, '-struct', 'savevar')
end

%--------------------------------------------------------------------------

function SSID = load_in_parfor(filename) 
    load(filename);
end
