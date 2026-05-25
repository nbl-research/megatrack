function [] = NBL_maptrack(track_file, input_map,scalar_name, output_trk)
%%%% FOR NOW SCALAR NAME MUST HAVE A MAXIMUM OF 10 letters
%%%% AND THERE IS A MAXIMUM OF 10 SCALARS YOU CAN ADD
%% Load information
[INFO, TRACTS]=NBL_readtrk(track_file);
[TRACTSFX]=NBL_trk_FOV2MTX(INFO,TRACTS);

map = Load_maps(input_map);
map_img=map.img;

%% Peform AND ROI and keep the values of the ROI for each streamline (aaa)
size_ROI=size(map_img);
[nrows, ncols] = cellfun(@size, TRACTSFX);

XX=cell2mat(TRACTSFX);
if ~isempty(XX)
    %Luis please comment this part of code. I like it but it need to be easy to read 
    XX(find(((XX(:,1)<=0) | (XX(:,1)>INFO.dim(1)))|((XX(:,2)<=0) | (XX(:,2)>INFO.dim(2))) | ((XX(:,3)<=0) | (XX(:,3)>INFO.dim(3)))),:)=-1; %VEEEERRRRRRRRRRRRRRR
    fix_XX=fix(XX);
    if ~isempty(fix_XX(fix_XX(:,3)<=0,:))
        fix_XX(fix_XX(:,3)<=0,:)=-1; % (in bad points do nothing)
    end
      
    linearInd = sub2ind(size_ROI, fix_XX(:,1), fix_XX(:,2),fix_XX(:,3));%Tract positions inside the ROI
    aaa=map_img(linearInd);%Value of the ROI for a specific point of the streamline - just to check if we have a zero or not
    XX=mat2cell(aaa,nrows); %Building back the streamlines into a TRACTS structure
%     [ccc] = cellfun(@any, XX); %beautiful!!
%     TRACTSOUT=TRACTSFX(ccc);
    TRACTSOUT=TRACTSFX;
else
    TRACTSOUT=[];
end

%% Assign aaa to the TRACTs Structure

[nrows_final, nooutput] = cellfun(@size, TRACTSOUT);
double_tmp_tracks=cell2mat(TRACTSOUT);

double_tmp_tracks(:,size(double_tmp_tracks,2)+1)=aaa;
TRACTSOUT=mat2cell(double_tmp_tracks,nrows_final);

%% Saving the output

INFOOUT=INFO;
INFOOUT.n_count=length(TRACTSOUT);
INFOOUT.n_scalar=size(double_tmp_tracks,2) - 3; % X,Y,Z are always there
INFOOUT.add_scalar=scalar_name;

NBL_writetrk(INFOOUT,TRACTSOUT,output_trk);
% 
% %% Do some statistics (add this in the future) - three lines coming from the toolbox of John Colby
%     % Calculate descriptive statistics
%     meanInt = nanmean(ints(ints>0));
%     stdInt  = nanstd(ints(ints>0));
%     nVox    = length(unique(ceil(vert ./ repmat(header.voxel_size, size(vert,1),1)), 'rows'));

end