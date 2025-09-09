function [selected_centers,gamma] = calculategamma(rho, delta, landmark_points, p)

    landmark_rho = rho(landmark_points);

    landmark_delta = delta();
    gamma = landmark_rho .* landmark_delta;
    

    [~, sorted_indices] = sort(gamma, 'descend');
    

    selected_centers = landmark_points(sorted_indices(1:p));
    

end