                  去    q                                   clc;                                       
clear all;                                                                                                                                      
close all;                      
try
    %%        Collect subject's information
    inform=inputdlg({'Subject ID:','Name','Sequence','Clock'});    % collect participant ID.
    Sequence=str2double(inform{3});
    Clock=str2double(inform{4});
    Time= str2double(datestr(now,'HHMMSS'));                                                                               
    datafile=strcat('data/','prac_ReP_',inform{4},'_',inform{2},'.dat'); % generate the data file name.
    mSave =strcat('data/','Prac_ReP_',inform{4},'_',inform{2});
    xSave = strcat('data/','Prac_ReP_',inform{4},'_',inform{2},'.csv');
    fp=fopen(datafile,'wt');
    HideCursor;
    %% set besic parameters
    KbName('UnifyKeyNames');
    Screen('Preference', 'SkipSyncTests', 1);                                    
    [wPtr,rect]=Screen('OpenWindow',0);
    white=WhiteIndex(wPtr);
    black=BlackIndex(wPtr);
    spacekey=KbName('space');
    
    quit=KbName('q');
    [y,fs]=audioread('warning.wav');   % read in sound file for warning.
    
    monitorwidth=47.5; % monitor width in cm. key parameter            
    xresolution=rect(3);
    yresolution=rect(4);
    refresh=59; % refresh=Screen('FrameRate', wPtr);     % refresh rate in Hz.
    vdistance=57; % visual distance in cm.  key parameter
    pxlpdeg=(xresolution*vdistance*tan(pi/180))/monitorwidth; % pixels per degree.
    crossm=cross(0.05,0.8,pxlpdeg,[0 0 0],[255 255 255]); % read in file for fixation point
    cross=Screen('MakeTexture',wPtr,crossm);  % original cross matrix with width and length in degrees as input.
    
    angle=[-7 -21]';     % eccentricity in degrees.
    ccuesize=1;                
    cuesize=1;                % cue size in degrees.
    tarsize=1;                % target size in degrees.
    ccuepxl=round(ccuesize*pxlpdeg);
    centerx=xresolution/2+(xresolution*vdistance*tan(angle*pi/180))/monitorwidth;
    centery=ones(size(angle,1),1)*(yresolution/2);
    cuepxl=[cuesize*pxlpdeg cuesize*pxlpdeg]';
    tarpxl=[tarsize*pxlpdeg tarsize*pxlpdeg]';
    cuepxl=round(cuepxl);
    tarpxl=round(tarpxl);
    cuerect=[centerx-cuepxl/2 centery-cuepxl/2 centerx+cuepxl/2 centery+cuepxl/2];
    cuerect=round(cuerect);
    tarrect=[centerx-tarpxl/2 centery-tarpxl/2 centerx+tarpxl/2 centery+tarpxl/2];
    tarrect=round(tarrect);
    results = cell(40, 12);
    numberKeys          = [KbName('1!') KbName('2@') KbName('3#') KbName('4$') KbName('5%') ];
    Vasdata= cell(20,4);
    %% Main experiment
    % Load pictures
    Screen('FillRect',wPtr,black);
    exp_instruction = Screen('MakeTexture', wPtr, imread('pic/exp_instruction.tiff'));
    % Display instruction
    Screen('DrawTexture', wPtr, exp_instruction,[]);
    Screen(wPtr,'Flip');
    KbWait;
    Screen('FillRect',wPtr,black);
    when=Screen('Flip',wPtr);
    while KbCheck ; end
    
    % below is the trial loop
    trialArray=repmat([1 2 3 4]',15,1);
    trialOrder=Shuffle(trialArray);
    
    for i=1:30                                                                                                                                                                                    
        correct=1;
        SessionCode=fix((i-1)/5)+1;
        trialCode=trialOrder(i);      
        condflag=trialCode-1;
        eccen=mod(fix(condflag/2),2); % eccen=0, means -7; eccen=1, means -21
        cueloc=cuerect(eccen+1,:);
        tarloc=tarrect(eccen+1,:);
        if mod(trialCode,2)==0
            duration=4.5;
        else
            duration=1.5;
        end
        % present stimuli
        Screen('DrawTexture',wPtr,cross);
        when=Screen('Flip',wPtr,when+1); % ITI=1s
        Screen('DrawTexture',wPtr,cross);
        Screen('FrameRect',wPtr,[255 255 255],cueloc,4);
        when=Screen('Flip',wPtr,when+1);   % show fixation cross, ITI=1s
%         Screen('DrawTexture',wPtr,cross);
%         when=Screen('Flip',wPtr,when+0.5); % IsI=0.5s
        Screen('DrawTexture',wPtr,cross);
        Screen('FillRect',wPtr,[255 255 255],tarloc);
        [VBLTime, OnsetTime, FlipTime]=Screen('Flip',wPtr,when+duration); % Standard duration
        % record response 
        while 1
            [KeyIsDown, KeyTime, KeyCode]=KbCheck;      
            if KeyIsDown
                Screen('FillRect',wPtr,black);
                when=Screen('Flip',wPtr);
                break;
            end
        end
        if KeyIsDown
            rt=(KeyTime-OnsetTime)*1000;
            err=rt-duration*1000;
            if KeyCode(quit)
                Screen('CloseAll');
                ShowCursor;
            end
        elseif ~KeyIsDown
            rt=10;
            correct=0;
        end
        while KbCheck ; end
        % write in data file
        fprintf(fp,'%d %d %6d %d %d %3.1f %d %d %5.4f %5.4f %5.4f %5.4f\n',...
            [Sequence Clock Time SessionCode trialCode duration eccen correct VBLTime OnsetTime rt err]);
        results{i, 1}  = Sequence;
        results{i, 2}  = Clock;
        results{i, 3}  = Time;
        results{i, 4}  = SessionCode;
        results{i, 5}  = trialCode;
        results{i, 6} = duration;
        results{i, 7}  = eccen;
        results{i, 8} = correct;
        results{i, 9} = VBLTime;
        results{i, 10} = OnsetTime;
        results{i, 11} = rt;
        results{i, 12} = err;
        save(mSave, 'results');
        csvwrite(xSave, results);
        % Put all data to a table object
        header = {'TaskSequence', 'Clock', 'Time','Session','TrialCode',...
            'duration', 'eccen','correctness','VBLTime','OnsetTime','rt', 'err'};
        result_table = cell2table(results, 'VariableNames', header);
        % Create a csv file with header to save data
        exp_data = strcat('data/','PracReP-H_',inform{4},'_',inform{2},'.csv');
        writetable(result_table, exp_data);
        % set resting time
        if ~mod(i,5)&&i~=20 
            Screen('TextSize',wPtr,24);
            Screen('DrawText',wPtr,'Take a rest!',200,360,white);
            Screen('Flip',wPtr);
            WaitSecs(10); % rest for 20s
            sound(y,fs);
            Screen('DrawText',wPtr,'Strike space key to continue!',200,360,white);
            Screen('Flip',wPtr);
            KbWait;
            Screen('FillRect',wPtr,black);
            when=Screen('Flip',wPtr);
        end
        while KbCheck ; end
    end
    for n=1:4
        vas_img  = imread(strcat('VAS/VAS',num2str(n),'.jpg'));
        VAS_tex  = Screen('MakeTexture', wPtr, vas_img);
        Screen('DrawTexture',wPtr,VAS_tex,[]);
        Screen ('Flip',wPtr);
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
    exp_data = strcat('data/', 'VASrepro_',inform{4},'_',inform{2},'.csv');
    writetable(data_table, exp_data);
    Screen('TextSize',wPtr,24);
    Screen('DrawText',wPtr,'Thanks!Goodbye!',200,360,white);
    Screen(wPtr,'Flip');
    WaitSecs(1);
catch ME
    Screen('CloseAll');
    ShowCursor;
    fprintf(['ERROR: in line ', num2str(ME.stack.line), ', ', ME.message,'\n'])
end
fclose('all');
Screen('CloseAll');
ShowCursor;
                                                                                         
                                                                                     