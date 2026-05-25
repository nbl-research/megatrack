 function [] = test_quiver
% Parabola
% t=linspace(-2,2);
% x=t; y=t.^2;
% plot(x,y)
%
% hold on
%
t=-2:1:2;
x=t; y=t.^2;
xT=1./sqrt(1+4*t.^2);
yT=2*t./sqrt(1+4*t.^2);
quiver(x,y,xT,yT,0)
%
% hold on
%
% t=-2:1:2;
% x=t;y=t.^2;
% xTp=-4*t./(1+4*t.^2).^(3/2);
% yTp=2./(1+4*t.^2).^(3/2);
% quiver(x,y,xTp,yTp,0,'r')
%
% Helix
% t=linspace(0,4*pi);
% x=cos(t);y=sin(t);z=t;
% plot3(x,y,z)
% grid on
%
figure
s=linspace(0,4*pi*sqrt(2));
x=cos(s/sqrt(2));y=sin(s/sqrt(2));z=s/sqrt(2);
plot3(x,y,z,'k')
ax=axis;
grid on
%
% hold on
% s=4*pi*sqrt(2)*(0:7)/8;
% x=cos(s/sqrt(2));y=sin(s/sqrt(2));z=s/sqrt(2);
% xT=-1/sqrt(2)*sin(s/sqrt(2));
% yT=1/sqrt(2)*cos(s/sqrt(2));
% zT=1/sqrt(2)*ones(size(s));
% quiver3(x,y,z,xT,yT,zT,0,'b');
% axis(ax)
%
% xTp=-1/2*cos(s/sqrt(2));
% yTp=-1/2*sin(s/sqrt(2));
% zTp=zeros(size(yTp));
% quiver3(x,y,z,xTp,yTp,zTp,0,'r')
%
% for s=1:100
% k(s)=sqrt(xTp(s)^2 + yTp(s)^2 + zTp(s)^2)
% end
%
% figure
% plot(k,s);
 end