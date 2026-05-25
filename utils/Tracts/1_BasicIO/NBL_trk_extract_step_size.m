function [stepMean, stepStd] = NBL_trk_extract_step_size(trk)

% [stepMean, stepStd] = NBL_trk_extract_step_size(trk)
% 
% Calculates the spacing between the points of the input streamlines.
% 
% The input 'trk' can be
%   - a file name;
%   - a cell array of streamlines;
%   - a matrix representing a single streamline.
% 
% The output will be the mean and standard deviation.

% Lia Talozzi; Ahmad Beyh
% NatBrainLab
% Version date: 20181109

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if ischar(trk)
    [~,TRACTS] = NBL_readtrk(trk);
elseif iscell(trk)
    TRACTS = trk;
elseif isnumeric(trk)
    TRACTS{1} = trk;
else
    error('Input not supported.')
end

stepVec  = cell2mat( cellfun(@(x) diff(x(:,1:3)), TRACTS, 'UniformOutput', false) );
stepDist = sqrt( stepVec(:,1).^2 + stepVec(:,2).^2 + stepVec(:,3).^2 );
stepMean = mean(stepDist);
stepStd  = std(stepDist);

end