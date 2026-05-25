function [vect]=difcurv(x)

for i=1:length(x)-4
    
    r_1=x(i+1)-x(i);
    r_2=x(i+2)-x(i+1);
    
    r_3=x(i+3)-x(i+2);
    r_4=x(i+4)-x(i+3);  
    
    
    vect(i)=((r_2 - r_1) - (r_4 - r_3));    
end

end