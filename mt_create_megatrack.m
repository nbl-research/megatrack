% Copyright (C) 2014-2026 Neuroimaging and Biophysics Lab - NBL
% Id: mt_create_megatrack.m  MegaTrack 2017-08-04
% Authors: Flavio Dell'Acqua, Luis Lacerda, Pedro Luque Laguna

function []= mt_create_megatrack(data, out_dir, name, ANDROI, NOTROI, EITHER_END1_ROI, EITHER_END2_ROI, NEITHER_END_ROI, BOTH_ENDS_ROI, SYMPLANE, COMPRESS, GET_RESIDUAL, SYMFLIP)

output_trk  = fullfile(out_dir,[name,'.trk']);
output_residual_trk  = fullfile(out_dir,[name,'_Residual.trk']);
output_nii  = fullfile(out_dir,[name,'.nii']);
fulllogname = fullfile(out_dir,[name,'_SSID_log.mat']);
concatlog   = fullfile(out_dir,[name,'_Concat_log.txt']);
prefilt_mni_dir = [out_dir,filesep,'MNI_PREFILT'];
trk_count   = length(data.trk_name);

% Dont create Megatrack if it already exists
if  exist(output_trk,'file')
    disp(['Megatrack ' output_trk ' already generated']);
    return;
end;

% Create a MNI directory to put the filtered trk
if  ~exist(prefilt_mni_dir,'dir')
    mkdir(prefilt_mni_dir);
end;

% Set counters to zero
number_streamlines = 0;
number_residual_streamlines = 0;

fid = fopen(concatlog, 'a');
if fid == -1
    disp(['Cannot open file for writing:' concatlog]);
end

% Loop through each trk file to concatenate all streamlines into a big
% MEGATRACK cell array. We add a new column to each streamline to indicate
% its corresponding subject id
for k=1:trk_count
    
    [~, trk_name] = fileparts(data.trk_name{k});
    num_subj = data.subj_no{k};
    filtered_mni_trk = fullfile(prefilt_mni_dir,[trk_name,'.trk']);
    
    disp('----------------------')
    disp(['Filtering trk ' num2str(k) '/' num2str(trk_count)])
    
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %                           FILTERING                                 %
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    
    % Apply all general filters to each subject tractography
    if  ~exist(filtered_mni_trk,'file')
        disp(['Pre-filtering trk file ' ,trk_name,'.trk']);
        tmpSSID = [];
        % Read each input track file (and its compressed version)
        [mni_info, mni_tracks] = NBL_readtrk(data.trk_name{k});
        temp_info = mni_info;
%         tmp_mni_tracks = mni_tracks;
        
        % Upsample streamlines using a step size of 0.3 mm to avoid points
        % being missed by ROIs when filtering.
        disp('Upsampling streamlines...')
        tracts_up = NBL_trk_upsample(mni_tracks, 0.3);
        
        % Apply symmetric flipping if required.
        if exist('SYMFLIP','var') && ~isempty(SYMFLIP) && SYMFLIP == 1
            [temp_info, tracts_up, tmpSSID] = NBL_trk_symmetric_flip(temp_info,tracts_up,tmpSSID);
        end
        
        % Remove any streamlines containing NaNs.
        [temp_info, tracts_up, tmpSSID] = NBL_trk_filterNAN(temp_info,tracts_up,tmpSSID);
        
        % Convert to voxel indexing.
        [tracts_up] = NBL_trk_FOV2MTX(temp_info, tracts_up);
        
        % Apply pre-filters to the uncompressed trk files
        if ~isempty(ANDROI)
            [temp_info, tracts_up,tmpSSID] = NBL_trk_filterAND(temp_info,tracts_up,ANDROI.img,tmpSSID);
        end
        
        if ~isempty(NOTROI)
            [temp_info, tracts_up,tmpSSID] = NBL_trk_filterNOT(temp_info,tracts_up,NOTROI.img,tmpSSID);
        end
        
