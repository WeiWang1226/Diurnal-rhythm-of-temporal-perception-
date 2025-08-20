 [w, wRect]=Screen('OpenWindow', 0);                                                                                                                                                                                            qq[w, wRect]=Screen('OpenWindow', 0);
MaxTime = 5; %Set maximum time for all stimuli to be presented in seconds
Hz = 4; %Set Hz for stimulus flicker
Screen('Flip',w);
Frametime=Screen('GetFlipInterval',w); %Find refresh rate in seconds

FramesPerFull = round(5/Frametime); % Number of frames for all stimuli
FramesPerStim = round((1/Hz)/Frametime); %Number of frames for each stimulus

StartT = GetSecs; %Measure start time of session
Framecounter = 0; %Frame counter begins at 0
while 1

    if Framecounter==FramesPerFull
        break; %End session
    end

    if ~mod(Framecounter,FramesPerStim)
        randomcolour = rand(1, 3)*255; %Change background stimulus colour
    end

    Screen('FillRect', w, randomcolour, wRect);
    Screen('Flip',w);

    Framecounter = Framecounter + 1; %Increase frame counter
end

EndT = GetSecs; %Measure end time of session
Screen('CloseAll');

EndT - StartT %Shows full length of time all stimuli were presented