function [rho,landmark_points,leader,updated_regions,knn_dist,self_leader,knn_idx] = MDPC3(data,k)
import java.util.LinkedListcxz.*
import Library.*
close all
tic;

data=(data-min(data))./(max(data)-min(data));
data(isnan(data))=0;

[~,d]  = size(data);


% if d<=10
[knn_idx,knn_dist] = knnsearch(data,data,'k',k);
% else
%     dist = squareform(pdist(data));
%     [knn_dist,knn_idx] = sort(dist,2);
%     knn_idx = knn_idx(:, 1:k);
%     knn_dist = knn_dist(:, 1:k); 
% end

for i=1:size(data,1)
    rho(i) = k / sum(knn_dist(i,:));
end                 

leader = find_leader(data,knn_dist,rho,knn_idx);
[self_leader] = find_local_representatives(data,leader,rho,knn_idx);
[landmark_points, regions] = find_landmark_points(data, knn_idx, knn_dist, rho, leader);
% visualize_landmark_points(data, landmark_points, regions);

[point_assignments, updated_regions] = remainder_assign(data, landmark_points, regions, knn_idx, leader, rho);
% visualize_first_level_assignment(data, landmark_points, point_assignments);
%[updated_regions, point_assignments] = remainder_assign(data, landmark_points, regions, knn_idx, leader);
%point_assignments = remainder_assign(data, landmark_points, regions, knn_idx, leader);
% visualize_final_assignment(data, landmark_points, point_assignments);




function [leader] = find_leader(data,knn_dist,rho,knn_idx)

leader = zeros(size(data,1), 1);


[sorted_rho, sorted_indices] = sort(rho, 'descend');


for i = 1:size(data,1)
    current_point = sorted_indices(i);
 
    neighbors_idx = [current_point, knn_idx(current_point,:)];

    neighbors_rho = rho(neighbors_idx);

    [~, max_rho_idx] = max(neighbors_rho);

    leader(current_point) = neighbors_idx(max_rho_idx);
end

function [self_leader] = find_local_representatives(data,leader,rho,knn_idx)

self_leader = zeros(size(data,1), 1);


for i = 1:size(data,1)

    neighbors_idx = [i, knn_idx(i,:)];

    neighbors_rho = rho(neighbors_idx);

    [~, max_rho_idx] = max(neighbors_rho);

    if max_rho_idx == 1
        self_leader(i) = 1;
    end
end


function [point_assignments, updated_regions] = remainder_assign(data, landmark_points, regions, knn_idx, leader, rho)
n_points = size(data, 1);
point_assignments = zeros(n_points, 1);


for i = 1:length(landmark_points)
    region = regions(landmark_points(i));
    point_assignments(region) = landmark_points(i);
end


[~, density_order] = sort(rho, 'descend');


for i = 1:n_points
    current_point = density_order(i);

    if point_assignments(current_point) ~= 0
        continue;
    end
    

    higher_density_points = find(rho > rho(current_point));
    
    if ~isempty(higher_density_points)

        distances = zeros(length(higher_density_points), 1);
        for j = 1:length(higher_density_points)
            distances(j) = norm(data(current_point,:) - data(higher_density_points(j),:));
        end

        [~, min_idx] = min(distances);
        nearest_higher_point = higher_density_points(min_idx);

        for j = 1:length(landmark_points)
            landmark = landmark_points(j);
            if ismember(nearest_higher_point, find(point_assignments == landmark))

                point_assignments(current_point) = landmark;
                break;
            end
        end
    end
end

unassigned_points = find(point_assignments == 0);
if ~isempty(unassigned_points)
    for i = 1:length(unassigned_points)
        current_point = unassigned_points(i);
        

        landmark_distances = zeros(length(landmark_points), 1);
        for j = 1:length(landmark_points)
            landmark_distances(j) = norm(data(current_point,:) - data(landmark_points(j),:));
        end
        

        [~, min_landmark_idx] = min(landmark_distances);
        point_assignments(current_point) = landmark_points(min_landmark_idx);
    end
end


updated_regions = containers.Map('KeyType', 'double', 'ValueType', 'any');
for i = 1:length(landmark_points)
    landmark = landmark_points(i);

    region_points = find(point_assignments == landmark);

    updated_regions(landmark) = region_points;
end




