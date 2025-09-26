function D_M = mahalanobis_distance(pc_scores, cluster_labels)
% Computes Mahalanobis distance between two clusters in PC space
% 
% Inputs:
%   pc_scores       : N x 2 matrix of PC1 and PC2 scores (each row = a spike)
%   cluster_labels  : N x 1 vector with cluster assignments (1 or 2)
%
% Output:
%   D_M             : Mahalanobis distance between cluster centroids

    % Check input size
    if size(pc_scores,2) ~= 2
        error('This function expects a 2-column matrix of PCA scores (PC1 and PC2)');
    end

    % Separate data into two clusters
    cluster1 = pc_scores(cluster_labels == 1, :);
    cluster2 = pc_scores(cluster_labels == 0, :);

    % Cluster sizes
    n1 = size(cluster1, 1);
    n2 = size(cluster2, 1);

    % Means
    mu1 = mean(cluster1, 1)';
    mu2 = mean(cluster2, 1)';

    % Covariances
    S1 = cov(cluster1);
    S2 = cov(cluster2);

    % Pooled covariance
    Sp = ((n1 - 1)*S1 + (n2 - 1)*S2) / (n1 + n2 - 2);

    % Mahalanobis distance
    delta = mu1 - mu2;
    D_M = sqrt((Sp \ delta)' * delta);
end
