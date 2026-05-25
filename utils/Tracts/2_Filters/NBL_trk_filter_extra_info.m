function [ INFO, TRACTS_FILTERED ] = NBL_trk_filter_extra_info(INFO,TRACTS,subj_extra_info)


% Filter subject streamlines
TRACTS_FILTERED=TRACTS(subj_extra_info(:,2));

% Filter cut streamlines 
if sum(subj_extra_info(:,3))~=0 || sum(subj_extra_info(:,4))~=0
    subj_cut_info=subj_extra_info(:,3:4);
    Cutinfo_cell=mat2cell(subj_cut_info,ones(size(TRACTS_FILTERED,1),1));
    TRACTS_FILTERED = cellfun(@(x,y) x(y(1):y(2),:), TRACTS_FILTERED,Cutinfo_cell, 'UniformOutput', false);
end
INFO.n_count=size(TRACTS_FILTERED,1);

end
