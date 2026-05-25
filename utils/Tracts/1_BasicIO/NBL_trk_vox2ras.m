function NBL_trk_vox2ras(trk, nifti, shift, outname)

% NBL_trk_vox2ras(trk, nifti, shift, outname)
% Updates the vox2ras field of a .trk file header with information
% extracted from a NIfTI file header.
% 
% Required
%   trk ....... StarTrack output.
%   nifti ..... Any StarTrack DWI map (e.g. AP).
%   shift ..... If 0 or []: no shift;
%              If [x y z]: uses the shift provided (in mm).
% Optional
%   outname ... Default = input trk name followed by '_vox2ras'.
 
% Ahmad Beyh, 2017-05-18
% Last update 2017-06-15

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

narginchk(2,4)

% Read trk.
[INFO,TRK] = NBL_readtrk(trk);

% Get vox2ras from nifti header.
niihdr = NBL_load_nii(nifti,'hdr');

INFO.vox_to_ras = [niihdr.hist.srow_x;
                   niihdr.hist.srow_y;
                   niihdr.hist.srow_z;
                   0 0 0 1]';

% Apply coord shift.
if exist('shift','var') && ~isempty(shift) && ~isequal(shift, 0)
    INFO.coord_shift = shift ./ [INFO.voxel_size(1) INFO.voxel_size(2) INFO.voxel_size(3)];
else
    INFO.coord_shift = [0 0 0];
end

% Write to file.
if ~exist('outname','var') || isempty(outname)
    outname = [trk(1:end-4),'_vox2ras.trk'];
end

NBL_writetrk_v2(INFO,TRK,outname);

