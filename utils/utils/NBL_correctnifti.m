function []=NBL_correctnifti(folder)
%function []=NBL_correctnifti(folder)
%simple script to force all files under the same orientation (Neurological)
%
%WARNING ! ThiS is a dirty script. It overwrites the original file and bye bye...
%
%Flavio Dell'Acqua

clc

cd(folder)
A=dir;
dirlength=length(A);


for i=1:dirlength

     if ~A(i).isdir

         if A(i).name(end-3:end)=='.nii'
             disp(A(i).name)
             B=NBL_load_nii(A(i).name);
             vox=B.hdr.dime.pixdim(2:4);
             newNII=make_nii(single(B.img),vox); %check if single/double or int16.
             save_nii(newNII,A(i).name);
         end
     end
end
