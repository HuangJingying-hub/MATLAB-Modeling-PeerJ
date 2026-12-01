function [ps,pf,tempEXA]=MO_Ring_PSO_SCD(func_name,VRmin,VRmax,n_obj,Particle_Number,Max_Gen)


%% Initialize parameters.
n_var=size(VRmin,2);  % Determine the number of decision variables.
Max_FES=Max_Gen*Particle_Number;  % Maximum number of fitness evaluations.
n_PBA=10;  % Maximum size of the personal-best archive (PBA).
n_NBA=3*n_PBA;  % Maximum size of the neighborhood-best archive (NBA).
cc=[2.05 2.05];  % Acceleration coefficients.
iwt=0.7298;  % Inertia weight.
%% Initialize particle positions and velocities.
Vmin = -3 *ones(1,n_var);
Vmax = 3 *ones(1,n_var);
mv = rand(1,n_var);
pos = initial(Particle_Number,n_var);
vel=Vmin+2.*Vmax.*rand(Particle_Number,n_var);  % Initialize particle velocities.
%% Evaluate the population.
fitness=zeros(Particle_Number,n_obj);  % Preallocate the two fitness objectives.
for i=1:Particle_Number
    fitness(i,:)=feval(func_name,pos(i,:));  % Evaluate each particle using the fitness function.
end
fitcount=Particle_Number;  % Count initial fitness evaluations.
particle=[pos,fitness];  % Combine particle positions and objective values.
%% Initialize personal-best (PBA) and neighborhood-best (NBA) archives.
row_of_cell=ones(1,Particle_Number);  % One row for each cell.
col_of_cell=size(particle,2);  % Number of columns equals the feature dimensions plus objectives.
PBA=mat2cell(particle,row_of_cell,col_of_cell);  % Create one cell per particle.
NBA=PBA;  % Initialize each neighborhood archive with its corresponding personal archive.

