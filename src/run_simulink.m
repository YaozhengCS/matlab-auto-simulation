%% Run Buck-Boost Simulink simulation (-batch compatible)
% Call from terminal: matlab -batch "run('src/run_simulink.m')"
% Requires buck_boost_simulink.slx to exist (run create_buck_boost_slx.m first)

fprintf('>>> Running Buck-Boost Simulink simulation...\n');

% Load and run model
load_system('buck_boost_simulink');
simOut = sim('buck_boost_simulink');

% Extract results
t = simOut.tout;
iL = simOut.iL;
vC = simOut.vC;
pwm = simOut.pwm;

% Steady-state analysis
n80 = round(length(t)*0.8);
vC_ss = vC(n80:end);
Vout_mean = mean(vC_ss);
Vout_ripple = max(vC_ss) - min(vC_ss);
iL_mean = mean(iL(n80:end));
iL_ripple = max(iL(n80:end)) - min(iL(n80:end));

fprintf('\n===== Simulink Results =====\n');
fprintf('Vout (avg) = %.3f V\n', Vout_mean);
fprintf('Vout ripple = %.3f V (%.2f%%)\n', Vout_ripple, abs(Vout_ripple/Vout_mean*100));
fprintf('iL (avg) = %.3f A\n', iL_mean);
fprintf('iL ripple = %.3f A\n', iL_ripple);

% Save results
save('simulation_results.mat','t','iL','vC','pwm','Vout_mean','Vout_ripple','iL_mean','iL_ripple');

% Plot
figure('Visible','off');
subplot(3,1,1);
plot(t*1e3,vC); grid on; ylabel('Vout (V)'); xlabel('Time (ms)');
title(sprintf('Buck-Boost Vout: %.2f V (ripple %.3f V)', Vout_mean, Vout_ripple));
subplot(3,1,2);
plot(t*1e3,iL); grid on; ylabel('iL (A)'); xlabel('Time (ms)');
title(sprintf('Inductor Current: %.2f A', iL_mean));
subplot(3,1,3);
plot(t*1e3,pwm); grid on; ylabel('PWM'); xlabel('Time (ms)'); ylim([-0.1 1.3]);
title('Switching Signal');
saveas(gcf,'simulation_waveforms.png');
fprintf('Waveforms saved: simulation_waveforms.png\n');

% Generate simple text report
fid = fopen('simulation_report.txt','w');
fprintf(fid,'Buck-Boost Simulink Simulation Report\n');
fprintf(fid,'====================================\n');
fprintf(fid,'Vout (avg) = %.3f V\n', Vout_mean);
fprintf(fid,'Vout ripple = %.3f V (%.2f%%)\n', Vout_ripple, abs(Vout_ripple/Vout_mean*100));
fprintf(fid,'iL (avg) = %.3f A\n', iL_mean);
fprintf(fid,'iL ripple = %.3f A\n', iL_ripple);
fclose(fid);
fprintf('Report saved: simulation_report.txt\n');
fprintf('Done.\n');
