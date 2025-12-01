function load_constants()
    % Параметры двигателя
    motor.R = 0.8;              % Сопротивление, Ом
    motor.L = 0.0001;           % Индуктивность, Гн
    motor.Kt = 0.275;           % Коэффициент момента
    motor.Ke = 36.548;          % Коэффициент скорости
    motor.J = 0.36;             % Момент инерции, кг*м²
    
    % Параметры редуктора
    gear.ratio = 175;           % Передаточное отношение
    gear.J = 0.001;             % Момент инерции редуктора
    
    % Параметры люльки
    cradle.mass = 4000;         % Масса, кг
    cradle.wheel_radius = 0.24; % Радиус шкива, м
    cradle.target_velocity = 0.45; % Целевая скорость, м/с
    
    % Параметры ПИД-регулятора (из лабы 5)
    pid.Kp = 8;
    pid.Ki = 0.73;
    pid.Kd = 1.3;
    pid.N = 5.2;
    
    % Сохранение в workspace
    assignin('base', 'motor', motor);
    assignin('base', 'gear', gear);
    assignin('base', 'cradle', cradle);
    assignin('base', 'pid', pid);
    
    fprintf('✅ Константы проекта загружены:\n');
    fprintf('   - motor: параметры двигателя\n');
    fprintf('   - gear: параметры редуктора\n');
    fprintf('   - cradle: параметры люльки\n');
    fprintf('   - pid: параметры ПИД-регулятора\n');
end