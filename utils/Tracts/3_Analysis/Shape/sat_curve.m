function sat_curve (track)
% function to test shape analysis on streamlines, so that it can be
% implemented in main SAT for the automatic parcellation of tractography
% data.
%
% See also: SAT

% possible beginning to alternate between subjects and trk files
% work_path=[root,'/Track_analysis'];
% cd(work_path);

% TRKstruct=[];
% 
% for i=1:length(list)
%     
%     cd([list{i},'/Dissection_Results']);
% .
% .
% .
% end
%% First Step - Load Track
% 
% [INFO, TRACTS]=NBL_readtrk_teste(track);

%% Second step - Calculate variation of position for all streamlines (untill n_count) 

for k=1:INFO.n_count
            
            x=TRACTS{k}(:,1);
            y=TRACTS{k}(:,2);
            z=TRACTS{k}(:,3);
end

% funcao CURV_POLI - calculates derivatives of polinomial functions
% [] = curv_poli(x,y,z)

% funcao FRENET - Frenet-Serret Space Curve Invarients
% [T,N,B,k,t] = frenet(x,y,z);

% funcao FRENET_DIFF - Frenet-Serret Space Curve Invarients
% [curv] = frenet_diff(x,y,z)

% funcao FRENET_LL - Frenet-Serret Space Curve Invarients
% [BCH_metrix] = frenet_ll(x,y,z)

%   end
%% Third step - Store shape indexes into cell structures


%% Optional step - Visualization

% funcao TRACT_CURVE to visualize results
% [TRKstruct] = tract_curve(root,list)

% funcao TEST_QUIVER to visualize results
% [] = test_quiver
% 
% %% Fourth step - Write track
% NBL_writetrk_teste(INFO,TRACTS,outputTRK);
% 

end


