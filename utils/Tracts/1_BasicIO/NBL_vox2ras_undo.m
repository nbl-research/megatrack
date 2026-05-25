function [TRACTS_OUT] = NBL_vox2ras_undo(INFO, TRACTS)

% [TRACTS_OUT] = NBL_vox2ras_undo(INFO, TRACTS)
% 
% Applies the inverse of the vox_to_ras transformation in INFO to TRACTS.
% INFO is not modified. This effectively takes the coordinates of the
% streamlines from world space to voxel space.
% 
% See also: NBL_vox2ras_apply, NBL_trk_vox2ras.
% 
% Ahmad Beyh | NatBrainLab
% Version date: 20170908

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

vox2ras    = INFO.vox_to_ras';
TRACTS_OUT = TRACTS;

if sum(sum(vox2ras)) == 0
    warning('vox_to_ras is all zeros...not applying.')
    return
end

for i = 1:3
    vox2ras(:,i) = vox2ras(:,i) ./ INFO.voxel_size(i);
end

for i = 1:length(TRACTS)
    new = vox2ras \ ([TRACTS{i}(:,1:3)'; ones(1, size(TRACTS{i},1))] + 1);
    TRACTS_OUT{i}(:,1:3) = new(1:3,:)';
end
end
