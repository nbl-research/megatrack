function NBL_writetrk_v2(INFO,TRACTS,outputTRK)


%======================================
%====== Starting Spaghetti=>TRK =======
%======================================

%hard coded data parameters
id_string  = ['TRACK'];
dim        = INFO.dim;
voxel_size = INFO.voxel_size;
origin     = [0 0 0];

if isfield(INFO,'coord_shift')
    shift = INFO.coord_shift;
else
    shift = [0 0 0];
end

for i=1:20
    scalar_name(i,1:10)=0;
end

n_scalars = INFO.n_scalar;

if INFO.n_scalar > 0
    if INFO.n_scalar == 1   %for the future better to remove this and add a field in INFO.n_scalar.name()
        name1 = ['subjID'];
        scalar_name(1:6,1 ) =name1;
    elseif ~isempty(INFO.scalar_name)
% % %         for k=1:INFO.n_scalar
% % %             scalar_name(1:10,k)=INFO.scalar_name(k,1:10);
% % %         end
% % %         for i=1: INFO.n_scalar
% % %             
% % %             scalar_name(1:length(INFO.scalar_name(isletter(INFO.scalar_name(:,i*2 - 1))|(INFO.scalar_name(:,i*2 - 1)=='_'),i*2 - 1)),i)=...
% % %                 INFO.scalar_name(isletter(INFO.scalar_name(:,i*2 - 1))|(INFO.scalar_name(:,i*2 - 1)=='_'),i*2 - 1);
% % %         end    
        scalar_name=INFO.scalar_name; % just copying scalar_name seems to work... that is I just commented out above code (pedro)

    elseif INFO.n_scalar == 3
        % scalar names
        name1=['IdxAFD'];
        name2=['IdxDWI'];
        name3=['IdxAng'];
        
        scalar_name(1:6,1)=name1;
        scalar_name(1:6,2)=name2;
        scalar_name(1:6,3)=name3;
        
    elseif INFO.n_scalar  > 3
        
        % scalar names
        name1=['IdxAFD'];
        name2=['IdxDWI'];
        name3=['IdxAng'];
        
        scalar_name(1:6,1)=name1;
        scalar_name(1:6,2)=name2;
        scalar_name(1:6,3)=name3;
        
        %FOR NOW DOING THIS ONLY FOR OUR ADDED ROIS, CLEAN THE CODE LATER
        
        %%% RETRIEVE NAME FROM PREVIOUSLY ADDED INDIXES%%
        %%% DUE TO THE STRUCTURE OF THE DATA NAME OF THE
        %%% SCALARS ARE SEPARATED BY A BLANK LINE
        
        if isfield(INFO,'add_scalar')
            
            for i=4: INFO.n_scalar - 1
                
                scalar_name(1:length(INFO.scalar_name(isletter(INFO.scalar_name(:,i*2 - 1)),i*2 - 1)),i)=...
                    INFO.scalar_name(isletter(INFO.scalar_name(:,i*2 - 1)),i*2 - 1);
                
            end
            nameX=INFO.add_scalar;%%%%%%%%%%%%%%%%%%%%%%%%%%%
            scalar_name(1:length(nameX),INFO.n_scalar)=nameX;%%%%%%%%%%%%%%%%%%%%%%%%%%%
            
        else
            for i=4: INFO.n_scalar
                
                scalar_name(1:length(INFO.scalar_name(isletter(INFO.scalar_name(:,i*2 - 1)),i*2 - 1)),i)=...
                    INFO.scalar_name(isletter(INFO.scalar_name(:,i*2 - 1)),i*2 - 1);
                
            end
        end
        
    end
    
end

n_properties=0;
for i=1:10
    property_name(i,1:20)=0;
end

if isfield(INFO,'vox_to_ras')
    vox_to_ras = INFO.vox_to_ras;
    if sum(sum(vox_to_ras(1:3,:))) == 0
        usexfm = 0;
    else
        usexfm = 1;
    end
else
    vox_to_ras = zeros(4);
    usexfm = 0;
end

reserved(1:444)     = 0;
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


if sum(shift) ~= 0
    for t = 1:n_count
        TRACTS{t}(:,1:3) = TRACTS{t}(:,1:3) - (shift .* [voxel_size(1) voxel_size(2) voxel_size(3)]);
    end
end

% Currently NOT applied
% if false && usexfm == 1
%     disp('Shifting streamline data...')
%     xfm  = vox_to_ras';
%     xfmS = [xfm(1,1), xfm(2,2), xfm(3,3)];
%     xfmT = [xfm(1,4), xfm(2,4), xfm(3,4)];
%     tic
%     for t=1:n_count
%         TRACTS{t}(:,1:3) = TRACTS{t}(:,1:3) ./ xfmS - xfmT;
%     end
%     toc
% end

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
fwrite(fid,property_name,'char');

fwrite(fid,vox_to_ras,'float32');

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

disp(['saving ' outputTRK ' ...'] );


for t=1:n_count
    fwrite(fid,size(TRACTS{t},1),'int32');
    fwrite(fid,TRACTS{t}','float32');
end

fclose(fid);
end








