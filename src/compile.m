sourceDir = fileparts(mfilename('fullpath'));
outputDir = fullfile(sourceDir,'build');

if ~isfolder(outputDir)
    mkdir(outputDir);
end

addpath(genpath(sourceDir));
mcc('-m',fullfile(sourceDir,'qsm_direct_cli.m'), ...
    '-d',outputDir,'-o','leafgen_qsm_direct');