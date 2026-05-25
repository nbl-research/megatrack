function lengths = NBL_trk_length(trk)

% length = NBL_trk_length(trk)
% 
% Returns the length for every streamline in the input trk.
% 
% The input 'trk' can be
%   - a file name;
%   - a cell array of streamlines;
%   - a matrix representing a single streamline.
% 
% The output will be a column vector.

% Ahmad Beyh | NatBrainLab
% Version date: 20181212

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

stepCell = cellfun(@(x) diff(x(:,1:3)), TRACTS, 'UniformOutput', false);
lengths  = cell2mat( cellfun(@(x) sum(sqrt(x(:,1).^2 + x(:,2).^2 + x(:,3).^2 )), stepCell, 'UniformOutput', false) );

end