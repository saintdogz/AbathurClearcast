-- Abathur Clearcast | Botanical Saintdogz and ChatGPT
-- Blizzard owns live visibility. Never inspect a live button or its aura.
local addon = "Abathur Clearcast"
local spell = 16870
local mana, blue, previews = 29166, nil, {}
local path = "Interface\\AddOns\\AbathurClearcast\\"
local defaults = {enabled=true, leaves=true, brightness=.85}
local cfg, host, container, live
local ready, pending, problem, animationProblem = false, false

local sides = {"TOP","BOTTOM","LEFT","RIGHT"}
local coords = {{0,0,0,1,1,0,1,1},{0,1,0,0,1,1,1,0},
                {0,0,1,0,0,1,1,1},{0,1,1,1,0,0,1,0}}
local function random(i) return (math.sin(i*78.233)*43758.5453)%1 end
local function message(s) print("|cff64ffae"..addon.."|r "..s) end

-- All textures are anchored before handing their animation groups to WoW.
local function art(parent,button,inner)
    local scene={groups={}}
    local function layer()
        local f=CreateFrame("Frame",nil,parent)
        f:SetAllPoints(parent)
        f:EnableMouse(false)
        return f
    end
    scene.light=layer()
    scene.foliage=layer()
    local function texture(frame,name,blend)
        local t=frame:CreateTexture(nil,"ARTWORK")
        t:SetTexture(path..name..".tga")
        t:SetBlendMode(blend)
        return t
    end
    local function animate(t,build,once)
        if animationProblem then return end
        local ok,err=pcall(function()
            local g=t:CreateAnimationGroup()
            if not once then g:SetLooping("REPEAT") end
            build(g)
            if button then button:AddAuraShownAnimation(g)
            else table.insert(scene.groups,g) end
        end)
        if not ok then animationProblem=tostring(err) end
    end
    local function alpha(g,order,seconds,a,b)
        local anim=g:CreateAnimation("Alpha")
        anim:SetOrder(order)
        anim:SetDuration(seconds)
        anim:SetFromAlpha(a)
        anim:SetToAlpha(b)
        anim:SetSmoothing("IN_OUT")
    end
    local w,h=UIParent:GetWidth(),UIParent:GetHeight()
    for i=inner and 3 or 1,4 do
        local edge=sides[i]
        if inner then
            local moon=texture(scene.light,"Luna","ADD")
            moon:SetSize(h*.12,h*.12)
            moon:SetPoint(edge,scene.light,edge,(i==3 and 1 or -1)*h*.007,0)
            if i==4 then moon:SetTexCoord(1,0,0,1) end
            animate(moon,function(g)
                alpha(g,1,1.3,.62,1)
                alpha(g,2,1.3,1,.62)
            end)
        end
        for n=0,1 do
            local t=texture(scene.light,(inner and "Tide" or "Veil")..n,inner and n==0 and "BLEND" or "ADD")
            t:SetTexCoord(unpack(coords[i]))
            t:SetPoint(edge,scene.light,edge)
            local depth=n==0 and .095 or .14
            t:SetSize(i<3 and w or w*depth,i<3 and h*depth or h)
            t:SetAlpha(n==0 and .58 or .12)
            animate(t,function(g)
                if inner then
                    local d=n==0 and 1.65 or 1.15
                    local lo,hi=n==0 and .84 or .22,n==0 and 1 or .82
                    alpha(g,1,d,lo,hi)
                    alpha(g,2,d,hi,lo)
                    if n==1 then
                        t:SetSize(w*depth,h*1.14)
                        for j=1,2 do
                            local m=g:CreateAnimation("Translation")
                            m:SetOrder(j)
                            m:SetOffset(0,(j==1 and 1 or -1)*h*.06)
                            m:SetDuration(d)
                            m:SetSmoothing("IN_OUT")
                        end
                    end
                elseif n==0 then
                    alpha(g,1,1.05,.42,.78)
                    alpha(g,2,1.05,.78,.42)
                else
                    alpha(g,1,.48,1,.12)
                end
            end,not inner and n==1)
        end
    end
    for i=1,inner and 54 or 88 do
        local leaf=not inner and i<=28
        local frame=leaf and scene.foliage or scene.light
        local t=texture(frame,inner and "Spark" or leaf and ("Leaf"..(i%3==0 and 1 or 0)) or "Wisp",leaf and "BLEND" or "ADD")
        local side=(i-1)%4+1
        local along=((math.floor((i-1)/4)+random(i)*.78)/(leaf and 7 or 15))%1
        if inner then side=3+i%2 along=(math.floor((i-1)/2)+random(i))/28 end
        local depth=.018+.065*random(i+85)
        local x,y=along,depth
        if side==2 then y=1-depth
        elseif side==3 then x,y=depth,along
        elseif side==4 then x,y=1-depth,along end
        local size=(leaf and 31 or 13)*(1+random(i+50))*h/850
        t:SetSize(size,size)
        t:SetPoint("CENTER",frame,"TOPLEFT",x*w,-y*h)
        if leaf then t:SetRotation(random(i+32)*6.28) end
        t:SetAlpha(.78)
        animate(t,function(g)
            local d=(leaf and 1.8 or .65)*(1+random(i+66))
            local dx=(side<3 and .04 or .016)*(side==4 and -1 or 1)*w
            local dy=(side<3 and .018 or .04)*(side==1 and -1 or 1)*h
            for j=1,2 do
                local m=g:CreateAnimation("Translation")
                m:SetOrder(j)
                m:SetOffset(j==1 and dx or -dx,j==1 and dy or -dy)
                m:SetSmoothing("IN_OUT")
                m:SetDuration(d)
                local bright=(i%2==0)==(j==1)
                alpha(g,j,d,bright and .28 or .93,bright and .93 or .28)
            end
        end)
    end
    return scene
