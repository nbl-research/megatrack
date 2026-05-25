function ps = NBL_dpsimplify(p,tol)

% ps = NBL_dpsimplify(p,tol)
% 
% Simplifies a 3D line using the Ramer-Douglas-Peucker recursive algorithm.
% This is a simplified version of the original function dpsimplify.m by
% Wolfgang Schwanghart, 13. July, 2010 (w.schwanghart[at]unibas.ch).
% Unlike the original function which uses NaN values to split the input
% array into several lines, this function will NOT process any input if it
% contains NaN elements. Instead, it will simply return the input array as
% an output.
% 
% 
% p ..... [Mx3] coordinates of the line points.
% tol ... Tolerance value. Larger values lead to more simple lines (less 
%         like the input line).
% 


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if any(any(isnan(p))) || size(p,1) < 3
   ps = p;
   return
end

ixe     = size(p,1);
ixs     = 1;

% logical vector for the vertices to be retained
I   = true(ixe,1);

% call recursive function
p   = NBL_simplifyrec(p,tol,ixs,ixe);
ps  = p(I,:);


% -------------------------------------------------------------------------

function p  = NBL_simplifyrec(p,tol,ixs,ixe)


% calculate shortest distance of all points to the line from ixs to ixe
% subtract starting point from other locations

pt = p(ixs+1:ixe,:) - p(ixs,:);

% end point to first point vector
a = pt(end,:)';

beta = (a' * pt')./(a'*a);
b = pt - (beta .* a)';
d = sqrt(sum(b.^2,2));

% identify maximum distance and get the linear index of its location
[dmax,ixc] = max(d);
ixc  = ixs + ixc;

% if the maximum distance is smaller than the tolerance remove vertices
% between ixs and ixe
if dmax <= tol
    if ixs ~= ixe-1
        I(ixs+1:ixe-1) = false;
    end
    % if not, call simplifyrec for the segments between ixs and ixc (ixc
    % and ixe)
else
    p   = NBL_simplifyrec(p,tol,ixs,ixc);
    p   = NBL_simplifyrec(p,tol,ixc,ixe);
end

end
end
