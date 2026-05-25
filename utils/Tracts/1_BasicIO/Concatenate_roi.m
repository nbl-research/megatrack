function [FullROIf]=Concatenate_roi(ROIs,thr)

len=length(ROIs);
ROIs=cell(ROIs);

for j=1:len

   [ROI]=NBL_load_roi(ROIs{j},thr);

     
    if j==1
        FullROI=ROI.img;
    else
        FullROI=FullROI + ROI.img;
    end
end

FullROI(FullROI>0)=1;
FullROIf=make_nii(im2int16(FullROI), [1 1 1]);

end

