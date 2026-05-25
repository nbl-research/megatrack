function [INFOOUT, TRACTSOUT,strlistout]=NBL_filterTract_each_end_2_rois(INFO,TRACTS,ROI1,ROI2,strlist)

n_count    = INFO.n_count;
TRACTSshort=cell(n_count,1);

if INFO.n_count==0
    disp(['Found zero streamline count in filtered trk']);
    return;
end

if ~exist('strlist','var') || isempty(strlist)         %if there is a prelist it means it has been filtered already
    strlist=zeros(n_count,4);
    strlist(:,2)=1:n_count; %no previus filter applied before
    disp(['Assuming no previous filter applied']);
end
strlistout=zeros(size(strlist));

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
    X1=max(1,fix(TRACTSshort{i}(:,1:3))); %first and last point of each fibre
    
    
    if (ROI1(X1(1,1),X1(1,2),X1(1,3))>0)
        %         X1(2,:)=0;
        if (ROI2(X1(2,1),X1(2,2),X1(2,3))>0)
            TRACTSOUT{t}=TRACTS{i};
            strlistout(t,:)=strlist(i,:);
            t=t+1;
        end
    elseif (ROI1(X1(2,1),X1(2,2),X1(2,3))>0)
        %         X1(2,:)=0;
        if (ROI2(X1(1,1),X1(1,2),X1(1,3))>0)
            TRACTSOUT{t}=TRACTS{i};
            strlistout(t,:)=strlist(i,:);
            t=t+1;
        end
    end
    
    
    
end

TRACTSOUT=TRACTSOUT(1:t-1);
strlistout=strlistout(1:t-1,:);
INFOOUT.n_count=t-1;

end
