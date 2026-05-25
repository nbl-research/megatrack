function [nii, form] = NBL_load_nii(name,method)

% [nii, form] = NBL_load_nii(name, method)
% 
% Loads a NIfTI file (or header).
% 
% Required:
%   'name' .....: Input file name.
%                 Can be without an extension.
%                 File can be gzipped.
% 
% Optional:
%   'method' ...: [] .......... loads full NIfTI and re-orients the image
%                               to match the RAS convention (default).
%                 'hdr' ....... loads header only.
%                 'untouch' ... loads full NIfTI but does not re-orient the
%                               image. I.e., it is laoded 'as-is'.
%                 'exist' ..... checks if file exists (.nii or .nii.gz).
% 
% Output:
%    If loading a NIfTI file, then output 'nii' will be a structure 
%    containing the header (nii.hdr) and image (nii.img).
%   
%    If called with 'exist', output 'nii' will be one of the below values:
%      0 ... File does NOT exist as '.nii' NOR as '.nii.gz'.
%      1 ... File exists as EITHER '.nii' OR '.nii.gz' (no conflict).
%      2 ... File exists as BOTH '.nii' AND '.nii.gz' (will not load).
% 
%    The output 'form' can be:
%      'nii' .... File found is in .nii format.
%      'gz' ..... File found is in .nii.gz format.
%      'both' ... File found in both .nii and .nii.gz formats.
% 


% Ahmad Beyh | NatbrainLab
% Version date: 2019-04-10

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

narginchk(1,2)
file = name;


% Remove extension.
if length(file) > 4 && strcmp(file(end-3:end),'.nii')
    file = file(1:end-4);
elseif length(file) > 7 && strcmp(file(end-6:end),'.nii.gz')
    file = file(1:end-7);
end


% Determine format and check for multiple copies.
fileNii  = [file '.nii'];
fileGz   = [file '.nii.gz'];

if exist(fileNii,'file') == 2 && exist(fileGz,'file') == 2
    existVal = 2; %both
    form = 'both';
elseif exist(fileNii,'file') == 2
    existVal = 1; %nii
    form = 'nii';
elseif exist(fileGz,'file') == 2
    existVal = 1; %gz
    form = 'gz';
else
    existVal = 0; %none
    form = 'none';
end


% Check loading method.
if exist('method','var') && ~isempty(method)
    if ~ischar(method)
        error('Reading method argument must be char not %s.', class(method))
    elseif ~strcmpi(method, 'nii') && ~strcmpi(method, 'hdr') && ~strcmpi(method, 'untouch') && ~strcmpi(method,'exist')
        error('Unrecognised reading method ''%s''.', method)
    end
else
    method = 'full';
end


% If only checking file.
if strcmpi(method,'exist')
    nii = existVal;
    return
end


% % Is load_nii in the path?
% if isempty(which('load_nii'))
%     error('Cannot access ''load_nii.m''. Make sure it is in the Matlab path.')
% end

% % Is mricroS_readNifti in the path?
% if isempty(which('mricroS_readNifti'))
%     error('Cannot access ''mricroS_readNifti.m''. Make sure it is in the Matlab path.')
% end

% Are niftiinfo and niftiread in the path?
if isempty(which('niftiinfo'))
    error('Cannot access ''niftiinfo.m''. Make sure it is in the Matlab path.')
end
if isempty(which('niftiread'))
    error('Cannot access ''niftiread.m''. Make sure it is in the Matlab path.')
end


% If conflict or cannot find file.
if existVal == 2
    error('Both a .nii and a .nii.gz versions of the file ''%s'' exist.', file)
elseif existVal == 0
    error('Could not find a NIfTI file with the name ''%s''(.nii/.nii.gz).', file)
end


% Use load_nii, mricroS_readNifti, or Matlab's niftiread?
% if strcmp(method,'untouch') || strcmp(method,'hdr')
%     reader = 'load_nii';
% else
%     reader = 'matlab'; % 'mricros'
% end
reader = 'matlab'; % only using Matlab's niftiread.m.


% Load file.
switch reader
    
    case 'load_nii'
        
        % If the file is .gz.
        if strcmp(form,'gz')
            gunzip(fileGz);
            
            % Try to load the file.
            try
                nii = local_loadnii(fileNii, method);
                
            % If load_nii throws an error, display it and delete the
            % gunzipped version of the file.
            catch loadNiiErr
                disp(' ')
                disp('ERROR in load_nii! See error message below:')
                disp(' ')
                disp('---')
                disp(loadNiiErr.message)
                disp(' ')
                disp('---')
                disp(' ')
                local_deleteNii(fileNii);
                return
            end
            
            % Delete gunzipped version of NIfTI after successful loading.
            local_deleteNii(fileNii);
        
        else
            nii = local_loadnii(fileNii, method);
        end
        
    case 'mricros'
        
        if strcmp(form,'gz')
            nii = local_mricros_loadnii(fileGz, file);
        else
            nii = local_mricros_loadnii(fileNii, file);
        end
        
    case 'matlab'
        
        if strcmp(form,'gz')
            nii = NBL_niftireader(fileGz, method);
        else
            nii = NBL_niftireader(fileNii, method);
        end
        
end

end


% -------------------------------------------------------------------------
% The nested functions below are only needed if using the readers from
% Chris Rorden or Jimmy Shen. When using Matlab's niftiinfo/niftiread, the
% function you need is NBL_niftireader.m.
% -------------------------------------------------------------------------

%%% local_load_nii %%%

function n = local_loadnii(file,form)

if strcmpi(form,'full')
    n = load_nii(file);
    n.hdr.dime.pixdim = n.original.hdr.dime.pixdim; % fix for oblique transform.
elseif strcmpi(form,'untouch')
    n = load_untouch_nii(file);
elseif strcmpi(form,'hdr')
    n = load_nii_hdr(file);
end

end


% -------------------------------------------------------------------------

%%% local_mricros_loadnii %%%

%%% THIS NESTED FUNCTION HAS NOT BEEN PROPERLY TESTED. DO NOT USE.

function n = local_mricros_loadnii(file, fileName)
%%% Load data.
[hdr,img] = mricroS_readNifti(file);

%%% Image needs no change. (?)
n.img = img;

%%% Header needs to match output of load_nii.
n.hdr.hk   = hdr.private.hk;
n.hdr.dime = hdr.private.dime;
n.hdr.hist = hdr.private.hist;

% Originator.
n.hdr.hist.originator = [0 0 0];
for i = 1:3
    voxdim = single(hdr.private.dime.pixdim(i+1));
    fovdim = single(hdr.private.dime.dim(i+1));
    if hdr.mat(i,i) < 0
        n.hdr.hist.originator(i) = abs((hdr.mat(i,4) - ((fovdim+1) * voxdim)) / voxdim);
    else
        n.hdr.hist.originator(i) = abs(hdr.mat(i,4) / voxdim);
    end
end

% Prefix.
n.fileprefix = fileName; % does not contain extension.

end

% -------------------------------------------------------------------------

%%% local_deleteNii %%%

%%% Deletes the gunzipped version of the nifti file.

function local_deleteNii(niiFile)

% Delete gunzipped version of NIfTI.
s = warning; %get current warning status.
warning('error','MATLAB:DELETE:Permission'); %#ok
warning('error', 'MATLAB:DELETE:FileNotFound'); %#ok
try delete(niiFile)
catch err1 %#ok
    pause(3)
    try delete(niiFile)
    catch err2
        warning('Could not delete temporary file ''%s'' from disk.\n%s', niiFile, err2.message)
    end
end
warning(s); %set warnings to previous status.

end


