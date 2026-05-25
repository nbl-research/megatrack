% Copyright (C) 2014-2026 Neuroimaging and Biophysics Lab - NBL
% Id: mt_clean_megatrack_residual.m  MegaTrack 2016-11-18
% Authors: Flavio Dell'Acqua, Luis Lacerda, Pedro Luque Laguna

function [] = mt_clean_megatrack_residual( mgt_out_dir,dissection,GET_RESIDUAL)

dissect_dir = [ mgt_out_dir,'/',dissection ];

if ~exist(dissect_dir,'dir')
    disp(['Expected directory with ROIs for dissection ',  dissect_dir , ' does not exit.']);
    return;
end

dissect_mni_dir = [ dissect_dir,'/MNI'];
txt_info=[mgt_out_dir,'/Megatrack_Concat_log.txt'];
if ~exist( dissect_mni_dir, 'dir'), mkdir(dissect_mni_dir); end

residual_mni_trk = fullfile(mgt_out_dir,dissection,['Megatrack_', dissection, '_MNI_residual.trk']);
clean_mni_trk = [residual_mni_trk(1:end-4),'_clean.trk'];
shit_trk  = [residual_mni_trk(1:end-4),'_RESIDUAL.trk'];

if  exist(clean_mni_trk,'file')
    disp(['Skiping ' clean_mni_trk ' already generated']);
    return;
end;

[residual_info, residual_tracks] = NBL_readtrk(residual_mni_trk);
[residual_tracks_fx]=NBL_trk_FOV2MTX(residual_info, residual_tracks);
load([residual_mni_trk(1:end-4),'_SSID_log.mat']);
residual_SSID=SSID;

AND_ONLY=1;
[shit_info,shit_tracks,shit_SSID]=mt_trk_filter_tract(residual_info,residual_tracks_fx,dissect_dir,residual_SSID,AND_ONLY);

NBL_writetrk(shit_info,shit_tracks,shit_trk)
SSID=shit_SSID;
save([shit_trk(1:end-4),'_SSID_log.mat'],'SSID')


if GET_RESIDUAL==1
    clean_indxs = find(~ismember(residual_SSID(:,2),shit_SSID(:,2)));
    shit_indxs = ismember(residual_SSID(:,2),shit_SSID(:,2));
    clean_TRACTSmtx=residual_tracks(clean_indxs);
    INFO_clean=residual_info;
    INFO_clean.n_count=length(clean_indxs);
    NBL_writetrk(INFO_clean,clean_TRACTSmtx,clean_mni_trk);
    residual_ssid=residual_SSID;
    residual_ssid(shit_indxs,:)=[];
    SSID=residual_ssid;
    save([clean_mni_trk(1:end-4),'_SSID_log.mat'],'SSID');
end


