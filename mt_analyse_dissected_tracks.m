% Copyright (C) 2014-2026 Neuroimaging and Biophysics Lab - NBL
% Id: mt_analyse_dissected_tracks.m  MegaTrack 2016-11-18
% Authors: Flavio Dell'Acqua, Luis Lacerda, Pedro Luque Laguna, Ahmad Beyh

function [] = mt_analyse_dissected_tracks(NATIVE_TRK_IN_DIR, MGT_OUT_DIR, MGT_NAME, DISSECTION, METRICS, NO_OUTLIERS)

if ~exist('NO_OUTLIERS','var')
    NO_OUTLIERS = 0;
end

dissection_dir = strcat(MGT_OUT_DIR,filesep,DISSECTION);
ssid_log = fullfile(dissection_dir,[MGT_NAME,'_',DISSECTION,'_MNI_SSID_log.mat']);
concat_log = fullfile(MGT_OUT_DIR,[MGT_NAME, '_Concat_log.txt']);

% if ~exist(ssid_log,'file')
%     disp(['Cannot find Megatrack Dissection SSID Log '  ssid_log ]);
%     return;
% end;

if ~exist(concat_log,'file')
    disp(['Cannot find Megatrack Dissection Concat Log '  concat_log ]);
    return;
end;

% load(ssid_log);
% extra_info = SSID;


%how many metrics to analyse?
nummaps = numel(METRICS);

tract_stats.subject_id  = [];
tract_stats.Trackfile   = [];
tract_stats.track_count = [];
tract_stats.voxel_count = [];
tract_stats.volume_ml   = [];

tracts_T = struct2table(tract_stats);

maps_T = cell(nummaps,1);

trk_scalars_T = cell(10);


fid = fopen(concat_log);
metric_counter = 1;

missingCode = -999;

while ~feof(fid)
    lin = fgetl(fid);
    if isempty(lin)
        continue
    elseif strcmp(lin(1),'S')
        z3 = strfind(lin,sprintf('\t'));
        subjct_id = str2num(lin(2:z3(1)-1));
        mni_trk = lin(z3(end)+1:end);
        mni_trk = strrep(mni_trk, '_Compressed', '');
        native_trk = [mni_trk(1:end-8),'.trk'];
        subject_name = native_trk(1:end-4);
        disp(native_trk);
        if NO_OUTLIERS == 0
            dissected_trk = fullfile(dissection_dir,'Native',[native_trk(1:end-4),'_',DISSECTION,'.trk']);
        else
            dissected_trk = fullfile(dissection_dir,'Native',[native_trk(1:end-4),'_',DISSECTION,'_no_outliers.trk']);
        end
        if false % ~exist(dissected_trk,'file')
            sbj_xtra_info = extra_info(extra_info(:,1)==subjct_id,:);
            [subject_info, subj_native_tracts] = NBL_readtrk(fullfile(NATIVE_TRK_IN_DIR, native_trk));
            [subject_tracts_mtx] = NBL_trk_FOV2MTX(subject_info, subj_native_tracts);
            [subject_info, filter_native_tracts] = NBL_trk_filter_extra_info(subject_info, subject_tracts_mtx,sbj_xtra_info);
            cut_filter_native_track = filter_native_tracts;
            NBL_writetrk(subject_info,cut_filter_native_track,dissected_trk)
            %NBL_densitymap(subject_info,cut_filter_native_track,[dissected_trk(1:end-4),'.nii'])
        else
            disp(dissected_trk)
            [subject_info,filter_native_tracts] = NBL_readtrk(dissected_trk);
            [cut_filter_native_track] = NBL_trk_FOV2MTX(subject_info, filter_native_tracts);
            
        end;
        
        track_density_nii = [dissected_trk(1:end-4),'.nii'];
        
        if NBL_load_nii(track_density_nii,'exist') == 0
           NBL_densitymap(subject_info,cut_filter_native_track,track_density_nii) 
        end
        
        %=====================================================
        % Calculating Results...
        %=====================================================
        
        track_density = NBL_load_map([dissected_trk(1:end-4),'.nii']);
        
        %fist i_metric_stats.voxel_count and streamline count.
        
        % Subject ID
        tract_stats.subject_id = subjct_id;
        
        % Trackcount
        tract_stats.track_count = size(cut_filter_native_track,1);
        
        % Volume In voxel count
        tract_stats.voxel_count = length(find(track_density.img>0));
        
        % In ml
        tract_stats.volume_ml = (tract_stats.voxel_count * subject_info.voxel_size(1)*subject_info.voxel_size(2)*subject_info.voxel_size(3))/1000;
        
        % Set values to missing value code if trk is empty
        if tract_stats.track_count<1
            tract_stats.track_count = missingCode;
            tract_stats.voxel_count = missingCode;
            tract_stats.volume_ml   = missingCode;
        end
        
        % trk file name
        [~,Trackfile] = fileparts(dissected_trk);
        tract_stats.Trackfile = [Trackfile,'.trk'];
        tracts_T = [tracts_T;struct2table(tract_stats)];
        map_stats = tract_stats;
        trk_specific_stats = tract_stats;
        
        % skip if no the trk file is empty
        if tract_stats.track_count == missingCode
            continue
        end
        
        % Tract Specific metric (from trk)
        for s=1:subject_info.n_scalar
            double_subj_cut_filter_native_tracks = cell2mat(cut_filter_native_track);
            trk_specific_stats.trk_specific_mean = mean(double_subj_cut_filter_native_tracks(:,3+s));
            trk_specific_stats.trk_specific_std  = std(double_subj_cut_filter_native_tracks(:,3+s));
            trk_scalars_T{s} = [trk_scalars_T{s};struct2table(trk_specific_stats)];
        end        
        
        % Continue if no maps specified
        if nummaps<1, continue, end;  
        
        % Compute stats for each requested map 
        for m=1:nummaps            
            % Voxel wise metrics (from maps)
            map_file = fullfile([NATIVE_TRK_IN_DIR],[subject_name,'_',METRICS{m},'.nii']);
