function generate_cv_partition()
%% Generate fixed stratified five-fold cross-validation partitions.
% Called by newmain.m; saves cv_partition.mat.
% Reuse identical folds for all feature subset evaluations.

%% Load the outcome labels.
fprintf('Loading outcome labels...\n');
raw_Y = readmatrix('Raw_Data_Y.xlsx', 'Range', 'B2');  % Read the numeric values starting from B2, omitting the header.
Y = raw_Y(:, 1);  % Use the outcome column.

% Remove possible NaN labels.
valid_idx = ~isnan(Y);
Y = Y(valid_idx);

n_samples = length(Y);
fprintf('Valid sample size: %d\n', n_samples);

%% Check class distribution.
unique_labels = unique(Y);
fprintf('\nClass distribution:\n');
for i = 1:length(unique_labels)
    count = sum(Y == unique_labels(i));
    fprintf('  Class %g: %d observations (%.1f%%)\n', unique_labels(i), count, count/n_samples*100);
end

%% Generate stratified five-fold partitions.
fprintf('\nGenerating fixed stratified five-fold partitions...\n');
rng(42);  % Set the random seed to 42 for reproducible folds.
cv = cvpartition(Y, 'KFold', 5, 'Stratify', true);
rng('shuffle');  % Restore a shuffled seed so PSO trajectories may vary across runs.

%% Check class balance in each fold.
fprintf('\nChecking per-fold class distribution:\n');
for k = 1:5
    test_idx = test(cv, k);
    Y_test = Y(test_idx);
    n_test = sum(test_idx);
    n_class1 = sum(Y_test == 1);
    n_class2 = sum(Y_test == 2);
    fprintf('  Fold %d: %d samples (class 1: %d=%.1f%%, class 2: %d=%.1f%%)\n', ...
        k, n_test, n_class1, n_class1/n_test*100, n_class2, n_class2/n_test*100);
end

%% Save the partition object.
save('cv_partition.mat', 'cv', 'valid_idx');
fprintf('\nSaved cv_partition.mat\n');
end
