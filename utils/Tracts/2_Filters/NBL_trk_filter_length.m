function [INFOOUT, TRACTSOUT, strlistout] = NBL_trk_filter_length(INFO, TRACTS, lengthFile, strlist)

% [INFOOUT, TRACTSOUT, strlistout] = NBL_trk_filter_length(INFO, TRACTS, lengthFile, strlist)
% 
% lengthFile ... Name of text file with min and max length thresholds.
%                The text file should contain a single line with the two
%                numbers only. E.g., '53.1 113.2'.
% 
% See also: NBL_trk_length


% Ahmad Beyh | NatBrainLab
% Version date: 2020-01-09

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

n_count   = INFO.n_count
INFOOUT   = INFO;

if INFO.n_count == 0
    disp(['Found zero streamline count in filtered trk']);
    return;
end

% Load length threshold.
lengthFid  = fopen(lengthFile, 'r');
lengthCell = textscan(lengthFid, '%f %f');
fclose(lengthFid);
minLengthScalar = lengthCell{1};
maxLengthScalar = lengthCell{2};

% Get length of streamlines.
streamLength = NBL_trk_length(TRACTS);

% If there is  a prelist it means it has been filtered already.
if isempty(strlist)         
    strlist = zeros(n_count,4);
    strlist(:,2) = 1:n_count; %no previus filter applied before    
    disp(['Assuming no previous filter applied']);
end

% Filter and save.
keepers    = ( (streamLength >= minLengthScalar) + (streamLength <= maxLengthScalar) ) > 0;
TRACTSOUT  = TRACTS(keepers);
strlistout = strlist(keepers,:); %keeping only the str with the rigth ID
INFOOUT.n_count = length(TRACTSOUT);

end