for i=1:Max_Gen
i    

    %% Update NBA
    for j=1:Particle_Number  % Update the neighborhood-best archive for each particle.
        % Ring topology: exchange information with adjacent particles.
        if j==1
            tempNBA=PBA{Particle_Number,:};  % For the first particle, include the last particle as its left neighbor.
            tempNBA=[tempNBA;PBA{1,:}];
            tempNBA=[tempNBA;PBA{2,:}];  % Include the first and second particles in the first particle neighborhood.
        elseif j==Particle_Number
            tempNBA=PBA{Particle_Number-1,:};
            tempNBA=[tempNBA;PBA{Particle_Number,:}];
            tempNBA=[tempNBA;PBA{1,:}];  % Connect the last particle to the first particle under ring topology.
        else
            tempNBA=PBA{j-1,:};
            tempNBA=[tempNBA;PBA{j,:}];
            tempNBA=[tempNBA;PBA{j+1,:}];  % Include the current particle and its two adjacent neighbors.
        end
        NBA_j=NBA{j,1};  % Load the previous neighborhood archive for particle j.
        tempNBA=[tempNBA;NBA_j];  % Combine the candidate neighborhood information.
        tempNBA=non_domination_scd_sort(tempNBA(:,1:n_var+n_obj), n_obj, n_var);  % Sort the neighborhood by nondominance and crowding.
        % Limit NBA size to reduce computation.
        if size(tempNBA,1)>n_NBA  % Trim the neighborhood archive if it exceeds the maximum size.
            NBA{j,1}=tempNBA(1:n_NBA,:);  % Retain the highest ranked neighborhood entries.
        else  % Otherwise retain the complete neighborhood archive.
            NBA{j,1}=tempNBA;  % Assign all candidates to the neighborhood archive.
        end
    end  % Finish updating this neighborhood archive.
    % Each particle maintains its own neighborhood archive.
    
    
    for k=1:Particle_Number  % Update particle positions and personal-best archives.
        % Use the first PBA entry as the personal best.
        PBA_k=PBA{k,1};  % PBA contains the particle history and associated objective values.
        pbest=PBA_k(1,:);  % Choose the first PBA candidate as pbest.
        % Use the first NBA entry as the neighborhood best.
        NBA_k=NBA{k,:};  % NBA contains neighboring candidates, not only personal history.
        
        nbest=NBA_k(1,:);  % Choose the first NBA candidate as nbest.
        % Update particle velocity.
        vel(k,:)=iwt.*vel(k,:)+cc(1).*rand(1,n_var).*(pbest(1,1:n_var)-pos(k,:))+cc(2).*rand(1,n_var).*(nbest(1,1:n_var)-pos(k,:));
        % Restrict velocities to the configured bounds.
        vel(k,:)=(vel(k,:)>mv).*mv   +  (vel(k,:)<=mv).*vel(k,:);
        vel(k,:)=(vel(k,:)<(-mv)).*(-mv)+(vel(k,:)>=(-mv)).*vel(k,:);
        
        % Update the binary position vector.
        %             pos(k,:)=pos(k,:)+vel(k,:);
        % Restrict positions to decision bounds (inactive alternative implementation).
        %             pos(k,:)=((pos(k,:)>=VRmin(1,:))&(pos(k,:)<=VRmax(1,:))).*pos(k,:)...
        %                 +(pos(k,:)<VRmin(1,:)).*(VRmin(1,:)+0.25.*(VRmax(1,:)-VRmin(1,:)).*rand(1,n_var))+(pos(k,:)>VRmax(1,:)).*(VRmax(1,:)-0.25.*(VRmax(1,:)-VRmin(1,:)).*rand(1,n_var));       
        for ig = 1:n_var
            sig = 1/( 1 + exp(-vel(k,ig)));
            r1 = rand;
            if sig > r1
                pos(k,ig)=0;
            else
                pos(k,ig)=1;
            end
            while sum(pos(k,:))==0
                pos(k,:)=randi([0, 1], 1, n_var);
            end
        end
        
        % Evaluate the population fitness.
        fitness(k,:)=feval(func_name,pos(k,1:n_var));
        fitcount=fitcount+1;
        particle(k,1:n_var+n_obj)=[pos(k,:),fitness(k,:)];  % Update the current particle and both objective values.



        %% Update PBA
        PBA_k=[PBA_k(:,1:n_var+n_obj);particle(k,:)];  % Append the current particle to its personal-best archive.
        PBA_k = non_domination_scd_sort(PBA_k(:,1:n_var+n_obj), n_obj, n_var);  % Sort the personal-best archive by nondominance and crowding.
        % Limit PBA size for computational efficiency.
        if size(PBA_k,1)>n_PBA
            PBA{k,1}=PBA_k(1:n_PBA,:);
        else
            PBA{k,1}=PBA_k;  % Otherwise preserve all PBA entries.
        end
    end
    
    % if fitcount>Max_FES
    %     break;
    % end
    
end

%% Do not apply optional VNS diversification in this baseline implementation.
% Use the personal-best archive produced by PSO.

%% Return the Pareto solution set ps and objective front pf.
tempEXA=cell2mat(PBA);  % Convert the archive from cells to a numeric matrix.

tempEXA=tempEXA(:,1:n_var+n_obj);
uniqueRows = unique(tempEXA, 'rows');
tempEXA=uniqueRows;

tempEXA=non_domination_scd_sort(tempEXA(:,1:n_var+n_obj), n_obj, n_var);  % Rank solutions by Pareto front and crowding distance.
if size(tempEXA,1)>Particle_Number
    EXA=tempEXA(1:Particle_Number,:);  % Keep up to Particle_Number candidates.
else
    EXA=tempEXA;
end
% Legacy implementation retained only rank-1 candidates.

% Include rank-1 and near-Pareto solutions within the code-specified error tolerance.
% Restrict near-Pareto selection to feature counts represented among rank-1 solutions.
% Find all rank-1 solutions.
% Identify the true rank-1 Pareto front.
rank1_indices = find(EXA(:, n_var+n_obj+1) == 1);
tempindex = rank1_indices;

tolerance = 0.5;
all_objs = EXA(:, n_var+1:n_var+n_obj);
all_errors = all_objs(:, 1);
all_feats = all_objs(:, 2);