%         if ~isempty(EITHER_END1_ROI) && ~isempty(EITHER_END2_ROI)
%             [temp_info, tracts_up,tmpSSID] = NBL_filterTract_each_end_2_rois(temp_info,tracts_up,EITHER_END1_ROI.img,EITHER_END2_ROI.img,tmpSSID);
%         end
        
        if ~isempty(EITHER_END1_ROI)
            [temp_info, tracts_up,tmpSSID] = NBL_filterTract_either_end(temp_info,tracts_up,EITHER_END1_ROI.img,tmpSSID);
        end
        
        if ~isempty(EITHER_END2_ROI)
            [temp_info, tracts_up,tmpSSID] = NBL_filterTract_either_end(temp_info,tracts_up,EITHER_END2_ROI.img,tmpSSID);
        end
        
        if ~isempty(NEITHER_END_ROI)
            [temp_info, tracts_up,tmpSSID] = NBL_filterTract_neither_end(temp_info,tracts_up,NEITHER_END_ROI.img,tmpSSID);
        end
        
        if ~isempty(BOTH_ENDS_ROI)
            [temp_info, tracts_up,tmpSSID] = NBL_filterTract_both_ends(temp_info,tracts_up,BOTH_ENDS_ROI.img,tmpSSID);
        end
        
        if ~isempty(SYMPLANE)
            [temp_info, tracts_up,tmpSSID] = NBL_trk_filter_assym(temp_info,tracts_up,SYMPLANE,0.45,tmpSSID);
        end
        
        tracts_up = []; % reduce memory usage once done filtering.
        
        % Initialise the ID strings if no pre-filter has been applied yet
        if isempty(tmpSSID)
            tmpSSID = zeros(temp_info.n_count,4);
            tmpSSID(:,2) = 1:temp_info.n_count;
        end
        
        % Select filtered streamlines only.
        tmp_mni_tracks = mni_tracks(tmpSSID(:,2));
        if exist('SYMFLIP','var') && ~isempty(SYMFLIP) && SYMFLIP == 1
            [~, tmp_mni_tracks, ~] = NBL_trk_symmetric_flip(temp_info, tmp_mni_tracks, [], false);
        end
        
        % Set up the first column in tmpSSID to map streamline ids to subject id
        tmpSSID(:,1) = num_subj;
        
        % If using compression, we concat the compressed trk after pre-filtering them
        % using the indexes obtained from the previous pre-filtering.
        remove_scalar = 1;
        if COMPRESS == 1
            if exist(data.trk_name_compressed{k})~=2
                NBL_compress_trk(data.trk_name{k},data.trk_name_compressed{k},remove_scalar);
            end
            disp(['Applying found pre-filters to compressed trk file ',data.trk_name_compressed{k}]);
            [mni_info_compressed, tmp_tracks_compressed] = NBL_readtrk(data.trk_name_compressed{k});
            if exist('SYMFLIP','var') && ~isempty(SYMFLIP) && SYMFLIP == 1
                [~, tmp_tracks_compressed, ~] = NBL_trk_symmetric_flip(mni_info_compressed, tmp_tracks_compressed, [], false);
            end
            [tmp_tracks_compressed] = NBL_trk_FOV2MTX(mni_info_compressed, tmp_tracks_compressed);
            disp(['Concatenating using pre-filtered compressed trk ', data.trk_name_compressed{k}]);
            concat_mni_tracks = tmp_tracks_compressed(tmpSSID(:,2));
        else
            disp(['Concatenating using pre-filtered mni trk ', filtered_mni_trk]);
            concat_mni_tracks = tmp_mni_tracks;
        end
        
        % We need to save the pre-filtered track to be used later for the
        % dissections
        [~,trk_name,~] = fileparts(data.trk_name{k});
        filtered_mni_trk = fullfile(prefilt_mni_dir,[trk_name,'.trk']);
        tmp_mni_tracks = NBL_trk_FOV2MTX(temp_info, tmp_mni_tracks);
        NBL_writetrk(temp_info,tmp_mni_tracks,filtered_mni_trk);
        %NBL_densitymap(temp_info,tmp_mni_tracks,[filtered_mni_trk(1:end-4),'.nii']);
        SSID = tmpSSID;
        save([filtered_mni_trk(1:end-4),'_SSID_log.mat'],'SSID');
        
        if GET_RESIDUAL == 1
            residual_trk = fullfile(prefilt_mni_dir,[trk_name(1:end-4),'_Residual.trk']);
            residual_indxs = find(~ismember(1:mni_info.n_count,tmpSSID(:,2)));
            dissected_indxs = tmpSSID(:,2);
            [residual_mni_tracks] = NBL_trk_FOV2MTX(mni_info, mni_tracks);
            residual_mni_tracks = residual_mni_tracks(residual_indxs);
            INFO_residuals = mni_info;
            INFO_residuals.n_count = length(residual_indxs);
            NBL_writetrk(INFO_residuals,residual_mni_tracks,residual_trk);
            %NBL_densitymap(INFO_residuals,residual_tracks,[residual_trk(1:end-4),'.nii']);
            residual_ssid = zeros(mni_info.n_count,4);
            residual_ssid(:,2) = 1:mni_info.n_count;
            residual_ssid(dissected_indxs,:) = [];
            residual_ssid(:,1) = num_subj;
            SSID = residual_ssid;
            save([residual_trk(1:end-4),'_SSID_log.mat'],'SSID');
        end
        
    else % If the mni track was pre-filtered in a previous run, just read the pre-filtered track info
        disp(['Subject trk ' trk_name ' already pre-filtered. Using previous filtered info.']);
        SSID_info = [filtered_mni_trk(1:end-4),'_SSID_log.mat'];
        load(SSID_info);
        tmpSSID = SSID;
        if COMPRESS == 1
            [mni_info_compressed, tmp_tracks_compressed] = NBL_readtrk(data.trk_name_compressed{k});
            if exist('SYMFLIP','var') && ~isempty(SYMFLIP) && SYMFLIP == 1
                [~, tmp_tracks_compressed, ~] = NBL_trk_symmetric_flip(mni_info_compressed, tmp_tracks_compressed, [], false);
            end
            [tmp_tracks_compressed] = NBL_trk_FOV2MTX(mni_info_compressed, tmp_tracks_compressed);
            tmp_mni_tracks = tmp_tracks_compressed(tmpSSID(:,2));
            disp(['Concatenating using pre-filtered compressed trk ', data.trk_name_compressed{k}]);
            temp_info = mni_info_compressed;
        else
            [mni_info, mni_tracks] = NBL_readtrk(filtered_mni_trk);
            [tmp_mni_tracks] = NBL_trk_FOV2MTX(mni_info, mni_tracks);
            temp_info = mni_info;
            disp(['Concatenating using pre-filtered mni trk ', filtered_mni_trk]);           
        end
        concat_mni_tracks = tmp_mni_tracks;
    end
    
    
    
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %                           CONCATENATION                             %
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    
    % nrows contain an array with the sizes of each streamline
    % double_tmp_tracks is a big array with all points in all streamlines
    [nrows, ~] = cellfun(@size, concat_mni_tracks);
    double_tmp_tracks = cell2mat(concat_mni_tracks);
    
    % Add a new column at the end of the array to store the subject id
    double_tmp_tracks(:,end+1) = ones(sum(nrows,1),1)*num_subj; %SBJID need to be update to property OBSOLETE
    
    % Convert back all points to a cell array of tracks now with subject ids
    big_tmp = mat2cell(double_tmp_tracks, nrows);
    
    % Finally, concatenate the array of tracks to the big Megatrack and the
    % big SSID
    if num_subj == 1
        MEGATRACK = big_tmp;
        MEGA_SSID = tmpSSID;
    else
        MEGATRACK = cat(1,MEGATRACK,big_tmp);
        MEGA_SSID = cat(1,MEGA_SSID,tmpSSID);
    end
    
    % Update the total streamline count and write the log file
    number_streamlines = number_streamlines + length(nrows);
    fprintf(fid,'S%s\t%s\n', num2str(num_subj),[trk_name,'.trk']);

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %                    CONCATENATION of RESIDUALS                       %
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    
    if GET_RESIDUAL == 1
        % nrows contain an array with the sizes of each streamline
        % double_tmp_tracks is a big array with all points in all streamlines
        [nrows, ~] = cellfun(@size, residual_mni_tracks);
        double_tmp_tracks = cell2mat(residual_mni_tracks);
        
        % Add a new column at the end of the array to store the subject id
        double_tmp_tracks(:,end+1) = ones(sum(nrows,1),1)*num_subj; %SBJID need to be update to property OBSOLETE
        
        % Convert back all points to a cell array of tracks now with subject ids
        big_tmp = mat2cell(double_tmp_tracks, nrows);
        
        % Finally, concatenate the array of tracks to the big Megatrack and the
        % big SSID
        if num_subj == 1
            RESIDUAL_MEGATRACK = big_tmp;
            RESIDUAL_MEGA_SSID = tmpSSID;
        else
            RESIDUAL_MEGATRACK = cat(1,RESIDUAL_MEGATRACK,big_tmp);
            RESIDUAL_MEGA_SSID = cat(1,RESIDUAL_MEGA_SSID,tmpSSID);
        end
        
        % Update the total streamline count and write the log file
        number_residual_streamlines = number_residual_streamlines + length(nrows);
        % % %     fprintf(fid,'S%s\t%s\n', num2str(num_subj),[trk_name,'.trk']);
        
    end

end
fclose (fid);

INFO = temp_info;
INFO.n_scalar = size(double_tmp_tracks,2)-3;
INFO.n_count  = number_streamlines;

NBL_writetrk(INFO,MEGATRACK,output_trk);
% NBL_densitymap(INFO,MEGATRACK,output_nii);
SSID = MEGA_SSID;
save(fulllogname,'SSID');

if GET_RESIDUAL == 1
    
    INFO.n_count = number_residual_streamlines;
    NBL_writetrk(INFO,RESIDUAL_MEGATRACK,output_residual_trk);
end




