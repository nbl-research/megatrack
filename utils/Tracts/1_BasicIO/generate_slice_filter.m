function [] = generate_roi()

% NOTE: ASK FLAVIO

% INCLUDE LATER AS ANOTHER FILTER ROI IN CONFIGURATION FILE

% The axes between matlab and trackvis aren't switched but they star from
% different "referentials" example:

% matlab
%0--------------------------->307

% trackvis
%307<--------------------------0 

% This is, to generate slice 160 e.g we need to create in matlab 
% 307 - 160 -----> (Sort of.. because there are 308 slides, to get the
% slice 160 we have to do 308-160..) 

roi=zeros(145,174,145);

roi(:,:,43)=1;
nii = make_nii(roi, [1.25 1.25 1.25]);
save_nii(nii, 'plane.nii');


end
