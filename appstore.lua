--appstore v2.1
--by nobleRadical

-- gets a file from the remote repository.
function getFile(path)
    local RQ, reason = http.get("https://raw.githubusercontent.com/nobleRadical/appstore/refs/heads/main/" .. path.."?time="..os.epoch())
    if RQ then
        return RQ.readAll()
    else
        return nil, reason
    end
end

function usage()
printError[[Usage: 
appstore <program>
appstore list]]
end

function main()
    if arg[1]=="list" then
        list()
    elseif arg[1]=="help" or arg[1]=="/?" or arg[1]=="?" or arg[1]==nil then
        usage()
    else
        download(arg[1])
    end
end

function list()
    local RQ, reason = http.get("https://api.github.com/repos/nobleRadical/appstore/git/trees/main?recursive=1")
    if not RQ then
        printError"Couldn't connect. Reason:"
        printError(reason)
        return
    end
    local resTable, reason = textutils.unserialiseJSON(RQ.readAll())
    if not resTable then
        printError"Couldn't read program list. Reason:"
        printError(reason)
        return
    end
    local programs = {}
    for _,node in ipairs(resTable.tree) do
        if string.sub(node.path, -4)==".lua" then
            table.insert(programs, string.sub(node.path, 1, -5))
        end
    end
    print("Programs:")
    textutils.pagedTabulate(programs)
end

function download(name)
    print("Downloading "..name.."...")
    local filename, filetext, reason
    for _,fn in ipairs{name, name..".lua", "apis/"..name,"apis/"..name..".lua"} do
        filename = fn
        filetext, reason = getFile(filename)
        if filetext then break end
    end
    if not filetext then
        printError("Couldn't download file:")
        printError(reason)
        return
    end
    print("Downloaded.")
    local f = fs.open(filename, "w")
    f.write(filetext)
    f.close()
    print("Saved as "..filename)
end

main()