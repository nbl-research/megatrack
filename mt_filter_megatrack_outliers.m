% Copyright (C) 2014-2026 Neuroimaging and Biophysics Lab - NBL
% Id: mt_filter_megatrack_outliers.m  MegaTrack 2016-11-18
% Authors: Flavio Dell'Acqua, Luis Lacerda, Pedro Luque Laguna
function [] = mt_filter_megatrack_outliers(mgt_out_dir, mgt_name, dissection)

dissect_dir = [ mgt_out_dir,'/',dissection ];

if ~exist(dissect_dir,'dir')
    disp(['Expected directory with ROIs for dissection ',  dissect_dir , ' does not exit.']);
    return;
end

concat_mgtk_name = [ mgt_name,'_',dissection,'_MNI'];
concat_trk = fullfile(dissect_dir, [concat_mgtk_name,'.trk']);
concat_SSID = fullfile(dissect_dir, [concat_mgtk_name,'_SSID_log.mat']);
concat_log = fullfile(dissect_dir, [concat_mgtk_name,'_Concat_log.txt']);
load(concat_SSID);

no_outliers_SSID=SSID;
d=0.9;
N=5;
n=5;
s=0.1;
min_ksize=2;
max_k_out=100;
conn_type='strong';
concat_trk_no_outliers=[concat_trk(1:end-4),'_no_outliers.trk'];
[no_outliers_info,no_outliers_tracks,no_outliers_SSID]=tbca_clean_trk(concat_trk,d,N,n,s,min_ksize,max_k_out,conn_type,no_outliers_SSID,concat_trk_no_outliers);
SSID=no_outliers_SSID;
save([concat_trk_no_outliers(1:end-4),'_SSID_log.mat'],'SSID');


subjct_id={};
mni_trk={};
dissected_mni_trk={};
dissected_native_trk={};
dissected_mni_trk_no_outliers={};
dissected_native_trk_no_outliers={};
mni_tracts_no_outliers={};
info_sub_tmp={};
tracks_sub_tmp={};
tracks_fx_sub_tmp={};
info_sub_tmp={};
filter_mni_tracks={};




fid=fopen(concat_log);
count=1;
while ~feof(fid)
    
    lin=fgetl(fid);
    
    if isempty(lin)
        continue
    elseif strcmp(lin(1),'S')
        z3=strfind(lin,sprintf('\t'));
        subjct_id{count}=str2num(lin(2:z3(1)-1));
        mni_trk{count}=lin(z3(end)+1:end);
        mni_trk{count} = strrep(mni_trk{count}, '_Compressed', '');
        native_trk{count} = strrep(mni_trk{count}, '_MNI', '');
        dissected_mni_trk{count} = fullfile(dissect_dir,'MNI',mni_trk{count});
        dissected_native_trk{count} = fullfile(dissect_dir,'Native',native_trk{count});
        dissected_mni_trk_no_outliers{count}=[dissected_mni_trk{count}(1:end-4),'_no_outliers.trk'];
        dissected_native_trk_no_outliers{count}=[dissected_native_trk{count}(1:end-4),'_no_outliers.trk'];
        mni_tracts_no_outliers{count}=SSID(SSID(:,1)==subjct_id{count},2);
        count=count+1;
    end
end
fclose(fid);


for count=1:length(subjct_id)
       
        if  exist(dissected_mni_trk_no_outliers{count},'file')
            disp(['Skiping ' dissected_mni_trk_no_outliers{count} ' already generated']);
            continue;
        end;
        
        disp(['Removing group outliers from mni in ',mni_trk{count}]);


        [info_sub_tmp{count}, tracks_sub_tmp{count}] = NBL_readtrk(dissected_mni_trk{count});
        [tracks_fx_sub_tmp{count}]=NBL_trk_FOV2MTX(info_sub_tmp{count}, tracks_sub_tmp{count});
        filter_mni_tracks{count}=tracks_fx_sub_tmp{count}(mni_tracts_no_outliers{count});
        info_sub_tmp{count}.n_count = length(mni_tracts_no_outliers{count});
        NBL_writetrk(info_sub_tmp{count},filter_mni_tracks{count},dissected_mni_trk_no_outliers{count});
        NBL_densitymap(info_sub_tmp{count},filter_mni_tracks{count},[dissected_mni_trk_no_outliers{count}(1:end-4),'.nii']);
end

for count=1:length(subjct_id)
    if  exist([dissected_mni_trk_no_outliers{count}(1:end-4),'_SSID_log.mat'],'file')==2
        disp(['Skiping ' ,[dissected_mni_trk_no_outliers{count}(1:end-4),'_SSID_log.mat'], ' already generated']);
        continue;
    end;
    save([dissected_mni_trk_no_outliers{count}(1:end-4),'_SSID_log.mat'],'SSID')
    
end


for count=1:length(subjct_id)
       
        if  exist(dissected_native_trk_no_outliers{count},'file')
            disp(['Skiping ' dissected_native_trk_no_outliers{count} ' already generated']);
            continue;
        end;
        
        disp(['Removing group outliers from native trk in ',dissected_native_trk{count}]);


        [info_sub_tmp{count}, tracks_sub_tmp{count}] = NBL_readtrk(dissected_native_trk{count});
        [tracks_fx_sub_tmp{count}]=NBL_trk_FOV2MTX(info_sub_tmp{count}, tracks_sub_tmp{count});
        filter_native_tracks{count}=tracks_fx_sub_tmp{count}(mni_tracts_no_outliers{count});
        info_sub_tmp{count}.n_count = length(mni_tracts_no_outliers{count});
        NBL_writetrk(info_sub_tmp{count},filter_native_tracks{count},dissected_native_trk_no_outliers{count});
        NBL_densitymap(info_sub_tmp{count},filter_native_tracks{count},[dissected_native_trk_no_outliers{count}(1:end-4),'.nii']);
end

for count=1:length(subjct_id)
    if  exist([dissected_native_trk_no_outliers{count}(1:end-4),'_SSID_log.mat'],'file')==2
        disp(['Skiping ' ,[dissected_native_trk_no_outliers{count}(1:end-4),'_SSID_log.mat'], ' already generated']);
        continue;
    end;
    save([dissected_native_trk_no_outliers{count}(1:end-4),'_SSID_log.mat'],'SSID')
    
end




return