%             map_file_gz = fullfile([NATIVE_TRK_IN_DIR],[subject_name,'_',METRICS{m},'.nii.gz']);
%             trk_scalar_map_file = fullfile(MGT_OUT_DIR,DISSECTION,'Native',[subject_name,'_',DISSECTION,'_',METRICS{m},'.nii']);
%             trk_scalar_map_file_gz = fullfile(MGT_OUT_DIR,DISSECTION,'Native',[subject_name,'_',DISSECTION,'_',METRICS{m},'.nii']);
            
%             mapgz = 0;
%             if exist(map_file_gz,'file')==2
%                 system(['gunzip ', map_file_gz]);
%                 mapgz = 1;
%             end
%             if exist(trk_scalar_map_file_gz,'file')==2
%                 system(['gunzip ', trk_scalar_map_file_gz]);
%             end
%             if ~exist(map_file,'file')
%                 if ~exist(trk_scalar_map_file,'file')
%                     disp(['Cannot find MAP file '  map_file]);
%                     disp(['Cannot find trk scalar MAP file ' trk_scalar_map_file]);
%                     continue;
%                 end
%                 map_file=trk_scalar_map_file;
%             end
            
            
            map = NBL_load_map(map_file);
            trk_mask = track_density.img>0;
            trk_masked_map = map.img.*trk_mask;
            trk_masked_mean = sum(trk_masked_map(:))/sum(trk_mask(:));
            trk_density_map = map.img.*(track_density.img);
            trk_density_mean = sum(trk_density_map(:))/sum(track_density.img(:));
            map_stats.density_means = trk_density_mean;
            map_stats.mask_means = trk_masked_mean;
            
%             if exist(map_file,'file')==2 && mapgz == 1
%                 system(['gzip ', map_file]);
%             end
%             if exist(trk_scalar_map_file,'file')==2
%                 system(['gzip ', trk_scalar_map_file]);
%             end            
            maps_T{m} = [maps_T{m};struct2table(map_stats)];
            metric_counter = metric_counter+1;            
        end
       
    end
end
fclose(fid);

if nummaps > 0 && isempty(maps_T{1}) % <<<<<<<<< ahmad: fix for case of all empty tracks
    for m = 1:nummaps
        map_stats.subject_id = nan;
%         map_stats.Trackfile = nan;
        map_stats.track_count = nan;
        map_stats.voxel_count = nan;
        map_stats.volume_ml = nan;
        map_stats.density_means = nan;
        map_stats.mask_means = nan;
        maps_T{m} = [maps_T{m};struct2table(map_stats)];
    end
end

if isempty(trk_scalars_T{1}) % <<<<<<<<< ahmad: fix for case of all empty tracks
    for s=1:subject_info.n_scalar
        trk_specific_stats.subject_id = nan;
