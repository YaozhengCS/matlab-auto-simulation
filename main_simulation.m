%% Main Simulation Entry Point (Auto-detect: Simulink .slx or MATLAB script)
rptFile = 'simulation_report.txt';
if isfile('buck_boost_simulink.slx')
    fprintf('>>> Using Simulink model: buck_boost_simulink.slx\n');
    run('src/run_simulink.m');
else
    fprintf('>>> Using MATLAB script (no .slx found)\n');
    run('src/buck_boost_simulation.m');
    run('src/generate_report.m');
end
fprintf('Done. Output in: %s\n', pwd);
