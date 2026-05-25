function track_dissection_naianna (track_file,Dissection_name,ROIone,ROItwo)
% This function is responsible for extracting the streamlines that
% intersect a specific ROI or isolating streamlines between two regions of
% interest.
%
% The different inputs are:
%
% track_file - file to be dissected
%
% steps - how far inside the ROI you want the streamlines to stop; i.e 1 -
% on the border; 5 - more interior layer, etc ...
%
% ROI1 - region of interest to dissect the track with (dilation)
%
% ROI2 - region of interest to dissect the track with (erosion)
addpath('/home/k1193710/BRC080_SD_EC/NIFTI_toolbox');

sprintf ('Loading track... \n')
[INFO, TRACTS]=Readtrk(track_file);
[TRACTSFX]=NBL_tractsFOV2MTX(INFO,TRACTS);

sprintf ('Loading ROIs... \n')
ROIa = Load_roi(ROIone,50);
ROIb = Load_roi(ROItwo,50);

sprintf ('Processing ROIs... \n')
A=imdilate(ROIa.img,ones(3,3,3));
ROI1=A;

B=imerode(ROIb.img,ones(3,3,3));
ROI2 = B;

ROIs = [{ROI1},{ROI2}];

sprintf ('Filtering... \n')
[INFOOUT, TRACTSOUT]=NBL_filterTract_cut(INFO,TRACTSFX,ROIs);

sprintf ('Saving track... \n')
Writetrk(INFOOUT, TRACTSOUT,Dissection_name);

end

function [INFO, TRACTS]=Readtrk(trk)

%======================================
%  reading TRK
%======================================

fid=fopen(trk,'r','l');

disp('reading header....')

INFO.id_string     = fread(fid,6,'*char');
INFO.dim           = fread(fid,3,'int16');
INFO.voxel_size    = fread(fid,3,'float32');
INFO.origin        = fread(fid,3,'float32');

INFO.n_scalar      = fread(fid,1,'int16');
% n_scalars is just a tag that tells how many
% scalars (for each track point) are saved
%in the track file

INFO.scalar_name   = fread(fid,[10 20],'*char');
INFO.n_properties  = fread(fid,1,'int16');
INFO.property_name = fread(fid,[10 20],'*char');
INFO.vox_to_ras    = fread(fid,[4 4],'float32');
% INFO.vox_to_ras =   fread(fid, 16, 'float32');

INFO.reserved      = fread(fid,444,'*char');

INFO.voxel_order   = fread(fid,4,'*char');
INFO.pad2          = fread(fid,4,'*char');
INFO.img_orient_pat= fread(fid,6,'float32');
INFO.pad1          = fread(fid,2,'*char');

INFO.invert_x      = fread(fid,1,'*uchar');
INFO.invert_y      = fread(fid,1,'*uchar');
INFO.invert_z      = fread(fid,1,'*uchar');
INFO.swap_xy       = fread(fid,1,'*uchar');
INFO.swap_yz       = fread(fid,1,'*uchar');
INFO.swap_zx       = fread(fid,1,'*uchar');

INFO.n_count       = fread(fid,1,'int32');
% voxel count is basically the number of voxels in connection with
% the fiber tracks. So there is no multiple counting

INFO.version       = fread(fid,1,'int32');
INFO.hdr_size      = fread(fid,1,'int32');


disp('reading data....')

%INFO.n_count=1102900;

TRACTS=cell(INFO.n_count,1);

% coordinates + #of scalars
datasize=double(3+INFO.n_scalar);

if INFO.n_properties > 0
    disp('WARNING! There are track properties here and are not loaded!')
end


% tic
for t=1:INFO.n_count
    
    %according to the body of the track file
    
    trlen      = double(fread(fid,1,'*int32'));
    TRACTS{t}  = fread(fid,[datasize trlen],'float32')';
    
    
end
% toc
fclose(fid);

INFO
end

function [TRACTS]=NBL_tractsFOV2MTX(INFO,TRACTS)

% CHECK

% [TRACTS]=NBL_tractsFOV2MTX(INFO,TRACTS,conf)

