function [NORM_INFO, NORM_TRACTS] = mt_normalize_track(input_trk, mni_affine_trk, output_trk, t1_affine_trk, t1_trk, native_brain, t1_brain, t1_brain_MNI, affine2t1, affine2mni, warp2t1, warp2mni, remove_scalar, antsWarp)

% [NORM_INFO, NORM_TRACTS] = mt_normalize_track(input_trk, mni_affine_trk, output_trk, t1_affine_trk, t1_trk, native_brain, t1_brain, t1_brain_MNI, affine2t1, affine2mni, warp2t1, warp2mni, remove_scalar, antsWarp)
% 
% Applies affine and warp transforms to input trk.
% This can be a single or two step transformation, e.g.:
% Native -> Templte   OR   Native -> T1 -> Template.

% Copyright (C) 2014-2026 Neuroimaging and Biophysics Lab - NBL
% Id: mt_normalize_track.m  MegaTrack 2020-03-24
% Authors: Flavio Dell'Acqua, Luis Lacerda, Pedro Luque Laguna, Ahmad Beyh

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%% Skip is final trk already generated.
if exist(output_trk,'file')
    disp(['Normalised trk file ', output_trk, ' already generated.']);
    NORM_INFO   = [];
    NORM_TRACTS = [];
    return;
end

%%% Default is to keep scalar values.
if ~exist('remove_scalar','var') || isempty(remove_scalar)
    remove_scalar=0;
end

%%% Display start message.
disp(['Normalising trk file ', input_trk, ' to space of ', t1_brain_MNI])

% --------------------------------------- %
% STAGE 1: AFFINE + WARP TRK TO T1 SPACE. %
% --------------------------------------- %

%%% If this is a two-stage transformation.
if ~isempty(warp2t1) || ~isempty(affine2t1)
    
    %%% Skip if T1 trk already generated.
    if exist(t1_trk,'file')==2
        disp(['Found existing ', t1_trk]);
    else
        
        %%% Read input trk file and remove scalars.
        [NATIVE_INFO, NATIVE_TRACTS] = NBL_readtrk(input_trk);
        
        if NATIVE_INFO.n_scalar > 0 && remove_scalar
            disp('Removing scalars')
            n_count = length(NATIVE_TRACTS);
            tic
            for t = 1:n_count
                NATIVE_TRACTS{t}(:,4:end) = [];
            end
            toc
            NATIVE_INFO.n_scalar = 0;
        end
        
        %%% Skip if already generated.
        if exist(t1_affine_trk,'file')==2
            disp(['Found existing ', t1_affine_trk]);
        else
            
            %%% Apply affine transformation (Native->T1).
            [T1_AFF_INFO, T1_AFF_TRACTS] = NBL_trk_affine_transf(NATIVE_INFO, NATIVE_TRACTS, native_brain, t1_brain, affine2t1);
            
            clear NATIVE_INFO NATIVE_TRACTS
            
            %%% If Native->T1 is based on affine + warp.
            if ~strcmp(t1_trk, t1_affine_trk)
                
                %%% If using FSL warp...
                if ~exist('antsWarp','var') || isempty(antsWarp) || antsWarp==0
                    
                    %%% Convert trk coordinates to voxel indexing.
                    [T1_AFF_TRACTS_MTX] = NBL_trk_FOV2MTX(T1_AFF_INFO, T1_AFF_TRACTS);
                    clear T1_AFF_TRACTS
                    
                    %%% Apply warp.
                    [T1_TRACTS] = NBL_trk_warp_transf(T1_AFF_INFO, T1_AFF_TRACTS_MTX, warp2t1, 10); % smooth kernel size 10
                    
                    %%% Convert warped coordinates back to mm.
                    T1_TRACTS = NBL_trk_MTX2FOV(T1_AFF_INFO, T1_TRACTS);
                    
                else
                    
                    %%% If using ANTs warp...
                    [T1_TRACTS] = NBL_trk_warp_ants(T1_AFF_INFO, T1_AFF_TRACTS, warp2t1);
                    
                end
                
            else
                
                %%% If Native->T1 is based on affine only.
                T1_TRACTS = T1_AFF_TRACTS;
                
            end
        end
    end
    
    T1_INFO = T1_AFF_INFO;
    
else
    
    %%% If this is a single-stage transformation,
    %%% assign native trk to output of first stage. 
    [T1_INFO, T1_TRACTS] = NBL_readtrk(input_trk);
    
    t1_brain = native_brain;
    
end

clear T1_AFF_INFO T1_AFF_TRACTS T1_AFF_TRACTS_MTX

% ---------------------------------------- %
% STAGE 2: AFFINE + WARP TRK TO MNI SPACE. %
% ---------------------------------------- %

%%% Apply affine to T1 tracts (T1->MNI affine).
if exist(mni_affine_trk,'file')==2
    disp(['Found existing ',mni_affine_trk]);
else
    [MNI_AFF_INFO, MNI_AFF_TRACTS] = NBL_trk_affine_transf(T1_INFO, T1_TRACTS, t1_brain, t1_brain_MNI, affine2mni);
end

clear T1_INFO T1_TRACTS

%%% If using FSL warp...
if ~exist('antsWarp','var') || isempty(antsWarp) || antsWarp==0
    
    %%% Convert trk coordinates to voxel indexing.
    [MNI_AFF_TRACTS_MTX] = NBL_trk_FOV2MTX(MNI_AFF_INFO, MNI_AFF_TRACTS);
    clear MNI_AFF_TRACTS
    
    %%% Apply warp.
    [NORM_TRACTS]  = NBL_trk_warp_transf(MNI_AFF_INFO, MNI_AFF_TRACTS_MTX, warp2mni, 10); % smooth kernel size 10
    
else
    
    %%% If using ANTs warp...
    [NORM_TRACTS] = NBL_trk_warp_ants(MNI_AFF_INFO, MNI_AFF_TRACTS, warp2mni);
    
end

NORM_INFO = MNI_AFF_INFO;

clear MNI_AFF_TRACTS MNI_AFF_TRACTS_MTX

%%% Convert final trk coordinates to voxel indexing then write to file.
NORM_TRACTS_MTX = NBL_trk_FOV2MTX(NORM_INFO, NORM_TRACTS);

NBL_writetrk(MNI_AFF_INFO, NORM_TRACTS_MTX, output_trk);

end

