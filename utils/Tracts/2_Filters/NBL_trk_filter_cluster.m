function [INFOOUT, TRACTSOUT]=NBL_trk_filter_cluster(INFO,TRACTS,ROI,threshold)

n_count    = INFO.n_count
INFOOUT=INFO;
TRACTSOUT=cell(n_count,1);

if INFO.n_count==0
    disp(['Found zero streamline count in filtered trk']);
    return;
end
t=1;

for i=1:n_count
    
    X2=zeros(length(TRACTS{i}),1);
    X1=fix(TRACTS{i}(:,1:3));

    %dealing with problematic points...
    X1(find(((X1(:,1)<=0) | (X1(:,1)>INFO.dim(1)))|((X1(:,2)<=0) | (X1(:,2)>INFO.dim(2))) | ((X1(:,3)<=0) | (X1(:,3)>INFO.dim(3)))),:)=1;

    %identifying the points inside each ROI
    for j=1:size(X1)
        if (ROI(X1(j,1),X1(j,2),X1(j,3))>0)
            X2(j)=1;
        end
    end
    
    
    points= find(X2==1);
    first=find(points,1,'first');
    if isempty(first)
        continue
    end
    
    last=find(points,1,'last');
    if isempty(last)
        continue
    elseif first==last
        continue
    end

    gap=find(diff(points)>threshold+1,1,'first');
    while ~isempty(gap)
            [points_before_gap, points]=split_points(points,gap);
            if length(points_before_gap) < 2
                gap=find(diff(points)>threshold,1,'first');
                continue;
            end
            rows = points_before_gap(1):points_before_gap(end); % Between the two
            TRACTSOUT{t}=cell2mat({TRACTS{i}(rows,:)});
            t=t+1;
            gap=find(diff(points)>threshold+1,1,'first');
    end
    
    if isempty(points)
        continue;
    end
    
    rows = points(1):points(end); % Between the two
    TRACTSOUT{t}=cell2mat({TRACTS{i}(rows,:)});
    t=t+1;
    
end

TRACTSOUT=TRACTSOUT(1:t-1);
INFOOUT.n_count=t-1;

function [points_before_gap, points_after_gap]=split_points(points,gap)
    if gap == 1
        points_before_gap=[];
        points_after_gap=points(2:end);
    elseif gap == length(points)-1
        points_before_gap=points(1:gap);
        points_after_gap=[];
    else
        points_before_gap=points(1:gap);
        points_after_gap=points(gap+1:end);
        
    end
end


end


