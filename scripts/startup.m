function startup()
    % Инициализация проекта Cradle Control System
    clc;
    fprintf('Инициализация проекта Cradle Control System...\n');
    
    % Добавление путей к папкам проекта
    add_project_paths();
    
    % Загрузка констант проекта
    load_constants;
    
    % Отображение информации о проекте
    show_project_info();
    
    fprintf('---Проект успешно инициализирован---\n');
end

function add_project_paths()
    % Добавление путей проекта в MATLAB path
    
    project_folders = {
        'scripts',
        'models', 
        'tests',
        'documentation'
    };
    
    for i = 1:length(project_folders)
        if exist(project_folders{i}, 'dir')
            addpath(genpath(project_folders{i}));
            fprintf('-Добавлен путь: %s\n', project_folders{i});
        else
            fprintf('(!)Папка не найдена: %s\n', project_folders{i});
        end
    end
end

function show_project_info()
    % Отображение информации о проекте
    
    fprintf('\n=== ИНФОРМАЦИЯ О ПРОЕКТЕ ===\n');
    fprintf('Модель: ConstructionCradleControl.slx\n');
    fprintf('Система: Управление приводом подъема люльки\n');
    fprintf('Группа: СМ11-51Б\n');
    fprintf('Студент: Желтяков Т.А.\n');
    fprintf('==============================\n\n');
    
    % Показ доступных моделей
    if exist('models', 'dir')
        model_files = dir('models/*.slx');
        if ~isempty(model_files)
            fprintf('Доступные модели:\n');
            for i = 1:length(model_files)
                fprintf('  - %s\n', model_files(i).name);
            end
        end
    end
    
end