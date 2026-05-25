function [TRKstruct] = tract_curve(root,list)

% Curvature analysis for all subjects (first level), every trk file
% (second level) and streamline (third level)
%
% See also: SAT

work_path=[root,'/Track_analysis'];
cd(work_path);

TRKstruct=[];

for i=1:length(list)
    
    cd([list{i},'/Dissection_Results']);
    
    opt=dir('*optic_radiation*');
    
    for j=1:length(opt)
         cd(opt(j).name);
         mp=dir('*optic*.trk');
         
        [INFO,TRACTS]=NBL_readtrk_teste(mp.name);
        TRACTS_curvature={};
        
        for k=1:INFO.n_count
            
            x=diff(diff(TRACTS{k}(:,1)));
            y=diff(diff(TRACTS{k}(:,2)));
            z=diff(diff(TRACTS{k}(:,3)));
            
            TRACTS_curvature{k,1}(:,1)=x;
            TRACTS_curvature{k,1}(:,2)=y;
            TRACTS_curvature{k,1}(:,3)=z;
            
            
        end
        TRKstruct.(sprintf('%s',list{i})).(sprintf('%s',mp.name(1:end-4))).tract=TRACTS;
        TRKstruct.(sprintf('%s',list{i})).(sprintf('%s',mp.name(1:end-4))).inf=INFO;
        TRKstruct.(sprintf('%s',list{i})).(sprintf('%s',mp.name(1:end-4))).curv=TRACTS_curvature;
                
        cd([work_path,'/',list{i},'/Dissection_Results'])
    end
    cd(work_path);
end
%% visual inspection
   close all; 
   for i=1:INFO.n_count     
plot3(TRACTS{i}(:,1),TRACTS{i}(:,2),TRACTS{i}(:,3));grid on;
       %    plot3(TRK.BRC001.BRC001_optic_radiation_L.tract{lev}(:,1),TRK.BRC001.BRC001_optic_radiation_L.tract{lev}(:,2),TRK.BRC001.BRC001_optic_radiation_L.tract{lev}(:,3),'k');grid on;
   hold on; %quiver3(TRK.BRC001.BRC001_optic_radiation_L.tract{lev}(2:end-1,1),TRK.BRC001.BRC001_optic_radiation_L.tract{lev}(2:end-1,2),TRK.BRC001.BRC001_optic_radiation_L.tract{lev}(2:end-1,3),TRK.BRC001.BRC001_optic_radiation_L.curv{lev}(:,1),TRK.BRC001.BRC001_optic_radiation_L.curv{lev}(:,2),TRK.BRC001.BRC001_optic_radiation_L.curv{lev}(:,3),'r'); grid on;
% %    hold off;
%    figure;
%    plot(sqrt((TRK.BRC001.BRC001_optic_radiation_L.curv{lev}(:,1)).^2+(TRK.BRC001.BRC001_optic_radiation_L.curv{lev}(:,2)).^2+(TRK.BRC001.BRC001_optic_radiation_L.curv{lev}(:,3)).^2))
   end
% %% trying to get an abstract
%      work=TRK.BRC003;
%      
%      fib=work.BRC003_optic_radiation_L_cut.inf.n_count;
%      
%      
%      % 3d plot with all streamlines (analagous to trackvis)
%      for l=1:fib
%        plot3(work.BRC003_optic_radiation_L_cut.tract{l}(:,1),work.BRC003_optic_radiation_L_cut.tract{l}(:,2),work.BRC003_optic_radiation_L_cut.tract{l}(:,3));grid on;
%        hold on;
%      end
%      
%      % visualization of one streamline and curvature values
%      l=194;   
%      hold on; quiver3(work.BRC003_optic_radiation_L_cut.tract{l}(2:end-1,1),work.BRC003_optic_radiation_L_cut.tract{l}(2:end-1,2),work.BRC003_optic_radiation_L_cut.tract{l}(2:end-1,3),work.BRC003_optic_radiation_L_cut.curv{l}(:,1),work.BRC003_optic_radiation_L_cut.curv{l}(:,2),work.BRC003_optic_radiation_L_cut.curv{l}(:,3),'r'); grid on;
% 
%      % visualization of magnitude of curvature for one streamline
%      plot(sqrt(((work.BRC003_optic_radiation_L_cut.curv{l}(:,1)).^2)+((work.BRC003_optic_radiation_L_cut.curv{l}(:,2)).^2)+((work.BRC003_optic_radiation_L_cut.curv{l}(:,3)).^2)));
%      figure; plot(sqrt(((work.BRC003_optic_radiation_L_manual.curv{l}(:,1)).^2)+((work.BRC003_optic_radiation_L_manual.curv{l}(:,2)).^2)+((work.BRC003_optic_radiation_L_manual.curv{l}(:,3)).^2)));
%      
%      % visualization of magnitude of curvature for all streamlines
%      
% %      plot(t,norm_curv{) 
%      
%      % generating average shape profile for one bundle
%      norm_curv={};
%      ll={};
%      
%      for m=1:fib
%          norm_curv{1,m}(:,1)=sqrt(((work.BRC003_optic_radiation_L_cut.curv{m}(:,1)).^2)+((work.BRC003_optic_radiation_L_cut.curv{m}(:,2)).^2)+((work.BRC003_optic_radiation_L_cut.curv{m}(:,3)).^2));
%          
%          normi_curvi(m)=((sum(norm_curv{1,m}(:,1)))/(length(norm_curv{1,m}(:,1))));
%          
% %          ll{1,m}(:,1)=1:1:length(norm_curv{1,m}(:,1));
%         
%      end
%      
%      
%      
%% neverending story



end