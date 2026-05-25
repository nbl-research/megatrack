function [FullROIf]=Concatenate_maps(ROIs,name)

len=length(ROIs);
ROIs=cell(ROIs);

for j=1:len

     [ROI]=Load_maps(ROIs{j});
     
    if j==1
        FullROI=ROI.img;
    else
        FullROI=FullROI + ROI.img;
    end
end

FullROIf=make_nii(FullROI, [1 1 1]);
save_nii(FullROIf,[name,'.nii'])

end

