--kasutils v1.20
--by nobleRadical

-- colorPrint - a utility function that should be
-- part of the standard library. (nobleRadical)
function colorPrint(text, color, bgColor)
    local oldBgColor = term.getBackgroundColor()
    local oldColor = term.getTextColor()
    term.setTextColor(color)
    if bgColor then term.setBackgroundColor(bgColor) end
print(text)
    term.setTextColor(oldColor)
    term.setBackgroundColor(oldBgColor)
end
    
--colorWrite - colorPrint's cousin.
function colorWrite(text, color, bgColor)
    local oldBgColor = term.getBackgroundColor()
    local oldColor = term.getTextColor()
    term.setTextColor(color)
    if bgColor then term.setBackgroundColor(bgColor) end
write(text)
    term.setTextColor(oldColor)
    term.setBackgroundColor(oldBgColor)
end
    
--internal function
local function _redraw(choices, cursor, startPoint)
    local drawPoint = startPoint
    for k, v in ipairs(choices) do
        term.setCursorPos(1, drawPoint)
        local char = (cursor == k) and ">" or " "
        term.write(char..v)
        drawPoint = drawPoint + 1
    end
end
        
        
--choice provides the user a list of values to choose from, and returns their choice.
--choices = { string .. }
function choice(choices)
    local _, startPoint = term.getCursorPos()
    local cursor = 1
    local input = nil
    for k, v in ipairs(choices) do
        print(" "..v)
    end
    repeat
        _redraw(choices, cursor, startPoint)
        local _, key = os.pullEvent("key")
        if key == keys.up then
            cursor = cursor - 1
            if cursor < 1 then
                cursor = #choices
            end
        elseif key == keys.down then
            cursor = cursor + 1
            if cursor > #choices then
                cursor = 1
            end
        elseif key == keys.enter then
            input = choices[cursor]
        end
    until input
return input
end

--internal function
local function _fredraw(choices, cursor, startPoint)
    local drawPoint = startPoint
    for k, v in ipairs(choices) do
        term.setCursorPos(1, drawPoint)
        local char = (cursor == k) and ">" or " "
        term.write(char..v[1])
        drawPoint = drawPoint + 1
    end
end

--provides the user a list of values to choose from, and runs a function based on that choice.
--choiceTable = { {string, function}, ... }
--returns whatever is returned from the called function.
function fchoice(choiceTable)
    local _, startPoint = term.getCursorPos()
    local cursor = 1
    local input = nil
    for k, v in ipairs(choiceTable) do
        print(" "..v[1])
    end
    repeat
        _fredraw(choiceTable, cursor, startPoint)
        local _, key = os.pullEvent("key")
        if key == keys.up then
            cursor = cursor - 1
            if cursor < 1 then
                cursor = #choiceTable
            end
        elseif key == keys.down then
            cursor = cursor + 1
            if cursor > #choiceTable then
                cursor = 1
            end
        elseif key == keys.enter then
            input = choiceTable[cursor]
        end
    until input
return input[2]()
end

-- returns string of path
function fileread(path)
    if fs.exists(path) then
        local fileHnd = fs.open(path, "r")
        local string = fileHnd.readAll()
        fileHnd.close()
        return string
    end
end

-- overwrites file with string
function filewrite(path, string)
    local fileHnd = fs.open(path, "w")
    fileHnd.write(string)
    fileHnd.close()
end

function configread()
    local fname = arg[0]
    if string.sub(fname,-4)==".lua" then
        fname = string.sub(fname,1,-5)
    end
    local cname = fname..".config"
    return table.unpack(textutils.unserialise(fileread(cname)))
end

function configwrite(...)
    local fname = arg[0]
    if string.sub(fname,-4)==".lua" then
        fname = string.sub(fname,1,-5)
    end
    local cname = fname..".config"
    local t = textutils.serialize{...}
    filewrite(cname, t)
end

--prints a small message and waits for keypress before continuing
function pause(message) -- defaults to [press any key]
    local tX,tY = term.getCursorPos()
    print(message or "[press any key]")
    os.pullEvent("key")
    term.setCursorPos(tX,tY)
end

--provides the user a list of values to choose from by clicking, and runs a function based on that choice.
--choiceTable = { {string, function}, ... }
--monitor - optional monitor peripheral to read touch events from. If nil, defaults to mouse_click events.
--returns whatever is returned from the called function.
function mouse_fchoice(choiceTable, monitor)
    local oldTerm = term.current()
    if monitor then
        term.redirect(monitor)
    end
    local _, startPoint = term.getCursorPos()
    local cursor = 1
    local input = nil
    for k, v in ipairs(choiceTable) do
        print(" "..v[1])
    end
    repeat
        for k, v in ipairs(choices) do
            term.setCursorPos(1, startPoint+(k-1))
            term.write(v[1])
        end
        local tx, ty
        if monitor then
            local name
            repeat
            _, name, tx, ty = os.pullEvent("monitor_touch")
            until name==peripheral.getName(monitor)
        else
            _, _, tx, ty = os.pullEvent("mouse_click")
        end
        local index = (ty-startPoint)+1
        if index > 0 and index <= #choiceTable then
            input = choiceTable[index]
        end
    until input
    term.redirect(oldTerm)
return input[2]()
end

function is_in(target, list)
    for _, v in ipairs(list) do
        if v == target then
            return true
        end
    end
    return false
end

--inclusive.
function between(low, mid, high)
    return low <= mid and mid <= high
end

return {colorPrint = colorPrint, colorWrite = colorWrite, choice = choice, fchoice=fchoice, fileread = fileread, filewrite = filewrite, configread=configread, configwrite=configwrite, pause = pause, is_in=is_in, mouse_fchoice=mouse_fchoice, between=between}
