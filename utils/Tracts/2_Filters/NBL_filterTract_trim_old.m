function [INFOOUT, TRACTSOUT]=NBL_filterTract_trim(trk,outputTRK,varargin)

[INFO, TRACTS]=NBL_readtrk(trk);
[TRACTS]=NBL_tractsFOV2MTX(INFO,TRACTS);

if ~(isempty(varargin{1})) && ~(isempty(varargin{2}))  
    
    below_HMOA= cellfun(@(x) find(x(:,4)>varargin{2}), TRACTS,'UniformOutput', false);
    TRACTSTMP = cellfun(@(x,y) x(y,:), TRACTS,below_HMOA,'UniformOutput', false);
    
    diffs_angle= cellfun(@(x) diff(x(:,6),2), TRACTSTMP,'UniformOutput', false);
    thr_diffs_angle= cellfun(@(x) find(abs(x(:,1))>varargin{1}), diffs_angle,'UniformOutput', false);
    indxss=cellfun(@isempty,thr_diffs_angle);
    TRACTSOUT=TRACTSTMP(indxss);
    
elseif ~(isempty(varargin{1})) 

    diffs_angle= cellfun(@(x) diff(x(:,6),2), TRACTS,'UniformOutput', false);
    thr_diffs_angle= cellfun(@(x) find(abs(x(:,1))>varargin{1}), diffs_angle,'UniformOutput', false);
    indxss=cellfun(@isempty,thr_diffs_angle);
    TRACTSOUT=TRACTS(indxss);
    
elseif ~(isempty(varargin{2})) 
    
    below_HMOA= cellfun(@(x) find(x(:,4)>varargin{2}), TRACTS,'UniformOutput', false);
    TRACTSOUT = cellfun(@(x,y) x(y,:), TRACTS,below_HMOA,'UniformOutput', false);
    
end

INFOOUT=INFO;
INFOOUT.n_count=length(TRACTSOUT);
NBL_writetrk(INFOOUT,TRACTSOUT,outputTRK)

end