% Read rank-1 objective values.
rank1_objs = EXA(rank1_indices, n_var+1:n_var+n_obj);
rank1_errors = rank1_objs(:, 1);
rank1_feats = rank1_objs(:, 2);

% Iterate over feature counts that occur in the rank-1 front.
unique_rank1_feats = unique(rank1_feats);
for f = unique_rank1_feats'
    % Find the minimum classification error for that feature count.
    rank1_feat_mask = (rank1_feats == f);
    min_err = min(rank1_errors(rank1_feat_mask));
    
    % Include candidates whose error is within tolerance of the minimum error.
    current_feat_indices = find(all_feats == f);
    current_feat_errors = all_errors(current_feat_indices);
    
    valid_mask = current_feat_errors <= min_err + tolerance;
    valid_indices = current_feat_indices(valid_mask);
    
    tempindex = [tempindex; valid_indices];
end

tempindex = unique(tempindex);  % Remove duplicate indices.
% Optional alternative: retain all solutions for diversity.
% tempindex = find(EXA(:, n_var + n_obj + 1) == 1 | EXA(:, n_var + n_obj + 1) == 2);
jmq=EXA(tempindex,1:n_var);  % Extract binary feature-selection decisions.

% Reuse saved fitness values without reevaluating selected solutions.
% Historical fix: the earlier implementation reevaluated each candidate.
% Reevaluation could change results when stochastic partitions are used.
% Such changes can alter error ranking and drop candidates.

% Reuse objective values stored during optimization.
jmh = [EXA(tempindex, n_var+1:n_var+n_obj), jmq];  % Concatenate two objective values and feature decisions.

% Deprecated reevaluation implementation.
% for ii = 1:length(jmq(:,1))
%     xx=feval(func_name,jmq(ii,:));
% Concatenate decoded objective values and feature decisions (deprecated).
% end

%————————
ps=jmh; 

pf=EXA(tempindex,n_var+1:n_var+n_obj);
end



function f = non_domination_scd_sort(x, n_obj, n_var)  % Sort the population by non-dominated fronts and crowding distance.
% non_domination_scd_sort:  sort the population according to non-dominated relationship and special crowding distance
% Non-dominated sorting with special crowding distance.
%% Input：

%                      Dimension                      Description
%      x               num_particle x n_var+n_obj     population to be sorted
% Number of objective dimensions.
% Number of decision variables.

%% Output:
%              Dimension                                  Description
%      f       N_particle x (n_var+n_obj+4)               Sorted population
%    in f      the (n_var+n_obj+1)_th column stores the front number
%              the (n_var+n_obj+2)_th column stores the special crowding distance
%              the (n_var+n_obj+3)_th column stores the crowding distance in decision space
%              the (n_var+n_obj+4)_th column stores the crowding distance in objective space


[N_particle, ~] = size(x);  % Determine the number of particles.

% Initialize the Pareto-front index.
front = 1;

% Initialize an empty front structure for further processing.
% MATLAB.
F(front).f = [];
individual = [];

%% Non-Dominated sort.
n_obj1 = n_obj;
n_var1 = 2;
for i = 1 : N_particle
    % Count individuals that dominate the current individual.
    individual(i).n = 0;
    % Record individuals dominated by the current individual.
    individual(i).p = [];
    
    for j = 1 : N_particle
        dom_less = 0;
        dom_equal = 0;
        dom_more = 0;
        for k = 1 : n_obj1
            if (x(i,n_var + k) < x(j,n_var + k))  % Increment if the objective is smaller.
                dom_less = dom_less + 1;
            elseif (x(i,n_var+k) == x(j,n_var+k))
                dom_equal = dom_equal + 1;
            else
                dom_more = dom_more + 1;  % Increment if the objective is larger.
            end
        end
        
        if dom_less == 0 && dom_equal ~= n_obj1  % Identify candidates with better objective values.
            individual(i).n = individual(i).n + 1;  % Increment the domination count.
        elseif dom_more == 0 && dom_equal ~= n_obj1  % Record individuals dominated by this individual.
            individual(i).p = [individual(i).p j];  % Append the dominated individual index.
            
        end
    end
    if individual(i).n == 0  % Mark the candidate as belonging to the first front if not dominated.
        x(i,n_obj + n_var + 1) = 1;
        F(front).f = [F(front).f i];  % Append the nondominated candidate index.
    end  % Note: first-front candidates are not necessarily equal in each objective.
