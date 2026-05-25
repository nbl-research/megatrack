function [TRACTSOUT]=NBL_trk_reorient(TRACTS,reference)

n_count    = length(TRACTS);
TRACTSOUT=TRACTS;

ref=TRACTS{reference};
for i=1:n_count
    tract=TRACTS{i};
    d1=norm(double(tract(1,:)-ref(1,:)))+norm(double(tract(end,:)-ref(end,:)));
    d2=norm(double(tract(1,:)-ref(end,:)))+norm(double(tract(end,:)-ref(1,:)));
    if d2< d1
        TRACTSOUT{i}=flip(TRACTS{i});
    end
end

