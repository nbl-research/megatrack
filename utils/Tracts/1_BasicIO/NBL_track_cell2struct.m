function [tracksNBLstruct] = NBL_track_cell2struct (tracksNBL)
% Reads a cell array of tracks as read by NBL_read_trk and converts it to
% a struct array to be used in along_tract_statistics_toolbox functions

[points,ncolumns]=cellfun(@size, tracksNBL);
[matrices]=cellfun(@(x) x(:,1:3), tracksNBL,'UniformOutput',false);

pointsC=mat2cell(points,ones(734,1));

pointsCStruct = cell2struct(pointsC,'nPoints',2)';
matricesStruct = cell2struct(matrices,'matrix',2)';


fn1 = fieldnames(pointsCStruct);
fn2 = fieldnames(matricesStruct);
fn = [fn1; fn2];

c1 = struct2cell(pointsCStruct);
c2 = struct2cell(matricesStruct);
c = [c1;c2];

tracksNBLstruct = cell2struct(c,fn,1);

end