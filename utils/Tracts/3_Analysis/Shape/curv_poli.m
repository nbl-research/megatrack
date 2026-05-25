function [] = curv_poli(x,y,z)

     plot3(x,y,z,'k'); grid on;
    
     % in order to parameterize the 3D curve,
     % there are three 2-D parameterizations taking
     % each point of the curve in each direction
     % and fitting a polynomial to it.
     
    t=1:1:length(fib);
    
     % Polynomial coefficients from 2-D fits
     
    Px=polyfit(t,x,20);
    Py=polyfit(t,y,20);
    Pz=polyfit(t,z,20);
    
    % In order to get the curve, we must apply
    % polyval with the coefficients we have, on
    % the length t of the streamline
    
    Pxx=polyval(Px,t);
    Pyy=polyval(Py,t);
    Pzz=polyval(Pz,t);
    
    
    % TRACTS_coefficients stores the coefficients 
    % of polynomial fits
    
    TRACTS_coefficients{i}(1:length(Px),1)=Px(1:length(Px));
    TRACTS_coefficients{i}(1:length(Py),2)=Py(1:length(Py));
    TRACTS_coefficients{i}(1:length(Pz),3)=Pz(1:length(Pz));
    
    % Derive the first polynomials to obtain the
    % coefficients for "velocity" - tangent vector
    
    PxD=polyder(Px);
    PyD=polyder(Py);
    PzD=polyder(Pz);
    
      
    % In order to get the curve of the unit tangent vector
    % we must calculate the norm of velocity so that we can
    % have T= r'(t) // ||r'(t)|| where r'(t) = v(t)
    
    asdsads
    
    % In order to get the curve, we must apply
    % polyval with the coefficients we have, on
    % the length t of the streamline  
    
    PxxD=polyval(PxD,t);
    PyyD=polyval(PyD,t);
    PzzD=polyval(PzD,t);
         
    clear x; 
    clear y;
    clear z;

          
    %     Param_TRACTS{t}(1:233,1)=Pxx(1:233);
    %     Param_TRACTS{t}(1:233,2)=Pyy(1:233);
    %     Param_TRACTS{t}(1:233,3)=Pzz(1:233);
    %      res(i)=sum([sum(abs(x - Pxx)),sum(abs(y - Pyy)),sum(abs(z - Pzz))]);
    
    % To be able to obtain an estimative of curvature
    % one need to parameterize everything according 
    % to the arc length (s)
    
    spdjosjao
    
    
    % After this we can compute the value of curvature (k)
    % given by k(s) = dT / ds
    
    apdpa
    
%     hold on; quiver3(u(2:end-1),v(2:end-1),w(2:end-1),x,y,z,'r'); grid on;
%     
%     plot(sqrt(x.^2+y.^2+z.^2))

% plot values of the curvature for each streamline

%  plot3(x,y,z,'k',Pxx,Pyy,Pzz,'r'); grid on;
%
%  res4=[sum(abs(x - Pxx4)); sum(abs(y - Pyy4)); sum(abs(z - Pzz4))]

end