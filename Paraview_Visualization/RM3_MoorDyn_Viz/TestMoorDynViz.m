classdef TestMoorDynViz < matlab.unittest.TestCase
    
    properties
        OriginalDefault
        testDir
        h5Dir = '../../_Common_Input_Files/RM3/hydroData/'
        h5Name = 'rm3.h5'
        outName = 'rm3.out'
    end    
    
    methods (Access = 'public')        
        function obj = TestMoorDynViz
            obj.testDir = fileparts(mfilename('fullpath'));
        end
    end
    
    methods (TestMethodSetup)
        function killPlots (~)
            set(0,'DefaultFigureVisible','off');
        end
    end
    
    methods(TestClassSetup)
        function captureVisibility(testCase)
            testCase.OriginalDefault = get(0,'DefaultFigureVisible');
        end
        function checkMoorDynInstall(testCase)            
            % Check for MoorDyn
            assumeEqual(testCase,                           ...
                        exist("MoorDyn_caller", "file"), 2, ...
                        "MoorDyn is not installed");
        end
        function runBemio(testCase)
            cd(testCase.h5Dir);
            if isfile(testCase.h5Name)
                fprintf('runBemio skipped, *.h5 already exists\n')
            else
                bemio
            end
            cd(testCase.testDir)
        end
        function simulationSettingsForTest(testCase)
            d = dir('**/wecsimInputFile.m');
            files = strcat({d(:).folder},filesep,{d(:).name});
            for file = files
                fid = fopen(file, 'a');
                fprintf(fid, '%s', 'simu.endTime = 1;');
                fprintf(fid, '%s', 'simu.explorer = off;');
                fclose(fid);
            end
        end
    end
    
    methods(TestClassTeardown)
        function checkVisibilityRestored(testCase)
            set(0,'DefaultFigureVisible',testCase.OriginalDefault);
            testCase.assertEqual(get(0,'DefaultFigureVisible'),     ...
                                 testCase.OriginalDefault);
        end        
        function removeVTK(testCase)
            folderPath = fullfile(testCase.testDir, 'vtk');
            if exist(folderPath, 'dir')
                rmdir(folderPath, 's');
            end
        end        
    end
    
    methods(Test)        
        function testParaview_Visualization_RM3_MoorDyn_Viz(testCase)
%             assumeError(testCase,                               ...
%                         @() run("wecSim"),                      ...
%                         'Simulink:Engine:CallbackEvalErr',      ...
%                         'Expected failure');
            wecSim
        end        
    end    
end
