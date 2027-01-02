-- scripts/say_ready.lua
-- Tells the server that this player's screen exists, so that it sends the build and opens the level-up cards. DST loses
-- messages that a client sends while its player is still appearing, so this repeats until the server has answered.

local EVERY = 1 -- seconds

-- inst: anything with DoPeriodicTask. send(): the message. answered(): has the server replied?
return function(inst, send, answered)
    local task
    task = inst:DoPeriodicTask(EVERY, function()
        if answered() then task:Cancel() else send() end
    end)
    send()
end
