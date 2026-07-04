%% Main Simulation Entry Point
% This script is called by GitHub Actions CI pipeline.
% It runs the simulation and generates the analysis report.
%
% Usage:
%   matlab -batch "run('main_simulation.m')"

% Ensure we work from the project root directory
[projDir, ~, ~] = fileparts(mfilename('fullpath'));
cd(projDir);
addpath(fullfile(projDir, 'src'));

fprintf('========================================\n');
fprintf('  Buck-Boost Simulation Pipeline\n');
fprintf('========================================\n');
fprintf('Starting: %s\n', datestr(now));
fprintf('Working directory: %s\n', pwd);
fprintf('\n');

%% Step 1: Run Simulation (add src to path to keep output in root)
fprintf('>>> Step 1/2: Running Buck-Boost simulation...\n');
buck_boost_simulation;
fprintf('>>> Step 1 complete.\n\n');

%% Step 2: Generate Report
fprintf('>>> Step 2/2: Generating analysis report...\n');
generate_report;
fprintf('>>> Step 2 complete.\n\n');

%% Summary
fprintf('========================================\n');
fprintf('  Pipeline Complete\n');
fprintf('========================================\n');
fprintf('Output files:\n');
fprintf('  - simulation_waveforms.png   (waveform plots)\n');
fprintf('  - simulation_report.txt      (text report)\n');
fprintf('  - simulation_results.mat     (raw data)\n');
if isfile('BuckBoost_Simulation_Report.pdf')
    fprintf('  - BuckBoost_Simulation_Report.pdf (formatted PDF)\n');
end
fprintf('========================================\n');
