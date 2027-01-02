--auto-tool-enchanter v1.0
--by nobleRadical

assert(fs.exists("apis/kasutils.lua"), [[Requires kasutils. If you have appstore, use
appstore kasutils to install.]])
ks = require "apis.kasutils"

-- A mapping of enchantments to the peripheral name of an inventory.
-- When the inventory receives an item, it should remove it, enchant it, and place it back.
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

print("input depot peripheral name:")
item_depot_name = ks.fileread("auto-enchanter.config") or read()
ks.filewrite("auto-enchanter.config", item_depot_name)


len_ench = 0
for _,_ in pairs(ench) do len_ench = len_ench + 1 end

if not peripheral.hasType(item_depot_name, "inventory") then
    printError("That's not a depot, stupid.")
    return
end
item_depot = peripheral.wrap(item_depot_name)

function convMonitor()
    monitor = peripheral.find("monitor")
    if monitor then
        term.redirect(monitor)
    end
end

function CLI()
    while true do
    ::start::
        os.startTimer(1)
        term.clear()
        term.setCursorPos(1,1)
        print("Auto-Enchanter v1")
        ks.colorPrint("nobleRadical\n", colors.gray)
    ::mainmenu::
        item = item_depot.getItemDetail(1)
        if not item then
            print("No item found.\nPut an item on the depot to get started!")
            os.pullEvent("timer")
        else
            ench_on_item = {}
            for i,_ in pairs(ench) do
                ench_on_item[i]=false
            end

            if not item.enchantments then
                print(string.format("Item: %s\nNo Enchantments.", item.displayName))
            else
                print("Item: "..item.displayName)
                for i,v in pairs(item.enchantments) do
                    ks.colorPrint(v.displayName, colors.cyan)
                    if ench_on_item[v.displayName]==false then ench_on_item[v.displayName]=true end
                end
            end
    ::options::
            local _,ySize = term.getSize()
            term.setCursorPos(1,ySize)
            ks.colorWrite("[ADD]", colors.yellow)
            term.write(" Enchantments")
    ::react::
            repeat
                local e = os.pullEvent()
                if ks.is_in(e, {"mouse_click","monitor_touch"}) then
                    pick()
                    break
                end
            until e=="timer"
        end
    end
end

function pick()
    ::setup::
    local pageNum = 1
    local readbuffer = {}
    local _, ySize = term.getSize()

    ::linebuffer::
    local linebuffer = {}
    local index = 1
    for i,v in pairs(ench_on_item) do
        if not ench[i]=="" then
            linebuffer[index] = {i, (ench_on_item[i] and 1 or 0)}
            index = index + 1
        end
    end

    while true do
        local displaybuffer = {}
    ::filter::
        local searchtext = table.concat(readbuffer,"")
        for i,v in ipairs(linebuffer) do
            if string.sub(string.lower(v[1]), 1, #searchtext)==searchtext then
                table.insert(displaybuffer, v)
            end
        end
    
    ::paginate::
        local total = #displaybuffer
        local perPage = ySize - 2
        local pages = math.ceil(total/perPage)
    
    ::draw:: --(pageNum, displaybuffer)
        term.clear()
        term.setCursorPos(1,1)
        --header
        if searchtext=="" then
            write("Type to search")
        else
            write(searchtext)
        end
        --body
        term.setCursorPos(1,2)
        local start = perPage*(pageNum-1) + 1
        for i=start,start-1+perPage,1 do
            if not displaybuffer[i] then break end
            if displaybuffer[i][2]==0 then
                ks.colorPrint(displaybuffer[i][1], colors.lightGray)
            elseif displaybuffer[i][2]==1 then
                local oldB = term.getBackgroundColor()
                term.setBackgroundColor(colors.gray)
                term.clearLine()
                ks.colorPrint(displaybuffer[i][1], colors.white)
                term.setBackgroundColor(oldB)
            elseif displaybuffer[i][2]==2 then
                local oldB = term.getBackgroundColor()
                term.setBackgroundColor(colors.green)
                term.clearLine()
                ks.colorPrint(displaybuffer[i][1], colors.white)
                term.setBackgroundColor(oldB)
            end
        end
        --footer
        term.setCursorPos(1,ySize)
        ks.colorWrite("[<-] [->] [ADD] [BACK]", colors.yellow)
        ::react::
        local e,k,x,y
        repeat
            e,k,x,y = os.pullEvent()
        until ks.is_in(e, {"key","mouse_click","monitor_touch"})
        if e=="key" then
            if k==keys.backspace then
                table.remove(readbuffer)
            else
                local temp = keys.getName(k)
                if #temp==1 then
                    table.insert(readbuffer,temp)
                end
            end
        else
            if y < ySize then
                local i = y+start-2
                if displaybuffer[i][2]==0 then
                    displaybuffer[i][2]=2
                elseif displaybuffer[i][2]==2 then
                    displaybuffer[i][2]=0
                end
            else
                if ks.between(1,x,4) then
                    pageNum = math.max(pageNum-1,1)
                elseif ks.between(6,x,9) then
                    pageNum = math.min(pageNum+1,pages)
                elseif ks.between(11,x,15) then
            ::add::
                    local enchToAdd = {}
                    local existingEnch = {}
                    for _,v in ipairs(displaybuffer) do
                        if v[2]==2 then
                            table.insert(enchToAdd,v[1])
                        end
                        if v[2]==1 then
                            table.insert(existingEnch,v[1])
                        end
                    end
                    add(existingEnch, enchToAdd)
                    return
                elseif ks.between(17,x,22) then
                    return
                end
            end
        end
    end
end

function add(existingEnch, enchToAdd)
    item = item_depot.getItemDetail(1)
    term.clear()
    term.setCursorPos(1,1)
    print(">"..item.displayName)
    for i,v in ipairs(existingEnch) do
        sleep(0.1)
        ks.colorPrint(v, colors.green)
    end

    for i,v in ipairs(enchToAdd) do
        local sx,sy = term.getCursorPos()
        ks.colorWrite(v.."...", colors.orange)

        peripheral.call(ench[v], "pullItems", item_depot_name, 1)
        sleep(5)
        while not next(peripheral.call(ench[v], "list")) do
            sleep(1)
        end
        peripheral.call(ench[v], "pushItems", item_depot_name, 1)

        item = item_depot.getItemDetail(1)
        term.clearLine()
        term.setCursorPos(sx,sy)
        local hasNewEnch = false
        for _,e in pairs(item.enchantments or {}) do
            if e.displayName==v then
                hasNewEnch = true
            end
        end
        if hasNewEnch then
            ks.colorPrint(v.."...V", colors.green)
        else
            ks.colorWrite(v.."...X", colors.red)
            --diagnose the issue
            print("")
        end
    end
    print"Done!"
    sleep(0.5)
end


if arg[1]=="monitor" then convMonitor() end
CLI()
