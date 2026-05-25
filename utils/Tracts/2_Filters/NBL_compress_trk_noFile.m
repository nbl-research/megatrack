function [] = NBL_compress_trk_noFile(INFO, TRACTS, input_trk_name, comp_input_trk, compression_tolerance)

% NBL_compress_trk_noFile(INFO, TRACTS, input_trk_name, comp_input_trk, compression_tolerance)
% 
% This function assumes that the coordinates of the input trk are in mm.
% If you've applied NBL_trk_FOV2MTX.m to the input trk, you should first
% convert the coordinates back to mm by running NBL_trk_MTX2FOV.m.
% 
% INFO .................... Info structure of pre-loaded trk file.
% TRACTS .................. Tracts cell of pre-loaded trk file.
% input_trk_name .......... Name of the input trk (to save temporary
%                           'NoScalar' trk file).
% comp_input_trk .......... Name of compressed (output) trk file.
% compression_tolerance ... Default = 0.4.
% 

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Read input trk file.
% [INFO, TRACTS] = NBL_readtrk(input_trk);

% Remove scalars.
if INFO.n_scalar > 0 
    disp('Removing scalars...')
    n_count = length(TRACTS);

    for t=1:n_count
        TRACTS{t}(:,4:end)=[];
    end

    INFO.n_scalar = 0;
end

% Set compression tolerance.
if ~exist('compression_tolerance','var') || isempty(compression_tolerance)
    compression_tolerance = 0.4;
end

% Simplify streamlines.
method = 'dpfor'; %fc, dpfor, dpcellfun

disp(['Streamline simplification tolerance = ' num2str(compression_tolerance)])

if strcmp(method,'fc')
    noscalar_trk = [input_trk_name(1:end-4),'_NoScalar.trk'];
    TRACTSMTX = NBL_trk_FOV2MTX(INFO, TRACTS);
    NBL_writetrk(INFO,TRACTSMTX,noscalar_trk);
    tic
    COMPRESS_COMMAND = ['fibercompression ', noscalar_trk,' ', comp_input_trk, ' -c -e ', num2str(compression_tolerance)];
    system(COMPRESS_COMMAND);
    delete(noscalar_trk);
    toc
else % if we switch to the matlab based DP algorithm in the future...
    if strcmp(method,'dpfor')
        disp(['Simplifying ' num2str(INFO.n_count) ' streamlines...'])
        SIMPLE = cell(size(TRACTS));
        tic
        for t = 1:INFO.n_count
            SIMPLE{t} = NBL_dpsimplify(TRACTS{t}(:,1:3), compression_tolerance);
        end
        toc
    elseif strcmp(method,'dpcellfun')
        disp(['Simplifying ' num2str(INFO.n_count) ' streamlines...'])
        tic
        SIMPLE = cellfun(@(x) NBL_dpsimplify(x(:,1:3), compression_tolerance), TRACTS, 'UniformOutput', false);
        toc
    end
    numPointsOld = sum(cellfun(@(x) size(x,1), TRACTS));
    numPointsNew = sum(cellfun(@(x) size(x,1), SIMPLE));
    compressionVal = 100 * (1 - (numPointsNew / numPointsOld)); 
    disp(['Compression = ' num2str(compressionVal) '%'])
    TRACTSMTX = NBL_trk_FOV2MTX(INFO, SIMPLE);
    NBL_writetrk(INFO,TRACTSMTX,comp_input_trk);
end
