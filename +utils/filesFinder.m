% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Scan for compatible files (DICOM, png, jpg) within selectedDir
function [finalPathsList, displayNames] = filesFinder(selectedDir) 

    % Find all non-empty subfolders
    listOfFolderNames = strsplit(genpath(selectedDir), pathsep);
    listOfFolderNames = listOfFolderNames(~cellfun("isempty", listOfFolderNames));

    % Loop through all non-empty subfolders
    finalPathsList = {};
    for i = 1:numel(listOfFolderNames)

        folderName = listOfFolderNames{i};

        % Look for files with '.dcm', '.ex.dcm', '.png', '.jpg', '.jpeg' (function is insensitive to casing) extensions
        files = [dir(char(fullfile(folderName, '*.dcm')));
                 dir(char(fullfile(folderName, '*.ex.dcm')));
                 dir(char(fullfile(folderName, '*.png')));
                 dir(char(fullfile(folderName, '*.jpg')));
                 dir(char(fullfile(folderName, '*.jpeg')))];

        if ~isempty(files)
            for j = 1:numel(files)
                finalPathsList{end+1} = fullfile(files(j).folder, files(j).name);
            end
        end

    end

    % Remove duplicates
    [~, idx] = unique(string(finalPathsList), 'stable');
    finalPathsList = finalPathsList(idx);

    % Get the shortest unique paths to use as display names
    nFiles = numel(finalPathsList);
    
    % Split full paths
    parts = cell(nFiles,1);
    for i = 1:nFiles
        parts{i} = strsplit(finalPathsList{i}, filesep);
    end
    displayNames = cellfun(@(x)x{end}, parts, 'UniformOutput', false);
    level = 1;
    while numel(unique(displayNames)) < nFiles
        [~,~,idx] = unique(displayNames);
        for k = unique(idx)'
            dup = find(idx == k);
            if numel(dup) > 1
                for j = dup'
                    p = parts{j};
                    if level < numel(p)
                        displayNames{j} = fullfile(p{end-level}, displayNames{j});
                    end
                end
            end
        end
        level = level + 1;
    end
    
end

