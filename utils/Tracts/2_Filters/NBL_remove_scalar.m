function [] = NBL_remove_scalar(track_file,scalar_position, output_trk)
%%%% FOR NOW SCALAR NAME MUST HAVE A MAXIMUM OF 10 letters
%%%% AND THERE IS A MAXIMUM OF 10 SCALARS YOU CAN ADD
%% Load information
[INFO, TRACTS]=NBL_readtrk(track_file);
[TRACTSFX]=NBL_trk_FOV2MTX(INFO,TRACTS);

[nrows_final, nooutput] = cellfun(@size, TRACTSFX);
double_tmp_tracks=cell2mat(TRACTSFX);

double_tmp_tracks(:,scalar_position+3)=[]; %scalar X corresponds to X+3 in the structure
TRACTSOUT=mat2cell(double_tmp_tracks,nrows_final);

%% Saving the output

INFOOUT=INFO;
INFOOUT.n_count=length(TRACTSOUT);
INFOOUT.n_scalar=size(double_tmp_tracks,2) - 3; % X,Y,Z are always there
INFOOUT.scalar_name(:,2*scalar_position -1)=[];
NBL_writetrk(INFOOUT,TRACTSOUT,output_trk);


end