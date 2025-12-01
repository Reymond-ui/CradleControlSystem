function [test_passed, results] = test_settling_time()
% ТЕСТ 1: ВРЕМЯ СТАБИЛИЗАЦИИ СИСТЕМЫ
% Цель: Проверить, что система достигает целевой скорости за заданное время

    fprintf('=== ТЕСТ 1: ВРЕМЯ СТАБИЛИЗАЦИИ СИСТЕМЫ ===\n');
    
    % ЯВНЫЕ ПАРАМЕТРЫ ТЕСТА
    REQUIRED_SETTLING_TIME = 20;      % Требуемое время стабилизации [с]
    SETTLING_TIME_TOLERANCE = 0.5;     % Допуск по времени [с]
    SPEED_TOLERANCE = 0.05;            % Допуск по скорости (5%)
    SIMULATION_TIME = 50;              % Время симуляции [с]
    
    fprintf('Параметры теста:\n');
    fprintf('• Требуемое время стабилизации: %.1f ± %.1f с\n', REQUIRED_SETTLING_TIME, SETTLING_TIME_TOLERANCE);
    fprintf('• Допуск по скорости: ±%.1f%%\n', SPEED_TOLERANCE*100);
    fprintf('• Время симуляции: %.1f с\n', SIMULATION_TIME);
    
    % Загрузка констант
    if ~evalin('base', 'exist(''cradle'', ''var'')')
        load_constants();
    end
    
    target_velocity = evalin('base', 'cradle.target_velocity');
    
    % Запуск модели
    fprintf('\nЗапуск модели ConstructionCradleControl...\n');
    try
        simOut = sim('ConstructionCradleControl', 'StopTime', num2str(SIMULATION_TIME));
        fprintf('✓ Модель успешно запущена\n');
    catch ME
        fprintf('❌ Ошибка запуска модели: %s\n', ME.message);
        test_passed = false;
        results = [];
        return;
    end
    
    % Извлечение данных
    t = simOut.tout;
    speed = [];
    
    if ~isempty(simOut.logsout)
        try
            speed = simOut.logsout.getElement('speed').Values.Data;
            fprintf('✓ Данные получены из logsout\n');
        catch
            fprintf('❌ Не удалось найти сигнал speed в logsout\n');
            test_passed = false;
            results = [];
            return;
        end
    end
    
    % Расчет времени стабилизации (после перерегулирования)
    speed_upper_limit = target_velocity * (1 + SPEED_TOLERANCE);
    speed_lower_limit = target_velocity * (1 - SPEED_TOLERANCE);
    
    % Находим момент, когда система ВХОДИТ в допуск и НЕ ВЫХОДИТ из него
    in_tolerance = (speed >= speed_lower_limit) & (speed <= speed_upper_limit);
    
    % Ищем первый момент, после которого система постоянно в допуске
    settling_index = [];
    for i = 1:length(in_tolerance)
        if all(in_tolerance(i:end))
            settling_index = i;
            break;
        end
    end
    
    if isempty(settling_index)
        settling_time = NaN;
        fprintf('❌ Система не стабилизировалась в допуске за время симуляции\n');
    else
        settling_time = t(settling_index);
        fprintf('✓ Время стабилизации: %.2f с\n', settling_time);
    end
    
    % --- АССЕСМЕНТ ---
    fprintf('\n--- ВЫПОЛНЕНИЕ АССЕСМЕНТА ---\n');
    
    max_settling_time = REQUIRED_SETTLING_TIME + SETTLING_TIME_TOLERANCE;
    
    if ~isnan(settling_time) && settling_time <= max_settling_time
        fprintf('✅ АССЕСМЕНТ ПРОЙДЕН: ');
        fprintf('Время стабилизации %.2f с ≤ %.1f с\n', settling_time, max_settling_time);
        assessment_passed = true;
    else
        fprintf('❌ АССЕСМЕНТ НЕ ПРОЙДЕН: ');
        if isnan(settling_time)
            fprintf('Система не стабилизировалась за время симуляции\n');
        else
            fprintf('Время стабилизации %.2f с > %.1f с\n', settling_time, max_settling_time);
        end
        assessment_passed = false;
    end
    
    % Построение графика
    figure('Name', 'Тест 1: Время стабилизации', 'Position', [100, 100, 900, 700]);
    
    % Основной график скорости
    subplot(2,1,1);
    plot(t, speed, 'b-', 'LineWidth', 2);
    hold on;
    yline(target_velocity, 'r--', 'LineWidth', 1);
    yline(speed_upper_limit, 'g.', 'LineWidth', 1, 'Label', 'Верхний допуск');
    yline(speed_lower_limit, 'g.', 'LineWidth', 1, 'Label', 'Нижний допуск','LabelVerticalAlignment','bottom');
    
    if ~isnan(settling_time)
        xline(settling_time, 'm-', 'LineWidth', 1, 'Label', sprintf('Стабилизация: %.2f с', settling_time),'LabelVerticalAlignment','bottom','LabelHorizontalAlignment','center');
        xline(max_settling_time, 'k--', 'LineWidth', 1, 'Label', 'Макс. допустимое время', 'LabelVerticalAlignment','bottom','LabelHorizontalAlignment','center');
        
        % Закрашиваем область после стабилизации
        fill([settling_time, t(end), t(end), settling_time], ...
             [speed_lower_limit, speed_lower_limit, speed_upper_limit, speed_upper_limit], ...
             'g', 'FaceAlpha', 0.1, 'EdgeColor', 'none');
    end
    
    xlabel('Время, с');
    ylabel('Скорость, м/с');
    title('Тест 1: Время стабилизации системы');
    legend('Скорость люльки', 'Location', 'best');
    grid on;
    
    % Текстовая информация под графиком
    subplot(2,1,2);
    axis off;
    
    info_str = {
        sprintf('Целевая скорость: %.3f м/с', target_velocity),
        sprintf('Время стабилизации: %.2f с', settling_time),
        sprintf('Максимальное допустимое время: %.1f с', max_settling_time),
        sprintf('Допуск по скорости: ±%.1f%%', SPEED_TOLERANCE * 100),
        sprintf('Допуск по времени: ±%.1f с', SETTLING_TIME_TOLERANCE),
        '',
        sprintf('Результат теста: %s', string(assessment_passed))
    };
    
    % Выводим текст красным если тест не пройден, зеленым если пройден
    if assessment_passed
        text_color = [0, 0.5, 0]; % темно-зеленый
    else
        text_color = [0.8, 0, 0]; % красный
    end
    
    text(0.1, 0.9, info_str, 'FontSize', 12, 'VerticalAlignment', 'top', ...
         'FontName', 'Courier', 'Color', text_color, 'FontWeight', 'bold');
    
    test_passed = assessment_passed;
    results.t = t;
    results.speed = speed;
    results.settling_time = settling_time;
    results.target_velocity = target_velocity;
    
    fprintf('\n--- ИТОГ ТЕСТА 1 ---\n');
    if test_passed
        fprintf('✅ ТЕСТ 1 ПРОЙДЕН УСПЕШНО\n');
    else
        fprintf('❌ ТЕСТ 1 НЕ ПРОЙДЕН\n');
    end
end