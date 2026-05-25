function [D,N,E] = NBL_nii_fileparts(name)

% NBL_nii_fileparts  Like fileparts.m but for NIfTI files (.nii/.nii.gz).
% [D,N,E] = NBL_nii_fileparts(name)
% 
% D will always be the full path to the directory.
% E will be empty if not a valid extension (see examples).
% 
% Examples:
% 
%  [D,N,E] = NBL_nii_fileparts('/home/user/Desktop/file.nii.gz')
%    > D = '/home/user/Desktop'
%    > N = 'file'
%    > E = '.nii.gz'
% 
%  [D,N,E] = NBL_nii_fileparts('/home/user/Desktop/file')
%    > D = '/home/user/Desktop'
%    > N = 'file'
%    > E = ''


% Ahmad Beyh | NatBrainLab
% Version date 20180719

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if isstring(name)
    name = char(name);
end

if length(name) > 4 && strcmp(name(end-3:end),'.nii')
    name = name(1:end-4);
    E    = '.nii';
elseif length(name) > 7 && strcmp(name(end-6:end),'.nii.gz')
    name = name(1:end-7);
    E    = '.nii.gz';
else
    E    = '';
end

[fpD, fpN, fpE] = fileparts(name);

if isempty(fpD)
    fpD = '.';
end

wd = pwd; cd(fpD); D = pwd; cd(wd);

N = [fpN fpE];

