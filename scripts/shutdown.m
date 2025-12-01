function shutdown()
    % Деинициализация проекта
    clc
    fprintf('Деинициализация проекта Cradle Control System...\n');
    clear_trash;
    % Очистка workspace
    unload_workspace;
    
    % Удаление добавленных путей
    remove_project_paths();
    
    % Очистка временных файлов
    
    
    fprintf('Проект Cradle Control System деинициализирован\n');
end

function remove_project_paths()
    % Удаление путей проекта из MATLAB path
    
    project_folders = {
        'scripts',
        'models', 
        'tests',
        'documentation'
    };
    
    for i = 1:length(project_folders)
        if exist(project_folders{i}, 'dir')
            rmpath(genpath(project_folders{i}));
            fprintf('Удален путь: %s\n', project_folders{i});
        end
    end
end