function nii = NBL_niftireader(niftiFile, method)

% nii = NBL_niftireader(niftiFile, method)
% Reads a NIfTI file into a Matlab structure.
% 
%   niftiFile ... Name of file with extension (.nii/.nii.gz).
%   method ...... One of: 'full' ...... Load header and image (default).
%                         'hdr' ....... Load header only.
%                         'untouch' ... Load image and header but do not
%                                       change image orientation or header
%                                       info to match the RAS convention.
%
% The output 'nii' is identical to that of Jimmy Shen's 'load_nii.m'.
%
% Unless the function is called with the 'untouch' method, the loaded image
% is re-oriented to the RAS convention. No other rotations are applied.


% Ahmad Beyh | NatBrainLab
% Version date: 2019-04-10

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%
%%% Read NIfTI file using Matlab's built-in 'niftiinfo' and 'niftiread'.
%%%

%%% Info.
niiInfo = niftiinfo(niftiFile);

%%% Image.
if ~exist('method','var') || isempty(method); method = 'full'; end

switch method
    case {'full','untouch'}
        niiImg  = niftiread(niiInfo);
    case 'hdr'
        % Nothing.
    otherwise
        error('Method not recognised.')
end

%%%
%%% Match structure to that from 'load_nii.m'.
%%%

%%% nii
loadNiiStruct.hdr                     = struct('hk',[], 'dime',[], 'hist',[]);
loadNiiStruct.filetype                = []; % Set later after reading magic.
[~,loadNiiStruct.fileprefix,~]        = NBL_nii_fileparts(niiInfo.Filename);
loadNiiStruct.machine                 = []; % ------------------- Empty for now.
loadNiiStruct.img                     = []; % Set later after image orientation.
loadNiiStruct.original                = struct('hdr', struct('hk',[], 'dime',[], 'hist',[]));

%%% nii.hdr.hk
loadNiiStruct.hdr.hk.sizeof_hdr       = niiInfo.raw.sizeof_hdr;
loadNiiStruct.hdr.hk.data_type        = niiInfo.raw.datatype;
loadNiiStruct.hdr.hk.db_name          = '';
loadNiiStruct.hdr.hk.extents          = 0;
loadNiiStruct.hdr.hk.session_error    = 0;
loadNiiStruct.hdr.hk.regular          = '';  % ------------------- Check.
loadNiiStruct.hdr.hk.dim_info         = 0;

%%% nii.hdr.dime
loadNiiStruct.hdr.dime.dim            = niiInfo.raw.dim;
loadNiiStruct.hdr.dime.intent_p1      = niiInfo.raw.intent_p1;
loadNiiStruct.hdr.dime.intent_p2      = niiInfo.raw.intent_p2;
loadNiiStruct.hdr.dime.intent_p3      = niiInfo.raw.intent_p3;
loadNiiStruct.hdr.dime.intent_code    = niiInfo.raw.intent_code;
loadNiiStruct.hdr.dime.datatype       = niiInfo.raw.datatype;
loadNiiStruct.hdr.dime.bitpix         = niiInfo.raw.bitpix;
loadNiiStruct.hdr.dime.slice_start    = niiInfo.raw.slice_start;
loadNiiStruct.hdr.dime.pixdim         = niiInfo.raw.pixdim;
loadNiiStruct.hdr.dime.vox_offset     = niiInfo.raw.vox_offset;
loadNiiStruct.hdr.dime.scl_slope      = niiInfo.raw.scl_slope;
loadNiiStruct.hdr.dime.scl_inter      = niiInfo.raw.scl_inter;
loadNiiStruct.hdr.dime.slice_end      = niiInfo.raw.slice_end;
loadNiiStruct.hdr.dime.slice_code     = niiInfo.raw.slice_code;
loadNiiStruct.hdr.dime.xyzt_units     = niiInfo.raw.xyzt_units;
loadNiiStruct.hdr.dime.cal_max        = niiInfo.raw.cal_max;
loadNiiStruct.hdr.dime.cal_min        = niiInfo.raw.cal_min;
loadNiiStruct.hdr.dime.slice_duration = niiInfo.raw.slice_duration;
loadNiiStruct.hdr.dime.toffset        = niiInfo.raw.toffset;
if ~strcmp(method,'hdr')
    loadNiiStruct.hdr.dime.glmax          = max(niiImg(:));
    loadNiiStruct.hdr.dime.glmin          = min(niiImg(:));
end

%%% nii.hdr.hist
loadNiiStruct.hdr.hist.descrip        = niiInfo.raw.descrip;
loadNiiStruct.hdr.hist.aux_file       = niiInfo.raw.aux_file;
loadNiiStruct.hdr.hist.qform_code     = niiInfo.raw.qform_code;
loadNiiStruct.hdr.hist.sform_code     = niiInfo.raw.sform_code;
loadNiiStruct.hdr.hist.quatern_b      = niiInfo.raw.quatern_b;
loadNiiStruct.hdr.hist.quatern_c      = niiInfo.raw.quatern_c;
loadNiiStruct.hdr.hist.quatern_d      = niiInfo.raw.quatern_d;
loadNiiStruct.hdr.hist.qoffset_x      = niiInfo.raw.qoffset_x;
loadNiiStruct.hdr.hist.qoffset_y      = niiInfo.raw.qoffset_y;
loadNiiStruct.hdr.hist.qoffset_z      = niiInfo.raw.qoffset_z;
loadNiiStruct.hdr.hist.srow_x         = niiInfo.raw.srow_x;
loadNiiStruct.hdr.hist.srow_y         = niiInfo.raw.srow_y;
loadNiiStruct.hdr.hist.srow_z         = niiInfo.raw.srow_z;
loadNiiStruct.hdr.hist.intent_name    = niiInfo.raw.intent_name;
loadNiiStruct.hdr.hist.magic          = deblank(niiInfo.raw.magic);
loadNiiStruct.hdr.hist.originator     = []; % Set later after image orientation.
loadNiiStruct.hdr.hist.rot_orient     = []; % Set later after image orientation.
loadNiiStruct.hdr.hist.flip_orient    = []; % Set later after image orientation.

