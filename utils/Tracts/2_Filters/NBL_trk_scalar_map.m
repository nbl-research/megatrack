function NBL_trk_scalar_map(INFO,TRACTS,outputNII,scalar)

dim        = INFO.dim';
voxel_size = INFO.voxel_size;

% MIGHT NOT BE NECESSARY
IMG=zeros(dim(1),dim(2),dim(3),'single');

TRACTS_ARRAY=cell2mat(TRACTS);
X=fix(TRACTS_ARRAY(:,1:3));
Y=TRACTS_ARRAY(:,3+scalar);
while(size(X,1)>0)
    Z=X-repmat(X(1,:),size(X,1),1);
    Q=(Z(:,1)==0 & Z(:,2)==0 & Z(:,3)==0);
    IMG(X(1,1),X(1,2),X(1,3))=mean(Y(Q));
    X(Q,:)=[];
    Y(Q,:)=[];
end

IMGnii=make_nii(single(IMG),voxel_size,[0 0 0],16,INFO.scalar_name(:,scalar)');
disp(['Saving ', outputNII ]);
save_nii(IMGnii,[outputNII,'.nii']);
end
