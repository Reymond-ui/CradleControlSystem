function [test_passed, results] = test_overshoot()
% ТЕСТ 2: ПЕРЕРЕГУЛИРОВАНИЕ
% Цель: Проверить что перерегулирование не превышает допустимое значение

    fprintf('=== ТЕСТ 2: ПЕРЕРЕГУЛИРОВАНИЕ ===\n');
    
    % ЯВНЫЕ ПАРАМЕТРЫ ТЕСТА
    MAX_ALLOWED_OVERSHOOT = 0.15;          % Максимальное перерегулирование (10%)
    SIMULATION_TIME = 50;                  % Время симуляции [с]
    
    fprintf('Параметры теста:\n');
    fprintf('• Макс. перерегулирование: %.1f%%\n', MAX_ALLOWED_OVERSHOOT*100);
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
    
    % --- АНАЛИЗ ПЕРЕРЕГУЛИРОВАНИЯ ---
    fprintf('\n--- АНАЛИЗ ПЕРЕРЕГУЛИРОВАНИЯ ---\n');
    
    % Находим максимальную скорость (перерегулирование)
    max_speed = max(speed);
    overshoot = (max_speed - target_velocity) / target_velocity;
    
    % Находим время достижения максимума
    [~, max_index] = max(speed);
    max_time = t(max_index);
    
    fprintf('Максимальная скорость: %.3f м/с (время: %.2f с)\n', max_speed, max_time);
    fprintf('Перерегулирование: %.2f%%\n', overshoot * 100);
    
    % Ассесмент: Перерегулирование
    test_passed = overshoot <= MAX_ALLOWED_OVERSHOOT;
    
    if test_passed
        fprintf('✅ АССЕСМЕНТ ПРОЙДЕН: ');
        fprintf('Перерегулирование %.2f%% ≤ %.1f%%\n', overshoot * 100, MAX_ALLOWED_OVERSHOOT * 100);
    else
        fprintf('❌ АССЕСМЕНТ НЕ ПРОЙДEN: ');
        fprintf('Перерегулирование %.2f%% > %.1f%%\n', overshoot * 100, MAX_ALLOWED_OVERSHOOT * 100);
    end
    
    % Построение графика
    figure('Name', 'Тест 2: Перерегулирование', 'Position', [150, 150, 900, 700]);
    
    % Основной график скорости
    subplot(2,1,1);
    plot(t, speed, 'b-', 'LineWidth', 2);
    hold on;
    yline(target_velocity, 'r--', 'LineWidth', 1);
    yline(max_speed, 'm-', 'LineWidth', 1, 'Label', 'Максимальная скорость');
    yline(target_velocity * (1 + MAX_ALLOWED_OVERSHOOT), 'g--', 'LineWidth', 1, 'Label', 'Допуск перерегулирования','LabelVerticalAlignment','bottom');
    xline(max_time,  'k--', 'LineWidth', 1, 'Label', ' ', 'LabelVerticalAlignment','bottom','LabelHorizontalAlignment','center')
    % Отмечаем точку максимума
    plot(max_time, max_speed, 'ro', 'MarkerSize', 5, 'MarkerFaceColor', 'red');
    
    xlabel('Время, с');
    ylabel('Скорость, м/с');
    title('Тест 2: Анализ перерегулирования системы');
    legend('Скорость люльки', 'Location', 'best');
    grid on;
    
    % Текстовая информация под графиком
    subplot(2,1,2);
    axis off;
    
    info_str = {
        sprintf('Целевая скорость: %.3f м/с', target_velocity),
        sprintf('Максимальная скорость: %.3f м/с', max_speed),
        sprintf('Время достижения максимума: %.2f с', max_time),
        sprintf('Перерегулирование: %.2f%%', overshoot * 100),
        sprintf('Допустимое перерегулирование: %.1f%%', MAX_ALLOWED_OVERSHOOT * 100),
        '',
        sprintf('Результат теста: %s', string(test_passed))
    };
    
    % Выводим текст красным если тест не пройден, зеленым если пройден
    if test_passed
        text_color = [0, 0.5, 0]; % темно-зеленый
    else
        text_color = [0.8, 0, 0]; % красный
    end
    
    text(0.1, 0.9, info_str, 'FontSize', 12, 'VerticalAlignment', 'top', ...
         'FontName', 'Courier', 'Color', text_color, 'FontWeight', 'bold');
    
    results.t = t;
    results.speed = speed;
    results.max_speed = max_speed;
    results.max_time = max_time;
    results.overshoot = overshoot;
    results.target_velocity = target_velocity;
    
    fprintf('\n--- ИТОГ ТЕСТА 2 ---\n');
    if test_passed
        fprintf('✅ ТЕСТ 2 ПРОЙДЕН УСПЕШНО\n');
    else
        fprintf('❌ ТЕСТ 2 НЕ ПРОЙДЕН\n');
    end
end