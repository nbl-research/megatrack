% Copyright (C) 2014-2026 Neuroimaging and Biophysics Lab - NBL
% Id: mt_dissect_megatrack.m  MegaTrack 2023-12-23
% Authors: Flavio Dell'Acqua, Luis Lacerda, Pedro Luque Laguna

function []= mt_dissect_megatrack(mgt_out_dir,mgt_name,dissection)

dissect_dir = strcat(mgt_out_dir,'/',dissection);

if ~exist(dissect_dir,'dir')
    disp(['Expected directory with ROIs for dissection ',  dissect_dir, ' does not exit.']);
    return;
end

mgt_trk = fullfile(mgt_out_dir,[mgt_name,'.trk']);
dissected_trk = fullfile(dissect_dir,[ mgt_name,'_',dissection,'.trk']);

if exist(dissected_trk,'file')
    disp(['Disssected Megatrack for '  dissection ' already generated: ' dissected_trk]);
    return;
end;

%=================================
%loading SSID
%=================================
SSID_info = fullfile(mgt_out_dir,[mgt_name,'_SSID_log.mat']);
load(SSID_info);

%=================================
%loading MNI tract
%=================================

[INFO,TRACTS] = NBL_readtrk(mgt_trk);
[TRACTSmtx]   = NBL_trk_FOV2MTX(INFO,TRACTS);

[INFO,TRACTSmtx,SSID] = mt_trk_filter_tract(INFO,TRACTSmtx,dissect_dir,SSID);

cd(dissect_dir)

NBL_writetrk(INFO,TRACTSmtx,dissected_trk);
%NBL_densitymap(INFO,TRACTSmtx,[dissected_trk(1:end-4),'.nii']);
save([dissected_trk(1:end-4),'_SSID_log.mat'],'SSID')

return;
