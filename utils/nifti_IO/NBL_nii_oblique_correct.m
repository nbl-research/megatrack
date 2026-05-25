function[]=NBL_nii_oblique_correct(folder)
%function[]=NBL_nii_oblique_correct(folder)
%
%Usage :  NBL_nii_oblique_correct('path_to_my_files')
%
%This script will remove all header information from a nifti dataset and will
%create a new blanck nifti file with only voxel size preserved.

%
%This program is developed for research purposes and distributed in the hope that it will 
%be useful, but WITHOUT ANY WARRANTY. The author assumes no responsibility whatsoever for 
%the use of this software by other parties, and make no guarantees, expressed or implied, 
%about its quality, reliability, or any other characteristic.

warning off
cd(folder)

A=dir;

for i=1:length(A)

    if ~A(i).isdir
        if A(i).name(end-3:end)=='.nii'
            disp(['Correcting ',A(i).name])
            niitmp=load_nii(A(i).name);
            vox=niitmp.original.hdr.dime.pixdim(2:4);
            newnii=make_nii(niitmp.img,vox);
            save_nii(newnii,[A(i).name(1:end-4),'_C.nii'])
        end
    end
end

            
            
            
            