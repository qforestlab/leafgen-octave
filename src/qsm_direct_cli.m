function qsm_direct_cli(configPath)
% Invoke with: qsm_direct_cli('path/config.json')

% Include the LeafGen source directory in the search path
addpath(genpath(fileparts(mfilename('fullpath'))))

    if nargin ~= 1
        error('Usage: qsm_direct_cli(configFile)')
    end
    if ~isfile(configPath)
        error('Configuration file not found: %s', configPath)
    end

    config = load_config(configPath);

    [Leaves,~] = generate_foliage_qsm_direct(config.QSM, ...
        config.targetDistributions,config.leafProperties, ...
        config.totalLeafArea,config.optionalArgs{:});

    precision = 5;
    Leaves.export_geometry('OBJ',true,config.outputLeavesFile,precision);
end

function config = load_config(configPath)
    config = jsondecode(fileread(configPath));
    requireFields(config,{'qsmInputFile','leafProperties', ...
        'targetDistributions','totalLeafArea','outputLeavesFile', ...
        'preventIntersections','overSamplingFactor','leafDirection', ...
        'leaflessBranchInds', ...
        }, 'configuration')
    requireFields(config.leafProperties, ...
        {'vertices','triangles','petioleLengthLimits'},'leafProperties')
    requireFields(config.leafDirection,{},'leafDirection')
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
    TargetDistributions.fun_pLODinc = str2func(sprintf('@(h,d,c) %s', pLODinc));
    TargetDistributions.fun_pLODaz = str2func(sprintf('@(h,d,c) %s', pLODaz));
    TargetDistributions.fun_pLSD = str2func(sprintf('@(h,d,c) %s', pLSD));
    config.targetDistributions = TargetDistributions;
    config.leafProperties = LeafProperties;

    leafDirection = config.leafDirection;
    
    % Handle the arugments that needs to be passed as varargin
    hasPetioleDistribution = ...
        isfield(leafDirection,'petioleDirectionDistribution');
    hasPhyllotaxis = isfield(leafDirection,'phyllotaxis');
    if hasPetioleDistribution == hasPhyllotaxis
        error(['leafDirection must contain exactly one of ' ...
               '"petioleDirectionDistribution" or "phyllotaxis".'])
    end

    optionalArgs = {'preventintersections',config.preventIntersections, ...
                    'oversamplingFactor',config.overSamplingFactor, 'leaflessbranchinds',config.leaflessBranchInds};
    if hasPetioleDistribution
        petioleDistribution = leafDirection.petioleDirectionDistribution;
        if ~ischar(petioleDistribution)
            error(['leafDirection.petioleDirectionDistribution must be ' ...
                   'a MATLAB/Octave expression string.'])
        end
        optionalArgs(end+1:end+2) = ...
            {'petioledirectiondistribution', ...
             str2func(sprintf('@(x,len,rad,inc,az) %s', ...
                              petioleDistribution))};
    else
        optionalArgs(end+1:end+2) = {'phyllotaxis',leafDirection.phyllotaxis};
    end

    config.optionalArgs = optionalArgs;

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
