function pos = initial(Particle_Number, n_var)
% Initialize the particle population.
% Generate random binary feature-selection vectors for each particle.
% Each particle selects at least one feature.

pos = zeros(Particle_Number, n_var);

for i = 1:Particle_Number
    % Randomly choose the number of selected features (1 to n_var).
    num_features = randi([1, n_var]);
    
    % Randomly select the feature indices.
    selected = randperm(n_var, num_features);
    
    % Create a binary selection vector and mark selected features with 1.
    pos(i, selected) = 1;
end

end
