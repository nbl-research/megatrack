function [INFOOUT, TRACTSOUT,strlistout]=NBL_filterTract_neither_end(INFO,TRACTS,ROI,strlist)

n_count    = INFO.n_count;
TRACTSshort=cell(n_count,1);
strlistout=zeros(size(strlist));

if isempty(strlist)         %if there is a prelist it means it has been filtered already
    strlist=zeros(n_count,4);
    strlist(:,2)=1:n_count; %no previus filter applied before
    disp(['Assuming no previous filter applied']);
end

%get only the ending point +-10steps
for t=1:n_count
    
    %     TRACTSshort{t}=TRACTS{t}(1:2,1:3);
    TRACTSshort{t}=TRACTS{t}(1,1:3);
    %     TRACTSshort{t}(3:4,1:3)=TRACTS{t}(end-1:end,1:3);
    TRACTSshort{t}(2,1:3)=TRACTS{t}(end,1:3);
    
end

INFOOUT=INFO;
TRACTSOUT=cell(n_count,1);
t=1;

for i=1:n_count % every fibre
    X1=[];
    X1=max(1,fix(TRACTSshort{i}(:,1:3))); %length of each fibre
    
    for j=1:size(X1,1) % every point of each fibre
        
        if (ROI(X1(j,1),X1(j,2),X1(j,3))>0)
            X1(j,:)=0;
        end
    end
    
    % sum columns
    temp = sum(X1,2);
    
    %find row index of data with 0's on all columns
    Indx1 = find(temp == 0, 1);
    
    if (isempty(Indx1))
        TRACTSOUT{t}=TRACTS{i};
        strlistout(t,:)=strlist(i,:);
        t=t+1;
        continue;
    end
    
end

TRACTSOUT=TRACTSOUT(1:t-1);
strlistout=strlistout(1:t-1,:);
INFOOUT.n_count=t-1;

end
