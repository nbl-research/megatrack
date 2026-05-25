function [sphereInfo] = NBL_read_sphere_info(sphereTxt)

% [sphereInfo] = NBL_read_sphere_info(sphereTxt)
% 
% Returns a 4x1 vector containing the sphere info described in sphereTxt.
% The input text file must contain only 4 numbers that describe the
% coordinates of the sphere centre and its radius. The order in which the
% numbers appear must be: x, y, z, r.


% Ahmad Beyh | NatBrainLab
% Version date: 2019-01-14

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

sphereFid  = fopen(sphereTxt, 'r');
sphereCell = textscan(sphereFid, '%f'); 
fclose(sphereFid);
sphereInfo = sphereCell{1};

