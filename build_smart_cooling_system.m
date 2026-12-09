clc; clear; close all;
bdclose('all');

model = 'Smart_Cooling_System';
if exist([model '.slx'], 'file')
    delete([model '.slx']);
end
new_system(model);
open_system(model);
set_param(model, 'Location', [100 100 1100 650]);

C = 500;
H = 2;
Kfan = 30;

Kp = 0.15;
Ki = 0.003;

add_block('simulink/Sources/Constant', [model '/Reference_Temperature'], ...
    'Value', '5', 'Position', [30 70 80 100]);
add_block('simulink/Math Operations/Sum', [model '/Error'], ...
    'Inputs', '+-', 'Position', [150 70 175 110]);
add_block('simulink/Continuous/PID Controller', [model '/PI_Controller'], ...
    'P', num2str(Kp), 'I', num2str(Ki), 'D', '0', 'Position', [230 70 330 110]);
add_block('simulink/Discontinuities/Saturation', [model '/Fan_Limit'], ...
    'UpperLimit', '1', 'LowerLimit', '0', 'Position', [380 70 430 110]);
add_block('simulink/Math Operations/Gain', [model '/Fan_Cooling'], ...
    'Gain', num2str(Kfan), 'Position', [480 70 550 110]);
add_block('simulink/Sources/Step', [model '/Heat_Disturbance'], ...
    'Time', '1', 'Before', '0', 'After', '20', 'Position', [380 220 430 250]);
add_block('simulink/Math Operations/Sum', [model '/Net_Heat'], ...
    'Inputs', '+-', 'Position', [600 160 625 210]);
add_block('simulink/Continuous/Transfer Fcn', [model '/Thermal_System'], ...
    'Numerator', '[1]', 'Denominator', mat2str([C H]), 'Position', [680 150 800 200]);
add_block('simulink/Sinks/Scope', [model '/Temperature_Scope'], ...
    'Position', [900 140 940 180]);
add_block('simulink/Sinks/To Workspace', [model '/Temperature_Data'], ...
    'VariableName', 'temperature_data', 'Position', [900 220 1000 250]);

add_line(model, 'Reference_Temperature/1', 'Error/2',             'autorouting', 'on');
add_line(model, 'Error/1',                 'PI_Controller/1');
add_line(model, 'PI_Controller/1',         'Fan_Limit/1');
add_line(model, 'Fan_Limit/1',             'Fan_Cooling/1');
add_line(model, 'Heat_Disturbance/1',      'Net_Heat/1',          'autorouting', 'on');
add_line(model, 'Fan_Cooling/1',           'Net_Heat/2',          'autorouting', 'on');
add_line(model, 'Net_Heat/1',              'Thermal_System/1');
add_line(model, 'Thermal_System/1',        'Error/1',             'autorouting', 'on');
add_line(model, 'Thermal_System/1',        'Temperature_Scope/1', 'autorouting', 'on');
add_line(model, 'Thermal_System/1',        'Temperature_Data/1',  'autorouting', 'on');

set_param(model, 'StopTime', '2000', 'Solver', 'ode45');
save_system(model);

out = sim(model);
open_system([model '/Temperature_Scope']);
open_system(model);

ts = out.get('temperature_data');
figure('Name', 'Smart Cooling System Response', 'Color', 'w');
plot(ts.Time, ts.Data, 'b', 'LineWidth', 2); hold on;
yline(5, '--r', 'Target Temperature (5 deg C)', 'LineWidth', 1.5);
grid on;
title('Smart Cooling System Response');
xlabel('Time (Seconds)');
ylabel('Temperature Rise (Degree C)');
legend('Actual Temperature', 'Target Temperature', 'Location', 'southeast');
