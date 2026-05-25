function [R_INFO, R_TRK] = NBL_trk_rescale_voxels(trk, new_vox, output_trk)

% function [R_INFO, R_TRK] = NBL_trk_rescale_voxels(trk, new_vox, output_trk)
% 
% Rescales the voxel size of the input trk file using the provided scaling factor.
% 
% trk .......... Trk file name or cell with {INFO, TRK}.
% new_vox ...... Output voxel size.
% output_trk ... (Optional) File name of output trk.


% Ahmad Beyh | NatBrainLab
% Version date: 2019-07-12

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

switch class(trk)
    case 'char'
        [INFO, TRK] = NBL_readtrk(trk);
    case 'cell'
        INFO = trk{1};
        TRK  = trk{2};
    otherwise
        error('Bad input: trk.')
end

oldVox  = INFO.voxel_size;
oldDim  = INFO.dim;

newVox  = reshape(new_vox, [3 1]);
sfactor = newVox ./ oldVox;
newDim  = floor(oldDim ./ sfactor);

R_TRK  = TRK;
R_INFO = INFO;
R_INFO.voxel_size = newVox;
R_INFO.dim = newDim;

if exist('output_trk','var') && ~isempty(output_trk)
    MTX = NBL_trk_FOV2MTX(R_INFO, R_TRK);
    NBL_writetrk(R_INFO, MTX, output_trk);
end
