rednet.open("top")
require "avio"

targetY = nil
control = false

function save()
    local t = {
        grav=grav,
        sea=sea,
        targetY=targetY,
        control=control
    }
    local f = fs.open("altCtrl.config", "w")
    f.write(textutils.serialise(t))
    f.close()
end

function load()    
    if not fs.exists("altCtrl.config") then return end
    local f = fs.open("altCtrl.config", "r")
    local t = textutils.unserialize(f.readAll())
    f.close()
    if not t then return end
    
    grav = t.grav
    sea = t.sea
    targetY=t.targetY
    control=t.control        
end

function mainLoop()
while true do
    term.clear()
    term.setCursorPos(1,1)
    print("Assumed gravity: "..grav.." pN")
    print("Assumed sea level Y="..sea)
    if control then
        print("Mode: Computer Control")
        if targetY then
            print("Target Altitude Y="..targetY)
        else
            print("No target altitude")
        end
    else
        print("Mode: Redstone Control")
    end
    if control and targetY then
        lockControl()
        toHeight(targetY)
    else
        releaseControl()
    end
    local id, message = rednet.receive(":)")
    handler(id, table.unpack(message))
end
end

function handler(id, op, payload)
    if op=="get" then
        rednet.send(id,
        {grav=grav,sea=sea,targetY=targetY,control=control},
        ":)")
    elseif op=="set" then
        grav = payload.grav or grav
        sea = payload.sea or sea
        targetY = payload.targetY or targetY
        control = payload.control
        save()
    end
end

function lockControl()
    redstone.setOutput("right", true)
end
function releaseControl()
    for i,v in pairs(hot) do
        v.setTargetAmount(10000)
    end
    redstone.setOutput("right", false)
end


load()
mainLoop()
