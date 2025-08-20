 %% Initialization
sca; 
close all; 
clear; 
clc;
% rng('Shuffle');
Screen('Preference', 'SkipSyncTests', 1);
monitorWidth = 62; %cm
vdis = 57; %visual dist 

try
    %% Startup Questions and Data File %% always start from practice and informaion entering
    inform=inputdlg({'SubjectNumber','Name','Sequence','Clock'});
    Sequence=str2double(inform{3});
    Clock=str2double(inform{4});
    SubjID = str2double (inform{1});
    SubjName = inform{2};
    % Prompt = {'Subject Number', 'Your Famliy Name', 'Your Age', 'Your Gender: (1 is male, 2 is female)'};
    %         DlgTitle = 'Personalia';
    %         NumLines = 1;
    %         Answer = inputdlg(Prompt, DlgTitle, NumLines);
    %         SubjID = str2double (Answer{1});
    %         SubjName = Answer{2};
    %         SubjAge = str2double (Answer{3});
    %         SubjGender = str2double (Answer{4});  % 1- male; 2- female
    back = [100 100 100];
    [win,wrect] = Screen('OpenWindow',0,back);
    FlipIntv = Screen('GetFlipInterval',win);
    
    %file name;
    data_dir = 'Data/';
    DataFileName = sprintf('%s%s%d%s%s%s%s%s',data_dir,'PracFT_Sub',SubjID,'_',SubjName,'_',inform{4},'/');
    % suject data file name, e.g. ...\Data\Sub1_x_1-Jan-2016\
    mkdir(DataFileName);
    
    save([DataFileName,'subj_info_temp.mat'], 'SubjName', 'SubjID', 'Sequence', 'Clock', 'DataFileName');
    % save file to directory 'DataFileName'
    
    BevFileName='Behave_Data'; % name of the behavioral file
    
    PressMapping_index = mod(SubjID,2)+1;      % 偶数被试 1 - c corresponds to 1 target; 奇数被试 2 - c corresponds to 1 target
    % key balance
    SubPressType =        [ 1 2;...    % 2 X 2 matrix
       2 1];      % each subject selects one row of two
    % within each row, each number is target press index
    % 1st- for simultaneoust;
    % 2nd- for unsimultaneous; qqqqq qqq
    % Press button
    % Press button
    PressCodeArray  = ['C' ,'M'];
    
    % SubjTarPressButtonMapping
    SubPressArray = PressCodeArray( SubPressType (PressMapping_index,:) ); % e.g. [ 'C', 'M' ]
    % 1st number: Z for Utarget first;
    % 2nd number: M for Ltarget first;
    
    % get key code
    KbName('UnifyKeyNames');
    space=KbName('space');
    C = KbName('c');
    M = KbName('m');
    quit=KbName('q'); % set the quit botton
    numberKeys          = [KbName('1!') KbName('2@') KbName('3#') KbName('4$') KbName('5%') ];
    Vasdata= cell(20,4);
     [y,fs]=audioread('warning.wav'); 
    %% basic parameters
    % set the experimental parameters 
    intensity1 = [0;1;2;3;4;5]*FlipIntv; %6种SOA+
    ntrial = 2; %trial number for each levels（20，cause sequence(3,:)没用）
    Total_Trial = size(intensity1,1)*ntrial*3; % total trial number
    Block = 3;
    Block_trial = Total_Trial/Block;
    a1 = (1:1:Total_Trial); 
    a1 = a1';%转置成列向量
    %trial_order = Shuffle(a1); %Shuffle顺序
    Result_List = zeros(Total_Trial,11);
    
    %% Preparation
    
    %----------temporal parameters----------
    fixDur = 1; %duration of fixation(sec)（ITI）
    stiDur = FlipIntv; %duration of stimuli(sec)
    cuetime = 5*FlipIntv;  % duration of cue sec
    SOA = 0.5; % cue-target SOA 固定在500ms
    rest = 5;
    
    %----------conditions-----------
    sequence = -1 * ones(1,Total_Trial);
    
    for i=1:Total_Trial %180个试次
        conflag=a1(i)-1;
        sequence(1,i)=mod(fix(conflag/6),2);  %0代表cue left
        sequence(2,i)=mod(fix(conflag/12),2); %0代表target left
        sequence(3,i)=mod(fix(conflag/24),2); %0代表upper first 没有用到这一列
        sequence(4,i)=mod(fix(conflag/16),2); %0代表7°，1代表21°
        sequence(5,i)=mod(conflag,6); %有6种SOA条件mod就除以6
        %intensity2(i)=intensity1(sequence(5,i)+1);
    end
    sequence2 = sequence(:,randperm(Total_Trial));
    
    % Get the pixels/ centre coordinate/refreshrate of the window
    HideCursor;
    grey = [200 200 200];  %stimuli color
    back = [100 100 100];
    
    vb = FlipIntv; % 单帧刷新时间
    slack = FlipIntv / 2;
    [screenXpixels, screenYpixels] = Screen('WindowSize', win);
    wwidth = wrect(3);    %窗口的横向像素数目
    wheight = wrect(4);
    wx = wwidth / 2;
    wy = wheight / 2;
   
    % caculate pixel per visual angle
    pxlpdeg=(screenXpixels/2)/rad2deg(atan((monitorWidth/2)/vdis));
    %----------fixation----------
    fixAngel = 1; %length of the fixation (in visual angel)
    pixCm = wwidth / monitorWidth; %pixel(s) per cm 每个cm多少像素数
    fixLength = round(vdis*tand(0.5*fixAngel)*2*pixCm);  %number of pixels of the length of the fixation
    fix = back(1)*ones(fixLength); %generate the matrix of fixation
    fix(fixLength/2-1:fixLength/2+2,:) = 200;
    fix(:,fixLength/2-1:fixLength/2+2) = 200;
    
    %% prepare for images and stimulis
    ecc = [7 21];  %eccentricity (in visual angel)
    Tarsize = [1.5 1.5]; %大小 in degree
    Cuesize = [1.5 5];
    
    %----------stimuli-----------
    x_tar1 = screenXpixels/2 - ecc(1)*pxlpdeg; %tar1的水平中心横坐标
    y_tar1 = screenYpixels/2; %tar1的竖直中心纵坐标
    L7=[x_tar1-Tarsize(2)*pxlpdeg/2,y_tar1-Tarsize(2)*pxlpdeg/2,x_tar1+Tarsize(2)*pxlpdeg/2,y_tar1+Tarsize(2)*pxlpdeg/2];
    %tar出现在左7°
    
    x_tar2 = screenXpixels/2 + ecc(1)*pxlpdeg; %tar2的水平中心横坐标
    y_tar2 = screenYpixels/2; %tar2的竖直中心纵坐标
    R7=[x_tar2-Tarsize(2)*pxlpdeg/2,y_tar2-Tarsize(2)*pxlpdeg/2,x_tar2+Tarsize(2)*pxlpdeg/2,y_tar2+Tarsize(2)*pxlpdeg/2];
    %tar出现在右7°
    
    x_tar3 = screenXpixels/2 - ecc(2)*pxlpdeg; %tar3的水平中心横坐标
    y_tar3 = screenYpixels/2; %tar3的竖直中心纵坐标
    L21=[x_tar3-Tarsize(2)*pxlpdeg/2,y_tar3-Tarsize(2)*pxlpdeg/2,x_tar3+Tarsize(2)*pxlpdeg/2,y_tar3+Tarsize(2)*pxlpdeg/2];
    %tar出现在左21°
    
    x_tar4 = screenXpixels/2 + ecc(2)*pxlpdeg; %tar4的水平中心横坐标
    y_tar4 = screenYpixels/2; %tar4的竖直中心纵坐标
    R21=[x_tar4-Tarsize(2)*pxlpdeg/2,y_tar4-Tarsize(2)*pxlpdeg/2,x_tar4+Tarsize(2)*pxlpdeg/2,y_tar4+Tarsize(2)*pxlpdeg/2];
    %tar出现在右21°
    
    %% Instruction
    if PressMapping_index == 1
        press_text = [ 'The Two-flash Fusion Task','. \n\n', ...
            'Please press ',SubPressArray(1),' button if you think only 1 flash appears','. \n\n', ...
            'Please press ',SubPressArray(2),' button if you think 2 flashes appear','. \n\n\n', ...
            'Press space to start if you are ready. '];
    elseif PressMapping_index ==2
        press_text = [ 'The Two-flash Fusion Task','. \n\n', ...
            'Please press ',SubPressArray(2),' button if you think 2 flashes appear','. \n\n', ...
            'Please press ',SubPressArray(1),' button if you think only 1 flash appears','. \n\n\n', ...
            'Press space to start if you are ready. '];
    end
    % e.g.1 Please press M button if you think only 1 target appears
    %       Please press C button if you think the 2 targets appear
    % e.g.2 Please press C button if you think the 2 targets appear
    %       Please press M button if you think only 1 target appears
    DrawFormattedText(win, press_text, 'center', 'center', grey, 0);
    Screen('Flip',win,[]);
    WaitSecs(1);
    while 1
        [keyIsdown, keyTime, keyCode] = KbCheck;
        if (keyIsdown && keyCode(KbName('space')))
            break;
        end
    end
    %% Trial loop starts
    for i = 1:Total_Trial
        %CuePos = sequence(1,i);
        
        %----------fixation----------
        fixtext = Screen('MakeTexture',win,fix);
        Screen('DrawTexture',win,fixtext);
        tOnset = Screen('Flip',win);
        
        %----------Cue conditions-----------
        if sequence2(2,i) == 0 && sequence2(4,i) == 0 % left 7°cue
            x_cue = screenXpixels/2 - ecc(1)*pxlpdeg; % cue的水平中心横坐标
            cue=[x_cue-Cuesize(1)*pxlpdeg/2,wy-Cuesize(2)*pxlpdeg/2,x_cue+Cuesize(1)*pxlpdeg/2,wy+Cuesize(2)*pxlpdeg/2];
        elseif sequence2(2,i) == 0 && sequence2(4,i) == 1 % left 21° cue
            x_cue = screenXpixels/2 - ecc(2)*pxlpdeg; % cue的水平中心横坐标
            cue=[x_cue-Cuesize(1)*pxlpdeg/2,wy-Cuesize(2)*pxlpdeg/2,x_cue+Cuesize(1)*pxlpdeg/2,wy+Cuesize(2)*pxlpdeg/2];
        elseif sequence2(2,i) == 1 && sequence2(4,i) == 0 % right 7° cue
            x_cue = screenXpixels/2 + ecc(1)*pxlpdeg; % cue的水平中心横坐标
            cue=[x_cue-Cuesize(1)*pxlpdeg/2,wy-Cuesize(2)*pxlpdeg/2,x_cue+Cuesize(1)*pxlpdeg/2,wy+Cuesize(2)*pxlpdeg/2];
        elseif sequence2(2,i) == 1 && sequence2(4,i) == 1 % right 21° cue
            x_cue = screenXpixels/2 + ecc(2)*pxlpdeg; % cue的水平中心横坐标
            cue=[x_cue-Cuesize(1)*pxlpdeg/2,wy-Cuesize(2)*pxlpdeg/2,x_cue+Cuesize(1)*pxlpdeg/2,wy+Cuesize(2)*pxlpdeg/2];
        end
        
        %----------Target conditions-----------
        if sequence2(2,i) == 0 && sequence2(4,i) == 0 % left 7°target
            pic = L7;
        elseif sequence2(2,i) == 0 && sequence2(4,i) == 1 % left 21°target
            pic = L21;
        elseif sequence2(2,i) == 1 && sequence2(4,i) == 0 % right 7°target
            pic = R7;
        elseif sequence2(2,i) == 1 && sequence2(4,i) == 1 % right 21°target
            pic = R21;
        end
        
        Screen('FrameRect', win,grey,cue,4);
        Screen('DrawTexture',win,fixtext);
        tOnset = Screen('Flip',win,tOnset + fixDur - slack);
        
        Screen('DrawTexture',win,fixtext);
        tOnset = Screen('Flip',win,tOnset +  cuetime - slack); %cue呈现时间 70ms
        
        intensity = intensity1(sequence2(5,i)+1);
        %----------Target SOA-----------
        if intensity == 0 %fusion
            Screen('DrawTexture',win,fixtext);
            Screen('FrameRect', win,grey,pic,4);
            tOnset = Screen('Flip',win,tOnset + SOA - slack); % Cue-target SOA
            %fixation waiting for response
            Screen('DrawTexture',win,fixtext);
            [tOnset, OnsetTime, FlipTime] = Screen('Flip',win,tOnset + stiDur*6 - slack);
        elseif intensity == stiDur % ISI=0
            %First target
            Screen('DrawTexture',win,fixtext);
            Screen('FrameRect', win,grey,pic,4);
            tOnset = Screen('Flip',win,tOnset + SOA - slack);
            %Second target
            Screen('DrawTexture',win,fixtext);
            Screen('FrameRect', win,grey,pic,4);
            %intensity = intensity1(sequence2(5,i)+1);
            tOnset = Screen('Flip',win,tOnset + intensity - slack); %first second target之间间隔intensity
            %fixation waiting for response
            Screen('DrawTexture',win,fixtext);
            [tOnset, OnsetTime, FlipTime] = Screen('Flip',win,tOnset + stiDur - slack);
        else % ISI>0
            %First target
            Screen('DrawTexture',win,fixtext);
            Screen('FrameRect', win,grey,pic,4);
            tOnset = Screen('Flip',win,tOnset + SOA - slack);
            %Fixation in ISI
            Screen('DrawTexture',win,fixtext);
            tOnset = Screen('Flip',win,tOnset + stiDur - slack);
            %Second target
            Screen('DrawTexture',win,fixtext);
            Screen('FrameRect', win,grey,pic,4);
            %intensity = intensity1(sequence2(5,i)+1);
            tOnset = Screen('Flip',win,tOnset + intensity - slack); %first second target之间间隔intensity
            %fixation waiting for response
            Screen('DrawTexture',win,fixtext);
            [tOnset, OnsetTime, FlipTime] = Screen('Flip',win,tOnset+ stiDur - slack);
        end
        
        while 1
            [KeyIsDown, KeyTime, KeyCode]=KbCheck;
            if any([KeyCode(C),KeyCode(M),KeyCode(quit)])
                Screen('DrawTexture',win,fixtext);
                tOnset=Screen('Flip',win);
                break; %如果不break，一直循环while 1
            end
        end
        rt=(KeyTime-OnsetTime)*1000;
        if KeyCode(quit)
            Screen('CloseAll');
            ShowCursor;
        elseif KeyCode( KbName(SubPressArray(1)) ) && ( ~ KeyCode( KbName(SubPressArray(2)) ) ) % 1 target
            resp = 0;
        elseif KeyCode( KbName(SubPressArray(2)) ) && ( ~ KeyCode( KbName(SubPressArray(1)) ) ) % 2 targets
            resp = 1;
        end
        
        while KbCheck ; end %有被试按键的地方都要加这句话，避免程序跑太快
        %         fprintf(fp,'%d\t%5.4f\t%5.4f\t%5.4f\n',[i resp rt intensity]);
        %之前fp是.dat文件，看psychtoolbox那本书，保留更多小数位可以保存非整数
        
        if ~mod(i,Block_trial) && i~=Total_Trial %如果不是最后一个试次，也不能被一个block的试次整除
            Screen('TextSize',win,40);
            Screen('DrawText',win,'Take a rest!',wx,wy,grey);
            Screen('Flip',win);
            WaitSecs(rest); %wait 30s，WaitSecs对时间精度要求不高
             sound(y,fs);
            Screen('FillRect',win,back);
            Screen('DrawText',win,'Strike space key to continue!',wx,wy,grey);
            Screen('Flip',win);
            KbWait;
            Screen('FillRect',win,back);
            when=Screen('Flip',win);
        end
        while KbCheck ; end
        % save trial result
        result_trial=[SubjID, i, sequence2(1,i), sequence2(2,i), sequence2(3,i), sequence2(4,i),  ...
            sequence2(5,i), intensity, PressMapping_index, resp, rt];
        Result_List(i,:) = result_trial; %随时更新Result_List
    end
    save([DataFileName,BevFileName,'.mat'], 'Result_List','vdis', 'intensity', 'PressMapping_index');
    %% VAS evaluation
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
        Vasdata{1,n}= KbName(keyCode);
    end
    % Put all data to a table object
    header = {'Cognitive demand', 'Mental effort', 'Physical effort', 'Energy'};
    data_table = cell2table(Vasdata, 'VariableNames', header);
    % Create a csv file to save data
    exp_data = strcat('Data/', 'PracVAS_fusion_',inform{4},'_',inform{2},'.csv');
    writetable(data_table, exp_data);
    %% ending
    Screen('TextSize',win,24);
    Screen('DrawText',win,'Thanks!Goodbye!',200,360,[255 255 255]);
    Screen(win,'Flip');
    WaitSecs(1);
