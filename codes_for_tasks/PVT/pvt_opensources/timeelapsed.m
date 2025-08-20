clear all
r=input ('输入循环次数[>0] ');
start= GetSecs
for i=1:r
    array(i)=i;
end
stop=GetSecs-start
fprintf('Time elapsed %f s.\n Average time is %f s.\n\', stop,stop/r);