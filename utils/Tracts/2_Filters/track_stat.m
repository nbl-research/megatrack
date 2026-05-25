function [volume_laterality]=track_stat(subjects,maps)
% function [track_measures]=track_stat(subjs,maps,measure)

% get volume of tracks and their lateralization index

root='/home/k1193710/Documents/Track_analysis/';

fid=fopen(subjects);
subjs=textscan(fid,'%s','Delimiter');
fclose(fid);
subjs=subjs{1,1};

fid2=fopen(maps);
map=textscan(fid2,'%s','Delimiter');
fclose(fid2);
map=map{1,1};


% case measure=1
volume_laterality=zeros(length(map),length(subjs));

for i=1:length(subjs)
    
    for j=1:length(map)
        
        img_left = Load_maps(fullfile(root,subjs{i},'SMAs_vs_brain_freesurfer_new2',...
            ['Left_SMA_Left_',map{j}],[subjs{i},'_Left_SMA_Left_',map{j},'.nii']));
        
        img_right = Load_maps(fullfile(root,subjs{i},'SMAs_vs_brain_freesurfer_new2',...
            ['Right_SMA_Right_',map{j}],[subjs{i},'_Right_SMA_Right_',map{j},'.nii']));
        
        volume_left=length(find(img_left.img>0));
     
                      
        volume_right=length(find(img_right.img>0));
     

        volume_laterality(j,i) = (volume_left - volume_right) / ((volume_left + volume_right)/2);

    end

end

% visualization plot(volume_laterality,'k.'), axis ([ 0 7
% (min(volume_laterality(:)) - 1) (max(volume_laterality(:)) + 1) ])
% hold on,plot(1,volume_laterality(1,:),'c.'), axis ([ 0 7
% (min(volume_laterality(:)) - 1) (max(volume_laterality(:)) + 1) ])

figure,
hold on,plot(1,volume_laterality(1,:),'b.'), axis ([ 0 6 (min(volume_laterality(:)) - 1) (max(volume_laterality(:)) + 1) ])
hold on,plot(2,volume_laterality(2,:),'g.'), axis ([ 0 6 (min(volume_laterality(:)) - 1) (max(volume_laterality(:)) + 1) ])
hold on,plot(3,volume_laterality(3,:),'r.'), axis ([ 0 6 (min(volume_laterality(:)) - 1) (max(volume_laterality(:)) + 1) ])
hold on,plot(4,volume_laterality(4,:),'m.'), axis ([ 0 6 (min(volume_laterality(:)) - 1) (max(volume_laterality(:)) + 1) ])
% hold on,plot(5,volume_laterality(5,:),'y.'), axis ([ 0 6 (min(volume_laterality(:)) - 1) (max(volume_laterality(:)) + 1) ])
hold on,plot(5,volume_laterality(5,:),'k.'), axis ([ 0 6 (min(volume_laterality(:)) - 1) (max(volume_laterality(:)) + 1) ])
% hold on,plot(5,volume_laterality(5,:),'c.'), axis ([ 0 6 (min(volume_laterality(:)) - 1) (max(volume_laterality(:)) + 1) ])

as=repmat(0,7,1);
hold on, plot(0:6,as,'--k')
hold on,boxplot(volume_laterality')

set(findobj(gca,'Type','text'),'FontSize',12,'FontWeight','bold')

% set(gca,'FontSize',20)

% xlhand = get(gca,'xlabel')
% set(xlhand,'string','X','fontsize',20)




end