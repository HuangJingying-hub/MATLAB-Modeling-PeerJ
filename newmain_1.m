%% Add path
% addpath(genpath('MM_testfunctions/'));
clear
clc

%% Use all input features without LASSO, Relief, or SU preselection.
% Read input data to determine the total feature count.
raw_data = readmatrix('Raw_Data_X.xlsx');
data = raw_data(:, 2:end);  % Exclude the record identifier column.
n_var = size(data, 2);
fprintf('Using all %d features (without preselection).\n', n_var);

%% Generate fixed stratified five-fold cross-validation partitions.
generate_cv_partition();
fprintf('Fixed stratified five-fold partitions generated.\n');

  tic
%   rand('state',sum(100*clock));
  global fname
   %chushi = [1,1,1,1,1,1,1,0,1,1,0,1,1,1,1,1,1,0,1,1,0 ,1,1,0,1,1,1,1,1,1,1,1,1,1,1,1,1];
  
  % Choose population size near 200 and divisible by n_var.
  % This is required by some optimization operators.
  if n_var > 0
      multiplier = round(200 / n_var);  % Use rounding to keep population size near 200.
      if multiplier < 1
          multiplier = 1;  % Require a multiplier of at least one.
      end
      popsize = multiplier * n_var;
  else
      error('No input features were found.');
  end
  fprintf('Dynamic settings: n_var = %d, multiplier = %d, popsize = %d\n', n_var, multiplier, popsize);

  Max_evaluation= 20000; 
  Max_Gen=fix(Max_evaluation/popsize);  % Round down to determine the number of generations.
  % Legacy generic test-function note (not specific to this dataset).
  % Legacy generic population and generation size note.
  %  popsize to 100, Max_evaluation to 1000, to see how the MO_Ring_PSO_SCD
  % Legacy generic demonstration note.
  %  works.

    fname='calculate_mean_fitness';
    n_obj=2;
    % n_var=25; 
    xl= zeros(1, n_var);
    xu= ones(1,n_var);
    % repoint = [2,2];
            
            
   fprintf('Running test function: %s \n', fname);
   %% Search the PSs using MO_Ring_PSO_SC
    [ps1,pf1,tempEXA]=newMO_Ring_PSO_SCD(fname,xl,xu,n_obj,popsize,Max_Gen);
%     writematrix(ps1,'PS1.csv');
%     writematrix(pf1,'PF1.csv');
    [ps,ps1sy,fsy] = unique(ps1,'row','stable');  % Remove duplicate solutions while retaining original order; ps1sy gives retained row indices.
%     writematrix(ps1sy,'PS1sy.csv');
%     [~,index] = sort(ps(:,2));
%     ps = ps(index,:);
    
    pf = pf1(ps1sy,:);  % Retain fitness values aligned to the unique solutions.
%     pf = unique(pf,'row','stable'); 
    
    fprintf('  ps contains objective values and feature indicators\n');
    
    % Delete obsolete output files before writing new results.
    if exist('4ps.xlsx', 'file')
        delete('4ps.xlsx');
    end
    if exist('4pf.xlsx', 'file')
        delete('4pf.xlsx');
    end
    if exist('tempEXA.xlsx', 'file')
        delete('tempEXA.xlsx');
    end
    
    writematrix(ps,'4ps-2.xlsx');
    writematrix(tempEXA,'tempEXA.xlsx');
    writematrix(pf,'4pf-2.xlsx');
    cd = size(ps,1);

   toc
   %% Plot figure
       % figure
       % 
       % plot(ps(1:cd,1),ps(1:cd,2),'*','Color',[0.19 0.8 0.19]);
       % hold on;
       % 
       % title ('PS');
       % 
       figure;

       plot(pf(1:cd,1),pf(1:cd,2),'.','Color',[1 0 0],'MarkerSize', 15);
       hold on;
       % Optional line plot of the Pareto front.
       xlabel('Classification error (%)');  % Label the horizontal axis.
       ylabel('Number of selected features');  % Label the vertical axis.
%        plot(pf(81:380,1),pf(81:380,2),'r+');
%        hold on;
%        plot(pf(381:800,1),pf(381:800,2),'b+');
%        hold on;
       title ('PF (MMOFS - baseline)');

   save('result.mat');
   save('tempEXA.mat', 'tempEXA');
