classdef TestPTOSimRM3 < matlab.unittest.TestCase
    
    properties
        OriginalDefault
        testDir
        h5Dir = '../../_Common_Input_Files/RM3/hydroData/'
        h5Name = 'rm3.h5'
        outName = 'rm3.out'
    end    
    
    methods (Access = 'public')        
        function obj = TestPTOSimRM3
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
    
    methods(TestMethodTeardown)
        function returnHome(testCase)
            cd(testCase.testDir)
        end
    end
    
    methods(TestClassTeardown)        
        function checkVisibilityRestored(testCase)
            set(0,'DefaultFigureVisible',testCase.OriginalDefault);
            testCase.assertEqual(get(0,'DefaultFigureVisible'),     ...
                                 testCase.OriginalDefault);
        end
    end
    
    methods(Test)        
        function testRM3_cHydraulic_PTO(testCase)
            cd('RM3_cHydraulic_PTO')
            wecSim
        end        
        function testRM3_DD_PTO(testCase)
            cd('RM3_DD_PTO')
            wecSim
        end               
    end    
end