%%% File type.
if strcmp(loadNiiStruct.hdr.hist.magic, 'n+1')
    loadNiiStruct.filetype = 2;
elseif strcmp(loadNiiStruct.hdr.hist.magic, 'ni1')
    loadNiiStruct.filetype = 1;
else
    loadNiiStruct.filetype = 0;
end

%%%
%%% Handle image orientation.
%%%

xfm   = niiInfo.Transform.T'; % Note the transpose.

R     = [xfm(1,1),  0,  0
    0,  xfm(2,2),  0
    0,  0,  xfm(3,3)]; % Strip off-diagonal rotations.

diagR = diag(R); % Vector with diagonal elements of R.

T     = xfm(1:3,4); % Translations.

if ~strcmp(method,'untouch')
    originator = R \ (-T) + 1; % As in 'xform_nii.m' by Jimmy Shen.
    loadNiiStruct.hdr.hist.originator = originator';
    
    voxSz = loadNiiStruct.hdr.dime.pixdim(2:4);
    loadNiiStruct.hdr.hist.old_affine = xfm(1:3, 1:3);
    loadNiiStruct.hdr.hist.new_affine = [ sign(diagR(1))*voxSz(1),  0,  0
        0,  sign(diagR(2))*voxSz(2),  0
        0,  0,  sign(diagR(3))*voxSz(3) ];
    
    inv_R  = inv(R);
    orient = get_orient(inv_R);
    
    %%% Flip data if required. Target orientation is RAS.
    %%% I only flip dimensions here, no 'oblique' rotations are performed.
    %%% Code adapted from 'xform_nii.m' by Jimmy Shen.
    if ~isequal(orient, [1 2 3])
        
        old_dim = loadNiiStruct.hdr.dime.dim([2:4]);
        
        %%% Calculate for rotation after flip (needed to maintain header
        %%% structure like load_nii).
        rot_orient = mod(orient + 2, 3) + 1;
        
        %%% Flip dimensions to match RAS convention.
        flip_orient = orient - rot_orient;
        
        if ~strcmp(method,'hdr')
            for i = 1:3
                if flip_orient(i)
                    niiImg = flip(niiImg, i);
                end
            end
        end
        
        %%% Get index of orient (rotate inversely)
        [~, rot_orient] = sort(rot_orient);
        
        new_dim = old_dim;
        new_dim = new_dim(rot_orient);
        loadNiiStruct.hdr.dime.dim([2:4]) = new_dim;
        
        new_pixdim = loadNiiStruct.hdr.dime.pixdim([2:4]);
        new_pixdim = new_pixdim(rot_orient);
        loadNiiStruct.hdr.dime.pixdim([2:4]) = new_pixdim;
        
        %%% Re-calculate originator.
        tmp = loadNiiStruct.hdr.hist.originator([1:3]);
        tmp = tmp(rot_orient);
        flip_orient = flip_orient(rot_orient);
        
        for i = 1:3
            if flip_orient(i) & ~isequal(tmp(i), 0)
                tmp(i) = new_dim(i) - tmp(i) + 1;
            end
        end
        
        loadNiiStruct.hdr.hist.originator([1:3]) = tmp;
        loadNiiStruct.hdr.hist.rot_orient        = rot_orient;
        loadNiiStruct.hdr.hist.flip_orient       = flip_orient;
        
    else
        loadNiiStruct.hdr.hist.rot_orient  = [];
        loadNiiStruct.hdr.hist.flip_orient = [];
    end
end

if ~strcmp(method,'hdr')
    loadNiiStruct.img = niiImg;
end

%%% nii.original
loadNiiStruct.original.hdr.dime = loadNiiStruct.hdr.dime;

%%%
%%% What to output?
%%%
switch method
    case {'full','untouch'}
        nii = loadNiiStruct;
    case 'hdr'
        nii = loadNiiStruct.hdr;
end
nii.niftireadInfo = niiInfo; % Save info from niftiread just in case.


%-----------------------------------------------------------------------
% Function below copied from xform_nii.m by Jimmy Shen.
function orient = get_orient(R)

orient = [];

for i = 1:3
    switch find(R(i,:)) * sign(sum(R(i,:)))
        case 1
            orient = [orient 1]; % Left to Right
        case 2
            orient = [orient 2]; % Posterior to Anterior
        case 3
            orient = [orient 3]; % Inferior to Superior
        case -1
            orient = [orient 4]; % Right to Left
        case -2
            orient = [orient 5]; % Anterior to Posterior
        case -3
            orient = [orient 6]; % Superior to Inferior
    end
end

return;					% get_orient


