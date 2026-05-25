function [TRACTS_UP] = NBL_trk_upsample(input_trk, output_trk, minStep, keepScalars)

% [TRACTS_UP] = NBL_trk_upsample(TRACTS, minStep, keepScalars)
%
% Upsamples the input streamlines to a minimum step size defined by minStep.
% If keepScalars is true, any scalar values in the trk will also be
% interpolated and the new values exported in the output.
%
% input_trk ............... Name of input trk file.
% minStep ................. minimum step size of output
% keepScalars ............. 0 or 1

% Flavio Dell'Acqua
% Ahmad Beyh
% NatBrainLab
% Version date 2019-01-18
% Modified by RB to read and write trks from file 2019-09-30

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Read input trk file.
[INFO, TRACTS] = NBL_readtrk(input_trk);
% Calculate step size of input.

[stepSize, ~] = NBL_trk_extract_step_size(TRACTS);

% Minimum step size in output.
if ~exist('minStep','var') || isempty(minStep)
    minStep = 0.5;
end

factor  = ceil( stepSize / minStep );

% Keep scalars?
if ~exist('keepScalars','var') || isempty(keepScalars)
    keepScal = 0;
else
    keepScal = keepScalars;
end

% Output tracts.
TRACTS_UP = cell(size(TRACTS));

% Interpolate.
if factor > 1
    
    newEnd = factor-1; % defines end point from interpolated coordinates
    
    TRACTS_UP  = cellfun(@(x) upsample_streamline(x, factor, newEnd, keepScal), TRACTS, 'UniformOutput', false);
    
end

% Save trk
TRACTSMTX = NBL_trk_FOV2MTX(INFO, TRACTS_UP);
NBL_writetrk(INFO,TRACTSMTX, output_trk);

end

function streamUp = upsample_streamline(streamIn, factor, newEnd, keepScal)

x = streamIn(:,1);
y = streamIn(:,2);
z = streamIn(:,3);

newx = interp(x, factor);
newx = newx(1:end-newEnd);

newy = interp(y, factor);
newy = newy(1:end-newEnd);

newz = interp(z, factor);
newz = newz(1:end-newEnd);

newNumPoints = size(newx,1);
newScal      = [];

if size(streamIn,2) > 3 && keepScal
    numScal = size(streamIn,2)-3;
    newScal = zeros(newNumPoints, numScal);
    for col = 1:numScal
        oldScal = streamIn(:, col+3);
        tmpScal = interp(oldScal, factor);
        tmpScal = tmpScal(1:end-newEnd);
        newScal(:,col) = tmpScal;
    end
end

streamUp = [newx newy newz newScal];

end

