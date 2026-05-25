function [TRACTS_UP] = NBL_trk_upsample(TRACTS, minStep, interpMethod)

% [TRACTS_UP] = NBL_trk_upsample(TRACTS, minStep, interpMethod)
% 
% Upsamples the input streamlines to a minimum step size defined by minStep.
% 
% Default minimum step is 0.5 mm.
% 
% interpMethod should be set to 'linear' (default) or 'spline'.

% Flavio Dell'Acqua
% Ahmad Beyh
% NatBrainLab
% Version date 2020-02-17

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Calculate step size of input.
[stepSize, ~] = NBL_trk_extract_step_size(TRACTS);

% Minimum step size in output.
if ~exist('minStep','var') || isempty(minStep)
    minStep = 0.5;
end

factor  = ceil( stepSize / minStep );

% Interpolation method.
if ~exist('interpMethod','var') || isempty(interpMethod)
    interpMethod = 'linear';
end

% Output tracts.
TRACTS_UP = cell(size(TRACTS));

% Interpolate.
if factor > 1
    TRACTS_UP  = cellfun(@(x) upsample_streamline(x, factor, interpMethod), TRACTS, 'UniformOutput', false);
end

end

function streamUp = upsample_streamline(streamIn, factor, interpMethod)

N  = size(streamIn,1);
P  = 1:N;
qP = unique(sort( [linspace(1,N,N*factor),P] ));

streamUp = interp1(P, streamIn, qP, interpMethod);

end

