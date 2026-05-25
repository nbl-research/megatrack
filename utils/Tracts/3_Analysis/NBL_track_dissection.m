function NBL_trk_dissection (track_file,Dissection_name,processing_optionA,ROIa,processing_optionB,ROIb)
% This function is responsible for extracting the streamlines that
% intersect a specific ROI or isolating streamlines between two regions of
% interest.
%
% The different inputs are:
%
% track_file - file to be dissected
%
% dissection name - name of the output cut track
%
% processing_option (A and B) - operations to do to the regions of interest, either
% dilation (1), erosion (2) or nothing (0) at all.
%
% ROI1 - region of interest to dissect the track with
%
% ROI2 - region of interest to dissect the track with

% OPTIONAL - ADDPATH OF NIFTI TOOLBOX
%addpath('/home/k1193710/BRC080_SD_EC/NIFTI_toolbox');

sprintf ('Loading track... \n')
[INFO, TRACTS]=Readtrk(track_file);
[TRACTSFX]=NBL_tractsFOV2MTX(INFO,TRACTS);

sprintf ('Loading and Processing ROIs... \n')

if processing_optionA == 0
    ROIA = Load_roi(ROIa);
    ROI1 = ROIA.img;
    
elseif processing_optionA == 1
    ROIA = Load_roi(ROIa);
    A=imdilate(ROIA.img,ones(3,3,3));
    ROI1=A;
    
elseif processing_optionA == 2
    ROIA = Load_roi(ROIa);
    A=imerode(ROIA.img,ones(3,3,3));
    ROI1=A;
end

%%%%%%%%%%%%%%%%%%%%%%%%
if processing_optionB == 0
    ROIB = Load_roi(ROIb);
    ROI2 = ROIB.img;
    
elseif processing_optionB == 1
    ROIB = Load_roi(ROIb);
    B=imdilate(ROIB.img,ones(3,3,3));
    ROI2=B;
    
    
elseif processing_optionB == 2
    ROIB = Load_roi(ROIb);
    B=imerode(ROIB.img,ones(3,3,3));
    ROI2=B;
end
    

ROIs = [{ROI1},{ROI2}];

sprintf ('Filtering... \n')
[INFOOUT, TRACTSOUT]=NBL_filterTract_cut(INFO,TRACTSFX,ROIs);

sprintf ('Saving track... \n')
Writetrk(INFOOUT, TRACTSOUT,Dissection_name);


end








