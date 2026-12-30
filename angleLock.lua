require "avio"

local active = redstone.getInput("top")
left = peripheral.wrap("ship_analog_transmission_2")
right = peripheral.wrap("ship_analog_transmission_0")


function switch()
    os.pullEvent("redstone")
    active=redstone.getInput("top")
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

function main()
while true do
    parallel.waitForAny(switch,angleLock)
end
end

main()
