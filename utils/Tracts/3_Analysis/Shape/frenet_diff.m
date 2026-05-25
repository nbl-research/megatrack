function [curv] = frenet_diff(x,y,z)
% FRENET - Frenet-Serret Space Curve Invarients
%   adapted by Luis Lacerda, June 2012

% See also: GRADIENT

if nargin == 2,
    z = zeros(size(x));
end

% CONVERT TO COLUMN VECTOR
x = x(:);
y = y(:);
z = z(:);

[xii]=difcurv(x);
[yii]=difcurv(y);
[zii]=difcurv(z);

T=[xii yii zii];

curv=mag(T,1);

end