end  % Potential duplicate entries were noted in the original code.
% Construct subsequent Pareto fronts.
while ~isempty(F(front).f)  % Continue until the current front is empty.
    Q = [];
    for i = 1 : length(F(front).f)  % Loop over current front members.
        if ~isempty(individual(F(front).f(i)).p)  % Check whether the current member dominates other candidates.
            for j = 1 : length(individual(F(front).f(i)).p)  % Iterate over candidates dominated by this member.
                individual(individual(F(front).f(i)).p(j)).n = ...  % Decrease the domination count of each dominated candidate.
                    individual(individual(F(front).f(i)).p(j)).n - 1;
                if individual(individual(F(front).f(i)).p(j)).n == 0
                    x(individual(F(front).f(i)).p(j),n_obj + n_var + 1) = ...  % Set the next Pareto-front rank when domination count reaches zero.
                        front + 1;
                    Q = [Q individual(F(front).f(i)).p(j)];  % Add the candidate to the next front.
                end
            end
        end
    end
    front =  front + 1;  % Advance the Pareto-front index.
    F(front).f = Q;  % Store the current front candidate indices.
end
% Sort the population by front rank.
[~,index_of_fronts] = sort(x(:,n_obj + n_var + 1));  % Sort by the front-number column.
for i = 1 : length(index_of_fronts)
    sorted_based_on_front(i,:) = x(index_of_fronts(i),:);
end  % The population is now ordered by Pareto-front rank.
current_index = 0;

%% Special crowding distance (SCD).

for front = 1 : (length(F) - 1)  % Iterate over Pareto fronts.
    
    crowd_dist_obj = 0;
    y = [];
    previous_index = current_index + 1;  % Set the starting index for this front.
    for i = 1 : length(F(front).f)  % Iterate through all candidates in the current front.
        y(i,:) = sorted_based_on_front(current_index + i,:);  % Copy the current front candidate into temporary matrix y.
    end
    current_index = current_index + i;  % Advance the cumulative front index.
    % Sort candidates by objective values.
    sorted_based_on_objective = [];

    gs = size(y,1);
    diyi = y(randi(gs),1:n_var);
    for i = 1:gs
        y(i, n_var+n_obj+2) = length(find(xor(y(i,1:n_var),diyi)==1));
    end
    [sorted, index] =  sort(y(:,n_var+n_obj+2));  % Sort by decision-space distance.
    sorted = y(index,:);
    y(index(1), n_var+n_obj+3)=0;
    y(index(length(index)), n_var+n_obj+3)=1;
    for j = 2 : length(index) - 1
        next_obj  = sorted(j + 1, 1:n_var);
        previous_obj  = sorted(j - 1,1:n_var);
        zishen_obj = sorted(j ,1:n_var);
        y(index(j), n_var+n_obj+3) = ...
            (length(find(xor(next_obj,zishen_obj)==1)) +length(find(xor(zishen_obj,previous_obj)==1)) )/(length(index)-2);
