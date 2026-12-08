% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Get table header
function [header, strData] = getHeader(app)

    strData = [];

    if app.pxMode
        unit = 'px';
        unit2 = 'px';
    else
        unit = 'mm';
        unit2 = 'mm2';
    end

    % Primary mode
    if ~app.CMmodeCheckBox.Value

        header = {'imagePath', 'cropped', 'imageHeight', 'imageWidth', 'SSleftX', 'SSleftY', 'SSrightX', 'SSrightY', 'unit', 'AODloc', ...
                  'antCorneaLength', 'postCorneaLength', 'CCTapex', 'leftAOD', 'rightAOD', 'leftTISA', 'rightTISA', 'ACD', 'LV', 'SSD', 'PD', ...
                  'leftIrisArea', 'rightIrisArea', 'leftIrisCurv', 'rightIrisCurv', 'RIcorrection', 'cornea_n', 'AH_n', 'CL_n', 'detectionFailures'};
        header = cellstr(header);

        % Save paths
        [~,D,~] = fileparts(app.filePath);
        app.fileName = strcat(D, '.jpg');
        saveDirExcel = fullfile(app.savePathDir, 'AS-primary', 'excel');
        if ~exist(saveDirExcel, 'dir'), mkdir(saveDirExcel); end
        app.savePathExcel = char(fullfile(saveDirExcel, [char(app.ts) '_results.xlsx']));
        saveDirVisual = fullfile(app.savePathDir, 'AS-primary', 'visualisations');
        if ~exist(saveDirVisual, 'dir'), mkdir(saveDirVisual); end
        app.savePathVisual = char(fullfile(saveDirVisual, app.fileName));

        % Table data for each row
        if ~app.batchProcessing

            strData = {'Anterior | posterior cornea arc length', sprintf('%.2f | %.2f %s', app.CORupArcLength, app.CORlwArcLength, unit);
                       'Central corneal thickness' , sprintf('%.2f %s', app.CCT, unit);
                       'Left | right angle opening distance', sprintf('%.2f | %.2f %s', app.leftAOD, app.rightAOD, unit);
                       'Left | right Trabecular-iris space area', sprintf('%.2f | %.2f %s', app.leftTISA, app.rightTISA, unit2);
                       'Anterior chamber depth', sprintf('%.2f %s', app.ACD, unit);
                       'Lens vault (+ indicates anterior lens is above spur-to-spur line)', sprintf('%.2f %s', app.LV, unit);
                       'Spur-to-spur distance', sprintf('%.2f %s', app.SSdistance, unit);
                       'Pupil diameter', sprintf('%.2f %s', app.pupilDiameter, unit);
                       'Left | right iris area', sprintf('%.2f | %.2f %s', app.leftIrisArea, app.rightIrisArea, unit2);
                       'Left | right iris curvature (+ indicates anterior bowing)', sprintf('%.2f | %.2f %s', app.leftIrisCurvature, app.rightIrisCurvature, unit)};

        end

    % Ancillary mode
    elseif app.CMmodeCheckBox.Value

        header  = {'imagePath', 'cropped', 'imageHeight', 'imageWidth', 'SSx', 'SSy', 'unit', 'AODloc', 'TISA', 'AOD', 'CMlength', 'SClength', 'CMT25p', ...
                   'CMT50p', 'CMT75p', 'CMT1mm', 'CMT2mm', 'CMT3mm', 'CMT4mm', 'CMT5mm', 'CMT6mm', 'CMT7mm', 'SCT25p', 'SCT50p', 'SCT75p', 'SCT1mm', 'SCT2mm', ...
                   'SCT3mm', 'SCT4mm', 'SCT5mm', 'SCT6mm', 'SCT7mm', 'RIcorrection', 'CM_n', 'SC_n', 'cornea_n', 'AH_n', 'CL_n', 'detectionFailures'};
        header = cellstr(header);

        % Save paths
        [~,D,~] = fileparts(app.filePath);
        app.fileName = strcat(D, '.jpg');
        saveDirExcel = fullfile(app.savePathDir, 'AS-CM', 'excel');
        if ~exist(saveDirExcel, 'dir'), mkdir(saveDirExcel); end
        app.savePathExcel = char(fullfile(saveDirExcel, [char(app.ts) '_results.xlsx']));
        saveDirVisual = fullfile(app.savePathDir, 'AS-CM', 'visualisations');
        if ~exist(saveDirVisual, 'dir'), mkdir(saveDirVisual); end   
        app.savePathVisual = char(fullfile(saveDirVisual, app.fileName));

        % Table data for each row
        if ~app.batchProcessing

            % Common rows (exclude TISA and AOD for now)
            rows = {'Abbreviations:', 'CMT, ciliary muscle thickness; SCT, scleral thickness; SS, scleral spur'; 
                    'Ciliary muscle arc length', sprintf('%.2f %s', app.CMarcLength, unit);
                    'CMT 25% | 50% | 75% of arc length (magenta lines)', sprintf('%.2f | %.2f | %.2f %s', app.CMthks(1), app.CMthks(2), app.CMthks(3), unit);
                    'Scleral arc length', sprintf('%.2f %s', app.SCarcLength, unit);
                    'SCT 25% | 50% | 75% of arc length (magenta lines)', sprintf('%.2f | %.2f | %.2f %s', app.SCthks(1), app.SCthks(2), app.SCthks(3), unit)};

            % TISA and AOD
            if app.pxMode
                tisaVal = 'Not measured when pixel spacing is unknown';
                aodVal  = 'Not measured when pixel spacing is unknown';
            else
                tisaVal = sprintf('%.3f %s', app.TISA, unit2);
                aodVal  = sprintf('%.2f %s', app.AOD, unit);
            end
            rows = [rows; {'Trabecular-iris space area', tisaVal}; {'Angle opening distance', aodVal}];

            % Per-mm distance labels and values: labels always shown; values depend on pxMode
            cmDistLabel = ['CMT ' strtrim(sprintf('%.0f | ', 1:app.maxCMmm)) ' mm from SS (blue lines)'];
            scDistLabel = ['SCT ' strtrim(sprintf('%.0f | ', 1:app.maxSCmm)) ' mm from SS (blue lines)'];
            if app.pxMode
                cmDistVals = 'Not measured when pixel spacing is unknown';
                scDistVals = 'Not measured when pixel spacing is unknown';
            else
                cmDistVals = [strjoin(cellstr(compose('%.2f', app.CMthks(4:3+app.maxCMmm))), ' | ') ' ' unit];
                scDistVals = [strjoin(cellstr(compose('%.2f', app.SCthks(4:3+app.maxSCmm))), ' | ') ' ' unit];
            end

            % Insert CM per-mm row after first two rows and SC per-mm after SC arc length row
            rows = [rows(1:2,:); {cmDistLabel, cmDistVals}; rows(3:end,:)];
            scIdx = find(strcmp(rows(:,1), 'Scleral arc length'));
            rows = [rows(1:scIdx+1,:); {scDistLabel, scDistVals}; rows(scIdx+2:end,:)];
            strData = rows;

        end
        
    end
    
end