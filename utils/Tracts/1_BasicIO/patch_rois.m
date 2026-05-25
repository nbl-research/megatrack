function patch_rois(ROIfiles,outputname)

ll_rois=size(ROIfiles,1);

    for j=1:ll_rois
        mask=Load_roi([ROIfiles{j},'.nii.gz'],0);
        
        region=mask.img;
        if j==1
        totalregions=region;
        else
        totalregions(region(:)>0)=region(region(:)>0)*j;    
        end
    end
        
saba=make_nii(totalregions,[2 2 2],[0 0 0],4);
save_nii(saba,[outputname,'all_rois.nii']);

end