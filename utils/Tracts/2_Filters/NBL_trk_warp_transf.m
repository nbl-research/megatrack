function [TRACTS]=NBL_trk_warp_transf(info,TRACTS,transfile,smoothing_kernel_size)


%Load and apply transformations
a=NBL_load_map(transfile);
%not required since dim and vox already in target space (from affine)

SMOOTH=1;

disp(['Applying warp to ', num2str(info.n_count), ' streamlines...'])


%a refregion with no trasformation
a.img(1,1,1,1:3)=0;  %no trasformation for bad points

% setting kernel size for smoothing of the deltas
if exist('smoothing_kernel_size','var')
    k_size = max(1,smoothing_kernel_size);
else
    k_size = 1; % k_size=1 is equivalent to no smoothing
end;
g = gausswin(k_size);
g = g/sum(g);

%Correcting Mtx

xa=size(a.img);

for k=1:info.n_count
    
    
    %trying somethign differnt
    pxyz=round(TRACTS{k}(:,1:3));
    
    
    
    if ~isempty(pxyz(pxyz(:,3)<=0,:))
        pxyz(pxyz(:,3)<=0,:)=1; % (in bad points do nothing)
    end

    clear ('dfx', 'dfy', 'dfz', 'dfxyz', 'dfxs', 'dfys', 'dfzs', 'dfxyzs');
    dfx=a.img(sub2ind(xa,pxyz(:,1),pxyz(:,2),pxyz(:,3),ones(size(pxyz(:,1)))));
    dfy=a.img(sub2ind(xa,pxyz(:,1),pxyz(:,2),pxyz(:,3),2*ones(size(pxyz(:,1)))));
    dfz=a.img(sub2ind(xa,pxyz(:,1),pxyz(:,2),pxyz(:,3),3*ones(size(pxyz(:,1)))));
    dfxyz=[dfx -dfy -dfz]; % These deltas produces jittered streamlines
    
    % Calculate smoothed deltas to remove jittering only if the streamlines
    % are bigger than the used kernel size
    if  SMOOTH==0 || k_size>size(dfxyz,1)
        dfxyzs=dfxyz;
    else
        
        % Calculate smoothed deltas to remove jittering in the streamlines
        dfxs = conv(dfx, g, 'same');
        dfys = conv(dfy, g, 'same');
        dfzs = conv(dfz, g, 'same');
        dfxyzs=[dfxs -dfys -dfzs];
        
        % The convolution of the deltas is not appropiate near the extremes
        % where the k_size overflows the streamline. Athe extremes we uses the
        % original deltas.
        offset=max(1,floor(k_size/2));
        dfxyzs(1:offset,:)=dfxyz(1:offset,:);
        dfxyzs(end-offset:end,1)=dfxyz(end-offset:end,1);
        dfxyzs(end-offset:end,2)=dfxyz(end-offset:end,2);
        dfxyzs(end-offset:end,3)=dfxyz(end-offset:end,3);
    end
    
    % Apply the smoothed deltas
    TRACTS{k}(:,1:3)=TRACTS{k}(:,1:3)+dfxyzs;
    
    
    
    
    
end

