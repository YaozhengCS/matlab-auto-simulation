%% Main Simulation Entry Point
% Auto-mode: Simulink .slx for interactive MATLAB, script fallback for -batch
[projDir,~,~] = fileparts(mfilename('fullpath'));
cd(projDir);
addpath(fullfile(projDir,'src'));

if isfile('buck_boost_simulink.slx') && usejava('desktop')
    % Interactive MATLAB desktop → use Simulink
    fprintf('>>> [Interactive] Using Simulink model\n');
    run('src/run_simulink.m');
else
    % -batch mode or headless → use MATLAB script (proven reliable)
    fprintf('>>> [Headless] Using MATLAB script\n');
    buck_boost_simulation;
    generate_report;
end

fprintf('Done.\n');
