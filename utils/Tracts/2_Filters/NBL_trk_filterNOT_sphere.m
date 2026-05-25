function [INFOOUT, TRACTSOUT, strlistout] = NBL_trk_filterNOT_sphere(INFO, TRACTS, ROI, strlist)

% [INFOOUT, TRACTSOUT, strlistout] = NBL_trk_filterNOT_sphere(INFO, TRACTS, ROI, strlist)
% 
% ROI ... [x;y;z;r] Centre & radius of sphere in mm (RAS).
% 
% See also: NBL_sphere_trackvis_to_RAS


% Ahmad Beyh | NatBrainLab
% Version date: 2019-01-18

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

n_count   = INFO.n_count
INFOOUT   = INFO;
TRACTSOUT = cell(n_count,1);

if INFO.n_count == 0
    disp(['Found zero streamline count in filtered trk']);
    return;
end

% Make sure roi is 4x1.
sz = size(ROI);
if sz(1) == 1 && sz(2) == 4
    ROI = ROI';
elseif sz(1) ~= 4 || sz(2) ~= 1
    error('Unexpected size of input vector ''sphereROI''.')
end

if isempty(strlist)         %if there is  a prelist it means it has been filtered already
    strlist = zeros(n_count,4);
    strlist(:,2) = 1:n_count; %no previus filter applied before    
    disp(['Assuming no previous filter applied']);
end

[nrows, ~] = cellfun(@size, TRACTS);

XX = cell2mat(TRACTS);

if ~isempty(XX)
    
    distances = sqrt( (ROI(1)-XX(:,1)).^2 + (ROI(2)-XX(:,2)).^2 + (ROI(3)-XX(:,3)).^2 ); %distance of each point to sphere centre
    inSphere  = distances <= ROI(4); %logical indicating which points are within sphere
    
    XX    = mat2cell(inSphere, nrows);
    [ccc] = cellfun(@any, XX); %beautiful!!
    
    TRACTSOUT  = TRACTS(~ccc);
    strlistout = strlist(~ccc,:); %keeping only the str with the rigth ID
else
    TRACTSOUT  = [];
    strlistout = [];
end

INFOOUT.n_count = length(TRACTSOUT);

end

