--book-order v0.99
--by nobleRadical

assert(fs.exists("apis/kasutils.lua"), [[Requires kasutils. If you have appstore, use
appstore kasutils to install.]])
ks = require "apis.kasutils"

cc = require "cc.completion"

connections = {
    --the peripheral name of the inventory that contains the input books.
    input_name = "",
    -- A mapping of enchantments to the peripheral name of a depot 
    -- where a printer will copy the enchantment onto a book.
    ench = {
        ["Curse of Binding"]="",
        ["Curse of Vanishing"]="",
        ["Wind Burst III"]="",
        ["Channeling"]="",
        ["Frost Walker II"]="",
        ["Riptide III"]="",
        ["Soul Speed III"]="",
        ["Aqua Affinity"]="",
        ["Bane of Arthropods V"]="",
        ["Blast Protection IV"]="",
        ["Breach IV"]="",
        ["Density V"]="",
        ["Depth Strider III"]="",
        ["Efficiency V"]="",
        ["Feather Falling IV"]="",
        ["Fire Aspect II"]="",
        ["Fire Protection IV"]="",
        ["Flame"]="",
        ["Fortune III"]="",
        ["Impaling V"]="",
        ["Infinity"]="",
        ["Knockback II"]="",
        ["Looting III"]="",
        ["Loyalty III"]="",
        ["Luck of the Sea III"]="",
        ["Lure III"]="",
        ["Mending"]="",
        ["Multishot"]="",
        ["Piercing IV"]="",
        ["Power V"]="",
        ["Projectile Protection IV"]="",
        ["Protection IV"]="",
        ["Punch II"]="",
        ["Quick Charge III"]="",
        ["Respiration III"]="",
        ["Sharpness V"]="",
        ["Silk Touch"]="",
        ["Smite V"]="",
        ["Sweeping Edge III"]="",
        ["Swift Sneak III"]="",
        ["Thorns III"]="",
        ["Unbreaking III"]="",
        ["Capacity III"]="",
        ["Hell Strider II"]="",
        ["Potato Recovery III"]="",
        ["Backstabbing III"]="",
        ["Barbed II"]="",
        ["Execution III"]="",
    }
}

if fs.exists("book-order.config") then
    connections = textutils.unserialise(ks.fileread("book-order.config"))
end
if not peripheral.hasType(connections.input_name, "inventory") then
    printError("invalid input inventory")
    print("Enter input inventory peripheral name:")
    connections.input_name = read(nil,nil,cc.peripheral)
    print("Consider checking config. Command: edit book-order.config")
end
ks.filewrite("book-order.config", textutils.serialise(connections))

len_ench = 0
for _,_ in pairs(connections.ench) do len_ench = len_ench + 1 end

input = peripheral.wrap(connections.input_name)


function convMonitor()
    monitor = peripheral.find("monitor")
    if monitor then
        term.redirect(monitor)
    end
end

