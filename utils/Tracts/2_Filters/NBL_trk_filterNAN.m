function [INFOOUT, TRACTSOUT, strlistout] = NBL_trk_filterNAN(INFO,TRACTS,strlist)

% [INFOOUT, TRACTSOUT, strlistout] = NBL_trk_filterNAN(INFO,TRACTS,strlist)


n_count    = INFO.n_count
INFOOUT=INFO;
TRACTSOUT=cell(n_count,1); %do we need to allocate? Probably not...

if INFO.n_count==0
    disp(['Found zero streamline count in filtered trk']);
    return;
end


if isempty(strlist)         %if there is  a prelist it means it has been filtered already
    strlist=zeros(n_count,4);
    strlist(:,2)=1:n_count; %no previus filter applied before
    
end

t=1;

[nrows, ncols] = cellfun(@size, TRACTS);

XX = cell2mat(TRACTS);

if ~isempty(XX)
    
    nans = cellfun(@(x) sum(isnan(x(:,1:3)),'all'), TRACTS) > 0;
    
    TRACTSOUT = TRACTS(~nans);
    
    strlistout = strlist(~nans,:); %keeping only the str with the rigth ID
else
    TRACTSOUT=[];
    strlistout=[];
end


INFOOUT.n_count=length(TRACTSOUT);

end
