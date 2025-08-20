function [trialList, blocks] = gngCreateTrialList_v1_2(trialsPerBlock ,targetsPerBlock, numOfBlocks)
%Creates stimuli list for n-back task.
trialList = [];
blocks    = [];
%  First try of creating trial list with targetsPerBlock
for block      = 1:numOfBlocks
    targetCount    = 0; % Variable counting the n-back targets in a block
    blocksBlock    = zeros(1, trialsPerBlock) + block; % Indicating the block of every trial
    trialListBlock(1, 1:trialsPerBlock) = randi(12,1, trialsPerBlock); % Indicating stimulus number
    trialListBlock(2, 1:trialsPerBlock) = zeros(1, trialsPerBlock); % Indicating target status
    
    % Counting the number of targetsPerBlock in trialListBlock
    for position = 1:length(trialListBlock)
        if position > 1
            if trialListBlock(1, position) == trialListBlock(1, position - 1)
                targetCount = targetCount + 1;
                trialListBlock(2, position) = 1;
            end
        end
    end
    moreThanThree = 0;
    for i = 1:length(trialListBlock) - 4 % Checking whether a stimulus more than three times
        if trialListBlock(1, i + 1) ==  trialListBlock(1, i + 2) &&  trialListBlock(1, i + 3) == trialListBlock(1, i + 1) &&  trialListBlock(1, i + 1) == trialListBlock(1, i + 4)
            moreThanThree = 1;
        end
    end
    % Checking whether the number of targets in trialListBlock is
    % equal to targetsPerBlock
    if targetCount ~= targetsPerBlock || moreThanThree == 1% Not equal so do it again
        
        while targetCount ~= targetsPerBlock || moreThanThree == 1
            targetCount    = 0;
            moreThanThree  = 0;
            trialListBlock(1, 1:trialsPerBlock) = randi(12,1, trialsPerBlock);
            trialListBlock(2, 1:trialsPerBlock) = zeros(1, trialsPerBlock);
            for position = 1:length(trialListBlock)
                if position > 1
                    if trialListBlock(1, position) == trialListBlock(1, position - 1)
                        targetCount = targetCount + 1;
                        trialListBlock(2, position) = 1;
                    end
                end
            end
            for i = 1:length(trialListBlock) - 4 % Checking whether a stimulus is repeated more than three times
                if trialListBlock(1, i + 1) ==  trialListBlock(1, i + 2) &&  trialListBlock(1, i + 3) == trialListBlock(1, i + 1) &&  trialListBlock(1, i + 1) == trialListBlock(1, i + 4)
                    moreThanThree = 1;
                end
            end
        end
    end
    blocks    = [blocks blocksBlock];
    trialList = [trialList trialListBlock];
end
end


