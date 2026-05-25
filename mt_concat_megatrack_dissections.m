% Copyright (C) 2014-2026 Neuroimaging and Biophysics Lab - NBL
% Id: mt_concat_megatrack_dissections.m  MegaTrack 2016-11-18
% Authors: Flavio Dell'Acqua, Luis Lacerda, Pedro Luque Laguna

function []= mt_concat_megatrack_dissections(mgt_out_dir,mgt_name,dissection,GET_RESIDUAL, REMOVE_SUBJECT_OUTLIERS)

dissect_dir = strcat(mgt_out_dir,'/',dissection);

if ~exist(dissect_dir,'dir')
    disp(['Expected directory with ROIs for dissection ',  dissect_dir, ' does not exit.']);
    return;
end

concat_mgtk_name = [ mgt_name,'_',dissection,'_MNI'];
resisdual_mgtk_name = [ mgt_name,'_',dissection,'_MNI_residual'];
concat_trk = fullfile(dissect_dir, [concat_mgtk_name,'.trk']);

if exist(concat_trk,'file')
    disp(['Disssected Megatrack for '  dissection ' already generated: ' concat_trk]);
    return;
end;

%=================================
%loading SSID
%=================================
SSID_info = fullfile(mgt_out_dir,[mgt_name,'_SSID_log.mat']);
load(SSID_info);
mgtk_ssid=SSID;
mgtk_dissected_ind=zeros(size(mgtk_ssid,1),1);
concatlog   = fullfile(mgt_out_dir,[mgt_name, '_Concat_log.txt']);

trk_count=0;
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
        subjectname=mni_trk(1:end-4);
        disp(mni_trk);
        dissected_mni_trk = fullfile(dissect_dir,'MNI',[mni_trk(1:end-4),'_',dissection,'.trk']);        
        dissected_mni_no_outliers_trk = fullfile(dissect_dir,'MNI',[mni_trk(1:end-4),'_',dissection,'_no_outliers.trk']);        
        residual_trk     =  fullfile(dissect_dir,'MNI',[mni_trk(1:end-4),'_',dissection,'_Residual.trk']);

        trk_count=trk_count+1;
        if REMOVE_SUBJECT_OUTLIERS==0
        if  ~exist(dissected_mni_trk,'file')
            disp(['Dissected mni trk ' dissected_mni_trk ' does not exist']);
            continue;
        end;         
        data.subj_no{trk_count}      =subjct_id;
        data.subj_name{trk_count}    =subjectname;
        data.trk_name{trk_count}     =dissected_mni_trk;
        
        residual_data.subj_no{trk_count}      =subjct_id;
        residual_data.subj_name{trk_count}    =subjectname;
        residual_data.trk_name{trk_count}     =residual_trk;
        else
        if  ~exist(dissected_mni_no_outliers_trk,'file')
            disp(['Dissected mni trk ' dissected_mni_trk ' does not exist']);
            continue;
        end;         
        data.subj_no{trk_count}      =subjct_id;
        data.subj_name{trk_count}    =subjectname;
        data.trk_name{trk_count}     =dissected_mni_no_outliers_trk;
        
        residual_data.subj_no{trk_count}      =subjct_id;
        residual_data.subj_name{trk_count}    =subjectname;
        end
    end
end
fclose(fid);

% create megatrack with compress=0 as data here is already compressed
mt_concatenate_dissections(data,dissect_dir,concat_mgtk_name);
if GET_RESIDUAL==1
    mt_concatenate_dissections(residual_data,dissect_dir,resisdual_mgtk_name);
end

return;
