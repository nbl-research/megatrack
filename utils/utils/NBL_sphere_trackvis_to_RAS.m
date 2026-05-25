function [sphere_RAS] = NBL_sphere_trackvis_to_RAS(sphereROI, trkInfo)

% [sphere_RAS] = NBL_sphere_trackvis_to_RAS(sphereROI, trkInfo)
% Returns the coordinates and radius of the input sphere in mm (RAS).
% 
% sphereROI ... [x;y;z;r] 4x1 vector indicating the centre and radius of 
%               the sphere ROI as reported in TrackVis.
% trkInfo ..... header of the corresponding trk file. 


% Ahmad Beyh | NatBrainLab
% Version date: 2019-01-18

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

roi  = sphereROI;
info = trkInfo;
sz   = size(roi);

% Make sure roi is 4x1.
if sz(1) == 1 && sz(2) == 4
    roi = roi';
elseif sz(1) ~= 4 || sz(2) ~= 1
    error('Unexpected size of input vector ''sphereROI''.')
end

% Transform roi.
roi(1)   = info.dim(1) - roi(1) + 1; %flip X
roi(2)   = info.dim(2) - roi(2) + 1; %flip Y
roi(1:3) = roi(1:3) .* info.voxel_size; %convert to mm
roi(1:3) = roi(1:3) - (0.5 * info.voxel_size); %shift sphere to voxel centre
roi(4)   = roi(4) * info.voxel_size(1);

sphere_RAS = roi;

end
