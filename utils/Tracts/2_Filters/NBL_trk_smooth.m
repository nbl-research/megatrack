function [tractsSmooth] = NBL_trk_smooth(trk, order, framelen, smoothScalar)

% [tractsSmooth] = NBL_trk_smooth(trk, order, framelen, smoothScalar)
% Smooths the input streamlines using the Savitzky-Golay filter.
% 
% Required
%   trk ............ Can be a file name, cell array loaded by NBL_readtrk.m, 
%                    or a single streamline matrix.
% 
% Optional
%   order .......... Order of the polynomial used by the filter.
%                    Default = 3.
%   framelen ....... Number of points considered when fitting the polynomial.
%                    Default = 7.
%   smoothScalar ... Interpolate the scalar values along each streamline.
%                    (0/1) Default = 0.
% 
% order and framelen are the same used by the function sgolayfilt.m.
% 
% See also: NBL_readtrk, NBL_trk_upsample, sgolayfilt


% Ahmad Beyh | NatBrainLab
% Version date: 2020-02-27

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if iscell(trk)
    tracts = trk;
elseif ischar(trk)
    [~,tracts] = NBL_readtrk(trk);
elseif isnumeric(trk)
    tracts{1} = trk;
end

if ~exist('order','var') || isempty(order)
    order = 3;
end

if ~exist('framelen','var') || isempty(framelen)
    framelen = 7;
end

if ~exist('smoothScalar','var') || isempty(smoothScalar)
    smoothScalar = 0;
end

smoothed = cellfun(@(x) sgolayfilt(x(:,1:3), order, framelen), tracts, 'UniformOutput', false);

if size(tracts{1},2) > 3
    if smoothScalar
        scal = cellfun(@(x) sgolayfilt(x(:,4:end), order, framelen), tracts, 'UniformOutput', false);
    else
        scal = cellfun(@(x) x(:,4:end), tracts, 'UniformOutput', false);
    end
    tractsSmooth = cellfun(@(x,y) [x,y], smoothed, scal, 'UniformOutput', false);
end

end
