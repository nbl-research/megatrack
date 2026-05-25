function [INFOOUT, TRACTSOUT]=NBL_filterTract_length(trk,outputTRK,varargin)

[INFO, TRACTS]=NBL_readtrk(trk);

TRACTSOUT=TRACTS;
INFOOUT=INFO;

trk_out=[];
for i=1:length(TRACTSOUT)
    trk=TRACTSOUT{i};
    
    if length(trk) < varargin{1} || length(trk) > varargin{2}
        trk_out=union(trk_out,i);
    end
    
end

TRACTSOUT(trk_out)=[];
INFOOUT.n_count=length(TRACTSOUT);
[TRACTSOUT]=NBL_trk_FOV2MTX(INFOOUT,TRACTSOUT);

NBL_writetrk(INFOOUT,TRACTSOUT,outputTRK);

end