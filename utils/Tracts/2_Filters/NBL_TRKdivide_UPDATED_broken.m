function []= NBL_TRKdivide_UPDATED(trk, folderdestination)
% NBL_TRKdivide(bigtrk, folderdestination)

% and a split script to divide the trk to each individual subject.
if ~exist('folderdestination')
    path=pwd;
else
    path=folderdestination;
end
[Info, Tracks] = NBL_readtrk(trk);
% [Info, Tracks] = Readtrk(trk);
[Tracks_fx]=NBL_trk_FOV2MTX(Info, Tracks);
[nrows, ~] = cellfun(@size, Tracks_fx);

double_tmp_tracks=cell2mat(Tracks_fx);
% As we have ID of the subject followed by ID of the streamline, we need to
% divide by how many streamlines we allow tracks to have and do unique only
% on the subjects ID
number_ids=length(unique(floor(double_tmp_tracks(:,end)/10000000)));

for i=1:number_ids
    %for each of the cells (streamline) check which ones match the ID
    indxs= cell2mat(cellfun(@(x) unique(floor(double(x(:,end))/10000000)), Tracks_fx,'UniformOutput', false))==i;
    keep_double_tmp_tracks=double_tmp_tracks(floor(double_tmp_tracks(:,end)/10000000)==i,:);
    keep_double_tmp_tracks(:,end)=[];
    track=mat2cell(keep_double_tmp_tracks,nrows(indxs));
    
    Info.n_scalar=size(double_tmp_tracks,2)-3;
    Info.n_count=length(nrows(indxs));
    
    NBL_writetrk(Info,track,fullfile(path,['track',num2str(i),'.trk']));
    
end


end
