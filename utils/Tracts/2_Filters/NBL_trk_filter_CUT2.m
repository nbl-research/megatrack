function [INFOOUT, TRACTSOUT,strlistout]=NBL_trk_filter_CUT2(INFO,TRACTS,ROIs,strlist)
% In this version of NBL_filterTract_cut the streamlines are kept between
% the end of the first ROI and the beginning of the second ROI

n_count    = INFO.n_count
INFOOUT=INFO;
TRACTSOUT=cell(n_count,1);

if INFO.n_count==0
    disp(['Found zero streamline count in filtered trk']);
    return;
end


if isempty(strlist)         %if there is  a prelist it means it has been filtered already
    strlist=zeros(n_count,4)
    strlist(:,2)=1:n_count; %no previus filter applied before
    
    disp(['Assuming no previous filter applied']);
end

strlistout=zeros(size(strlist));
t=1;

for i=1:n_count
    
    X1=[];
    X1=fix(TRACTS{i}(:,1:3));
    ll=size(X1);

    %dealing with problematic points...
    X1(find(((X1(:,1)<=0) | (X1(:,1)>INFO.dim(1)))|((X1(:,2)<=0) | (X1(:,2)>INFO.dim(2))) | ((X1(:,3)<=0) | (X1(:,3)>INFO.dim(3)))),:)=1;


    %identifying the points inside both ROIs
    for j=1:ll(1)
        if (ROIs{1}(X1(j,1),X1(j,2),X1(j,3))>0)
            X1(j,:)=0.1;
        elseif (ROIs{2}(X1(j,1),X1(j,2),X1(j,3))>0)
            X1(j,:)=0;
        end
    end
    
    % sum columnss
    temp = sum(X1,2);
    
    %find row index of data with 0's on all columns
    Indx1 = find(temp == 0);
    
    %find row index of data with 0.1's on all columns (need to remove 1 because of problematic points)
    Indx2 = find(temp>0 & temp<1);
    

    
    if (isempty(Indx1)) || (isempty(Indx2))
        continue;
    else

        %This cut is not correcting for LOOPS!

        if Indx1(end) < Indx2(1)
            rows = Indx1(end):Indx2(1); % Between the two
                      
            TRACTSOUT{t}=cell2mat({TRACTS{i}(rows,:)});
            strlistout(t,:)=[strlist(i,1) strlist(i,2) Indx1(1) Indx2(end)]; 
            t=t+1;
            
        elseif Indx1(1) > Indx2(end)
            rows = Indx2(end):Indx1(1);% Between the two
        
            TRACTSOUT{t}=cell2mat({TRACTS{i}(rows,:)});
            strlistout(t,:)=[strlist(i,1) strlist(i,2) Indx2(1) Indx1(end)]; 
            t=t+1;
        end
    end
    
end

TRACTSOUT=TRACTSOUT(1:t-1);
strlistout=strlistout(1:t-1,:);
INFOOUT.n_count=t-1;

end
