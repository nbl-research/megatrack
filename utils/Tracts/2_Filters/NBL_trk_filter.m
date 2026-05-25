function [infoOut, tractsOut, strListOut] = NBL_trk_filter(info, mmTracts, roi, roiType, rule, operator, strList)

% [infoOut, tractsOut, strListOut] = NBL_trk_filter(info, mmTracts, roi, roiType, rule, operator, strList)
% 
% Filters the input tracts using the input ROI.
% Coordinates of the output tracts are in mm.
% 
% Required input
% 
%   info ....... Info structure obtained from NBL_readtrk.m.
% 
%   mmTracts ... Tracts cell array obtained from NBL_readtrk.m.
%                Coordinates should be in mm.
% 
%   roi ........ Pre-loaded ROI used for filtering. This can be:
%                - NIfTI structure obtained from NBL_load_nii.m.
%                - 4-element vector representing a sphere's centre and 
%                  radius (see below for accepted coordinate conventions).
% 
%   roiType .... One of:
%                - 'nii'.
%                - 'sphere' (coordinates in mm, RAS convention).
%                - 'trackvis_sphere' (coordinates as seen in TrackVis).
% 
%   rule ....... One of:
%                - 'any_part'.
%                - 'either_end'.
%                - 'both_ends'.
% 
%   operator ... One of:
%                - 'and'.
%                - 'not'.
% 
% Optional input
% 
%   strList .... SSID list matrix.
% 
% See also:
% NBL_readtrk, NBL_load_nii, NBL_sphere_trackvis_to_RAS, NBL_trk_MTX2FOV.


% Ahmad Beyh
% Flavio Dell'Acqua
% Luis Lacerda
% NatBrainLab
% Version: 2020-04-23


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%% Check inputs.

narginchk(6,7)

roiType  = lower(roiType);
rule     = lower(rule);
operator = lower(operator);

if ( strcmpi(roiType, 'nii') && ~isstruct(roi) )    || ...
   ( strcmpi(roiType, 'sphere') && ~isvector(roi) ) || ...
   ( strcmpi(roiType, 'trackvis_sphere') && ~isvector(roi) )

    error('Inputs ''roiType'' and ''roi'' are incompatible.')
    
end

infoOut = info;

if info.n_count == 0
    disp('Found zero streamline count in input trk.')
    tractsOut  = mmTracts;
    strListOut = [];
    return
end


%%% Create new SSID if none provided.
if ~exist('strList','var') || isempty(strList)
    strList = zeros(info.n_count, 4);
    strList(:,2) = 1:info.n_count;
end


%%% Remove scalars, and select end points if required.
if strcmpi(rule, 'either_end') || strcmpi(rule, 'both_ends')
    tracts = cell(size(mmTracts));
    for t = 1:info.n_count
        tracts{t} = [mmTracts{t}(1,1:3); mmTracts{t}(end,1:3)];
    end
else
    tracts = cellfun(@(x) x(:,1:3), mmTracts, 'UniformOutput',false);
end


%%% Convert tract coordinates to voxel indexing.
voxTracts = NBL_trk_FOV2MTX(info, tracts);


%%% Get a matrix of all point coordinates to speed up operations.
[nRows, ~] = cellfun(@size, voxTracts);
voxCoords  = cell2mat(voxTracts);


%%% Quit if empty.
if isempty(voxCoords)
    tractsOut  = [];
    strListOut = [];
    infoOut.n_count = 0;
    return
end


%%% If the ROI is voxel-based.
if strcmpi(roiType, 'nii')
    
    %%% Deal with bad points.
    voxCoords(find( ((voxCoords(:,1)<1) | (voxCoords(:,1)>info.dim(1))) | ...
                    ((voxCoords(:,2)<1) | (voxCoords(:,2)>info.dim(2))) | ...
                    ((voxCoords(:,3)<1) | (voxCoords(:,3)>info.dim(3))) ), :) = 1;
    
    %%% Round coordinates toward zero to use for matrix indexing.
    voxCoords = fix(voxCoords);
    
    %%% Convert coordinates from i,j,k indexing to linear indexing.
    linearInd = sub2ind(size(roi.img), voxCoords(:,1), voxCoords(:,2), voxCoords(:,3));
    
    %%% Determine which points are inside the ROI.
    isInRoi = roi.img(linearInd) > 0;
    
%%% If the ROI is a sphere.
elseif strcmpi(roiType, 'sphere') || strcmpi(roiType, 'trackvis_sphere')
    
    %%% Handling TrackVis sphere?
    if strcmpi(roiType, 'trackvis_sphere')
        roi = NBL_sphere_trackvis_to_RAS(roi, info);
    end
    
    %%% Convert sphere coordinates to voxel indexing.
    roi(1:3) = roi(1:3) ./ info.voxel_size;
    roi(4)   = roi(4) / info.voxel_size(1);
    
    %%% Calculate the distance from each point to the sphere centre.
    distances = sqrt( (roi(1)-voxCoords(:,1)).^2 + (roi(2)-voxCoords(:,2)).^2 + (roi(3)-voxCoords(:,3)).^2 );
    
    %%% Determine which points are inside the ROI.
    isInRoi   = distances <= roi(4);
    
end


%%% Pack logical vector back into cell array representing streamlines.
isInRoi = mat2cell(isInRoi, nRows);


%%% Determine which streamlines are 'in the ROI' according to rule.
switch rule
    case {'any_part','either_end'}
        isInRoi = cellfun(@any, isInRoi);
    case 'both_ends'
        isInRoi = cellfun(@all, isInRoi);
    otherwise
        error('Input ''rule'' not recognised.')
end


%%% Determine which streamlines to keep according to operator.
switch operator
    case 'and'
        isToKeep = isInRoi;
    case 'not'
        isToKeep = ~isInRoi;
    otherwise
        error('Input ''operator'' not recognised.')
end


%%% Update output.
tractsOut       = mmTracts(isToKeep);
strListOut      = strList(isToKeep,:);
infoOut.n_count = length(tractsOut);

end
