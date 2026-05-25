function [classic_dice, weighted_dice] = NBL_trk_dice_coeff(trk1, trk2)

% [classic_dice, weighted_dice] = NBL_trk_dice_coeff(trk1, trk2)
% 
% Calculates the Dice coefficient based on the two input trks.
% The trks must be in the same voxel space.
% The Dice coefficient is calculated based on the classic and the weighted 
% approaches and both results are given in the output.
% 
%   trk1 ..... Name of trk file or cell with {info, tracts}
%   trk2 ..... Name of trk file or cell with {info, tracts}


% Ahmad Beyh | NatBrainLab
% Version date: 2019-07-31

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%% Load trk data.
switch class(trk1)
    case 'char'
        [info1, tracts1] = NBL_readtrk(trk1);
    case 'cell'
        info1   = trk1{1};
        tracts1 = trk1{2};
    otherwise
        error('Could not load trk1.')
end

switch class(trk2)
    case 'char'
        [info2, tracts2] = NBL_readtrk(trk2);
    case 'cell'
        info2   = trk2{1};
        tracts2 = trk2{2};
    otherwise
        error('Could not load trk2.')
end


%%% Create density maps.
tractsMtx1 = NBL_trk_FOV2MTX(info1, tracts1);
dens1Nii   = NBL_densitymap_nofile(info1, tractsMtx1);
dens1      = double(dens1Nii.img(:));
mask1      = dens1 > 0; 

tractsMtx2 = NBL_trk_FOV2MTX(info2, tracts2);
dens2Nii   = NBL_densitymap_nofile(info2, tractsMtx2);
dens2      = double(dens2Nii.img(:));
mask2      = dens2 > 0; 


%%% Do a quick check before continuing.
if length(mask1) ~= length(mask2)
    error('Trks are not in the same space.')
end


%%% Calculate classic Dice coeff.
num1 = sum(mask1); % number of voxels occupied by trk1.
num2 = sum(mask2); % number of voxels occupied by trk2.
numC = sum(mask1 .* mask2);  % number of voxels common to both.

classic_dice = (2 * numC) / (num1 + num2);

clear num1 num2 numC

%%% Calculate weighted dice coeff.
dens1Norm = dens1 ./ (max(dens1)); % normalised density of trk1.
dens2Norm = dens2 ./ (max(dens2)); % normalised density of trk2.

inter = logical(mask1 .* mask2); % mask of common voxels.

num1 = sum(dens1Norm(inter)); % total normalised count of trk1 within common mask.
num2 = sum(dens2Norm(inter)); % total normalised count of trk2 within common mask.
num3 = sum(dens1Norm) + sum(dens2Norm); % total normalised count.

weighted_dice = (num1 + num2) / num3;

end