%         trk_specific_stats.Trackfile = nan;
        trk_specific_stats.track_count = nan;
        trk_specific_stats.voxel_count = nan;
        trk_specific_stats.volume_ml = nan;
        trk_specific_stats.trk_specific_mean = nan;
        trk_specific_stats.trk_specific_std = nan;
        trk_scalars_T{s} = [trk_scalars_T{s};struct2table(trk_specific_stats)];
    end
end

all_stats_T=tracts_T;
for m=1:nummaps
    maps_T{m}.Properties.VariableNames{'density_means'} = [METRICS{m},'_mean_TDens'];
    maps_T{m}.Properties.VariableNames{'mask_means'} = [METRICS{m},'_mean_TMask'];
    all_stats_T=outerjoin(all_stats_T,maps_T{m},'Mergekeys',true);  % <<<<<<<<< ahmad: changed join to outerjoin
    if NO_OUTLIERS==0
        T_file=fullfile(dissection_dir,'Native',[DISSECTION,'_',METRICS{m},'.csv']);
    else
        T_file=fullfile(dissection_dir,'Native',[DISSECTION,'_no_outliers_',METRICS{m},'.csv']);
    end
    writetable(maps_T{m},T_file);
end

for s=1:subject_info.n_scalar
    scalar_name=regexprep(deblank(subject_info.scalar_name(:,2*s-1)'),'\r\n|\n|\r','');
    trk_scalars_T{s}.Properties.VariableNames{'trk_specific_mean'} = [scalar_name,'_mean'];
    trk_scalars_T{s}.Properties.VariableNames{'trk_specific_std'} = [scalar_name,'_std'];
    all_stats_T=outerjoin(all_stats_T,trk_scalars_T{s},'Mergekeys',true);  % <<<<<<<<< ahmad: changed join to outerjoin
    if NO_OUTLIERS==0
        T_file=fullfile(dissection_dir,'Native',[DISSECTION,'_',scalar_name,'.csv']);
    else
        T_file=fullfile(dissection_dir,'Native',[DISSECTION,'_no_outliers_',scalar_name,'.csv']);
    end
    
    writetable(trk_scalars_T{s},T_file);
end


if NO_OUTLIERS==0
    all_stats_csv=fullfile(dissection_dir,'Native',[DISSECTION,'_STATS.csv']);
    all_stats_mat=fullfile(dissection_dir,'Native',[DISSECTION,'_STATS.mat']);
else
    all_stats_csv=fullfile(dissection_dir,'Native',[DISSECTION,'_no_outliers_STATS.csv']);
    all_stats_mat=fullfile(dissection_dir,'Native',[DISSECTION,'_no_outliers_STATS.mat']);
end

for i =1:length(all_stats_T.Properties.VariableNames) % <<<<<<<<< ahmad: set missing values to -999
    all_stats_T.(i)(isnan(all_stats_T.(i))) = missingCode;
end 

writetable(all_stats_T,all_stats_csv);
save(all_stats_mat,'all_stats_T');

return;

%==================================
% writing a nice table for results
%==================================
fid2 = fopen(txt_results, 'w');
fprintf(fid2,['MEGATRACK ANALYSIS:\t\t',metric_type,'\n']);
fprintf(fid2,'Trackfile\tTrackcount\tVol(voxel_count)\tVol(mL)\t');

if nummaps>0  %we may want to analyse only volume...
    for s=1:nummaps
        fprintf(fid2,['\t\t',METRICS{s},'(mean)\t']);
    end
end
if HMOA_MODE==1
    fprintf(fid2,['\t\tHMOA(mean)\t\tHMOA(std)']);
end

for s=1:numsubjects
    file=metric_stats{s}.Trackfile;
    fprintf(fid2,'\n%s\t%d\t\t\t%d\t\t%d', file(1:min(10,length(file))),metric_stats{s}.track_count,metric_stats{s}.voxel_count,metric_stats{s}.volume_ml);
    for m=1:nummaps
        fprintf(fid2,'\t%d',metric_stats{s}.density_means(m));
        
    end
    if HMOA_MODE==1
        fprintf(fid2,'\t%d\t%d',metric_stats{s}.mean_HMOA,metric_stats{s}.std_HMOA);
    end
end
fprintf(fid2,'\n');
fclose (fid2);


end


function [nosubjects] = get_nosubjects(txt_info)
nosubjects=0;
fid=fopen(txt_info);
while ~feof(fid)
    
    lin=fgetl(fid);
    if isempty(lin)
        continue
    elseif strcmp(lin(1),'S')
        nosubjects=nosubjects+1;
    else
        continue
    end
end
fclose(fid);
end

