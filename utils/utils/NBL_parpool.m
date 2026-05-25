function NBL_parpool(numWork)

% NBL_parpool(numWork)
% If numWork is 0, non-numeric or [], starts a parpool with the default 
% settings. Otherwise, starts a parpool with the specified number of
% workers.

% Ahmad Beyh, 2017-06-12
% Last update 2017-06-12

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if isempty(numWork) || isequal(numWork,0) || ~isnumeric(numWork) 
    parNumWork = [];
else
    parNumWork = numWork;
end

if isempty(gcp('nocreate'))
    if isempty(parNumWork)
        parpool;
    else
        parpool(parNumWork);
    end
else
    pool = gcp;
    if pool.NumWorkers ~= parNumWork
        delete(gcp('nocreate'));
        if isempty(parNumWork)
            parpool;
        else
            parpool(parNumWork);
        end
    end
end
