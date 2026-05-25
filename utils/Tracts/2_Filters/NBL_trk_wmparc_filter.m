function [hdr, DM_region] = NBL_trk_wmparc_filter(subj, subjWmparc,labelSet,mode)

% maskedIMG = NBL_wmparc_mask(subj, subjWmparc, hemi,regions)
%
% **Function to filter a trk using labels from the wmparc, segmentation
%   files, or custom atlases.
%
% Arguments:
%
%  - subj         = Subject's trk file
%  - subjWmparc   = Wmparc file from freesurfer
%  - labelSet     = Regions to create the mask
%  - mode         = Mode = 1 sequential filtering using multiple regions
%                   Mode = 2 combines all the regions and used the combined
%                   roi to filter the trk.
%
%  * The regions should be specified using the number from
%    Freesufer's colorLUT.
%
%  * If multiple regions are being used they must be specified as a
%    cell.
%
% Output:
%  - hdr ......... Header of the wmparc NIfTI file.
%  - DM_region ... Density map of the filtered track.
%
% Example 1
%   NBL_trk_wmparc_filter('HCP100610.trk', 'HCP100610_wmparc.nii',{1022,3022,1024,3024},1)
%
%
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Checking Inputs

if nargin < 3
    mode = 1;
end

setROIs = load_label_set(labelSet);

if exist('subj','var') && ~isempty(subj)
    if strcmp(subj(end-3:end),'.trk')
        [INFO, TRACTS] = NBL_readtrk(subj);
        TrkMTX = NBL_trk_FOV2MTX(INFO, TRACTS);
%     elseif strcmp(subj(end-2:end),'.gz')
%         eval(['!gunzip ',subj])
%         subjDm = NBL_load_nii(subj(1:end-3));
%         subjDm = subjDm.img;
%         eval(['!gzip ',subj(1:end-3)])
    else
        subjDm = NBL_load_nii(subj);
        subjDm = subjDm.img;
    end
end

if exist('subjWmparc','var') && ~isempty(subjWmparc)
    wmparc = NBL_load_nii(subjWmparc);
    hdr    = wmparc.hdr;
    wmparc = wmparc.img;
%     if strcmp(subjWmparc(end-2:end),'.gz')
%         eval(['!gunzip ',subjWmparc])
%         wmparc = load_nii(subjWmparc(1:end-3));
%         wmparc = wmparc.img;
%         eval(['!gzip ',subjWmparc(1:end-3)])
%     else
%         wmparc = load_nii(subjWmparc);
%         wmparc = wmparc.img;
%     end
end

%% Filtering

mask = int16(zeros(size(wmparc)));

if mode == 1
    
    if strcmp(subj(end-3:end),'.trk')
        
        for i=1:numel(setROIs)
            
            ROI = wmparc;
            ROI(ROI == setROIs{i}) = 1;
            ROI(ROI ~= 1) = 0;
            ROI = int16(ROI);
            
            mask = mask + ROI;
            
            [INFO, TrkMTX] = NBL_trk_filterAND(INFO,TrkMTX,ROI,[]);
            
        end
    end
    
    DM_region = densityMap(INFO,TrkMTX);
    %NBL_densitymap(INFO, TrkMTX,'Test_density.nii');
    %IMGnii=make_nii(int16(mask),[1.25 1.25 1.25],[0 0 0],4,['mask']);
    %save_nii(IMGnii,'Test_mask.nii')
    
elseif mode == 2
    
    if strcmp(subj(end-3:end),'.trk')
        
        for i=1:numel(setROIs)
            
            ROI = wmparc;
            ROI(ROI == setROIs{i}) = 1;
            ROI(ROI ~= 1) = 0;
            ROI = int16(ROI);
            
            mask = mask + ROI;
            
        end
        
        [INFO, TrkMTX] = NBL_trk_filterAND(INFO,TrkMTX,mask,[]);
        
        DM_region = densityMap(INFO,TrkMTX);
        %NBL_densitymap(INFO, TrkMTX,'Test_density.nii');
        %IMGnii=make_nii(int16(mask),[1.25 1.25 1.25],[0 0 0],4,['mask']);
        %save_nii(IMGnii,'Test_mask.nii')
        
    end
    
end

if nargout == 0
    NBL_writetrk(INFO, TrkMTX, [subj(1:end-3) '_wmparcflt.trk'])
end

end

function [set] = load_label_set(labelSet)
switch class(labelSet)
    case 'char'
        set = {labelSet};
    case 'cell'
        set = labelSet;
    otherwise
        error('labelSet must be char or cell')
end
end

function [IMG] = densityMap(inf,trk)

dim        = inf.dim';
n_count    = inf.n_count;

% MIGHT NOT BE NECESSARY
IMG=zeros(dim(1),dim(2),dim(3),'int16');

for t=1:n_count
    
    X=[];
    X=fix(trk{t}(:,1:3));
    ll=size(X);
    
    oldpoint=[0 0 0];
    % There will be repeated points because of
    % rounding effects, therefore, if it is the
    % same there is no point saving info again
    for i=1:ll(1)
        
        if all(X(i,:)>0) && all(X(i,:)<(dim))
            if all(oldpoint==X(i,:))
                % nothing
            else
                IMG(X(i,1),X(i,2),X(i,3))=IMG(X(i,1),X(i,2),X(i,3))+1;
            end
        end
        oldpoint=X(i,:);
    end
    
end

end

