classdef TestOSWECNonLinearViz < matlab.unittest.TestCase
    
    properties
        OriginalDefault
        testDir
        h5Dir = '../../_Common_Input_Files/OSWEC/hydroData/'
        h5Name = 'oswec.h5'
        outName = 'oswec.out'
    end
        
    methods (Access = 'public')        
        function obj = TestOSWECNonLinearViz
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
            try rmdir(fullfile(testCase.testDir, 'vtk'), 's'); end
        end        
    end
    
    methods(Test)        
        function testParaview_Visualization_OSWEC_NonLinear_Viz(testCase)
            wecSim
        end        
    end    
end