dim        = INFO.dim;
voxel_size = INFO.voxel_size;
n_count    = INFO.n_count;

%disp('reordering data...')

if isfield(INFO,'coord_shift')
    INFO.coord_shift=INFO.coord_shift;
else
    INFO.coord_shift=[1 1 1];
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% check if it is passing values correctly

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

for t=1:n_count
    TRACTS{t}(:,1)=(TRACTS{t}(:,1)/voxel_size(1))+INFO.coord_shift(1);
    TRACTS{t}(:,2)=(TRACTS{t}(:,2)/voxel_size(2))+INFO.coord_shift(2);
    TRACTS{t}(:,3)=(TRACTS{t}(:,3)/voxel_size(3))+INFO.coord_shift(3);
    
end

end


function [ROI]=Load_roi(roi,thrs)

if strcmp(roi(end-2:end),'.gz')
%     eval(['!gunzip ',roi])
        gunzip(roi)
    data=load_nii(roi(1:end-3));
        gzip(roi(1:end-3))
%     eval(['!gzip ',roi(1:end-3)])
else
    data=load_nii(roi);
end

ROI.dim=data.hdr.dime.dim(2:4);
ROI.vox=data.hdr.dime.pixdim(2:4);

%% ROI GENERAL

TMP=double((data.img))./double((max(data.img(:))));

ROI.img=zeros(size(TMP),'int16');
ROI.img(TMP>(thrs/100))=1;

end

function [INFOOUT, TRACTSOUT]=NBL_filterTract_cut(INFO,TRACTS,ROIs)

n_count    = INFO.n_count;
INFOOUT=INFO;
TRACTSOUT=cell(n_count,1);
t=1;

for i=1:n_count
    
    X1=[];
    X1=fix(TRACTS{i}(:,1:3));
    ll=size(X1);
    
    %identifying the points inside both ROIs
    for j=1:ll(1)
        if (ROIs{1}(X1(j,1),X1(j,2),X1(j,3))>0)
            X1(j,:)=1;
        elseif (ROIs{2}(X1(j,1),X1(j,2),X1(j,3))>0)
            X1(j,:)=0;
        end
    end
    
    % sum columns
    temp = sum(X1,2);
    
    %find row index of data with 0's on all columns
    Indx1 = find(temp == 0);
    
    %find row index of data with 1's on all columns
    Indx2 = find(temp == 3);
    
    %     lIx1=length(Indx1);
    %     lIx2=length(Indx2);
    %
    
    if (isempty(Indx1)) || (isempty(Indx2))
        %     if (isempty(Indx2))
        t=t;
    else
        
        %            rows = 1:Indx2(1)-1;
        %
        %             TRACTSOUT{t}=cell2mat({TRACTS{i}(rows,:)});
        %             t=t+1;
        
        if Indx1(1) < Indx2 (1)
            rows = Indx1(1):Indx2(end);
            
            %             rows = Indx1(1+(round(lIx1*path))):Indx2(end-(round(lIx2*path)));
            
            TRACTSOUT{t}=cell2mat({TRACTS{i}(rows,:)});
            t=t+1;
        elseif Indx1(1) > Indx2 (1)
            rows = Indx2(1):Indx1(end);
            
            %             rows = Indx2(1+(round(lIx2*path))):Indx1(end-(round(lIx1*path)));
            
            TRACTSOUT{t}=cell2mat({TRACTS{i}(rows,:)});
            t=t+1;
        end
    end
    
end

TRACTSOUT=TRACTSOUT(1:t-1);
INFOOUT.n_count=t-1;

end

function Writetrk(INFO,TRACTS,outputTRK)


%======================================
%====== Starting Spaghetti=>TRK =======
%======================================

%FOR NBL/BRC to correct from 1mm interpolation bias.
%NBL_writetrk(TRACTS,INFO,1.5,-1,-1,'test_shift.trk')

%hard coded data parameters
id_string           = ['TRACK'];
dim                 = INFO.dim;
voxel_size          = INFO.voxel_size;
origin              = [0 0 0];

if isfield(INFO,'coord_shift')
   INFO.coord_shift=INFO.coord_shift;
else 
   INFO.coord_shift=[1 1 1];
