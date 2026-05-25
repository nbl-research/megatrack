function NBL_trk_contain(trk_file, boundary, nameout, parallel)

% NBL_trk_contain(trk_file, boundary, nameout, parallel)
% Trims streamlines using a mesh or a mask.
% 
% Required
%   trk_file ... Name of input trk file.
%   boundary ... Name of mesh or mask to be used as boundary.
% 
% Optional
%   nameout .... Default is input trk name followed by '_contained'.
%   parallel ... Determines if parpool should be used.
%                If you provide a number, then it will be used as the
%                number of workers in the parpool. Otherwise the parpool 
%                will start with the local defaults.
% 
% Examples:
%   NBL_trk_contain('SLF1.trk', 'pial.surf.gii')
%   NBL_trk_contain('SLF1.trk', 'pial.surf.gii', [], 'par')
%   NBL_trk_contain('SLF1.trk', 'pial.surf.gii', [], 8)
% 
% Ahmad Beyh | NatBrainLab
% Version date 20170615

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Load data.

narginchk(2,4)

% Determine if boundary is surface or mask.
mask    = [];
surface = [];
if exist('boundary','var') && ~isempty(boundary)
    [~,~,E] = fileparts(boundary);
    if strcmp(E,'') || strcmp(E,'.nii') || strcmp(E,'.gz')
        mask = boundary;
    else
        surface = boundary;
    end
end

% Until I fix this...
if exist('mask','var') && ~isempty(mask)
    error('Using masks is currently unsupported.')
end

% Load tracks.
[INFO,TRACTS] = NBL_readtrk(trk_file);
TRACTS = NBL_vox2ras_apply(INFO, TRACTS);

% Load boundary.
if exist('mask','var') && ~isempty(mask)
    msk = NBL_load_nii(mask);
    msk = msk.img;
    usemask = 1;
else
    usemask = 0;
end

if exist('surface','var') && ~isempty(surface)
   mesh = NBL_read_mesh(surface);
   usemesh = 1;
else
    usemesh = 0;
end


%% Set-up parpool if requested.

fast = false;
if exist('parallel','var') && ~isempty(parallel)
    fast = true;
    if ~isnumeric(parallel)
        parNumWork = [];
    else
        parNumWork = parallel;
    end
    if isempty(gcp('nocreate'))
        if isempty(parNumWork); parpool; else; parpool(parNumWork); end
    else
        pool = gcp;
        if pool.NumWorkers ~= parNumWork
            delete(gcp('nocreate'));
            if isempty(parNumWork); parpool; else; parpool(parNumWork); end
        end
    end
end


%% Reduce number of segments passed to for loop (massive increase in speed).

trkMat    = cell2mat(TRACTS);
[sz1,~]   = cellfun(@size,TRACTS);
numPoints = size(trkMat,1);
chunkSize = 2000;
a   = floor(numPoints/chunkSize);
b   = rem(numPoints,chunkSize);
c   = a+1;
seg = zeros(c,1);
if a > 0
    seg(1:a) = chunkSize;
end
seg(end) = b;
TRACTS = mat2cell(trkMat,seg);


%% Contain streamlines.

tic
if usemesh == 1
    disp('Containing...')
    MSKTRK = cell(size(TRACTS));
    if fast
        parfor i = 1:c
            tmpTrk  = TRACTS{i};
            tmpOut  = zeros(size(tmpTrk));
            inLogic = inpolyhedron(mesh.f, mesh.v, tmpTrk(:,1:3)); %#ok %logical of points in or out.
            inInd   = find(inLogic); %indices of points in.
            tmpOut(inInd,:) = tmpTrk(inInd,:); %copy original values of points in.
            MSKTRK{i} = tmpOut;
        end
    else
        for i = 1:c
            MSKTRK{i} = zeros(size(TRACTS{i}));
            inLogic   = inpolyhedron(mesh.f, mesh.v, TRACTS{i}(:,1:3));
            inInd     = find(inLogic);
            MSKTRK{i}(inInd,:) = TRACTS{i}(inInd,:);
        end
    end
end

if usemask == 1
    MSKTRK = NBL_trk_FOV2MTX(INFO,TRACTS);
    for i = 1:INFO.n_count
        k = 0;
        for j = 1:size(MSKTRK{i},1)
            j = j-k; %#ok.
            xx = fix(MSKTRK{i}(j,1:3));
            if msk(xx(1),xx(2),xx(3)) == 0
                MSKTRK{i}(j,:) = [];
                k = k+1;
            end
        end
    end
end
toc


%% Go back to original shape and remove empty points and cells.

tempMat = cell2mat(MSKTRK);
MSKTRK  = mat2cell(tempMat,sz1);
for i = 1:INFO.n_count
    s = logical(sum(MSKTRK{i},2) == 0);
    MSKTRK{i}(s,:) = [];
end
emptycells = cellfun('isempty',MSKTRK);
MSKTRK(all(emptycells,2),:) = [];
INFO.n_count = size(MSKTRK(1));


%% Write output.

MSKTRK = NBL_vox2ras_undo(INFO, MSKTRK);

if ~exist('nameout','var') || isempty(nameout)
    nameout = [trk_file(1:end-4),'_contained.trk'];
end

NBL_writetrk_v2(INFO, MSKTRK, nameout);

end

