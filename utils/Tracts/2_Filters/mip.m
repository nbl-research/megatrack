function []=mip(map,dim,outputname)

Image=Load_maps(map);

c=max(Image.img,[],dim);

MIP=zeros(Image.dim(1),Image.dim(2),Image.dim(3));

if dim==1
    
    for i=1:Image.dim(dim)
        MIP(i,:,:)=c;
    end
    
elseif dim==2
    
    for i=1:Image.dim(dim)
        MIP(:,i,:)=c;
    end
    
elseif dim==3
    
    for i=1:Image.dim(dim)
        MIP(:,:,i)=c;
    end
    
end

final_mip=make_nii(MIP, [1 1 1]);
save_nii(final_mip,['MIP_',outputname,'.nii'])

end