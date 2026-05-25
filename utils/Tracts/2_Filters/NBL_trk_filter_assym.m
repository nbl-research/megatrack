function [INFOOUT, TRACTSOUT,strlistout]=NBL_trk_filter_assym(INFO,TRACTS,SYMPLANE,threshold,strlist)

n_count    = INFO.n_count;
INFOOUT=INFO;

if isempty(strlist)         %if there is  a prelist it means it has been filtered already
    strlist=zeros(n_count,4);
    strlist(:,2)=1:n_count; %no previus filter applied before
    
    disp(['Assuming no previous filter applied']);
end

ccc=zeros(length(strlist),1);
%li=zeros(length(strlist),1); % To display the dist of later idx as histogram

for i=1:length(TRACTS)
    diffTRACTS{i}=diff(TRACTS{i});
end

if sum(SYMPLANE(1:3)==0)==3
    CENTER=(INFO.dim/2)';
else
    CENTER=SYMPLANE(1:3);
end

NORMAL=SYMPLANE(4:6);

count=1;
for i=1:length(TRACTS)
    XX=TRACTS{i}(:,1:3);
    fix_XX=fix(XX);
    vXX=unique(fix_XX,'rows');
    CC=repmat(CENTER,length(vXX),1);
    NN=repmat(NORMAL,length(vXX),1);
    vYY=vXX+2*dot(CC-vXX,NN,2)*NORMAL;
    
    
    DX=sum(dot(CC-vXX,NN,2)>0);
    DY=sum(dot(CC-vYY,NN,2)>0);
    later_idx=(DX-DY)/length(vXX);
    if abs(later_idx) < threshold
        ccc(count)=i;
        count=count+1;
        % li(count)=later_idx; % To display the dist of later idx as histogram
    end
    
end

ccc(ccc==0)=[];

TRACTSOUT=TRACTS(ccc);
strlistout=strlist(ccc,:); %keeping only the str with the rigth ID
INFOOUT.n_count=length(TRACTSOUT);

% Display the histogram of the assymetric index of streamlines
% li_out=li;
% li_out(ccc==0)=[];
% save('../assym.mat','li','li_out');
% hist(li)
% hist(li_out)

end

