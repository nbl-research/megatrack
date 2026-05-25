% function freesurfer_regions(list,rois1,rois2,rois3,rois4,rois5)
function freesurfer_regions(list)
thr=50;
%% Get labels from big rois
%
root='/home/k1193710/Documents/Data/SD/';
% roiss='/home/k1193710/Documents/Programmes/SAT/Preparing_Data/teste.txt';
% fid=fopen(roiss);
% lop=textscan(fid,'%s %s','Delimiter');
% fclose(fid);
% 
% inter{1}(:,1)=lop{1}(:,1);
% inter{1}(:,2)=lop{2}(:,1);
% 
% regions=inter{1,1};


for i=1:length(list)
    i
    % Getting the big map
    %     mkdir(fullfile(root,num2str(list{i}),'freesurfer_parcel2'));
    %
    %     display(['Subject ',num2str(i),' out of ',num2str(length(list)),'....']);
    %
    %     %     %Brain extractions
    %     command1 =(['bet ',fullfile(root,num2str(list{i}),'T1w_acpc_dc_restore_1.25.nii.gz'),' ',...
    %         fullfile(root,num2str(list{i}),'freesurfer_parcel2',[num2str(list{i}),'_brain_T1w_acpc_dc_restore_1.25.nii.gz']),' -R']);
    %     system(command1);
    %
            copyfile(fullfile(root,num2str(list{i}),'freesurfer_parcel2',[num2str(list{i}),'_brain_T1w_acpc_dc_restore_1.25.nii.gz']),...
                fullfile(root(1:end-8),'Track_analysis',num2str(list{i}),[num2str(list{i}),'_brain_T1w_acpc_dc_restore_1.25.nii.gz']))
    
    %     command2=(['bet ',fullfile(root,num2str(list{i}),'T1w_acpc_dc_restore.nii.gz'),' ',...
    %         fullfile(root,num2str(list{i}),'freesurfer_parcel2',[num2str(list{i}),'_brain_T1w_acpc_dc_restore.nii.gz']),' -R']);
    %     system(command2);
    %
    %     %Flirt
    %     command3 =(['flirt -in ',fullfile(root,num2str(list{i}),'freesurfer_parcel2',[num2str(list{i}),'_brain_T1w_acpc_dc_restore.nii.gz']),...
    %         ' -ref ',fullfile(root,num2str(list{i}),'freesurfer_parcel2',[num2str(list{i}),'_brain_T1w_acpc_dc_restore_1.25.nii.gz']),...
    %         ' -omat ',fullfile(root,num2str(list{i}),'freesurfer_parcel2','up_to_desired.mat')]);
    %     system(command3);
    %
    %     %Saving maps in matlab
    %     abc=Load_maps(fullfile(root,num2str(list{i}),'aparc+aseg.nii.gz'));
    %     def=make_nii(abc.img,abc.vox,[0 0 0],4);
    %     save_nii(def,fullfile(root,num2str(list{i}),'freesurfer_parcel2','matlab_aparc+aseg.nii'));
    %
    %     %Applying transformations
    %     command4 = (['applywarp --ref=',fullfile(root,num2str(list{i}),'freesurfer_parcel2',...
    %         [num2str(list{i}),'_brain_T1w_acpc_dc_restore_1.25.nii.gz']),'  --in=',...
    %         fullfile(root,num2str(list{i}),'freesurfer_parcel2','matlab_aparc+aseg.nii'),' --out=',...
    %         fullfile(root,num2str(list{i}),'freesurfer_parcel2','desired_matlab_aparc+aseg.nii'),...
    %         ' --premat=',fullfile(root,num2str(list{i}),'freesurfer_parcel2','up_to_desired.mat'),...
    %         ' --interp=nn']);
    %     system(command4);
    
    %% Getting the individual regions
    
    %     mkdir(fullfile(root(1:end-8),'Track_analysis',num2str(list{i}),['ROIs_freesurfer_',num2str(list{i})]));
    %     %         mkdir(fullfile(root(1:end-8),'Track_analysis',num2str(list{i}),['ROIs_freesurfer_whitematterized_',num2str(list{i})]));
    %
    %     copyfile(fullfile(root,num2str(list{i}),'freesurfer_parcel2','desired_matlab_aparc+aseg.nii.gz'),...
    %         fullfile(root(1:end-8),'Track_analysis',num2str(list{i}),['ROIs_freesurfer_',num2str(list{i})],[num2str(list{i}),'_aparc+aseg.nii.gz']))
    %
    %     %         copyfile(fullfile(root,num2str(list{i}),'freesurfer_parcel2','desired_matlab_aparc+aseg.nii.gz'),...
    %     %             fullfile(root(1:end-15),'Track_analysis',num2str(list{i}),['ROIs_freesurfer_whitematterized_',num2str(list{i})],...
    %     %             [num2str(list{i}),'_aparc+aseg.nii.gz']))
    %
    %     %Load the big map
    %     mp=Load_maps(fullfile(root,num2str(list{i}),'freesurfer_parcel2','desired_matlab_aparc+aseg.nii.gz'));
    %     map=mp.img;
    
    %         %White matter labels to get more from the rois
    %         lwm=map==2;
    %         rwm=map==41;
    
    %     %Combined regions - anterior cingulate and posterior cingulate
    %     Left_Anterior_cingulate=zeros(size(map));
    %     Left_Posterior_cingulate=zeros(size(map));
    %     Right_Anterior_cingulate=zeros(size(map));
    %     Right_Posterior_cingulate=zeros(size(map));
    
    %Get individual regions
    %     for j=1:size(regions,1)
    %
    %         label=str2num(regions{j,1});
    %         roi=map==label;
    %
    %         mk=make_nii(double(roi),mp.vox,[0 0 0],4);
    %         save_nii(mk,fullfile(root(1:end-8),'Track_analysis',num2str(list{i}),['ROIs_freesurfer_',num2str(list{i})],[num2str(list{i}),'_',regions{j,2},'.nii']));
    %
    %         %             if i<11
    %         %                 roi2=roi + roi.*lwm;
    %         %
    %         %                 mk2=make_nii(double(roi2),mp.vox,[0 0 0],4);
    %         %                 save_nii(mk2,fullfile(root(1:end-8),'Track_analysis',num2str(list{i}),['ROIs_freesurfer_whitematterized_',num2str(list{i}),'.nii'],...
    %         %                     [num2str(list{i}),'_',regions{j,2}]));
    %         %
    %         %             elseif i>10 && i<21
    %         %                 roi2=roi + roi.*rwm;
    %         %
    %         %                 mk2=make_nii(double(roi2),mp.vox,[0 0 0],4);
    %         %                 save_nii(mk2,fullfile(root(1:end-8),'Track_analysis',num2str(list{i}),['ROIs_freesurfer_whitematterized_',num2str(list{i}),'.nii'],...
    %         %                     [num2str(list{i}),'_',regions{j,2}]));
    %         %
    %         %             end
    %
    %     end
    %
    
    % Concatenating some rois
%     
%     cd (fullfile(root(1:end-8),'Track_analysis',num2str(list{i}),['ROIs_freesurfer_',num2str(list{i})]));
%     
%     Concatenate_roi(num2str(list{i}),rois1,thr,[num2str(list{i}),'_Left_Cingulate_ant']);
%     Concatenate_roi(num2str(list{i}),rois2,thr,[num2str(list{i}),'_Right_Cingulate_ant']);
%     Concatenate_roi(num2str(list{i}),rois3,thr,[num2str(list{i}),'_Left_Cingulate_pos']);
%     Concatenate_roi(num2str(list{i}),rois4,thr,[num2str(list{i}),'_Right_Cingulate_pos']);
%     Concatenate_roi(num2str(list{i}),rois5,thr,[num2str(list{i}),'_Corpus_Callosum']);
    
    
end
end