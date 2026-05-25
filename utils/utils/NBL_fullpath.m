function [fullpath] = NBL_fullpath(file)

% [fullpath] = NBL_fullpath(file)
% Returns the full path to file.
% File can be the name or relative path of a file or directory.


% Ahmad Beyh | NatBrainLab
% Version date 20220126

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

wd = pwd();

[fD, fN, fE] = fileparts(file);

if isempty(fD)
    fD = pwd();
else
    cd(fD);
    fD = pwd();
end

fullpath = [fD filesep fN fE];

cd(wd);

end