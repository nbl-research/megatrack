function [INFO, TRACTS]=NBL_readtrk(trk)
% ADD help and comment here
%
%

% Last changes: deflavio@gmail.com - 21/06/2014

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
% n_scalars is the number of scalar measures saved along the track
% (for each streamline point)

INFO.scalar_name   = fread(fid,[10 20],'*char');
INFO.n_properties  = fread(fid,1,'int16');
INFO.property_name = fread(fid,[10 20],'*char');
INFO.vox_to_ras    = fread(fid,[4 4],'float32');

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
% n_count is the total number of streamline nothing to do with voxel.

INFO.version       = fread(fid,1,'int32');
INFO.hdr_size      = fread(fid,1,'int32');

% Return and save comp time if only first argument (INFO) required
if nargout == 1
  fclose(fid);
  return;
end


disp('reading trk file....')

TRACTS=cell(INFO.n_count,1);
PROPERTIES=cell(INFO.n_count,1);

% coordinates + #of scalars
datasize=double(3+INFO.n_scalar);
propertysize=double(INFO.n_properties);

if INFO.n_properties > 0
    disp('WARNING! There are track properties here and are not loaded!')
    INFO.n_properties=0;
end


% tic
for t=1:INFO.n_count
    
    %according to the body of the track file
    
   trlen      = double(fread(fid,1,'*int32')); 
   TRACTS{t}  = fread(fid,[datasize trlen],'float32')';
   PROPERTIES{t}  = fread(fid,[propertysize],'float32')';
   
          
end
% toc
fclose(fid);


end
