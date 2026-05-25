function [TRACTS]=NBL_trk_FOV2MTX(INFO,TRACTS,scaling_factor)

if ~exist('scaling_factor', 'var')
    scaling_factor=1;
elseif isempty(scaling_factor)
    scaling_factor=1;
end

dim        = INFO.dim;
voxel_size = INFO.voxel_size;
n_count    = INFO.n_count;

%disp('reordering data...')

if isfield(INFO,'coord_shift')
   INFO.coord_shift=INFO.coord_shift;
else 
   INFO.coord_shift=[1 1 1]; %this gives same results as trackvis density
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% check if it is passing values correctly

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

for t=1:n_count
    TRACTS{t}(:,1)=(TRACTS{t}(:,1)/voxel_size(1)+INFO.coord_shift(1))/scaling_factor;
    TRACTS{t}(:,2)=(TRACTS{t}(:,2)/voxel_size(2)+INFO.coord_shift(2))/scaling_factor;
    TRACTS{t}(:,3)=(TRACTS{t}(:,3)/voxel_size(3)+INFO.coord_shift(3))/scaling_factor;

end

end

