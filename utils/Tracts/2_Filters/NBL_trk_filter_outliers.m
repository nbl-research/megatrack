function [INFOOUT, TRACTSOUT,strlistout]=NBL_trk_filter_outliers(INFO,TRACTS,threshold,strlist)

n_count    = INFO.n_count;
INFOOUT=INFO;

if isempty(INFO.n_count <=30)
    TRACTSOUT=TRACTS;
    strlistout=zeros(0,4);
    return;
end

if isempty(strlist)
    strlist=zeros(n_count,4);
    strlist(:,2)=1:n_count;
    disp(['Assuming no previous filter applied']);
end

maxDist=threshold;
maxLen=3;
numNodes=100;
M=[];
count=0;
maxIter=10;

FGTRACTS=cell(INFO.n_count,1);

for i=1:INFO.n_count
    FGTRACTS{i}=(TRACTS{i}(:,1:3))';
end

% [FGTRACTSOUT, strlist_keep] = AFQ_removeFiberOutliers_NBL(FGTRACTS,maxDist,maxLen,numNodes,M,count,maxIter);

fb.fibers=FGTRACTS;
fb.name='Megatrack';
[fb_out, strlist_keep] = AFQ_removeFiberOutliers(fb,maxDist,maxLen,numNodes,M,count,maxIter);
FGTRACTSOUT=fb_out.fibers;

if isempty(fb_out.fibers)
    TRACTSOUT=cell(0);
    INFOOUT.n_count=0;
    strlistout=zeros(0,4);
    return;
end
    
INFOOUT.n_count=length(FGTRACTSOUT);
strlistout=strlist(strlist_keep,:);

TRACTS=TRACTS(strlist_keep,:);
TRACTSOUT=cell(INFOOUT.n_count,1);
num_colums=size(TRACTS{1},2);
for i=1:INFOOUT.n_count
    TRACTSOUT{i}(:,4:num_colums)=TRACTS{i}(:,4:num_colums);
    TRACTSOUT{i}(:,1:3)=(FGTRACTSOUT{i}(1:3,:))';
end



end

