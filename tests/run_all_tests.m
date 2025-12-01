function run_all_tests()
% RUN_ALL_TESTS Запуск всех тестов проекта управления приводом подъема люльки
% Запускает три основных теста и выводит сводный отчет

    fprintf('\n═══════════════════════════════════════════════\n');
    fprintf('🚀 ПОЛНЫЙ ТЕСТ СИСТЕМЫ УПРАВЛЕНИЯ ЛЮЛЬКОЙ\n');
    fprintf('═══════════════════════════════════════════════\n\n');

    % Инициализация результатов
    test_results = struct();
    overall_success = true;
    
    fprintf('Начало комплексного тестирования...\n\n');
    
    % --- ТЕСТ 1: Время стабилизации ---
    fprintf('▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬\n');
    fprintf('ТЕСТ 1: ВРЕМЯ СТАБИЛИЗАЦИИ\n');
    fprintf('▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬\n');
    
    try
        [test1_passed, results1] = test_settling_time();
        test_results.test1.passed = test1_passed;
        test_results.test1.results = results1;
        overall_success = overall_success && test1_passed;
        fprintf('\n✓ Тест 1 завершен\n');
    catch ME
        fprintf('❌ ОШИБКА в Тесте 1: %s\n', ME.message);
        test_results.test1.passed = false;
        test_results.test1.error = ME.message;
        overall_success = false;
    end
    
    % --- ТЕСТ 2: Перерегулирование ---
    fprintf('\n▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬\n');
    fprintf('ТЕСТ 2: ПЕРЕРЕГУЛИРОВАНИЕ\n');
    fprintf('▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬\n');
    
    try
        [test2_passed, results2] = test_overshoot();
        test_results.test2.passed = test2_passed;
        test_results.test2.results = results2;
        overall_success = overall_success && test2_passed;
        fprintf('\n✓ Тест 2 завершен\n');
    catch ME
        fprintf('❌ ОШИБКА в Тесте 2: %s\n', ME.message);
        test_results.test2.passed = false;
        test_results.test2.error = ME.message;
        overall_success = false;
    end
    
    % --- ТЕСТ 3: Устойчивость ---
    fprintf('\n▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬\n');
    fprintf('ТЕСТ 3: УСТОЙЧИВОСТЬ\n');
    fprintf('▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬\n');
    
    try
        [test3_passed, results3] = test_stability();
        test_results.test3.passed = test3_passed;
        test_results.test3.results = results3;
        overall_success = overall_success && test3_passed;
        fprintf('\n✓ Тест 3 завершен\n');
    catch ME
        fprintf('❌ ОШИБКА в Тесте 3: %s\n', ME.message);
        test_results.test3.passed = false;
        test_results.test3.error = ME.message;
        overall_success = false;
    end
    
    % --- СВОДНЫЙ ОТЧЕТ ---
    fprintf('\n═══════════════════════════════════════════════\n');
    fprintf('📊 СВОДНЫЙ ОТЧЕТ ПО ТЕСТИРОВАНИЮ\n');
    fprintf('═══════════════════════════════════════════════\n\n');
    
    % Детализация результатов
    fprintf('РЕЗУЛЬТАТЫ ТЕСТОВ:\n');
    fprintf('─────────────────────────────────────────────\n');
    
    % Тест 1
    if isfield(test_results, 'test1') && isfield(test_results.test1, 'passed')
        status1 = get_test_status(test_results.test1.passed);
        fprintf('1. Время стабилизации: %s\n', status1);
        if test_results.test1.passed && isfield(test_results.test1, 'results')
            fprintf('   ╰─ Время: %.2f с (допуск: ≤%.1f с)\n', ...
                   test_results.test1.results.settling_time, 5.5);
        end
    else
        fprintf('1. Время стабилизации: ❌ ОШИБКА ВЫПОЛНЕНИЯ\n');
    end
    
    % Тест 2
    if isfield(test_results, 'test2') && isfield(test_results.test2, 'passed')
        status2 = get_test_status(test_results.test2.passed);
        fprintf('2. Перерегулирование:   %s\n', status2);
        if test_results.test2.passed && isfield(test_results.test2, 'results')
            fprintf('   ╰─ Перерегулирование: %.2f%% (допуск: ≤%.1f%%)\n', ...
                   test_results.test2.results.overshoot * 100, 10.0);
        end
    else
        fprintf('2. Перерегулирование:   ❌ ОШИБКА ВЫПОЛНЕНИЯ\n');
    end
    
    % Тест 3
    if isfield(test_results, 'test3') && isfield(test_results.test3, 'passed')
        status3 = get_test_status(test_results.test3.passed);
        fprintf('3. Устойчивость:        %s\n', status3);
        if test_results.test3.passed && isfield(test_results.test3, 'results')
            fprintf('   ╰─ Отклонение: %.2f%% (допуск: ≤%.1f%%)\n', ...
                   test_results.test3.results.stability_error * 100, 5.0);
        end
    else
        fprintf('3. Устойчивость:        ❌ ОШИБКА ВЫПОЛНЕНИЯ\n');
    end
    
    fprintf('─────────────────────────────────────────────\n');
    
    % Итоговый результат
    fprintf('\n🎯 ИТОГОВЫЙ РЕЗУЛЬТАТ: ');
    if overall_success
        fprintf('✅ ВСЕ ТЕСТЫ ПРОЙДЕНЫ УСПЕШНО!\n\n');
        fprintf('   Система управления приводом подъема люльки\n');
        fprintf('   соответствует всем предъявленным требованиям.\n');
    else
        fprintf('❌ ТРЕБУЕТСЯ ДОРАБОТКА СИСТЕМЫ\n\n');
        fprintf('   Некоторые характеристики системы не соответствуют\n');
        fprintf('   установленным требованиям. Необходима настройка ПИД-регулятора.\n');
    end
    
    % Статистика
    passed_count = 0;
    total_count = 0;
    
    if isfield(test_results, 'test1') && isfield(test_results.test1, 'passed')
        total_count = total_count + 1;
        if test_results.test1.passed, passed_count = passed_count + 1; end
    end
    if isfield(test_results, 'test2') && isfield(test_results.test2, 'passed')
        total_count = total_count + 1;
        if test_results.test2.passed, passed_count = passed_count + 1; end
    end
    if isfield(test_results, 'test3') && isfield(test_results.test3, 'passed')
        total_count = total_count + 1;
        if test_results.test3.passed, passed_count = passed_count + 1; end
    end
    
    fprintf('\n📈 СТАТИСТИКА: %d/%d тестов пройдено (%.0f%%)\n', ...
           passed_count, total_count, (passed_count/total_count)*100);
    
    fprintf('\n═══════════════════════════════════════════════\n');
    fprintf('Тестирование завершено: %s\n', datestr(now, 'dd.mm.yyyy HH:MM:SS'));
    fprintf('═══════════════════════════════════════════════\n\n');
    
    % Сохранение результатов
    assignin('base', 'test_results', test_results);
    fprintf('💾 Результаты тестов сохранены в переменную ''test_results''\n');
end

function status_str = get_test_status(passed)
% Вспомогательная функция для форматирования статуса теста
    if passed
        status_str = '✅ ПРОЙДЕН';
    else
        status_str = '❌ НЕ ПРОЙДЕН';
    end
end