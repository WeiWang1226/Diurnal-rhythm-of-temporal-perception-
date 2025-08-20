clear all
close all
%%%%%%%%%%%%%%%%%%%%%%%%%%%%
Screen('Preference', 'SkipSyncTests', 1);
[window, rect]=Screen('OpenWindow',0);
starttime= GetSecs;
t = timer('TimerFcn', 'stat=false; disp(''Timer!'')',... 
                 'StartDelay',10);
start(t)
stat=true;
while(stat==true)
  s= GetSecs-starttime; 
%   disp(s);
  DrawFormattedText(window,s,'center'  ,'center',[255 0 255]);
  Screen('Flip',window);
  pause(0.01)
end
 ShowCursor();
 Screen('CloseAll'); 
  
 
% t2= GetSecs;
% fprintf('%fs.\n', t2-t1);












    
%     stop= GetSecs-starttime;
%     RTtext=sprintf('',stop);
%     DrawFormattedText(window,RTtext,'center','center',[0 255 0]);
%    
%     starttime=Screen('Flip',window);
%     WaitSecs(rand+.5)
% %     [pressed, firstPress]=KbQueueCheck;
% %     endtime=KbQueueWait();
% %     RTtext=sprintf('',endtime-starttime);
% %     DrawFormattedText(window,RTtext,'center','center',[255 0 255]);
% %     vbl=Screen('Flip',window);
% %     Screen('Flip',window,vbl+1);
%     NumSecondsEnd =GetSecs;
%     while KbCheck ; end
%     
%     ShowCursor();
%     Screen('CloseAll');