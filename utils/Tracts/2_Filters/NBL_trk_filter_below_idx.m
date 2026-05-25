function [] = NBL_trk_filter_below_idx(trk_file,NO_STREAMLINES)

[trk_dir,trk_name,ext] = fileparts(trk_file) 
orig_trk      =fullfile(trk_file);  
trimmed_trk   =fullfile(trk_dir,[trk_name,'_trimmed.trk']);

[INFO, TRACTS]=NBL_readtrk(orig_trk);

% Reducing the no of streamlines
NO_STREAMLINES=1000;
TRACTS(NO_STREAMLINES:length(TRACTS))=[];
INFO.n_count=length(TRACTS);
[TRACTS_MTX]=NBL_trk_FOV2MTX(INFO,TRACTS);
NBL_writetrk(INFO,TRACTS_MTX,trimmed_trk);
end
