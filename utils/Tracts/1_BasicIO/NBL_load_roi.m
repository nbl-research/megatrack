function [ROI]=NBL_load_roi(roi,thrs)
%function [ROI]=NBL_load_roi(roi,thrs)
%
%It loads 3D nifti and generates images binary map (e.g. ROI) 
%using a threshold given in % of the max value of the image.




% if strcmp(roi(end-2:end),'.gz')
%     eval(['!gunzip ',roi])
% 
%     data=load_nii(roi(1:end-3));
% 
%     eval(['!gzip ',roi(1:end-3)])
% else
%     data=load_nii(roi);
% end

data = NBL_load_nii(roi);

ROI.dim=data.hdr.dime.dim(2:4);
ROI.vox=data.hdr.dime.pixdim(2:4);

% ROI GENERAL

TMP=double((data.img))./double((max(data.img(:)))); 

ROI.img=zeros(size(TMP),'int16');
ROI.img(TMP>(thrs/100))=1;



end
