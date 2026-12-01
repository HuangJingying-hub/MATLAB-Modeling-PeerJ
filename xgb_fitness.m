function fitness=xgb_fitness(var)
% MMOFS baseline: evaluate all candidate features without preselection.

% Read predictor data.
raw_data = readmatrix('Raw_Data_X.xlsx', 'Range', 'B2');  % Read numeric predictor cells starting at B2, omitting identifiers and headers.
data = raw_data;  % Data already contain only predictor values.

% Impute missing predictor values using column means.
for i = 1:size(data, 2)
    col = data(:, i);
    nan_mask = isnan(col);
    if any(nan_mask)
        col(nan_mask) = mean(col(~nan_mask));
        data(:, i) = col;
    end
end

% Select features from the complete predictor matrix.
% Use binary vector var to select a feature subset.
X = data(:, var==1);

% Read labels.
raw_Y = readmatrix('Raw_Data_Y.xlsx', 'Range', 'B2');  % Read numeric outcomes from B2, excluding the header.
Y = raw_Y(:, 1);

% Load the fixed stratified five-fold partition object.
load('cv_partition.mat', 'cv');

% Perform five-fold cross-validation.
num_folds = 5;
fold_errors = zeros(num_folds, 1);

for k = 1:num_folds
    % Obtain training and test indices for this fold.
    train_idx = training(cv, k);
    test_idx = test(cv, k);
    
    p_train = X(train_idx, :);
    t_train = Y(train_idx);
    p_test = X(test_idx, :);
    t_test = Y(test_idx);
    
    N = sum(test_idx);
    
    % Train the LogitBoost classifier (gradient boosting).
    numTrees = 60;  % Number of boosting iterations.
    maxDepth = 4;  % Target maximum tree depth, expressed through MaxNumSplits.
    learningRate = 0.1;  % Boosting learning rate.
    
    t_template = templateTree('MaxNumSplits', 2^maxDepth - 1, 'MinLeafSize', 1);
    
    net = fitcensemble(p_train, t_train, ...
        'Method', 'LogitBoost', ...
        'NumLearningCycles', numTrees, ...
        'Learners', t_template, ...
        'LearnRate', learningRate);
    
    % Generate predictions.
    t_sim = predict(net, p_test);
    
    % Calculate classification accuracy.
    accuracy = sum(t_sim(:) == t_test(:)) / N * 100;
    fold_errors(k) = 100 - accuracy;
end

% Calculate mean error across five folds.
avg_error = mean(fold_errors);

% Use mean classification error as the first fitness objective.
fitness_val = avg_error;

sum_of_f = sum(var);

fitness=[fitness_val, sum_of_f];
end
