function quick_test()
% QUICK_TEST Быстрый запуск всех тестов с минимальным выводом

    fprintf('\n⚡ БЫСТРЫЙ ТЕСТ СИСТЕМЫ УПРАВЛЕНИЯ ЛЮЛЬКОЙ\n\n');
    
    results = [];
    
    % Запуск тестов
    try
        [test1, res1] = test_settling_time();
        results.test1 = test1;
        fprintf('Тест 1: %s\n', get_quick_status(test1));
    catch
        results.test1 = false;
        fprintf('Тест 1: ❌ ОШИБКА\n');
    end
    
    try
        [test2, res2] = test_overshoot();
        results.test2 = test2;
        fprintf('Тест 2: %s\n', get_quick_status(test2));
    catch
        results.test2 = false;
        fprintf('Тест 2: ❌ ОШИБКА\n');
    end
    
    try
        [test3, res3] = test_stability();
        results.test3 = test3;
        fprintf('Тест 3: %s\n', get_quick_status(test3));
    catch
        results.test3 = false;
        fprintf('Тест 3: ❌ ОШИБКА\n');
    end
    
    % Итог
    all_passed = results.test1 && results.test2 && results.test3;
    fprintf('\nИТОГ: %s\n', get_quick_status(all_passed));
end

function status = get_quick_status(passed)
    if passed
        status = '✅';
    else
        status = '❌';
    end
end