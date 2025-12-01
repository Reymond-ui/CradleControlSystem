function [test_passed, results] = test_stability()
% ТЕСТ 3: УСТОЙЧИВОСТЬ
% Цель: Проверить что система устойчива после стабилизации

    fprintf('\n=== ТЕСТ 3: УСТОЙЧИВОСТЬ ===\n');
    
    % ЯВНЫЕ ПАРАМЕТРЫ ТЕСТА
    STABILITY_TOLERANCE = 0.05;            % Допуск устойчивости (5%)
    SIMULATION_TIME = 6000;                  % Время симуляции [с]
    
    fprintf('Параметры теста:\n');
    fprintf('• Допуск устойчивости: ±%.1f%%\n', STABILITY_TOLERANCE*100);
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
    
    % --- АНАЛИЗ УСТОЙЧИВОСТИ ---
    fprintf('\n--- АНАЛИЗ УСТОЙЧИВОСТИ ---\n');
    
    % Находим момент стабилизации
    speed_tolerance = 0.05;
    speed_upper_limit = target_velocity * (1 + speed_tolerance);
    speed_lower_limit = target_velocity * (1 - speed_tolerance);
    in_tolerance = (speed >= speed_lower_limit) & (speed <= speed_upper_limit);
    
    % Находим момент окончательной стабилизации
    settling_index = [];
    for i = 1:length(in_tolerance)
        if all(in_tolerance(i:end))
            settling_index = i;
            break;
        end
    end
    
    if isempty(settling_index)
        fprintf('⚠ Система не стабилизировалась полностью, анализируем последнюю треть данных\n');
        % Если система не стабилизировалась полностью, анализируем последнюю треть
        settling_index = round(length(speed) * 2/3);
        settling_time = t(settling_index);
        fprintf('Анализ устойчивости с момента: %.2f с\n', settling_time);
    else
        settling_time = t(settling_index);
        fprintf('✓ Система стабилизировалась в момент: %.2f с\n', settling_time);
    end
    
    % Анализируем только данные ПОСЛЕ стабилизации
    stability_data = speed(settling_index:end);
    stability_time = t(settling_index:end);
    
    stability_mean = mean(stability_data);
    stability_std = std(stability_data);
    stability_error = abs(stability_mean - target_velocity) / target_velocity;
    
    fprintf('Период анализа устойчивости: %.1f с\n', stability_time(end) - stability_time(1));
    fprintf('Средняя скорость после стабилизации: %.3f м/с\n', stability_mean);
    fprintf('Стандартное отклонение: ±%.4f м/с\n', stability_std);
    fprintf('Отклонение от целевой: %.2f%%\n', stability_error * 100);
    
    % Ассесмент: Устойчивость
    test_passed = stability_error <= STABILITY_TOLERANCE;
    
    if test_passed
        fprintf('✅ АССЕСМЕНТ ПРОЙДЕН: ');
        fprintf('Отклонение %.2f%% ≤ %.1f%%\n', stability_error * 100, STABILITY_TOLERANCE * 100);
    else
        fprintf('❌ АССЕСМЕНТ НЕ ПРОЙДЕН: ');
        fprintf('Отклонение %.2f%% > %.1f%%\n', stability_error * 100, STABILITY_TOLERANCE * 100);
    end
    
    % Построение графика
    figure('Name', 'Тест 3: Устойчивость', 'Position', [200, 200, 900, 700]);
    
    % Основной график скорости
    subplot(2,1,1);
    plot(t, speed, 'b-', 'LineWidth', 2);
    hold on;
    yline(target_velocity, 'r--', 'LineWidth', 2, 'Label', 'Целевая скорость','LabelVerticalAlignment','bottom');
    
    % Закрашиваем область устойчивого режима
    fill([settling_time, t(end), t(end), settling_time], ...
         [min(speed), min(speed), max(speed), max(speed)], ...
         'g', 'FaceAlpha', 0.1, 'EdgeColor', 'none');
    
    xline(settling_time, 'k-', 'LineWidth', 2, 'Label', 'Начало анализа устойчивости','LabelVerticalAlignment','bottom');
    
    % Показываем среднюю скорость в устойчивом режиме (темно-фиолетовый)
    yline(stability_mean, 'Color', [0.5, 0.0, 0.5], 'LineWidth', 2, 'Label', 'Средняя скорость', ...
          'LineStyle', '-');
    
    xlabel('Время, с');
    ylabel('Скорость, м/с');
    title('Тест 3: Анализ устойчивости системы');
    legend('Скорость люльки', 'Location', 'best');
    grid on;
    
    % Текстовая информация под графиком
    subplot(2,1,2);
    axis off;
    
    info_str = {
        sprintf('Целевая скорость: %.3f м/с', target_velocity),
        sprintf('Начало анализа устойчивости: %.2f с', settling_time),
        sprintf('Средняя скорость после стабилизации: %.3f м/с', stability_mean),
        sprintf('Отклонение от целевой: %.2f%%', stability_error * 100),
        sprintf('Стандартное отклонение: ±%.4f м/с', stability_std),
        sprintf('Допуск устойчивости: ±%.1f%%', STABILITY_TOLERANCE * 100),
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
    results.settling_time = settling_time;
    results.stability_mean = stability_mean;
    results.stability_std = stability_std;
    results.stability_error = stability_error;
    results.target_velocity = target_velocity;
    
    fprintf('\n--- ИТОГ ТЕСТА 3 ---\n');
    if test_passed
        fprintf('✅ ТЕСТ 3 ПРОЙДЕН УСПЕШНО\n');
    else
        fprintf('❌ ТЕСТ 3 НЕ ПРОЙДЕН\n');
    end
end