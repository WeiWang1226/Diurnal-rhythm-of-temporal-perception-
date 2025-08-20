clear


try
%%
    
    Screen('Preference','SkipSyncTests', 0);
    HideCursor;
    
    [win,wrect] = Screen('OpenWindow',0,100);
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
    escape = KbName('escape'); 
    left = KbName('leftarrow');
    right = KbName('rightarrow'); 
    
    %%
   Screen('DrawText',win,num2str(0), wx, wy);
        ts = Screen('Flip',win);
        t0 = ts;
    while 1 
        [KeyIsDown,seconds,KeyCode] = KbCheck;
        if KeyIsDown(1) 
             break; 
              end 
        
        Screen('DrawText',win,num2str((ts+FlipIntv-t0)*1000),wx, wy);
        ts = Screen('Flip',win, ts+FlipIntv);
    end 
    WaitSecs(1)                 
    sca; 
catch          
    sca;
    lasterr
    
end