function export_scopes(sim_time)
    modelName = 'ConstructionCradleControl';
    open_system(modelName);
    if nargin > 0
        set_param(modelName, 'StopTime', num2str(sim_time));
    end
    sim(modelName);
    scopes = find_system(modelName, 'BlockType', 'Scope');
    scopePath = scopes{1};
    open_system(scopePath);
    
end