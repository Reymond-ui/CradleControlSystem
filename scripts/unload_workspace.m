function unload_workspace()
    % Очистка рабочего пространства от переменных проекта
    
    fprintf('Очистка рабочего пространства...\n');
    
    % Список переменных проекта для удаления (правильный формат)
    project_variables = {
        'motor', 'gear', 'cradle', 'pid', ...
        'simOut', 'yout', 'tout', ...
        'outcontrol_signal', 'outerror_signal', 'outspeed', ...
        'ControlSignal_Logger', 'Error_Logger', 'Speed_Logger'
    };
    
    % Удаляем переменные
    for i = 1:length(project_variables)
        if evalin('base', sprintf('exist(''%s'', ''var'')', project_variables{i}))
            evalin('base', sprintf('clear %s', project_variables{i}));
            fprintf('Удалена переменная: %s\n', project_variables{i});
        end
    end
    
    % Закрытие всех моделей Simulink
    close_system([], 0);
    
    fprintf('Рабочее пространство очищено\n');
end