function [INFOOUT, TRIMMED_TRACTS]=NBL_filterTract_trim(trk,outputTRK,varargin)

[INFO, TRACTS]=NBL_readtrk(trk);
[TRACTS]=NBL_trk_FOV2MTX(INFO,TRACTS);

NOTRIMMED=TRACTS;
TRIMMED_TRACTS={};

for i=1:length(NOTRIMMED)
    notrimmed=NOTRIMMED{i};
    
    while (~isempty(notrimmed))
        
        [trimmed, notrimmed] = NBL_trim_tract(notrimmed,varargin{1});
        TRIMMED_TRACTS=cat(1,TRIMMED_TRACTS,trimmed);
        
    end
    
end

INFOOUT=INFO;
INFOOUT.n_count=length(TRIMMED_TRACTS);
NBL_writetrk(INFOOUT,TRIMMED_TRACTS,outputTRK);

end