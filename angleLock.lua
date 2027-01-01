--angleLock v0.9
--by nobleRadical
--attach a redstone link to the computer. When powered by redstone, 
--will take over turn controls and make sure the ship stays on heading.

assert(fs.exists("apis/avio.lua") and fs.exists("apis/kasutils.lua"), [[Requires avio and kasutils. If you have appstore, use
appstore avio and appstore kasutils to install.]])
require "apis.avio"
ks = require "apis.kasutils"

ctrlSide = nil
active = false
left = nil
right = nil


function switch()
    os.pullEvent("redstone")
    active=redstone.getInput(ctrlSide)
end

function angleLock()
ref = nav.getHeading()+180
while true do
    if active then
        current = nav.getHeading()+180
        delta = moddiff(ref,current)
        term.clear();term.setCursorPos(1,1)
        print("Locked Angle: "..ref)
        print("Current Angle: "..current)
        print("Delta: "..delta)
        
        local clamped = math.floor(math.min(math.abs(delta),15))
        local dir = ""
        if delta > 0 then
            dir = "Left"
            --set right to move according to redstone.
            left.setSignal(15)
            right.setSignal(15-clamped)
        else
            dir = "Right"
            --set left to move according to redstone.
            right.setSignal(15)
            left.setSignal(15-clamped)
        end
        print("Drifting "..dir..". Corrective power: "..clamped.."/15")
        sleep(1)
    else
        left.releaseSignal()
        right.releaseSignal()
        os.pullEvent("timer")
    end
end
end

function moddiff(a1,a2)
    local cor
    if a2>a1 then
        cor = (a2-360)-a1
    else
        cor = a2-(a1-360)
    end
    local delta = a2-a1
    if math.abs(delta)<math.abs(cor) then
        return delta
    else
        return cor
    end
end

function getSettings()
    local ret = textutils.unserialize(ks.fileread"angleLock.config")
    if not ret then
        print("First-time setup: ")
        print("What side is the redstone link on?")
        ctrlSide = ks.choice{"up", "down", "left", "right", "front", "back"}
        print("What is the peripheral name of the analog transmission controlling the left-turn propulsion?")
        print("(If you don't know what this is, contact your local computercraft technician. (or nobleRadical.))")
        left_name = input()
        print("What is the peripheral name of the analog transmission controlling the right-turn propulsion?")
        right_name = input()
        
        

        ks.filewrite("angleLock.config", textutils.serialize{
            ctrlSide=ctrlSide,
            left_name=left_name,
            right_name=right_name
        })
    end
    ctrlSide = ret.ctrlSide
    left_name = ret.left_name
    right_name = ret.right_name
    left = peripheral.wrap(left_name)
    right = peripheral.wrap(right_name)
end

function main()
    getSettings()
    active = redstone.getInput(ctrlSide)
while true do
    parallel.waitForAny(switch,angleLock)
end
end

main()
