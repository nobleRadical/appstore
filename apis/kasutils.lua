--kasutils v1.10
--by nobleRadical

-- colorPrint - a utility function that should be
-- part of the standard library. (nobleRadical)
function colorPrint(text, color)
    local oldColor = term.getTextColor()
    term.setTextColor(color)
print(text)
    term.setTextColor(oldColor)
end
    
--colorWrite - colorPrint's cousin.
function colorWrite(text, color)
    local oldColor = term.getTextColor()
    term.setTextColor(color)
write(text)
    term.setTextColor(oldColor)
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

--prints a small message and waits for keypress before continuing
function pause(message) -- defaults to [press any key]
    local tX,tY = term.getCursorPos()
    print(message or "[press any key]")
    os.pullEvent("key")
    term.setCursorPos(tX,tY)
end

function mouse_fchoices(choiceTable)
    
end

return {colorPrint = colorPrint, colorWrite = colorWrite, choice = choice, fileread = fileread, filewrite = filewrite, pause = pause}
