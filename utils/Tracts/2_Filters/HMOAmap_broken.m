function HMOAmap(INFO,TRACTS,outputNII,msk)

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
    Y=TRACTS{t}(:,4);
    while(size(X,1)>0)
        Z=X-ones(size(X,1),1)*X(1,:);
        Q=(Z(:,1)==0 & Z(:,2)==0 & Z(:,3)==0);
        
        IMG(X(1,1),X(1,2),X(1,3))=mean(Y(Q));
        
        X(Q,:)=[];
        Y(Q,:)=[];
        
    end
    
end
    
IMGnii=make_nii(int16(IMG.*mask),voxel_size,[0 0 0],4,['density_map']);
save_nii(IMGnii,[outputNII,'_HMOA_mean.nii'])
end
