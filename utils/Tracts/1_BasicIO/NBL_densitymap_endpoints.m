function NBL_densitymap_endpoints(trk_file, num_end_points)

% NBL_densitymap_endpoints(trk_file, num_end_points)
% This function is converting .trk from FOV to MTX.
% Do not call as part of MgTk!

[INFO,TRK] = NBL_readtrk(trk_file);
MTXTRACTS     = NBL_trk_FOV2MTX(INFO,TRK);
dim           = INFO.dim';
voxel_size    = INFO.voxel_size;
n_count       = INFO.n_count;
trk_name      = trk_file(1:end-4);

if ~exist('num_end_points','var') || isempty(num_end_points)
    n_ends = 1;
else
    n_ends = num_end_points;
end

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
    
    X=zeros(2.*n_ends,3);
    
    % get first n end points
    for n=1:n_ends
        X(n,:)=fix(MTXTRACTS{t}(n,1:3));
    end
       
    % get last n end points
    for n=0:(n_ends-1)
        X(end-n,:)=fix(MTXTRACTS{t}(end-n,1:3));    
    end
        
    oldpoint=[0 0 0];
    % There will be repeated points because of
    % rounding effects, therefore, if it is the 
    % same there is no point saving info again
    
    ll=size(X);
     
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

IMGnii    = make_nii(int16(IMG.*mask),voxel_size,[0 0 0],4,['density_map']);
IMGniiBin = make_nii(int16((IMG.*mask)>0),voxel_size,[0 0 0],4,['density_map']);

maxVal = max(IMG(:));
if maxVal == 0
    IMGniiPer = IMGnii;
else
    IMGniiPer = make_nii(single(((IMG.*mask)/maxVal)*100),voxel_size,[0 0 0],16,['density_map']);
end

outputNii    = [trk_name,'_ENDS_n',num2str(n_ends),'_dens.nii'];
outputNiiBin = [trk_name,'_ENDS_n',num2str(n_ends),'_dens_bin.nii'];
outputNiiPer = [trk_name,'_ENDS_n',num2str(n_ends),'_dens_per.nii'];

disp('Saving...');
save_nii(IMGnii,outputNii)
save_nii(IMGniiBin,outputNiiBin)
save_nii(IMGniiPer,outputNiiPer)
end
