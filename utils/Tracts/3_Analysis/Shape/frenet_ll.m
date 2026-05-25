function [BCH_metrix] = frenet_ll(x,y,z)
% FRENET - Frenet-Serret Space Curve Invarients
%   adapted by Luis Lacerda, June 2012

%   [T,N,B,k,t] = frenet(x,y);
%   [T,N,B,k,t] = frenet(x,y,z);
% 
%   Returns the 3 vector and 2 scaler invarients of a space curve defined
%   by vectors x,y and z.  If z is omitted then the curve is only a 2D,
%   but the equations are still valid.
% 
%    _    r'
%    T = ----  (Tangent)
%        |r'|
% 
%    _    T'
%    N = ----  (Normal)
%        |T'|
%    _   _   _
%    B = T x N (Binormal)
% 
%    k = |T'|  (Curvature)
% 
%    t = dot(-B',N) (Torsion)
% 
% % 
%    Example:
%    theta = 2*pi*linspace(0,2,300);
%    x2 = cos(theta);
%    y2 = sin(theta);
%    z2 = theta/(2*pi);
% %    [T,N,B,k,t] = frenet(x,y,z);
% %    figure;
%    plot3(x,y,z,'k'), grid on, hold on
%    quiver3(x,y,z,T(:,1)',T(:,2)',T(:,3)','color','r');
%    hold on;
%    quiver3(x,y,z,N(:,1)',N(:,2)',N(:,3)','color','g');
%    hold on;
%    quiver3(x,y,z,B(:,1)',B(:,2)',B(:,3)','color','b');
%    legend('Curve','Tangent','Normal','Binormal')
%% ___
% figure;
% plot3(x1,y1,z1,'k'), grid on, hold on
% %   quiver3(x1,y1,z1,T1(:,1),T1(:,2),T1(:,3),'color','r');
% %    hold on;
%    quiver3(x1,y1,z1,N2(:,1),N2(:,2),N2(:,3),'color','g');
%    hold on;
%    quiver3(x1,y1,z1,B2(:,1),B2(:,2),B2(:,3),'color','r');
%    legend('Curve','Normal','Binormal')
   
%    
%    quiver3(x,y,z,t(:,1),t(:,2),t(:,3),'color','c')
%    quiver3(x,y,z,k(:,1),k(:,2),k(:,3),'color','k')
% 
% figure;
% subplot(2,1,1); plot(c,k4)
% title('curvature streamline')
% subplot(2,1,2); plot(c,t4)
% title('torsion streamline')

% 
% See also: GRADIENT
% Difference between diff and gradient is that diff will delete one 
% point for each differentiation. Reason for dr_1

if nargin == 2,
    z = zeros(size(x));
end

% CONVERT TO COLUMN VECTOR
x = x(:);
y = y(:);
z = z(:);

% SPEED OF CURVE

dx = diff(x);
dy = diff(y);
dz = diff(z);

dr = [dx dy dz];

ddx = diff(dx);
ddy = diff(dy);
ddz = diff(dz);

ddr = [ddx ddy ddz];


dddx = diff(ddx);
dddy = diff(ddy);
dddz = diff(ddz);

dddr = [dddx dddy dddz];

dr_1 = dr;
dr_1(1,:)=[];


%% Tangent, Normal and Binormal

% Tangent (T) first derivative
% T = dr;
% Unit Tangent --> Tn (using function mag)
Tn = dr./mag(dr,3);

% Tangent's derivative != ddx; use Tn or T
dTx =  diff(Tn(:,1));
dTy =  diff(Tn(:,2));
dTz =  diff(Tn(:,3));

dT = [dTx dTy dTz]; 


% Normal
% N = dT;
% Unit Normal
Nn = dT./mag(dT,3);

% Binormal (if the two vectors have norm 1 the third will have too).
dr_1 = T - 1; 
% -1 is due to diff's function limitation
B = cross(dr_1,Nn);

%% Curvature and Torsion

op=cross(dr_1,ddr);

k = mag(op,1)./((mag(dr_1,1)).^3);

k=abs(k);

op(1,:)=[];

t = vdot(op, dddr) ./ mag(op,1).^2;
t=abs(t);

if ~isempty(find(t>80, 1))
    t(t>80)=500;
end

BCH_metrix.tang=T;
BCH_metrix.norm=N;
BCH_metrix.binorm=B;
BCH_metrix.curv=k;
BCH_metrix.torsion=t;


end

%% Other functions
function M = vdot(A, B)
%row-wise dot-product of A and B
M=zeros(size(A,1),1);
for i=1:size(A,1)
    M(i) = dot(A(i,:), B(i,:));
end
end
