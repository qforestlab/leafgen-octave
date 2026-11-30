#!/usr/bin/octave-cli -qf
% mycmd.m  — invoke as: leafgen_qsm_direct path/qsm.mat path/config.json

% Include the LeafGen source directory in the search path
addpath(genpath(pwd))




function config = load_config(configPath)
    config = jsondecode(fileread(configPath));
    requireFields(config,{'qsmInputFile','leafProperties', ...
        'targetDistributions','totalLeafArea','outputLeavesFile', ...
        }, 'configuration')
    requireFields(config.leafProperties, ...
        {'vertices','triangles','petioleLengthLimits'},'leafProperties')
    requireFields(config.targetDistributions, ...
        {'dTypeLADDh','pLADDh','dTypeLADDd','pLADDd', ...
        'dTypeLADDc','pLADDc','dTypeLODinc','pLODinc', ...
        'dTypeLODaz','pLODaz','dTypeLSD','pLSD'}, ...
        'targetDistributions')

    config.QSM = importdata(config.qsmInputFile);
            
    LeafProperties = config.leafProperties;
    TargetDistributions = config.targetDistributions;
    pLODinc = TargetDistributions.pLODinc;
    pLODaz = TargetDistributions.pLODaz;
    pLSD = TargetDistributions.pLSD;
    TargetDistributions.fun_pLODinc = @(h,d,c) pLODinc;
    TargetDistributions.fun_pLODaz = @(h,d,c) pLODaz;
    TargetDistributions.fun_pLSD = @(h,d,c) pLSD;
    config.targetDistributions = TargetDistributions;
    config.leafProperties = LeafProperties;

    fprintf('Loaded configuration:\n');
    disp(config);
end

function requireFields(value,requiredFields,objectName)
    if ~isstruct(value) || ~isscalar(value)
        error('The %s configuration must be a JSON object.',objectName)
    end
    for iField = 1:numel(requiredFields)
        if ~isfield(value,requiredFields{iField})
            error('The %s configuration is missing "%s".', ...
                objectName,requiredFields{iField})
        end
    end
end

function main()
    if numel(argv()) < 1
    error('usage: leafgen_qsm_direct <configFile>');
    end

    configPath = argv(){1};
    if ~isfile(configPath)
    error('Configuration file not found: %s', configPath);
    end

    config = load_config(configPath);


    [Leaves,QSMbc] = generate_foliage_qsm_direct(config.QSM,config.targetDistributions, ...
                                                config.leafProperties,config.totalLeafArea);

    precision = 5                                             
    % Exporting to obj files
    Leaves.export_geometry('OBJ',true,config.outputLeavesFile,precision);

end 

main()