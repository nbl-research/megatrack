% Copyright (C) 2014-2026 Neuroimaging and Biophysics Lab - NBL
% Id: mt_filter_megatrack.m  MegaTrack 2016-11-18
% Authors: Flavio Dell'Acqua, Luis Lacerda, Pedro Luque Laguna

function []= mt_filter_megatrack(mgt_out_dir,mgt_name,dissection, GET_RESIDUAL)

dissect_dir = strcat(mgt_out_dir,'/',dissection);

if ~exist(dissect_dir,'dir')
    disp(['Expected directory with ROIs for dissection ',  dissect_dir, ' does not exit.']);
    return;
end

mgt_trk = fullfile(mgt_out_dir,[mgt_name,'.trk']);
compressed_trk = fullfile(dissect_dir,[ mgt_name,'_',dissection,'_compress.trk']);
residual_trk = fullfile(dissect_dir,[ mgt_name,'_',dissection,'_compress_residual.trk']);

if exist(compressed_trk,'file')
    disp(['Disssected Megatrack for '  dissection ' already generated: ' compressed_trk]);
    return;
end;

%=================================
%loading SSID
%=================================
SSID_info = fullfile(mgt_out_dir,[mgt_name,'_SSID_log.mat']);
load(SSID_info);
mgtk_ssid=SSID;
mgtk_dissected_ind=zeros(size(mgtk_ssid,1),1);
concatlog   = fullfile(mgt_out_dir,[mgt_name,'_Concat_log.txt']);

fid=fopen(concatlog);
while ~feof(fid)
    
    lin=fgetl(fid);
    
    if isempty(lin)
        continue
    elseif strcmp(lin(1),'S')
        z3=strfind(lin,sprintf('\t'));
        subjct_id=str2num(lin(2:z3(1)-1));
        mni_trk=lin(z3(end)+1:end);
        mni_trk = strrep(mni_trk, '_Compressed', '');
        disp(mni_trk);
        dissected_mni_ssid= fullfile(dissect_dir,'MNI',[mni_trk(1:end-4),'_',dissection,'_SSID_log.mat']);
        if  ~exist(dissected_mni_ssid,'file')
            disp(['SSID_log info for ' mni_trk ' does not exist']);
            continue;
        end;
        load(dissected_mni_ssid,'SSID');
        mni_trk_ssid=SSID;
        mni_trk_ssid(:,1)=subjct_id;
        mni_trk_dissected_ind=ismember( mgtk_ssid, mni_trk_ssid,'rows' );
        mgtk_dissected_ind=mgtk_dissected_ind + mni_trk_dissected_ind;
        
    end
end
fclose(fid);

%=================================
% Filtering MNI tract
%=================================

[INFO,TRACTS] = NBL_readtrk(mgt_trk);
[TRACTSmtx]   = NBL_trk_FOV2MTX(INFO,TRACTS);

mgtk_dissected_indicator=mgtk_dissected_ind==1;

dissected_indxs = find(mgtk_dissected_indicator==1);
non_dissected_indxs = find(mgtk_dissected_indicator==0);
dissected_TRACTSmtx=TRACTSmtx(dissected_indxs);
INFO_dissected=INFO;
INFO_dissected.n_count=length(dissected_indxs);
NBL_writetrk(INFO_dissected,dissected_TRACTSmtx,compressed_trk);
%NBL_densitymap(INFO_dissected,dissected_TRACTSmtx,[compressed_trk(1:end-4),'.nii']);
mgtk_concat_ssid=mgtk_ssid;
mgtk_concat_ssid(non_dissected_indxs,:)=[];
SSID=mgtk_concat_ssid;
save([compressed_trk(1:end-4),'_SSID_log.mat'],'SSID')

if GET_RESIDUAL==1
    mgtk_residual_ind=mgtk_dissected_ind==0;
    residual_indxs = find(mgtk_residual_ind==1);
    non_residual_indxs = find(mgtk_residual_ind==0);
    residual_TRACTSmtx=TRACTSmtx(residual_indxs);
    INFO_residuals=INFO;
    INFO_residuals.n_count=length(residual_indxs);
    NBL_writetrk(INFO_residuals,residual_TRACTSmtx,residual_trk);
    %NBL_densitymap(INFO_residuals,residual_TRACTSmtx,[residual_trk(1:end-4),'.nii']);
    mgtk_residual_ssid=mgtk_ssid;
    mgtk_residual_ssid(non_residual_indxs,:)=[];
    SSID=mgtk_residual_ssid;
    save([residual_trk(1:end-4),'_SSID_log.mat'],'SSID')
end

return;
