% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Compute spur-to-spur distance
function getSSD(app)

    try

        % Spur-to-spur distance
        leftSS = app.corrSS(1,:);
        rightSS = app.corrSS(end,:);
        dx = (leftSS(1) - rightSS(1)) * app.mmPerPxWidth;
        dy = (leftSS(2) - rightSS(2)) * app.mmPerPxHeight;
        app.SSdistance = sqrt((dx)^2 + (dy)^2);

    catch

        app.SSdistance = NaN;

    end

end