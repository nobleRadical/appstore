--throttle v1.0
--by nobleRadical

rps = {peripheral.find("Create_RotationSpeedController")}


function setSpeed(i)
for _,v in pairs(rps) do
v.setTargetSpeed(i)
end
end

function getSpeed()
local s = 0
local n = 0
for _,v in pairs(rps) do
n = n+1
s = v.getTargetSpeed(i)
end
s = math.floor(s / n)
return s
end

function getSpeedFast()
return rps[1].getTargetSpeed()
end

sLookup = {
[keys.up] = 1,
[keys.down] = -1,
[keys.pageUp] = 10,
[keys.pageDown] = -10,
[keys.enter] = 100,
[keys.numPadEnter] = 100,
[keys.backspace] = -100,
[keys.numPadDecimal] = -100,
[keys.zero] = 0,
[keys.numPad0] = 0,
[keys.space] = 0
}

function main()
while true do
    term.clear()
    term.setCursorPos(1,1)
    local s = getSpeed()
    print(s)
    local e, key = os.pullEvent("key")
    setSpeed(s+sLookup[key])
    if (sLookup[key] == 0) then
    setSpeed(0)
    end
    end
end

main()
