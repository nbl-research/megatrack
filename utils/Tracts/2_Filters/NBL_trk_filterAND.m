function [INFOOUT, TRACTSOUT,strlistout]=NBL_trk_filterAND(INFO,TRACTS,ROI,strlist)
%function [INFOOUT, TRACTSOUT,strlistout]=NBL_trk_filterAND(INFO,TRACTS,ROI,strlist)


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
    
    disp(['Assuming no previous filter applied']);
end

t=1;
size_ROI=size(ROI);

[nrows, ncols] = cellfun(@size, TRACTS);

XX=cell2mat(TRACTS);
if ~isempty(XX)
    %Luis please comment this part of code. I like it but it need to be easy to read
    XX(find(((XX(:,1)<=0) | (XX(:,1)>INFO.dim(1)))|((XX(:,2)<=0) | (XX(:,2)>INFO.dim(2))) | ((XX(:,3)<=0) | (XX(:,3)>INFO.dim(3)))),:)=1; %VEEEERRRRRRRRRRRRRRR
    fix_XX=fix(XX);
    if ~isempty(fix_XX(fix_XX(:,3)<=0,:))
        fix_XX(fix_XX(:,3)<=0,:)=1; % (in bad points do nothing)
    end
    
    linearInd = sub2ind(size_ROI, fix_XX(:,1), fix_XX(:,2),fix_XX(:,3));
    aaa=ROI(linearInd);
    XX=mat2cell(aaa,nrows);
    [ccc] = cellfun(@any, XX); %beautiful!!
    TRACTSOUT=TRACTS(ccc);
    strlistout=strlist(ccc,:); %keeping only the str with the rigth ID
else
    TRACTSOUT=[];
    strlistout=[];
end


INFOOUT.n_count=length(TRACTSOUT);

end

