function NBL_trk_length_voxelwise(trk)

% help message.


[INFO,TRACTS] = NBL_readtrk(trk);
LL = NBL_trk_length(TRACTS);
TRACTSMTX = NBL_trk_FOV2MTX(INFO,TRACTS);

dim        = INFO.dim';
voxel_size = INFO.voxel_size;
n_count    = INFO.n_count;

% MIGHT NOT BE NECESSARY
IMG  = zeros(dim(1),dim(2),dim(3));
FREQ = IMG;

for t = 1:n_count
    
    X  = fix(TRACTSMTX{t}(:,1:3));
    ll = size(X);
    
    oldpoint=[0 0 0];
    % There will be repeated points because of
    % rounding effects, therefore, if it is the 
    % same there is no point saving info again
    for i=1:ll(1)
        
        if all(X(i,:)>0) && all(X(i,:)<(dim))
            if all(oldpoint==X(i,:))
               % nothing
            else
                FREQ(X(i,1),X(i,2),X(i,3)) = FREQ(X(i,1),X(i,2),X(i,3)) + 1;
                IMG(X(i,1),X(i,2),X(i,3))  = IMG(X(i,1),X(i,2),X(i,3)) + LL(t);
            end
        end
        oldpoint=X(i,:);
    end
    
end

OUT = IMG ./ FREQ;
whereNan = isnan(OUT);
OUT(whereNan) = 0;

outputNII = [trk(1:end-4) '_meanLength.nii'];
OUTnii = make_nii(OUT, voxel_size);
disp(['Saving ', outputNII]);
save_nii(OUTnii,outputNII)

end
