function [tract_out, not_trimmed]=NBL_trim_tract(tract_in,varargin)

if isempty(varargin{1})
    return;
end

max_segment_length=varargin{1}{1};
min_trimmed_length=varargin{1}{2};

sc1_offset=varargin{1}{3};
sc1_order=varargin{1}{4};
sc1_threshold=abs(varargin{1}{5});
sc1_comparison_type=sign(varargin{1}{5});

% sc2_connector=varargin{1}{6};
% sc2_offset=varargin{1}{7};
% sc2_comparison_type=sign(varargin{1}{8});
% sc2_order=varargin{1}{9};
% sc2_threshold=abs(varargin{1}{10});


tract_out=tract_in;
not_trimmed={};

if size(tract_out,1)<min_trimmed_length
    tract_out={};
    return;
end

scalar_d0=tract_in(1:end,sc1_offset);
scalar_d1=diff([0 scalar_d0']',1);
scalar_d2=diff([0 0 scalar_d0']',2);


if sc1_comparison_type==-1
    zero_order_points=find(scalar_d0<sc1_threshold);
    first_order_points=find(abs(scalar_d1)<sc1_threshold);
    second_order_points=find(abs(scalar_d2)<sc1_threshold);
else
    zero_order_points=find(scalar_d0>sc1_threshold);
    first_order_points=find(abs(scalar_d1)>sc1_threshold);
    second_order_points=find(abs(scalar_d2)>sc1_threshold);
end



if sc1_order==0
    thr_points=zero_order_points;
elseif sc1_order==1
    thr_points=first_order_points;
else
    thr_points=second_order_points;
end


if isempty(thr_points)
    return;
end

% thr_points=find(tract_in(1:end,scalar_offset)<threshold);


thr_segments_start=thr_points(diff([-1 thr_points'])'~=1);
thr_segment_end=thr_points(fliplr(diff([length(tract_in)+2 fliplr(thr_points')]))~=-1);


thr_segments(1,:)=thr_segments_start;
thr_segments(2,:)=thr_segment_end;
cut_segments=thr_segments(:,find((thr_segment_end-thr_segments_start)>=max_segment_length));

if isempty(cut_segments)
    return;
end

if cut_segments(1,1)==1
    tract_out={};
else
    tract_out=tract_in(1:cut_segments(1,1)-1,:);
end

not_trimmed=tract_in(cut_segments(2,1)-max_segment_length+1:end,:);


if size(tract_out,1)<min_trimmed_length
    tract_out={};
end

end
