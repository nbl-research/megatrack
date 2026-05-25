function [cutpoints] = NBL_trk_dissection (track_file,Dissection_name,processing_optionA,ROIa,processing_optionB,ROIb)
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
[INFO, TRACTS]=NBL_readtrk(track_file);
[TRACTSFX]=NBL_trk_FOV2MTX(INFO,TRACTS);

sprintf ('Loading and Processing ROIs... \n')

if processing_optionA == 0
    ROIA = NBL_load_roi(ROIa,0);
    ROI1 = ROIA.img;
    
elseif processing_optionA == 1
    ROIA = NBL_load_roi(ROIa,0);
    A=imdilate(ROIA.img,ones(3,3,3));
    ROI1=A;
    
elseif processing_optionA == 2
    ROIA = NBL_load_roi(ROIa,0);
    A=imerode(ROIA.img,ones(3,3,3));
    ROI1=A;
end

%%%%%%%%%%%%%%%%%%%%%%%%
if processing_optionB == 0
    ROIB = NBL_load_roi(ROIb,0);
    ROI2 = ROIB.img;
    
elseif processing_optionB == 1
    ROIB = NBL_load_roi(ROIb,0);
    B=imdilate(ROIB.img,ones(3,3,3));
    ROI2=B;
    
    
elseif processing_optionB == 2
    ROIB = NBL_load_roi(ROIb,0);
    B=imerode(ROIB.img,ones(3,3,3));
    ROI2=B;
end
    

ROIs = [{ROI1},{ROI2}];

sprintf ('Filtering... \n')
[INFOOUT, TRACTSOUT,cutpoints]=NBL_filterTract_cut_UPDATED_change(INFO,TRACTSFX,ROIs);
% [INFOOUT, TRACTSOUT,cutpoints]=NBL_filterTract_cut_UPDATED(INFO,TRACTSFX,ROIs);

sprintf ('Saving track... \n')
NBL_writetrk(INFOOUT, TRACTSOUT,Dissection_name);


end








