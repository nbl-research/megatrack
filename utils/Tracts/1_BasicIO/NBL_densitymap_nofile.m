function [densityNii] = NBL_densitymap_nofile(INFO, TRACTS, ~, msk)

% [densityNii] = NBL_densitymap_nofile(INFO, TRACTS, ~, msk)
% 
% Computes the density map of the input trk.
% Like NBL_densitymap.m but output is a nii structure instead of a file.
% You must run NBL_trk_FOV2MTX before passing the data to this function!


dim        = INFO.dim';
voxel_size = INFO.voxel_size;
n_count    = INFO.n_count;

% MIGHT NOT BE NECESSARY
IMG=zeros(dim(1),dim(2),dim(3),'int16');

%cleaning tracts
if ~exist('msk')
    default_mask=ones(dim(1),dim(2),dim(3),'int16');
    mask = default_mask;
else
    mask=zeros(size(msk.img),'int16');
    mask(msk.img>0)=1;
end

for t=1:n_count
    
    X=[];
    X=fix(TRACTS{t}(:,1:3));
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

IMGnii=make_nii(int16(IMG.*mask),voxel_size,[0 0 0],4,['density_map']);
% disp(['Saving ', outputNII]);
% save_nii(IMGnii,outputNII)
densityNii = IMGnii;
end
