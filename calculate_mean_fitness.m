function mean_fitness = calculate_mean_fitness(var)
% tic
    % rng(5)
    num_iterations=1;
    fitness_values = zeros(num_iterations, 2);
    for i = 1:num_iterations
        fitness = xgb_fitness(var);  % Evaluate the feature subset using the LogitBoost-based fitness function.
        fitness_values(i, :) = fitness;  % Store both fitness objectives.

    end
    mean_fitness = mean(fitness_values,1);  % Average fitness values across repetitions.
    % toc

end