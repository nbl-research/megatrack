% Copyright (C) 2014-2026 Neuroimaging and Biophysics Lab - NBL
% Id: mt_concatenate_dissections.m  MegaTrack 2016-11-18
% Authors: Flavio Dell'Acqua, Luis Lacerda, Pedro Luque Laguna

function []= mt_concatenate_dissections(data,out_dir,name)

output_trk  = fullfile(out_dir,[name,'.trk']);
output_nii  = fullfile(out_dir,[name,'.nii']);
fulllogname = fullfile(out_dir,[name,'_SSID_log.mat']);
concatlog   = fullfile(out_dir,[name,'_Concat_log.txt']);
mni_dir_out = [out_dir,'/MNI'];
trk_count   = length(data.trk_name);

% Dont create Megatrack if it already exists
if  exist(output_trk,'file')
    disp(['Megatrack ' output_trk ' already generated']);
    return;
end;

% Create a MNI directory to put the filtered trk
if  ~exist(mni_dir_out,'dir')
    mkdir(mni_dir_out);
end;

% Set counters to zero
number_streamlines=0;

fid = fopen(concatlog, 'a');
if fid == -1
    disp(['Cannot open file for writing:' concatlog]);
end

% Loop through each trk file to concatenate all streamlines into a big
% MEGATRACK cell array. We add a new column to each streamline to indicate
% its corresponding subject id
for k=1:trk_count
    
    tmpSSID=[];
    % Read each input track file (and its compressed version)
    [mni_info, mni_tracks] = NBL_readtrk(data.trk_name{k});
    temp_info=mni_info;
    [tmp_mni_tracks]=NBL_trk_FOV2MTX(temp_info, mni_tracks);    
        
    % Initialise the ID strings if no filter has been applied yet
    if isempty(tmpSSID)
        tmpSSID=zeros(temp_info.n_count,4);
        tmpSSID(:,2)=1:temp_info.n_count;
    end
    
    concat_mni_tracks=tmp_mni_tracks;
    
    % nrows contain an array with the sizes of each streamline
    % double_tmp_tracks is a big array with all points in all streamlines
    [nrows, ~] = cellfun(@size, concat_mni_tracks);
    double_tmp_tracks=cell2mat(concat_mni_tracks);
    
    % Add a new column at the end of the array to store the subject id
    num_subj=data.subj_no{k};
    double_tmp_tracks(:,end+1)=ones(sum(nrows,1),1)*num_subj; %SBJID need to be update to property OBSOLETE
            
    % Convert back all points to a cell array of tracks now with subject ids
    big_tmp=mat2cell(double_tmp_tracks, nrows);
    
    % Also set up the tmpSSID array mapping streamline ids to subject id
    tmpSSID=tmpSSID;
    tmpSSID(:,1)=num_subj;
    
    % Finally, concatenate the array of tracks to the big Megatrack and the
    % big SSID
    if num_subj==1
        MEGATRACK=big_tmp;
        MEGA_SSID=tmpSSID;
    else
        MEGATRACK=cat(1,MEGATRACK,big_tmp);
        MEGA_SSID= cat(1,MEGA_SSID,tmpSSID);
    end
    
    % Update the total streamline count and write the log file
    number_streamlines=number_streamlines + length(nrows);
    [~, trk_name] = fileparts(data.trk_name{k});
    fprintf(fid,'S%s\t%s\n', num2str(num_subj),[trk_name,'.trk']);
    
end
fclose (fid);

INFO=temp_info;
INFO.n_scalar=size(double_tmp_tracks,2)-3;
INFO.n_count=number_streamlines;

NBL_writetrk(INFO,MEGATRACK,output_trk);
%NBL_densitymap(INFO,MEGATRACK,output_nii);
SSID=MEGA_SSID;
save(fulllogname,'SSID');

%maxgaussdist=4;
%for i=1:5
%    [INFO_MEGA_NO_OUTLIERS,MEGA_NO_OUTLIERS,forSSID_out]=NBL_trk_filter_outliers(INFO,MEGATRACK,maxgaussdist,MEGA_SSID);
%    output_trk_no_outliers  = fullfile(out_dir,[name,num2str(maxgaussdist),'.trk']);
%    NBL_writetrk(INFO_MEGA_NO_OUTLIERS,MEGA_NO_OUTLIERS,output_trk_no_outliers);
%    maxgaussdist=maxgaussdist+1;
%end


