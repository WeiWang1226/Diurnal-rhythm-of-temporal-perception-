clc;
clear;
sca;
try
    % Preliminary stuff
    % Clear Matlab/Octave window:
    clc;
    % Reseed randomization 4   6
    rand('state', sum(100*clock));
    
    % check for Opengl compatibility, abort otherwise:
    AssertOpenGL;
    
    % General information about subject and session
    subNo = input('Subject number: ');
    clock = input('Clock: ');
    date  = str2double(datestr(now,'yyyymmdd'));
    time  = str2double(datestr(now,'HHMMSS'));
    
    % Get information about the screen and set general things
    Screen('Preference', 'SuppressAllWarnings',0);
    Screen('Preference', 'SkipSyncTests', 0);
    screens       = Screen('Screens');
    if length(screens) > 1
        error('Multi display mode not supported.');
    end
    rect          = Screen('Rect',0);
    screenRatio   = rect(3)/rect(4);
    pixelSizes    = Screen('PixelSizes', 0);
    startPosition = round([rect(3)/2, rect(4)/2]);
    HideCursor;
    
    % Experimental variables
    % Number of trials etc.
    numOfBlocks         = 3;
    targetsPerBlock     = 18;
    nonTargetsPerBlock  = 42; % + n
    trialsPerBlock = nonTargetsPerBlock + targetsPerBlock + 1;
    nTrial         = trialsPerBlock*numOfBlocks;
    totalNTrial        = sum(nTrial);
    
    % Output files
    datafilename = strcat('results/gng_',num2str(subNo),'_',num2str(clock),'_',num2str(date),'.dat'); % name of data file to write to
    mSave        = strcat('results/gng_',num2str(subNo),'_',num2str(clock),'_',num2str(date),'.mat'); % name of another data file to write to (in .mat format)
    mSaveALL     = strcat('results/gng_',num2str(subNo),'_',num2str(clock),'_',num2str(date),'_all.mat'); % name of another data file to write to (in .mat format)
    xSave        = strcat('results/gng_',num2str(subNo),'_',num2str(clock),'_',num2str(date),'.csv'); % name of another data file to write to (in .csv format)
    % Checks for existing result file to prevent accidentally overwriting
    % files from a previous subject/session (except for subject numbers > 99):
    if subNo<99 && fopen(datafilename, 'rt')~=-1
        fclose('all');
        error('Result data file already exists! Choose a different subject number.');
    else
        datafilepointer = fopen(datafilename,'wt'); % open ASCII file for writing
    end
    
    % Temporal variables
    ISI                 = 0.7;
    stimDuration        = 0.5;
    
    % Experimental data
    RT                  = zeros(1, totalNTrial)-99;
    response            = zeros(1, totalNTrial)+99;
    correctness         = zeros(1, totalNTrial)+99; % Hit = 1, False alarm =  2, Miss =  3,  Correct rejection = 4
    results             = cell(totalNTrial, 13); % SubNo, date, time, trial, stim, level, block, rightAnswer, response, correctness, RT, StimulusOnsetTime1, StimulusEndTime1, trial length
    numberKeys          = [KbName('1!') KbName('2@') KbName('3#') KbName('4$') KbName('5%') ];
    Vasdata= cell(20,4);
    
    % Colors
    bgColor             = [0 0 0];
    
    % Creating screen etc.
    try
        [myScreen, rect]    = Screen('OpenWindow', 0, bgColor);
    catch
        try
            [myScreen, rect]    = Screen('OpenWindow', 0, bgColor);
        catch
            try
                [myScreen, rect]    = Screen('OpenWindow', 0, bgColor);
            catch
                try
                    [myScreen, rect]    = Screen('OpenWindow', 0, bgColor);
                catch
                    [myScreen, rect]    = Screen('OpenWindow', 0, bgColor);
                end
            end
        end
    end
    center              = round([rect(3) rect(4)]/2);
    
    % Keys and responses
    KbName('UnifyKeyNames');
    %     space               = KbName('space');
    space       = KbName('space');
    escKey=KbName('q');
    % Loading stimuli and making texture
    [trialList, blocks] = gngCreateTrialList(trialsPerBlock ,targetsPerBlock, numOfBlocks);
    images              = {};
    stimuli             = {};
    for i = 1:12
        images{i}  = imread(strcat('stimuli/Stim_',num2str(i),'.png'));
        stimuli{i} = Screen('MakeTexture', myScreen, images{i});
    end
    
    % Message for introdution
    FirstIntro=Screen ('MakeTexture', myScreen,imread('intro/exp_instruction.tiff'));
    % Experimental loop
    for trial = 1:length(trialList)
        % Block and n-back information
        if trial == 1 % Shows introduction
            Screen('DrawTexture',myScreen,FirstIntro,[]);
            Screen ('Flip',myScreen);
            [responseTime, keyCode] = KbWait;
            while keyCode(space) == 0
                [responseTime, keyCode] = KbWait;
            end
        end
        if trial == 1 || blocks(trial) ~= blocks(trial-1)
            if  blocks(trial) == 1
                % Start block
                TileN = imread(strcat('intro/Blocksintro_',num2str(blocks(trial)),'.tiff'));
                TileNtex=Screen('MakeTexture', myScreen, TileN);
                Screen('DrawTexture',myScreen,TileNtex,[]);
                Screen('Flip', myScreen);
                WaitSecs(0.5);
                [~, keyCode] = KbWait;
                while keyCode(space) == 0
                    [~, keyCode] = KbWait;
                end
            else
                % Start block
                TileN = imread(strcat('intro/Blocksintro_',num2str(blocks(trial)),'.tiff'));
                TileNtex=Screen('MakeTexture', myScreen, TileN);
                Screen('DrawTexture',myScreen,TileNtex,[]);
                Screen('Flip', myScreen);
                WaitSecs(0.5);
                [~, keyCode] = KbWait;
                while keyCode(space) == 0
                    [~, keyCode] = KbWait;
                end
            end
        end
        startOfTrial = GetSecs;
        
        % Stimulus presentation
        Screen('DrawTexture', myScreen, stimuli{trialList(1,trial)});
        [VBLTimestamp, StimulusOnsetTime1] = Screen('Flip', myScreen);
        % Response recording
        [keyIsDown, responseTime1, keyCode] = KbCheck; % saves whether a key has been pressed, seconds and the key which has been pressed.
        if keyCode(escKey)
            Screen('CloseAll');
            return
        end
        while keyCode(space) == 0
            [keyIsDown, responseTime1, keyCode] = KbCheck;
            if responseTime1 - StimulusOnsetTime1 >= stimDuration
                [VBLTimestamp, StimulusEndTime1]  = Screen('Flip', myScreen);
                if responseTime1 - StimulusOnsetTime1 >= stimDuration + ISI
                    break
                end
            end
        end
        
        if responseTime1 - StimulusOnsetTime1 < stimDuration
            WaitSecs(stimDuration - (responseTime1 - StimulusOnsetTime1));
            [VBLTimestamp, StimulusEndTime1]  = Screen('Flip', myScreen);
        end
        
        % Checking correctness
        if keyCode(space) == 1
            RT(trial) = (responseTime1 - StimulusOnsetTime1)*1000; % Converts to milliseconds
            response(trial) = 1;
            if trialList(2, trial) == 0
                correctness(trial) = 1; % Hit
            else
                correctness(trial) = 2; % False Alarm
            end
        else
            response(trial) = 0;
            if trialList(2, trial) == 0
                correctness(trial) = 3; % Miss
            else
                correctness(trial) = 4; % Correct rejection
            end
        end
        t2 = GetSecs;
        % Presenting blank screen for remaining time
        if t2 - StimulusEndTime1 < ISI
            WaitSecs(ISI - (t2 - StimulusEndTime1));
        end
        
        % SubNo, date, time, trial, stim, level, block, rightAnswer,
        % response, correctness, RT, StimulusOnsetTime1, StimulusEndTime1,
        % trial length
        endOfTrial = GetSecs;
        fprintf(datafilepointer,'%i %i %i %i %i %i %i %i %i %i %f %f %f %f\n', ...
            subNo, ...
            date, ...
            time, ...
            trial, ...
            trialList(1,trial), ...
            blocks(trial), ...
            trialList(2, trial), ...
            response(trial),...
            correctness(trial),...
            RT(trial),...
            (StimulusOnsetTime1-startOfTrial)*1000,... % Calculating stimulus onset time
            (StimulusEndTime1-startOfTrial)*1000,...
            (endOfTrial-startOfTrial)*1000);
        
        results{trial, 1}  = subNo;
        results{trial, 2}  = date;
        results{trial, 3}  = time;
        results{trial, 4}  = trial;
        results{trial, 5}  = trialList(1,trial);
        results{trial, 6}  = blocks(trial);
        results{trial, 7}  = trialList(2, trial);
        results{trial, 8}  = response(trial);
        results{trial, 9} = correctness(trial);
        results{trial, 10} = RT(trial);
        results{trial, 11} = (StimulusOnsetTime1-startOfTrial)*1000;
        results{trial, 12} = (StimulusEndTime1-startOfTrial)*1000;
        results{trial, 13} = (endOfTrial-startOfTrial)*1000;
        % Put all data to a table object
        header = {'Subject Number', 'date', 'Time', 'Trial No.',...
            'StimuliNo.', 'Block','target','Response',...
            'correctness','RT','StimulusOnsetTime','StimulusEndtime','TrialLength'};
        result_table = cell2table(results, 'VariableNames', header);
        % Create a csv file with header to save data
        exp_data = strcat('results/','GNG-H_',num2str(subNo),'_',num2str(clock),'_',num2str(date),'.csv');
        writetable(result_table, exp_data);
    end
    for n=1:4
        vas_img  = imread(strcat('VAS/VAS',num2str(n),'.jpg'));
        VAS_tex  = Screen('MakeTexture', myScreen, vas_img);
        Screen('DrawTexture',myScreen,VAS_tex,[]);
        Screen ('Flip',myScreen);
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
    exp_data = strcat('results/', 'VASgng_',num2str(subNo), '_', num2str(clock),'_',num2str(date),'.csv');
    writetable(data_table, exp_data);
    
    Endintro=Screen ('MakeTexture', myScreen,imread('intro/exp_end.tiff'));
    Screen('DrawTexture',myScreen,Endintro,[]);
    Screen('Flip',myScreen);
    WaitSecs(1);
    save(mSave, 'results');
    save(mSaveALL);
    csvwrite(xSave, results);
    Screen('CloseAll')
    fclose('all');
    
catch
    rethrow(lasterror)
    Screen('CloseAll')
    save(mSave,'results');
    save(mSaveALL);
    csvwrite(xSave, results);
    fclose('all')
end