catch err
    Screen('CloseAll');
    ShowCursor;
    rethrow(err);
    save([DataFileName,BevFileName,'.mat'], 'Result_List','vdis', 'intensity', 'PressMapping_index');
end
Screen('CloseAll');
ShowCursor;

% global Result_List;
% %data=dlmread(datafile);
% %g=dir([Datafile,'\',StandardR{nstandard},'Discrimination*']);
% %load([Datafile,'\',g(subj).name])
% for i=1:3
%     aa=rand;
%     bb=rand; %鍒濆鍊?
% opt = optimset('Display', 'off', 'MaxFunEvals', 100000, 'MaxIter', 100000, 'Algorithm', 'active-set');
% [x,y]=fmincon(@(X)mLHcode1(X),[aa,bb],[],[],[],[],[0 -inf],[inf inf],[], opt);
% if i == 1 || (y < ll_min1 && sum(x ~= xBest1) > 0)
% xBest1=x;
% ll_min1=y;
% end
% end
% a=xBest1(1);
% b=xBest1(2);
% probability=0.5;
% intensity0 = (-1/a)*(log(1-probability)-log(probability))+b
% trialNO=size(Result_List,1);
%
% intensity1=Result_List(:,8);
% intensity1=unique(intensity1);
% intensity1=sort(intensity1);
% x0=intensity1';
% result=zeros(1,size(x0,2));
% ino=size(x0,2)-1;
% for i=0:ino
%     data0=Result_List(Result_List(:,7)==i,:);
%     result(1,i+1)=sum(data0(:,10))/size(data0,1);
% end
% x3=x0(1)-0.01:0.001:x0(size(x0,2))+0.01;
% y3=zeros(size(x3));
% for i=1:size(x3,2)
%     y3(i)=1/(1+exp(-1*a*(x3(i)-b)));
% end
% hold on
% plot(x3,y3,'r');
% scatter(x0,result,25,[255 0 0]/255,'filled','LineWidth',1,'MarkerEdgeColor',[0 0 0])%scatter鎸囧畾棰滆壊闇?瑕佹槸0-1璧嬪?肩殑涓夊師鑹?
% scatter(intensity0,probability,25,[0 0 0]/255,'LineWidth',1,'MarkerEdgeColor',[0 0 0])
% hold off
% yhat1=zeros(size(x0));
% for i=1:size(x0,2)
%     yhat1(i)=1/(1+exp(-1*a*(x0(i)-b)));
% end
% yreal1=result;
% fenzi=0;
% fenmu=0;
% for i=1:size(x0,2)
%     fenzi=fenzi+(yhat1(i)-yreal1(i))^2;
%     fenmu=fenmu+(yreal1(i)-mean(yreal1))^2;
% end
% rsquare2 = 1-fenzi/fenmu

