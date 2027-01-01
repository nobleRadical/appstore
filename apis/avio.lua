--avio v0.9
--by nobleRadical

--required constants - set these before using API
grav = nil --The force of gravity on the ship
sea = 63 --The sea level of this dimension (defaults to overworld sea level)

hot1 = peripheral.find("hot_air_burner")
hot = {peripheral.find("hot_air_burner")}
alt = peripheral.find("altitude_sensor")
nav = peripheral.find("navigation_table")
gyro = peripheral.find("gimbal_sensor")

function getAllTracks()
    tracks = {}
    radars = {peripheral.find("create_radar:plane_radar")}
    for i,v in pairs(radars) do
        for _,track in pairs(v.getTracks()) do
            table.insert(tracks,track)
        end
    end
    return tracks
end

function getPos()
    r = peripheral.find("create_radar:plane_radar")
    return r.getPosition()
end

function kpaAtHeight(h)
    local kpa = math.exp( (-0.004*(h-sea)) )
    kpa = math.min(kpa, 1.5)
    kpa = math.max(kpa, 0)
    return kpa
end

function projLiftForce() -- get expected lift force at current height. For calibration purposes.
    return (1.4*11*hot1.getBalloonFilledVolume()*alt.getAirPressure())
end

function getTargetVolume(h)
    return (grav / (1.4*11*kpaAtHeight(h)) )
end

function setBalloon(vol)
    local perHot = vol / #hot
    local extra = vol % #hot
    for i,v in pairs(hot) do
        if i==1 then
            v.setTargetAmount(perHot+extra)
        else
            v.setTargetAmount(perHot)
        end
    end
end

function toHeight(h) setBalloon(getTargetVolume(h)) end
