--drone v1.0
--by nobleRadical

radar = peripheral.find("create_radar:plane_radar")

function setX(i) setDir(i, "front", "back") end
function setY(i) setDir(i, "top", "bottom") end
function setZ(i) setDir(i, "left", "right") end

function scale(val)
--block ranges that bind the redstone output
    local MIN = 15
    local MAX = 100
    local temp = math.floor(
        (math.abs(val)-MIN)*(15/(MAX-MIN))
        )
    if (temp > 15) then temp=15 end
    if (temp < 0) then temp=0 end
    if (val < 0) then temp=-temp end
    return temp
end


function signal(dx,dy,dz) 
    local ix = scale(dx)
    local iy = scale(dy)
    local iz = scale(dz)
    setX(ix);setY(iy);setZ(iz)
end

function invert(i)
    local temp = 15-math.absi)
    if (i<0) then temp = -temp end
    return temp
end

function setDir(i, posdir, negdir)
    if (i>0) then
        redstone.setAnalogOutput(negdir,0)
        redstone.setAnalogOutput(posdir,i)
    else
        redstone.setAnalogOutput(posdir,0)
        redstone.setAnalogOutput(negdir,-i)
    end
end

function locate()
    local pos = radar.getPosition()
    local x = math.floor(pos.x)
    local y = math.floor(pos.y)
    local z = math.floor(pos.z)
    return x,y,z
end

function gui()
    print("Input Targets")
    write("x:");tx = read()
    write("y:");ty = read()
    write("z:");tz = read()
    pathfind(tx,ty,tz)
end

function pathfind(tx,ty,tz)
    term.clear()
    term.setCursorPos(1,1)
    print("Tracking "..
    tostring(tx)..","..
    tostring(ty)..","..
    tostring(tz)
    )
    while true do
        local x,y,z = locate()
        local dx,dy,dz = distance(x,y,z,tx,ty,tz)
        local dist = math.sqrt(x*x+y*y+z*z)
        term.setCursorPos(1,2)
        term.clearLine()
        print(string.format("Distance: %.2f",dist))
        term.clearLine()
        print(string.format("Delta %.2f(pwr %d),%.2f(pwr %d),%.2f(pwr %d)",
            dx,scale(dx),dy,scale(dy),dz,scale(dz)
        ))
        signal(dx,dy,dz)
    end
end

function distance(x,y,z,tx,ty,tz)
    return tx-x,ty-y,tz-z
end
    
gui()