end

local function style(scene)
    scene.light:SetAlpha(cfg.brightness)
    scene.foliage:SetAlpha(cfg.leaves and cfg.brightness or 0)
end
local function bind()
    host=CreateFrame("Frame",nil,UIParent)
    host:SetAllPoints(UIParent)
    host:SetFrameStrata("LOW")
    host:EnableMouse(false)
    container=CreateFrame("AuraContainer",nil,host,"CustomAuraContainerTemplate")
    container:SetEnabled(false)
    container:SetAllPoints(host)
    container:EnableMouse(false)
    container:SetAuraProcessingPolicy(CustomAuraContainerAuraProcessingPolicy.None)
    container:AddAuraSlot("AbathurClearcasting","HELPFUL",{
        candidateFilters={includeSpellIDs={[spell]=true}},
        initializeFrame=function(button)
            button:SetAllPoints(container)
            button:EnableMouse(false)
            live=art(button,button)
            style(live)
        end
    })
    container:AddAuraSlot("AbathurInnervate","HELPFUL",{
        candidateFilters={includeSpellIDs={[mana]=true}},
        initializeFrame=function(button)
            button:SetAllPoints(container)
            button:EnableMouse(false)
            blue=art(button,button,true)
            style(blue)
        end
    })
    container:SetUnit("player")
    ready=true
end
local function configure()
    if InCombatLockdown() then pending=true return end
    pending=false
    local ok,err=pcall(function()
        if not container then bind() end
        if not ready then return end
        if live then style(live) end
        if blue then style(blue) end
        container:SetShown(cfg.enabled)
        container:SetEnabled(cfg.enabled)
        if cfg.enabled then container:UpdateAllAuras() end
    end)
    if not ok then
        problem=tostring(err)
        message("Setup failed. "..problem)
    elseif ready then problem=nil end
end
local function demo(inner)
    local preview=previews[inner]
    if not preview then
        local frame=CreateFrame("Frame",nil,UIParent)
        frame:SetAllPoints(UIParent)
        frame:SetFrameStrata("LOW")
        frame:EnableMouse(false)
        preview=art(frame,nil,inner)
        previews[inner]=preview
        preview.frame=frame
    end
    style(preview)
    preview.frame:Show()
    for _,g in ipairs(preview.groups) do g:Stop() g:Play() end
    preview.ticket=(preview.ticket or 0)+1
    local ticket=preview.ticket
    C_Timer.After(5,function()
        if ticket~=preview.ticket then return end
        for _,g in ipairs(preview.groups) do g:Stop() end
        preview.frame:Hide()
    end)
end
local events=CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent",function(_,event)
    if event=="PLAYER_LOGIN" then
        AbathurClearcastDB=AbathurClearcastDB or {}
        cfg=AbathurClearcastDB
        for k,v in pairs(defaults) do
            if type(cfg[k])~=type(v) then cfg[k]=v end
        end
        configure()
    elseif pending then configure() end
end)
SLASH_ABATHURCLEARCAST1="/abacc"
SlashCmdList.ABATHURCLEARCAST=function(msg)
    local arg=msg:lower():match("^%s*(.-)%s*$")
    if arg=="test" or arg=="" then demo(false) return end
    if arg=="inner" or arg=="both" then
        if arg=="both" then demo(false) end
        demo(true) return
    end
    if arg=="status" then
        message("1.2.0 | "..(cfg.enabled and "on" or "off").." | native slot "..(ready and "configured" or "unavailable").." | art "..(live and "built" or "pending").." | spell "..spell.." | Innervate "..mana.." "..(blue and "built" or "pending"))
        if problem then message(problem) end
        if animationProblem then message("Animation: "..animationProblem) end
        if pending then message("Changes waiting for combat to end.") end
        return
    elseif arg=="on" or arg=="off" then cfg.enabled=arg=="on"
    elseif arg=="leaves" then cfg.leaves=not cfg.leaves
    elseif tonumber(arg) then cfg.brightness=math.max(10,math.min(100,tonumber(arg)))/100
    else message("/abacc test, inner, both, status, on, off, leaves or 10-100") return end
    configure()
    for _,scene in pairs(previews) do style(scene) end
    message(pending and "Changes apply after combat." or ("Brightness %d%%, leaves %s, alert %s"):format(cfg.brightness*100,cfg.leaves and "on" or "off",cfg.enabled and "on" or "off"))
end
