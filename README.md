# MMOFS MATLAB Source Code and Clinical Modeling Data

## Contents
- `Raw_Data_X.xlsx`: 324 records, 25 predictor columns plus one record ID column. Only the header row has been translated into English; numerical values are unchanged.
- `Raw_Data_Y.xlsx`: 324 records, one binary outcome column plus matching record IDs. Coding: `1 = Yes`, `2 = No`. Numerical values are unchanged.
- `newmain.m`: main optimization script.
- `newmain_1.m`: alternative script that writes differently named outputs.
- `newMO_Ring_PSO_SCD.m`, `xgb_fitness.m`, `calculate_mean_fitness.m`, `generate_cv_partition.m`, `initial.m`, `is_non_dominated.m`: MATLAB functions used in the modeling workflow.

## Software and dependencies
- MATLAB (exact release not provided; confirm with the authors).
- Statistics and Machine Learning Toolbox for `cvpartition`, `fitcensemble`, `templateTree`, etc.
- Other MATLAB dependencies, including required `normalize` behavior, should be checked against the authors' MATLAB installation.

## Running the analyses
1. Keep the `.m` and `.xlsx` files in the same working directory.
2. Open MATLAB and change to this directory.
3. Run `newmain`. The script calls `generate_cv_partition`, creating `cv_partition.mat`, and then performs feature-subset optimization.
4. Inspect `4ps.xlsx`, `4pf.xlsx`, `tempEXA.xlsx`, and `result.mat` created by the program. The alternative `newmain_1.m` generates differently named PS/PF files.

## Important notes
- This is an English-language adaptation of the **supplied** source: executable formulas and parameter settings have not been changed; source filenames embedded in scripts and messages/plot labels were translated. Comments were translated, condensed, and in a few places clarified to match the executable code.
- The classifier used in the supplied `xgb_fitness.m` is MATLAB `fitcensemble(..., 'Method', 'LogitBoost', ...)`, **not XGBoost**, despite the function's filename.
- The first function declaration in `newMO_Ring_PSO_SCD.m` is named `MO_Ring_PSO_SCD`, which differs from the filename and should be checked in MATLAB. It has been preserved.
- The partitions are generated with `rng(42)`, followed by `rng('shuffle')` for the optimization. Exact stochastic optimization output is therefore not guaranteed to be identical on every run.
- The original code performs global-mean imputation if a predictor contains missing values. Ensure the analysis plan and cross-validation treatment are appropriate.
- `Age_Group`, `ASA_Class`, `BMI_Category`, `Preoperative_Comorbidities`, and `Cough_Intensity_After_Extubation` require confirmation of definitions or coding before final publication. A complete English data dictionary should accompany the data.
- These files have **not** been executed in MATLAB in this environment.
- Before making patient-level data publicly available, obtain confirmation that such sharing is consistent with ethics approval and participant consent.

## Data availability
Use the repository/DOI and license designated by the study authors.
