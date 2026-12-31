ks = require "kasutils"

item_depot_name = ""
ench = {
    ["Curse of Binding I"]="",
    ["Curse of Vanishing I"]="",
    ["Wind Burst III"]="",
    ["Channeling I"]="",
    ["Frost Walker II"]="",
    ["Riptide III"]="",
    ["Soul Speed III"]="",
    ["Aqua Affinity I"]="",
    ["Bane of Arthropods V"]="",
    ["Blast Protection IV"]="",
    ["Breach IV"]="",
    ["Density V"]="",
    ["Depth Strider III"]="",
    ["Efficiency V"]="",
    ["Feather Falling IV"]="",
    ["Fire Aspect II"]="",
    ["Fire Protection IV"]="",
    ["Flame I"]="",
    ["Fortune III"]="",
    ["Impaling V"]="",
    ["Infinity I"]="",
    ["Knockback II"]="",
    ["Looting III"]="",
    ["Loyalty III"]="",
    ["Luck of the Sea III"]="",
    ["Lure III"]="",
    ["Mending I"]="",
    ["Multishot I"]="",
    ["Piercing IV"]="",
    ["Power V"]="",
    ["Projectile Protection IV"]="",
    ["Protection IV"]="",
    ["Punch II"]="",
    ["Quick Charge III"]="",
    ["Respiration III"]="",
    ["Sharpness V"]="",
    ["Silk Touch I"]="",
    ["Smite V"]="",
    ["Sweeping Edge III"]="",
    ["Swift Sneak III"]="",
    ["Thorns III"]="",
    ["Unbreaking III"]="",
    ["Capacity III"]="",
    ["Hell Strider II"]="",
    ["Potato Recovery III"]="",
    ["Backstabbing III"]="",
    ["Barbed I"]="",
}
len_ench = 0
for _,_ in pairs(ench) do len_ench = len_ench + 1 end

item_depot = peripheral.wrap(item_depot_name)

function CLI()
    while true do
    ::start::
        print("Auto-Enchanter v1")
        kasutils.colorPrint("nobleRadical\n", colors.gray)
    ::mainmenu::
        local item = item_depot.getItemDetail(1)
        if not item then
            print("No item found.\nPut an item on the depot to get started!")
        else
            local ench_on_item = {}
            for i,_ in pairs(ench) do
                ench_on_item[i]=false
            end

            if not item.enchantments then
                print("Item: %s\nNo Enchantments.":format(item.displayName))
            else
                print("Item: "..item.displayName)
                for i,v in pairs(item.enchantments) do
                    kasutils.colorPrint(v.displayName, colors.cyan)
                    if ench_on_item[i]==false then ench_on_item[i]==true end
                end
            end
    ::options::
            ks.mouse_fchoice{{"[ADD] Enchantments", add}, {"[STRIP] All Enchantments", strip}}
        end
    end
end

function add()
    term.clear()
    term.setCursorPos(1,1)
    local total = len_ench
    local _, perPage = term.getSize()
    local pages = math.ceil(total/perPage)
    local pageNum = 1
    



end