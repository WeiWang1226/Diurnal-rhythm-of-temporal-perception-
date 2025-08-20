t = timer('TimerFcn', 'stat=false; disp(''Timer!'')',... 
                 'StartDelay',10000);
start(t)

stat=true;
while(stat==true)
  disp('.')
  pause(0.001)
end