%             length( find( xor(next_obj,previous_obj )==1)) /8;
             % Indices of ranks and crowding-distance metrics (legacy note).
        %          
    end

    for i =n_var+ 1 : n_obj+n_var  % Iterate over decision and objective columns.
        [sorted_based_on_objective, index_of_objectives] = ...
            sort(y(:,i));  % Sort candidate values in this column.
        sorted_based_on_objective = [];
        for j = 1 : length(index_of_objectives)
            sorted_based_on_objective(j,:) = y(index_of_objectives(j),:);
        end  % Store candidates in ascending order for this column.
        f_max = ...
            sorted_based_on_objective(length(index_of_objectives), i);
        f_min = sorted_based_on_objective(1,  i);
        
        if length(index_of_objectives)==1
            y(index_of_objectives(1),n_obj  + 1 + i) = 1;  % Assign a boundary value when the front contains one candidate.
        elseif  i > n_var && i < n_obj+n_var-1  % Handle an objective-space coordinate.
            % Assign crowding values to objective-space boundary points.
            % In minimization problem, set the largest distance to the low boundary points and the smallest distance to the up boundary points
            % Treat lower and upper objective boundaries separately for minimization.
            y(index_of_objectives(1),n_obj  + 1 + i) = 1;  % Set the lower boundary value.
            y(index_of_objectives(length(index_of_objectives)),n_obj  + 1 + i)=0;  % Set the upper boundary value.
        else
            % deal with boundary points in decision space
            % Handle decision-space boundary points.
            % twice the distance between the boundary points and its nearest neibohood
            % Use twice the spacing to the nearest neighbor.
            y(index_of_objectives(length(index_of_objectives)),n_obj  + 1 + i)...
                = 2*(sorted_based_on_objective(length(index_of_objectives), i)-...
                sorted_based_on_objective(length(index_of_objectives) -1, i))/(f_max - f_min);
            y(index_of_objectives(1),n_obj  + 1 + i)=2*(sorted_based_on_objective(2, i)-...
                sorted_based_on_objective(1, i))/(f_max - f_min);
        end
        for j = 2 : length(index_of_objectives) - 1
            next_obj  = sorted_based_on_objective(j + 1, i);
            previous_obj  = sorted_based_on_objective(j - 1,i);
            if (f_max - f_min == 0)
                y(index_of_objectives(j),n_obj  + 1 + i) = 1;
            else
                y(index_of_objectives(j),n_obj  + 1 + i) = ...
                    (next_obj - previous_obj)/(f_max - f_min);
            end  % Complete crowding-distance assignment for this element.
        end

    end  % Complete crowding calculations without changing candidate order.
    %% Calculate distance in decision space
    
    % Calculate crowding distance in objective space.
    crowd_dist_obj = [];
    crowd_dist_obj(:,1) = zeros(length(F(front).f),1);
    for i = 1 : n_obj1
        crowd_dist_obj(:,1) = crowd_dist_obj(:,1) + y(:,n_obj + n_var + 1 + i  );
    end
    crowd_dist_obj=crowd_dist_obj./n_obj1;  % Average objective-space crowding across objectives.
    crowd_dist_obj = normalize(crowd_dist_obj,'range');
    avg_crowd_dist_obj=mean(crowd_dist_obj);  % Calculate the average crowding distance for the front.


    %% Calculate special crowding distance
    % Calculate special crowding distance.
    % Initialize crowding-distance vector (inactive option).
    % for i = 1 : length(F(front).f)
    %     if crowd_dist_obj(i)>avg_crowd_dist_obj||crowd_dist_var(i)>avg_crowd_dist_var
    %         special_crowd_dist(i)=max(crowd_dist_obj(i),crowd_dist_var(i)); % Eq. (6) in the paper
    %     else
    %         special_crowd_dist(i)=min(crowd_dist_obj(i),crowd_dist_var(i)); % Eq. (7) in the paper
    %     end
    % end
    % y(:,n_obj + n_var + 2) = special_crowd_dist;     % n_obj + n_var + 2
    % y(:,n_obj+n_var+3)=crowd_dist_var;
    y(:,n_obj+n_var+2)=crowd_dist_obj;
    % Optional special crowding-distance sorting (inactive alternative).
    [~,index_sorted_based_crowddist]=sort(crowd_dist_obj,'descend');
    y=y(index_sorted_based_crowddist,:);  % Sort candidates by descending crowding distance.
    y = y(:,1 : n_obj + n_var+2 );
    z(previous_index:current_index,:) = y;  % Write the current Pareto front in descending crowding-distance order.
    
end

f = z();

end



%Write by Caitong Yue 2017.09.04
%Supervised by Jing Liang and Boyang Qu
