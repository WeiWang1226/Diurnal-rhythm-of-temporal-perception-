                                 clc;                                                                
clear;                                                       
try                 
    
    
    %%
    inform=inputdlg({'Subject Number','Name','Sequence','Clock'});
    title = 'Exp infor'; % The title of the dialog box
    Sequence=str2double(inform{3});
    Clock=str2double(inform{4});
    Time= str2double(datestr(now,'HHMMSS'));
    %     header = {'Sequence' 'Clock' 'Time' 'TrialNo' 'ISI'  'RT' 'Correctness'};
    %     datafile = cell2table(data, 'VariableNames', header);
    datafile=strcat('Results/','PVT_prac_',inform{4},'_',inform{1},'_',inform{2},'.dat');
    mSave =strcat('Results/','PVT_prac_',inform{4},'_',inform{1},'_',inform{2});
    xSave = strcat('Results/','PVT_prac_',inform{4},'_',inform{1},'_',inform{2},'.csv');
    fp=fopen(datafile,'wt');
    
    HideCursor;
    Screen('Preference','SkipSyncTests', 1);             
    %     HideCursor;
    [win,wrect] = Screen('OpenWindow',0,[0 0 0]);
    FlipIntv = Screen('GetFlipInterval',win);
    slack = FlipIntv / 2;
    wwidth = wrect(3);
    wheight = wrect(4);
    wx = wwidth / 2;
    wy = wheight / 2;
    monitorWidth = 80*wrect(3)/sqrt(wrect(3)^2+wrect(4)^2); %cm, temporally
    vdis = 57; %visual distance, temporally
    pixCm = wwidth / monitorWidth; %pixel(s) per cm
    
    %----------get key code---------
    KbName('UnifyKeyNames');
    space = KbName('space');
    quit = KbName('q');
    %%
    % Load pictures
    exp_instruction = Screen('MakeTexture', win, imread('pic/exp_instruction.tiff'));
    exp_end = Screen('MakeTexture', win, imread('pic/exp_end.tiff'));
    % Display instruction
    Screen('DrawTexture', win, exp_instruction, []);
    Screen('Flip', win);
    KbStrokeWait;
    StartT=Screen('Flip', win);
    t1= StartT;
    TrialN=1;
    % Experimental data
    isi=0;
    rt=0;
    correctness=0; % Hit = 1, False alarm =  2, Miss =  3
    results = cell(60, 7);
    numberKeys          = [KbName('1!') KbName('2@') KbName('3#') KbName('4$') KbName('5%') ];
    Vasdata= cell(20,4);
    %%
    while 1
        Screen('TextSize',win,40);
        Screen('DrawText',win,num2str(0), wx, wy,[0 128 0]);
        ts= Screen('Flip',win);
        t0= ts;      
        while 1
            Screen('TextSize',win,40);
            Screen('DrawText',win,num2str((ts+FlipIntv-t0)*1000),wx, wy,[0 128 0]);
            ts = Screen('Flip',win, ts+FlipIntv);
            [KeyIsDown,Second,KeyCode] = KbCheck;
            if KeyIsDown
                WaitSecs(1);
                 if KeyCode(space)
                rt= (ts+FlipIntv-t0)*1000;
                if rt<=100          
                    correctness= 2; %false
                elseif rt>=500
                    correctness =3;% miss
                else
                    correctness=1; % correct
                end
                ts = Screen('Flip',win, ts+FlipIntv);
                isi=unifrnd(1,9);
                WaitSecs(isi);
            end
            if KeyCode(quit)
                Screen('CloseAll');
                return
            end
           
                fprintf(fp,'%d %d %6d %d %5.4f %5.4f %d\n',...
                    [Sequence Clock Time TrialN isi  rt correctness]);
                results{TrialN, 1}  = Sequence;
                results{TrialN, 2}  = Clock;
                results{TrialN, 3}  = Time;
                results{TrialN, 4}  = TrialN;
                results{TrialN, 5}  = isi;
                results{TrialN, 6} = rt;
                results{TrialN, 7} = correctness;
                save(mSave, 'results');
                csvwrite(xSave, results);
                % Put all data to a table object
                header = {'TaskSequence', 'Clock', 'Time', 'TrialN',...
                    'isi', 'rt', 'correctness'};
                result_table = cell2table(results, 'VariableNames', header  );
                % Create a csv file with header to save data
                exp_data = strcat('Results/','PVT-H_prac_',inform{4},'_',inform{1},'_',inform{2},'.csv');
                writetable(result_table, exp_data);
                break
            end
            
        end
        t1 = GetSecs;
        TrialN= TrialN+1;                                                                                                                                                                                                                                                                          
        if t1-StartT >= 180                                                                                                                                    
            T= t1-StartT
            for n=1:4
                vas_img  = imread(strcat('VAS/VAS',num2str(n),'.jpg'));
                VAS_tex  = Screen('MakeTexture', win, vas_img);
                Screen('DrawTexture',win,VAS_tex,[]);
                Screen ('Flip',win);
                WaitSecs(0.5);
                [~, keyCode] = KbWait;
                while keyCode(numberKeys) == 0
                    [~, keyCode] = KbWait;
                end
                whichkey = KbName(keyCode);        
                Vasdata{1,n}= whichkey(1);
            end
            % Put all data to a table object
            header = {'Cognitive demand', 'Mental effort', 'Physical effort', 'Energy'};
            data_table = cell2table(Vasdata, 'VariableNames', header);
            
            % Create a csv file to save data
            exp_data = strcat('Results/', 'VASpvt_prac_',inform{4},'_',inform{1},'_',inform{2},'.csv');
            writetable(data_table, exp_data);
            for i = 1:round(1 / FlipIntv)
                Screen('DrawTexture', win, exp_end, []);
                Screen('Flip', win);
            end
            WaitSecs(3);
            Screen('CloseAll')
            fclose('all');
            return
        end
    end
    
catch ME                                                            
    %     save(mSave, 'results');
    %     csvwrite(xSave, results);
    Screen('CloseAll')
    fclose('all');
    ShowCursor;
    lasterr
end