function order()
    ::setup::
    local pageNum = 1
    local readbuffer = {}
    local xSize, ySize = term.getSize()

    ::linebuffer::
    local linebuffer = {}
    for i,v in pairs(connections.ench) do
        table.insert(linebuffer,{i, 0})
    end
    table.sort(linebuffer, function(a,b) return a[1]<b[1] end)

    while true do
        ::filter::
        local displaybuffer = {}
        local searchtext = table.concat(readbuffer,"")
        local totalBooks = 0
        for i,v in ipairs(linebuffer) do
            totalBooks = totalBooks + v[2]
            if string.sub(string.lower(v[1]), 1, #searchtext)==searchtext then
                table.insert(displaybuffer, v)
            end
        end
    
    ::paginate::
        local lines = #displaybuffer
        local perPage = ySize - 2
        local pages = math.ceil(lines/perPage)
    
    ::draw:: --(pageNum, displaybuffer)
        term.clear()
        term.setCursorPos(1,1)
        --header
        local oldBg = term.getBackgroundColor()
        term.setBackgroundColor(colors.gray)
        term.clearLine()
        if searchtext=="" then
            ks.colorWrite("Order Up!", colors.white)
        else
            ks.colorWrite(searchtext, colors.white)
        end
        term.setBackgroundColor(oldBg)
        --body
        term.setCursorPos(1,2)
        local start = perPage*(pageNum-1) + 1
        for i=start,start-1+perPage,1 do
            if not displaybuffer[i] then break end
            if displaybuffer[i][2]==0 then
                ks.colorPrint(displaybuffer[i][1], colors.lightGray)
            else
                ks.colorWrite(displaybuffer[i][1], colors.white)
                ks.colorWrite(" "..tostring(displaybuffer[i][2]), colors.green)
                local _, temp = term.getCursorPos()
                term.setCursorPos(xSize-2, temp)
                ks.colorWrite(" - ", colors.white, colors.lightGray)
            end
        end
        --footer
        term.setCursorPos(1,ySize)
        ks.colorWrite("[<] [ORDER] [CLEAR] [>]", colors.yellow)
        if totalBooks > 0 then
            write(" ("..totalBooks..")")
        end
        ::react::
        local e,k,x,y
        repeat
            e,k,x,y = os.pullEvent()
        until ks.is_in(e, {"key","mouse_click","monitor_touch"})
        if e=="key" then
            if k==keys.backspace then
                table.remove(readbuffer)
            elseif k==keys.left then
                pageNum = math.max(pageNum-1,1)
            elseif k==keys.right then
                pageNum = math.min(pageNum+1,pages)
            else
                local temp = keys.getName(k)
                if #temp==1 then
                    table.insert(readbuffer,temp)
                end
                pageNum = 1
            end
        else
            if y==1 then
            elseif y < ySize then
                local i = y+start-2
                if displaybuffer[i] then
                    if x < xSize-2 then
                        displaybuffer[i][2] = displaybuffer[i][2] + 1
                    else
                        displaybuffer[i][2] = math.max(0,displaybuffer[i][2] - 1)
                    end
                end
            else
                if ks.between(1,x,3) then
                    pageNum = math.max(pageNum-1,1)
                elseif ks.between(21,x,23) then
                    pageNum = math.min(pageNum+1,pages)
                elseif ks.between(13,x,19) then
                    for i,v in pairs(linebuffer) do
                        v[2]=0
                    end
                    pageNum = 1
                    readbuffer = {}
                elseif ks.between(5,x,11) then
            ::checkadd::
                    local numBooks, garbage = checkInv(input)
                    if numBooks<totalBooks then
                        local message = totalBooks.." books needed."
                        term.setCursorPos(xSize-#message,ySize)
                        ks.colorWrite(message, colors.red)
                        sleep(1)
                        goto filter
                    end
                    if garbage then
                        local message = "garbage in input"
                        term.setCursorPos(xSize-#message,ySize)
                        ks.colorWrite(message, colors.red)
                        sleep(1)
                        goto filter
                    end
            ::add::
                    local enchList = {}
                    for _,v in ipairs(linebuffer) do
                        for i=1,v[2],1 do
                            table.insert(enchList, v)
                        end
                    end
                    add(enchList)
                    for i,v in pairs(linebuffer) do
                        v[2]=0
                    end
                    pageNum = 1
                    readbuffer = {}
                end
            end
        end
    end
end

function add(ench)
    term.clear()
    term.setCursorPos(1,1)
    print("Enchanting books...")
    local maxQuantity = 1
    for i,v in ipairs(ench) do
        ks.colorPrint(v[1].."...", colors.orange)
        maxQuantity = math.max(maxQuantity, v[2])
        peripheral.call(connections.ench[v[1]], "pullItems", connections.input_name, next(input.list()) or 1, v[2])
    end
    sleep(5*maxQuantity)
    term.setCursorPos(1,2)
    for i,v in ipairs(ench) do
        term.clearLine()
        if peripheral.call(connections.ench[v[1]], "getItemDetail", next(peripheral.call(connections.ench[v[1]],"list") or {}) or 1).enchantments then
            ks.colorWrite(v[1].."...V", colors.green)
        else
            ks.colorWrite(v[1].."...X", colors.red)
        end
        
        ks.colorWrite(" (collect items)", colors.lightGray)
        while peripheral.call(connections.ench[v[1]], "pushItems", connections.input_name, next(peripheral.call(connections.ench[v[1]],"list") or {}) or 1)==0 do
            sleep(1)
        end
        print("")

    end
    print"Done!"
    sleep(1)
end

function checkInv(input)
    local numBooks = 0
    local garbage = false
    for i,v in pairs(input.list()) do
        if ks.is_in(v.name, {"minecraft:book"}) then
            numBooks = numBooks+v.count
        else
            garbage = true
        end
    end
    return numBooks, garbage
end


if arg[1]=="monitor" then convMonitor() end
order()
