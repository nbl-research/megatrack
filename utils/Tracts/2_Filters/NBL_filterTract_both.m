function [INFOOUT, TRACTSOUT]=NBL_filterTract_both(INFO,TRACTS,ROI)

n_count    = INFO.n_count;
TRACTSshort=cell(n_count,1);

for t=1:n_count
    
    TRACTSshort{t}(1,1:3)=TRACTS{t}(1,1:3);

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
        continue;
    else

        if any(X1(1,:)==0) && any(X1(end,:)==0)
            
            TRACTSOUT{t}=TRACTS{i};
            t=t+1;

        else
            continue;

        end
    end
    
end

TRACTSOUT=TRACTSOUT(1:t-1);
INFOOUT.n_count=t-1;

end
