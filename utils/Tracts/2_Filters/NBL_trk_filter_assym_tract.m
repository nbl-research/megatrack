function [INFOOUT, TRACTSOUT,avrg_later_idx,strlistout]=NBL_trk_filter_assym_tract(INFO,TRACTS,threshold,strlist)

n_count    = INFO.n_count;
INFOOUT=INFO;

if isempty(strlist)         %if there is  a prelist it means it has been filtered already
    strlist=zeros(n_count,4);
    strlist(:,2)=1:n_count; %no previus filter applied before
    
    disp(['Assuming no previous filter applied']);
end

ccc=zeros(length(strlist),1);
%li=zeros(length(strlist),1); % To display the dist of later idx as histogram
diffTRACTS=cell(length(TRACTS),1);
centerTRACTS=cell(length(TRACTS),1);
SYMPLANE=cell(length(TRACTS),1);
CENTER=cell(length(TRACTS),1);
NORMAL=cell(length(TRACTS),1);
for i=1:length(TRACTS)
    centerTRACTS{i}=TRACTS{i}(ceil(end/3):ceil(2*end/3),1:3);
    diffTRACTS{i}=diff(centerTRACTS{i},1,1);
    SYMPLANE{i}(1:3)=mean(centerTRACTS{i},1); % Baricenter of central section
    SYMPLANE{i}(4:6)=mean(diffTRACTS{i},1);
    SYMPLANE{i}(4:6)=SYMPLANE{i}(4:6)/norm(SYMPLANE{i}(4:6));
    if sum(SYMPLANE{i}(1:3)==0)==3
        CENTER{i}=(INFO.dim/2)';
    else
        CENTER{i}=SYMPLANE{i}(1:3);
    end
    NORMAL{i}=SYMPLANE{i}(4:6);
end

count=1;
avrg_later_idx=0;
for i=1:length(TRACTS)
    XX=TRACTS{i}(:,1:3);
    fix_XX=fix(XX);
    vXX=unique(fix_XX,'rows');
    
    CC=repmat(CENTER{i},length(vXX),1);
    NN=repmat(NORMAL{i},length(vXX),1);
    vYY=vXX+2*dot(CC-vXX,NN,2)*NORMAL{i};
    
    
    DX=sum(dot(CC-vXX,NN,2)>0);
    DY=sum(dot(CC-vYY,NN,2)>0);
    later_idx=(DX-DY)/length(vXX);
    avrg_later_idx=avrg_later_idx+later_idx;
    if abs(later_idx) < threshold
        ccc(count)=i;
        count=count+1;
        % li(count)=later_idx; % To display the dist of later idx as histogram
    end
    
end

avrg_later_idx=avrg_later_idx/length(TRACTS);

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

