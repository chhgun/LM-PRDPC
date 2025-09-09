clear all;close all;clc;
totalTic = tic;
  
load 'D:\Program Files\Polyspace\R2021a\bin\2022 DPC-CE\UCIdata\chainlink.mat'
data_with_lable =dataset; 



data_x = unique(data_with_lable,'rows');
if size(data_x,1) ~= size(data_with_lable,1)
    data_with_lable = data_x;
end
answer = data_with_lable(:,end);

% answer = label;
data = data_with_lable(:,1:end-1);

n = size(data,1);


% k = round(sqrt(n))-2; %default
k=15;
p=2;


[rho,landmark_points,leader,updated_regions,knn_dist,self_leader,knn_idx] = LM-DPC(data,k);
[distances] = calculateDistancebetweenlandmarks(data,landmark_points,knn_dist);
[delta,delta_link] = calculateLandmarkDelta(rho, distances, landmark_points);
[selected_centers,gamma] = calculategamma(rho, delta, landmark_points, p);
[final_assignments, center_labels] = assign_landmark_regions(data, rho, distances, landmark_points, selected_centers, updated_regions, delta_link,gamma);
labels = final_assignments;
% [fig, labels] = visualize_final_clusters(data, final_assignments)
plot(data,final_assignments);
% drawface(faceData,labels);



[AMI,ARI,NMI]=evaluation(answer,labels,n);
totalTime = toc(totalTic);
fprintf('>>>> 总运行时间: %.4f 秒 <<<<\n', totalTime);



