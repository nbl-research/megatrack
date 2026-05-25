function N = mag(T,n)
% MAGNATUDE OF A VECTOR (Nx3)
%  M = mag(U)
% Norm calculation
N = sqrt(sum(abs(T).^2,2));

% Avoiding imploding the unverse = divide by zero
d = find(N==0); 
N(d) = eps*ones(size(d));

% Everything that is one column is passed to n (vector's dimension) columns
% so that you can divide each element of the matrix for its norm
N = N(:,ones(n,1));
end