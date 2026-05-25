% Copyright (C) 2014-2026 Neuroimaging and Biophysics Lab - NBL
% Id: mt_dissect_native_tracks.m  MegaTrack 2017-08-04
% Authors: Flavio Dell'Acqua, Luis Lacerda, Pedro Luque Laguna

function [] = mt_dissect_native_tracks(input_dir, mgt_out_dir, dissection, parNumWork, SYMSPLIT)

dissect_dir = [mgt_out_dir,filesep,dissection];

if ~exist(dissect_dir,'dir')
    disp(['Expected directory with ROIs for dissection ',  dissect_dir , ' does not exit.']);
    return;
end

dissect_native_dir = [dissect_dir,filesep,'Native'];
txt_info=[mgt_out_dir, filesep, 'Megatrack_Concat_log.txt'];
if ~exist(dissect_native_dir, 'dir')
    mkdir(dissect_native_dir)
end

if exist ('SYMSPLIT','var') && ~isempty(SYMSPLIT) && SYMSPLIT==1
    for hemisphere = {'LH' 'RH'}
        hemi = char(hemisphere);
        dissect_dir_hemi        = [mgt_out_dir, filesep, dissection, '_', hemi];
        dissect_dir_hemi_native = [ dissect_dir_hemi, filesep, 'Native'];
        if ~exist(dissect_dir_hemi_native,'dir')
            mkdir(dissect_dir_hemi_native);
        end
        copyfile(txt_info, [dissect_dir_hemi, filesep, 'Megatrack_Concat_log.txt']);
    end
else
    SYMSPLIT = 0;
end

fid = fopen(txt_info);
numSubj = 0;

% Prepare for parfor.
allInfo = [];
allInfo.ids    = cell(1);
allInfo.mniTrk = cell(1);
allInfo.natTrk = cell(1);
allInfo.disTrk = cell(1);
allInfo.ssid   = cell(1);
% allInfo.resTrk = cell(1);

while ~feof(fid)
    lin = fgetl(fid);
    if isempty(lin)
        continue
    elseif strcmp(lin(1),'S')
        numSubj = numSubj+1;
        z3 = strfind(lin,sprintf('\t'));
        allInfo.ids{numSubj}    = str2num(lin(2:z3(1)-1));
        allInfo.mniTrk{numSubj} = lin(z3(end)+1:end);
        allInfo.mniTrk{numSubj} = strrep(allInfo.mniTrk{numSubj}, '_Compressed', '');
        allInfo.natTrk{numSubj} = [allInfo.mniTrk{numSubj}(1:end-8),'.trk'];
        allInfo.disTrk{numSubj} = fullfile(dissect_dir,'Native',[allInfo.natTrk{numSubj}(1:end-4),'_',dissection,'.trk']);
        allInfo.ssid{numSubj}   = fullfile(dissect_dir,'MNI',[allInfo.mniTrk{numSubj}(1:end-4),'_',dissection,'_SSID_log.mat']);
    end
end

NBL_parpool(parNumWork);
poolobj = gcp;
addAttachedFiles(poolobj, allInfo.ssid);

parfor subj=1:numel(allInfo.ids)
    
    subjct_id     = allInfo.ids{subj};
    mni_trk       = allInfo.mniTrk{subj};
    native_trk    = allInfo.natTrk{subj};
    
    for hemisphere = {'LH' 'RH' 'NoHemi'}
        
        hemi = char(hemisphere);
        
        if SYMSPLIT==1 && strcmp(hemi,'NoHemi')
            continue
        elseif SYMSPLIT==0 && (strcmp(hemi,'LH') || strcmp(hemi,'RH'))
            continue
        end
        
        if SYMSPLIT==1
            dissect_dir_hemi        = [mgt_out_dir, filesep, dissection, '_', hemi];
            dissect_dir_hemi_native = [ dissect_dir_hemi, filesep, 'Native'];
            dissected_trk           = fullfile(dissect_dir_hemi_native, [allInfo.natTrk{subj}(1:end-4),'_',dissection,'_',hemi,'.trk']);
            SSID_info               = fullfile(dissect_dir_hemi,'MNI',[allInfo.mniTrk{subj}(1:end-4),'_',dissection,'_',hemi,'_SSID_log.mat']);
        else
            dissected_trk = allInfo.disTrk{subj};
            SSID_info     = allInfo.ssid{subj};
        end
        
        disp(native_trk);
        
        if  exist(dissected_trk,'file')
            disp(['Skiping ' dissected_trk ' already generated']);
            continue;
        end;
        
        disp(['Dissecting ',dissection,' from mni trk in ',native_trk]);
        
        SSID = load_in_parfor(SSID_info);
        mni_dissected_tracts = SSID(:,2);
        [info_sub_tmp, tracks_sub_tmp] = NBL_readtrk(fullfile(input_dir, native_trk));
        [tracks_fx_sub_tmp]  = NBL_trk_FOV2MTX(info_sub_tmp, tracks_sub_tmp);
        
        filter_native_track  = tracks_fx_sub_tmp(mni_dissected_tracts);
        info_sub_tmp.n_count = length(mni_dissected_tracts);
        %[info_sub_tmp, filter_native_track] = NBL_trk_filter_extra_info(info_sub_tmp, tracks_fx_sub_tmp,sbj_xtra_info);
        cut_filter_native_track = filter_native_track;
        
        NBL_writetrk(info_sub_tmp,cut_filter_native_track,dissected_trk);
        NBL_densitymap(info_sub_tmp,cut_filter_native_track,[dissected_trk(1:end-4),'.nii']);
        save_in_parfor([dissected_trk(1:end-4),'_SSID_log.mat'],SSID)
        
        
        %     %%%% <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<< PROB OKAY TO REMOVE THIS.
        %     scalar_name = strtrim(info_sub_tmp.scalar_name(:,1)');
        %     scalar_name = scalar_name(scalar_name~=0);
        %     %         max_scalars=info_sub_tmp.n_scalar;
        %     max_scalars = 1;
        %     for i=1:max_scalars
        %         continue;
        %         scalar_name = strtrim(info_sub_tmp.scalar_name(:,2*i - 1)');
        %         scalar_name = scalar_name(scalar_name~=0);
        %         disp(['Computing ',  scalar_name , ' along ' dissection ' dissected tracts for '  mni_trk ]);
        %         NBL_trk_scalar_map(info_sub_tmp,cut_filter_native_track,[dissected_trk(1:end-4),'_',scalar_name,'.nii'],i);
        %     end
        %     %%%% <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
        
    end
end

fclose(fid);

end

%--------------------------------------------------------------------------

function save_in_parfor(varargin)
savefile = varargin{1};
for i = 2:nargin
    savevar.(inputname(i)) = varargin{i}; %#ok
end
save(savefile, '-struct', 'savevar')
end

%--------------------------------------------------------------------------

function SSID = load_in_parfor(filename) 
    load(filename);
end



