function [delta,delta_link] = calculateLandmarkDelta(rho, distances, landmark_points)


K = length(landmark_points);
delta = zeros(K, 1);
delta_link = zeros(K,1);


landmark_rho = rho(landmark_points);

max_rho = max(landmark_rho);
max_rho_idx = find(landmark_rho == max_rho);


delta=zeros(K,1);

for i = 1:K
    if ~ismember(i, max_rho_idx)
        higher_density_idx = find(landmark_rho > landmark_rho(i));
        if ~isempty(higher_density_idx)
            [delta(i),min_idx] = min(distances(i, higher_density_idx));
            delta_link(i) = higher_density_idx(min_idx);
        else
            delta(i) = 0;
            delta_link(i) = 0;
        end
    end
end
max_delta=max(delta);
for i=max_rho_idx'
    delta(i)=max_delta;
end

