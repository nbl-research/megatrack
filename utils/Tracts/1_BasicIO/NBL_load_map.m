function [ROI,typ]=NBL_load_map(roi)
%function [ROI,typ]=NBL_load_map(roi)
%
%It loads 3D nifti maps.


% 
% if strcmp(roi(end-2:end),'.gz')
%     eval(['!gunzip ',roi])
%     data=load_nii(roi(1:end-3));
%     eval(['!gzip ',roi(1:end-3)])
% else
%     data=load_nii(roi);
% end

data = NBL_load_nii(roi);

ROI.dim=data.hdr.dime.dim(2:4);
ROI.vox=data.hdr.dime.pixdim(2:4);

%% ROI GENERAL

TMP.img=double(data.img);
ROI.img=TMP.img;

typ=data.hdr.dime.datatype;

end
