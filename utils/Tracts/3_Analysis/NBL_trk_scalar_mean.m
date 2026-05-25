function [m, sd] = NBL_trk_scalar_mean(trk, map, method)

% [mean, sd] = NBL_trk_scalar_mean(trk, map, method)
% Computes mean scalar value of streamlines by interpolating a 3D map (e.g. 
% FA).
% 
% Required
%   trk ...... Name of trk file or {info, tracks}.
%   map ...... Name of NIfTI file or pre-loaded structure.
% Optional
%   method ... Interpolation method: 'linear' (default)
%                                    'nearest'
%                                    'spline'
%                                    'cubic'


% Ahmad Beyh | NatBrainLab
% Version date: 20180727

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Load.

narginchk(2,3)

% Tracks.
if ischar(trk)
    [info, tracks] = NBL_readtrk(trk);
else
    info   = trk{1};
    tracks = trk{2};
end

% Map.
if ischar(map)
    nii = NBL_load_nii(map);
else
    nii = map;
end

% Method.
if exist('method','var') && ~isempty(method)
    if strcmpi(method,'linear')
        method = 'linear';
    elseif strcmpi(method,'nearest')
        method = 'nearest';
    elseif strcmpi(method,'spline')
        method = 'spline';
    elseif strcmpi(method,'cubic')
        method = 'cubic';
    else
        error('Method option not recognised.')
    end
else
    method = 'linear';
end

% Check.

trkvox = info.voxel_size;
trkdim = info.dim;
trkfov = trkvox .* trkdim;
niivox = nii.hdr.dime.pixdim(2:4);
niidim = nii.hdr.dime.dim(2:4);
niifov = niivox .* niidim;

if trkvox(1) ~= niivox(1) || trkvox(2) ~= niivox(2) || trkvox(3) ~= niivox(3)
    warning('trk and map have different voxel sizes.')
end
if trkfov(1) ~= niifov(1) || trkfov(2) ~= niifov(2) || trkfov(3) ~= niifov(3)
    error('trk and map are not in the same field of view.')
end

%% Get values.

xyz      = cell2mat(tracks);
xyz(:,1) = xyz(:,1) / trkvox(1);
xyz(:,2) = xyz(:,2) / trkvox(2);
xyz(:,3) = xyz(:,3) / trkvox(3);

vals = interp3(nii.img, xyz(:,2), xyz(:,1), xyz(:,3), method); %swap x & y for interp3.

m  = mean(vals);
sd = std(vals);

