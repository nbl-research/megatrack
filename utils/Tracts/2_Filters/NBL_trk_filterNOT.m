function [INFOOUT, TRACTSOUT2, strlistout]=NBL_trk_filterNOT(INFO,TRACTS,ROI,strlist)
%function [INFOOUT, TRACTSOUT2, strlistout]=NBL_trk_filterNOT(INFO,TRACTS,ROI,strlist)


n_count    = INFO.n_count
INFOOUT=INFO;
TRACTSOUT2=cell(n_count,1);

if INFO.n_count==0
    disp(['Found zero streamline count in filtered trk']);
    return;
end


if isempty(strlist)         %if there is a prelist it means it has been filtered already
    strlist=zeros(n_count,4);
    strlist(:,2)=1:n_count; %no previus filter applied before
    disp(['Assuming no previous filter applied']);
end

strlistout=zeros(size(strlist));

u=1;
%going through each streamline

for i=1:n_count  %also this for can be removed...
    X=[];
    if ~isempty(TRACTS{i})
        
        X=fix(TRACTS{i}(:,1:3));
        %removing criticla points
        X(find(((X(:,1)<=0) | (X(:,1)>INFO.dim(1)))|((X(:,2)<=0) | (X(:,2)>INFO.dim(2))) | ((X(:,3)<=0) | (X(:,3)>INFO.dim(3)))),:)=1;
        if ~isempty(X(X(:,3)<=0,:))
            X(X(:,3)<=0,:)=1; % (in bad points do nothing) Again???? is not the same thing done in line before?
        end
        
        tmpcc=zeros(length(X),1);
        for iii=1:length(X)
            tmpcc(iii)=ROI(X(iii,1),X(iii,2),X(iii,3));
        end
        chknot=sum(tmpcc);
        
        if chknot==0  %if we are not touching the roi sum is zero
            TRACTSOUT2{u}=TRACTS{i};
            strlistout(u,:)=strlist(i,:);
            u=u+1;
        end
    end
end    
TRACTSOUT2=TRACTSOUT2(1:u-1);
strlistout=strlistout(1:u-1,:);
INFOOUT.n_count=u-1;

end
