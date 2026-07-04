function create_buck_boost_slx()
%% 创建 Buck-Boost Simulink 模型（基本块，无需 Simscape Electrical）
%
% 使用方法（只需运行一次）：
%   在 MATLAB 命令窗口执行:
%     >> cd /Volumes/Workspace/zheng/matlab-auto-simulation
%     >> run('src/create_buck_boost_slx')
%
% 生成的 buck_boost_simulink.slx 可被 CI 和 run_simulation.command 调用

mdl = 'buck_boost_simulink';
if bdIsLoaded(mdl), close_system(mdl,0); end
if exist([mdl '.slx'],'file'), delete([mdl '.slx']); end

new_system(mdl);

%% 模型工作区参数
wks = get_param(mdl,'ModelWorkspace');
vars = {'Vin',12; 'L',1e-4; 'C',2.2e-4; 'R',10; 'fs',5e4; 'D',0.6; 'tS',2e-2};
for i = 1:size(vars,1)
    assignin(wks, vars{i,1}, vars{i,2});
end

set_param(mdl,'StopTime','tS','Solver','ode45','MaxStep','2e-7');

%% 1) PWM — Pulse Generator
add_block('simulink/Sources/Pulse Generator',[mdl '/PWM'], ...
    'Position',[60 40 190 100], ...
    'Amplitude','1','Period','1/fs','PulseWidth','100*D','PhaseDelay','0');
add_block('simulink/Sinks/To Workspace',[mdl '/PWMout'], ...
    'Position',[250 60 310 100], ...
    'VariableName','pwm','SaveFormat','Array');
add_line(mdl,'PWM/1','PWMout/1');

%% 2) NOT 门（产生 1-pwm）
add_block('simulink/Math Operations/Unary Minus',[mdl '/U1'], ...
    'Position',[250 160 290 190]);
add_block('simulink/Commonly Used Blocks/Constant',[mdl '/C1'], ...
    'Position',[60 210 110 240],'Value','1');
add_block('simulink/Math Operations/Add',[mdl '/NOT'], ...
    'Position',[350 180 420 240],'Inputs','+-');
add_line(mdl,'PWM/1','U1/1');
add_line(mdl,'C1/1','NOT/1');
add_line(mdl,'U1/1','NOT/2');

%% 3) 电感电流支路
% dIL/dt = (Vin*pwm)/L + (-vC)*not_pwm/L
% -vC 来自电容电压反馈（vC 为负，所以 -vC 为正贡献）
add_block('simulink/Commonly Used Blocks/Constant',[mdl '/VinC'], ...
    'Position',[60 310 110 340],'Value','Vin');
add_block('simulink/Commonly Used Blocks/Product',[mdl '/P1'], ...
    'Position',[280 290 340 350],'Inputs','2');
add_block('simulink/Commonly Used Blocks/Product',[mdl '/P2'], ...
    'Position',[280 390 340 450],'Inputs','2');
add_block('simulink/Math Operations/Add',[mdl '/S1'], ...
    'Position',[420 310 480 400],'Inputs','++');
add_block('simulink/Commonly Used Blocks/Gain',[mdl '/G1'], ...
    'Position',[520 320 580 380],'Gain','1/L');
add_block('simulink/Continuous/Integrator',[mdl '/INTL'], ...
    'Position',[620 320 680 380],'InitialCondition','0');
add_block('simulink/Sinks/To Workspace',[mdl '/iLO'], ...
    'Position',[730 320 790 360],'VariableName','iL','SaveFormat','Array');

add_line(mdl,'VinC/1','P1/1');
add_line(mdl,'PWM/1','P1/2');
add_line(mdl,'NOT/1','P2/1');
add_line(mdl,'P1/1','S1/1');
add_line(mdl,'P2/1','S1/2');
add_line(mdl,'S1/1','G1/1');
add_line(mdl,'G1/1','INTL/1');
add_line(mdl,'INTL/1','iLO/1');

%% 4) 电容电压支路
% dVC/dt = -iL*not_pwm/C - VC/(R*C)
add_block('simulink/Commonly Used Blocks/Product',[mdl '/P3'], ...
    'Position',[280 510 340 570],'Inputs','2');
add_block('simulink/Commonly Used Blocks/Gain',[mdl '/G2'], ...
    'Position',[280 630 360 670],'Gain','-1/(R*C)');
add_block('simulink/Math Operations/Add',[mdl '/S2'], ...
    'Position',[420 540 480 640],'Inputs','++');
add_block('simulink/Continuous/Integrator',[mdl '/INTC'], ...
    'Position',[620 560 680 620],'InitialCondition','0');
add_block('simulink/Sinks/To Workspace',[mdl '/vCO'], ...
    'Position',[730 560 790 600],'VariableName','vC','SaveFormat','Array');
add_block('simulink/Commonly Used Blocks/Scope',[mdl '/Scope'], ...
    'Position',[730 630 800 690]);

add_line(mdl,'INTL/1','P3/1');
add_line(mdl,'NOT/1','P3/2');
add_line(mdl,'S2/1','INTC/1');
add_line(mdl,'INTC/1','G2/1');
add_line(mdl,'P3/1','S2/1');
add_line(mdl,'G2/1','S2/2');
add_line(mdl,'INTC/1','vCO/1');
add_line(mdl,'INTC/1','Scope/1');

%% 5) vC 反馈到电感支路 P2
% P2 第二输入接 vC（负值），与 NOT 相乘得 -vC*not_pwm
add_line(mdl,'INTC/1','P2/2');

%% 自动布局
Simulink.BlockDiagram.arrangeSystem(mdl);

%% 保存
save_system(mdl);
fprintf('✅ Buck-Boost Simulink 模型已创建：%s.slx\n', ...
    fullfile(pwd, [mdl '.slx']));
close_system(mdl);
end
