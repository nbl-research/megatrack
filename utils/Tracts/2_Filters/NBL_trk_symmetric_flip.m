function [INFOOUT, TRACTSOUT, STRLISTOUT] = NBL_trk_symmetric_flip(INFO, TRACTS, STRLIST, CLEAN_COMM)

% [INFOOUT, TRACTSOUT, STRLISTOUT] = NBL_trk_symmetric_flip(INFO, TRACTS, STRLIST, CLEAN_COMM)
%
% Flips input streamlines around the midsagittal plane so that all output
% streamlines are confined to the left hemisphere. Any streamlines that
% corss the midline are removed if the option CLEAN_COMM is true (default).
% The input trk must be non-linearly aligned to a symmetric template for
% this approach to be valid.
% Input and output trk coordinates are in mm.


% Ahmad Beyh | NatBrainLab
% Version: 2020-06-30
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%% Read info and initialise some variables.
n_count   = INFO.n_count
INFOOUT   = INFO;
TRACTSOUT = cell(n_count,1);


if ~exist('STRLIST','var') || isempty(STRLIST)
    STRLIST = zeros(n_count,4);
    STRLIST(:,2) = 1:n_count;
end
STRLISTOUT = STRLIST;

disp('Applying symmetric flipping...')

%%% If input is empty, return empty output and stop.
if n_count == 0
    disp('Found zero streamline count in filtered trk');
    return
end


%%% Clean commissural?
if ~exist('CLEAN_COMM','var') || isempty(CLEAN_COMM)
    CLEAN_COMM = true;
end


%%% Define mid-sagittal x-coordinate.
FOVX     = INFO.dim(1) * INFO.voxel_size(1);
midLine  = FOVX / 2; % midline in mm.


%%% Define a tolerance value based on number of streamline points.
tolerance = 2;


%%% Define logical of streamlines to remove later.
isToRemove = false(n_count,1);


%%% For each streamline...
for str = 1:n_count
    
    xCoords = TRACTS{str}(:,1);
    
    %%% If it is in both hemispheres, mark it for removal.
    if CLEAN_COMM
        if ( sum(xCoords < midLine) > tolerance ) && ( sum(xCoords > midLine) > tolerance )
            isToRemove(str) = true;
            continue
        end
    end
    
    %%% If it is in the RH, flip it around the mid-sagittal plane.
    if sum(xCoords > midLine) > tolerance
        TRACTS{str}(:,1) = FOVX - TRACTS{str}(:,1);
    end
    
end


%%% If all streamlines should be removed, update output and return. 
if all(isToRemove)
    TRACTSOUT       = [];
    INFOOUT.n_count = 0;
    STRLISTOUT      = [];
    return
end


%%% Select final output streamlines and update info and strlist.
TRACTSOUT  = TRACTS(~isToRemove);
STRLISTOUT = STRLIST(~isToRemove,:);
INFOOUT.n_count = length(TRACTSOUT);


end