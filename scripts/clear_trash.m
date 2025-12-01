function clear_trash()
    % Remove all trash from folder
    
    fprintf('Очистка временных файлов...\n');
    
    % Удаление временных файлов компиляции
    if exist('slprj', 'dir')
        rmdir('slprj', 's');
        fprintf('Удалена папка slprj\n');
    end
    
    % Удаление SLXC-файлов
    slxcFiles = dir('**/*.slxc');
    for i = 1:length(slxcFiles)
        delete(fullfile(slxcFiles(i).folder, slxcFiles(i).name));
    end
    if ~isempty(slxcFiles)
        fprintf('Удалено %d .slxc файлов\n', length(slxcFiles));
    end
    
    % Удаление других временных файлов
    tempFiles = {'*.asv', '*.m~', '*_old*', '*.autosave'};
    deleted_count = 0;
    for i = 1:length(tempFiles)
        files = dir(tempFiles{i});
        for j = 1:length(files)
            delete(files(j).name);
            deleted_count = deleted_count + 1;
        end
    end
    
    if deleted_count > 0
        fprintf('Удалено %d временных файлов\n', deleted_count);
    end
    
    % Закрытие всех моделей
    close_system([], 0);
    
    fprintf('Очистка завершена\n');
end