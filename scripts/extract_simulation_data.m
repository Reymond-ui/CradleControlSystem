function [t, speed] = extract_simulation_data(simOut)
% Извлечение данных симуляции с обработкой ошибок

    t = simOut.tout;
    speed = [];
    
    % Пробуем разные источники данных
    if ~isempty(simOut.logsout)
        try
            speed = simOut.logsout.getElement('speed').Values.Data;
            fprintf('✓ Данные получены из logsout\n');
            return;
        catch
            % Пробуем другие возможные имена
            possible_names = {'Velocity', 'velocity', 'Speed', 'out_speed', 'yout'};
            for i = 1:length(possible_names)
                try
                    speed = simOut.logsout.getElement(possible_names{i}).Values.Data;
                    fprintf('✓ Данные получены из logsout (%s)\n', possible_names{i});
                    return;
                catch
                    continue;
                end
            end
        end
    end
    
    if isempty(speed) && isfield(simOut, 'yout') && ~isempty(simOut.yout)
        try
            speed = simOut.yout(:,1);
            fprintf('✓ Данные получены из yout\n');
            return;
        catch
        end
    end
    
    if isempty(speed)
        fprintf('❌ Не удалось найти данные о скорости\n');
        fprintf('   Доступные сигналы в logsout: ');
        if ~isempty(simOut.logsout)
            fprintf('%s\n', strjoin(simOut.logsout.getElementNames, ', '));
        else
            fprintf('нет\n');
        end
    end
end