end

for i=1:20
    scalar_name(i,1:10)=0;
end

if INFO.n_scalar>0
    
    n_scalars=3;
    
    % scalar names
    name1=['IdxAFD'];
    name2=['IdxDWI'];
    name3=['IdxAng'];
    
    
    scalar_name(1:6,1)=name1;
    scalar_name(1:6,2)=name2;
    scalar_name(1:6,3)=name3;
    
end
%CHECKKK
% for i=1:20
%         scalar_name(i,1:10)=0;
% end
% 
% if strcmp(conf.technique,'dti')
%     n_scalars=0;
% elseif strcmp(conf.technique,'sd')
%     
%     n_scalars=3;
%     
%     % scalar names
%     name1=['IdxAFD'];
%     name2=['IdxDWI'];
%     name3=['IdxAng'];
% 
%     
% scalar_name(1:6,1)=name1;
% scalar_name(1:6,2)=name2;
% scalar_name(1:6,3)=name3;
%    
% end


n_properties=0;
for i=1:10
    property_name(i,1:20)=0;
end

reserved(1:508)     = 0;
voxel_order         = ['RAS'];
pad2                = ['RAS'];
image_orientation   = [-1 0 0 0 -1 0];
pad1                = 0;

invert_x            = uint8(0);
invert_y            = uint8(0);
invert_z            = uint8(0);
swap_xy             = uint8(0);
swap_yz             = uint8(0);
swap_zx             = uint8(0);

n_count             = length(TRACTS);
version             = INFO.version;
hdr_size            = 1000;

%============================================
%  Cleaning spaghetti (removing double points)
    % and going back to mm space
%============================================

disp('shifting streamling data...')

tic
for t=1:n_count
    TRACTS{t}(:,1)=(TRACTS{t}(:,1)-INFO.coord_shift(1))*voxel_size(1);
    TRACTS{t}(:,2)=(TRACTS{t}(:,2)-INFO.coord_shift(2))*voxel_size(2);
    TRACTS{t}(:,3)=(TRACTS{t}(:,3)-INFO.coord_shift(3))*voxel_size(3);
    
    %CHECK
    
%      TRACTS{t}(:,1)=(TRACTS{t}(:,1)-conf.coord_shift(1))*voxel_size(1);
%     TRACTS{t}(:,2)=(TRACTS{t}(:,2)-conf.coord_shift(2))*voxel_size(2);
%     TRACTS{t}(:,3)=(TRACTS{t}(:,3)-conf.coord_shift(3))*voxel_size(3);
%     
    
end
toc

%======================================
%  Writing TRK
%======================================
fid=fopen(outputTRK,'wb','l');

fwrite(fid,id_string,'char');
fwrite(fid,0,'uint8'); %PAD FLAVIO...
fwrite(fid,dim,'int16');
fwrite(fid,voxel_size,'float32');
fwrite(fid,origin,'float32');

fwrite(fid,n_scalars,'int16');
fwrite(fid,scalar_name,'char');
fwrite(fid,n_properties,'int16');
fwrite(fid,property_name,'uint8');

% fwrite(fid,mtx,'float32');

fwrite(fid,reserved,'uint8');
fwrite(fid,voxel_order,'char');
fwrite(fid,0,'uint8'); %PAD FLAVIO
fwrite(fid,pad2,'char');
fwrite(fid,0,'uint8'); %PAD FLAVIO
fwrite(fid,image_orientation,'float32');
fwrite(fid,pad1,'int16'); %double pad uint8

fwrite(fid,invert_x,'uchar');
fwrite(fid,invert_y,'uchar');
fwrite(fid,invert_z,'uchar');
fwrite(fid,swap_xy,'uchar');
fwrite(fid,swap_yz,'uchar');
fwrite(fid,swap_zx,'uchar');

fwrite(fid,n_count,'int32');
fwrite(fid,version,'int32');
fwrite(fid,hdr_size,'int32');

disp('saving....')

tic
for t=1:n_count
   fwrite(fid,size(TRACTS{t},1),'int32'); 
   fwrite(fid,TRACTS{t}','float32');
end
toc
fclose(fid);
end
    


