function [INFOOUT, TRACTSOUT,strlistout]=NBL_filterTract_both_ends(INFO,TRACTS,ROI,strlist)

n_count    = INFO.n_count;
TRACTSshort=cell(n_count,1);
strlistout=zeros(size(strlist));

if INFO.n_count==0
    disp(['Found zero streamline count in filtered trk']);
    return;
end


if isempty(strlist)         %if there is a prelist it means it has been filtered already
    strlist=zeros(n_count,4);
    strlist(:,2)=1:n_count; %no previus filter applied before
    disp(['Assuming no previous filter applied']);
end

%get only the ending points
for t=1:n_count   
    TRACTSshort{t}=TRACTS{t}(1,1:3);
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
    
    % zero those points within the ROI
    temp = sum(X1,2);
    
    % find which of the points are in the ROI (those whos sum is zero)
    Indx1 = find(temp == 0);
    
    % Only select streamlines where both ends are touching the ROI
    if (isempty(Indx1)) || numel(Indx1) ~= 2
        continue;
    else        
        TRACTSOUT{t}=TRACTS{i};
        strlistout(t,:)=strlist(i,:);
        t=t+1;

    end
    
end

TRACTSOUT=TRACTSOUT(1:t-1);
strlistout=strlistout(1:t-1,:);
INFOOUT.n_count=t-1;

end
