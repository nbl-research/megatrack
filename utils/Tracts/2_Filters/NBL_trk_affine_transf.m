function [AFF_TRACTS_INFO, AFF_TRACTS]=NBL_trk_affine_transf(TRACTS_INFO, TRACTS, SRC, REF, affine_mat)

% [AFF_TRACTS_INFO, AFF_TRACTS] = NBL_trk_affine_transf(TRACTS_INFO, TRACTS, SRC, REF, affine_mat)
% 
% Applies FSL affine to trk file.
% Coordinates of the input trk are in mm.
% 
%   TRACTS_INFO ... Trk header as returned by NBL_readtrk.m.
%   TRACTS ........ Trk data as returned by NBL_readtrk.m.
%   SRC ........... Nifti file defining source space.
%   REF ........... Nifti file defining target space.
%   affine_mat .... FSL affine matrix file.
% 
% See also: NBL_readtrk, NBL_trk_warp_transf, NBL_trk_warp_ants.

% Version: 2020-03-24

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%Load the affine transformations and source and ref images
[REF_INFO,REF_TYPE]=NBL_load_map(REF);
[SRC_INFO,SRC_TYPE]=NBL_load_map(SRC);
affineXYZ=load(affine_mat,'-ascii');

display(['Applying affine transform to ...',num2str(TRACTS_INFO.n_count)])

%Modidfy the affine transformations with the dimensions and voxels size
%from the REF image in ordoer to reproduce the output from diffusion toolkit
% affineXYZ(1,4)=(REF_INFO.dim(1)*REF_INFO.vox(1)) - affineXYZ(1,4);
affineXYZ(1,4)=(REF_INFO.dim(1)*REF_INFO.vox(1)) - affineXYZ(1,4) + 1;
affineXYZ(1,2)=-affineXYZ(1,2);
affineXYZ(1,3)=-affineXYZ(1,3);
affineXYZ(2,1)=-affineXYZ(2,1);
affineXYZ(3,1)=-affineXYZ(3,1);

%Apply the affine transformations to the tract points after updating the x
%coordinate with with the dimensions and voxels size from the SRC image in
%order to reproduce the output from diffusion toolkit
for k=1:TRACTS_INFO.n_count    
    pxyzXYZ=[TRACTS{k}(:,1:3),ones(size(TRACTS{k},1),1)];
    pxyzXYZ(:,1)=pxyzXYZ(:,1)-(SRC_INFO.dim(1)*SRC_INFO.vox(1));
    pxyzXYZ_a=(affineXYZ*pxyzXYZ')';
    AFF_TRACTS{k}(:,1:3)=pxyzXYZ_a(:,1:3);
end

if TRACTS_INFO.n_scalar>0
    for k=1:TRACTS_INFO.n_count
        AFF_TRACTS{k}(:,4:3+TRACTS_INFO.n_scalar)=TRACTS{k}(:,4:3+TRACTS_INFO.n_scalar);
    end
end
AFF_TRACTS_INFO=TRACTS_INFO;
AFF_TRACTS_INFO.dim=REF_INFO.dim;
AFF_TRACTS_INFO.voxel_size=REF_INFO.vox;
AFF_TRACTS_INFO.coord_shift=[0,0,0];
AFF_TRACTS = AFF_TRACTS';

return;
