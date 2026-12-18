import sys
sys.path.insert(0,'.testdeps')
from lupa.lua51 import LuaRuntime
from pathlib import Path
lua=LuaRuntime()
lua.execute("""
UIParent={GetWidth=function()return 1440 end,GetHeight=function()return 810 end}
SlashCmdList={} frames={} textures={} groups={} timers={}
CustomAuraContainerAuraProcessingPolicy={None=0}
C_Timer={After=function(seconds,fn) assert(seconds==5) table.insert(timers,fn) end}
function InCombatLockdown() return combat end
local f={}
local function object() return setmetatable({},{__index=f}) end
for _,k in ipairs({"SetAlpha","SetPoint","SetRotation","SetTexture","SetBlendMode","SetSize","SetFrameStrata","SetAllPoints","SetTexCoord","SetOrder","SetOffset","SetDuration","SetFromAlpha","SetToAlpha","SetLooping","SetSmoothing"}) do
 f[k]=function(self,...) self[k:sub(4)]={...} end
end
function f:EnableMouse(b) assert(b==false) self.clickThrough=true end
function f:RegisterEvent(event) self[event]=true end
function f:SetScript(k,v) assert(k=="OnEvent") self[k]=v end
function f:CreateTexture()
 local t=object() table.insert(textures,t) return t
end
function f:CreateAnimationGroup() return object() end
function f:CreateAnimation(k) assert(k=="Alpha" or k=="Translation") return object() end
function f:AddAuraShownAnimation(g) assert(not combat) table.insert(groups,g) end
function f:Play() self.playing=true end
function f:Stop() self.playing=false end
function f:Show() self.shown=true end
function f:Hide() self.shown=false end
function f:SetShown(b) assert(not combat) self.shown=b end
function f:SetEnabled(b) assert(not combat) self.enabled=b end
function f:SetAuraProcessingPolicy(p) assert(p==0) end
function f:SetUnit(u) assert(u=="player") end
function f:UpdateAllAuras() assert(self.enabled and self.shown) end
function f:AddAuraSlot(k,filter,config)
 local id=({AbathurClearcasting=16870,AbathurInnervate=29166})[k]
 assert(filter=="HELPFUL" and config.candidateFilters.includeSpellIDs[id])
 assert(next(config.candidateFilters)=="includeSpellIDs" and not next(config.candidateFilters,"includeSpellIDs"))
 button=object()
 config.initializeFrame(button)
end
function CreateFrame(kind,name,parent,template)
 local t=object()
 if kind=="AuraContainer" then
  assert(template=="CustomAuraContainerTemplate")
  container=t
 end
 table.insert(frames,t)
 return t
end
function f:SetAuraSlotEnabled(key,b) assert(not combat and key=="AbathurClearcasting") self.slot=b end
""")
lua.execute(Path('AbathurClearcast/Clearcast.lua').read_text())
lua.execute("""
local events=frames[1]
local cmd=SlashCmdList.ABATHURCLEARCAST
events:OnEvent("PLAYER_LOGIN")
cmd("status")
assert(container.enabled and button.clickThrough and container.clickThrough)
assert(#textures==156 and #groups==156)
combat=true
cmd("off")
assert(container.enabled)
combat=false
events:OnEvent("PLAYER_REGEN_ENABLED")
assert(not container.enabled)
cmd("on")
cmd("test")
cmd("test")
assert(#textures==252 and #groups==156)
timers[1]() timers[2]()
cmd("inner")
cmd("both")
assert(container.enabled and #textures==312 and #groups==156)
timers[3]()
assert(frames[11].shown and frames[8].shown)
timers[4]() timers[5]()
assert(not frames[11].shown and not frames[8].shown)
cmd("leaves")
cmd("45")
assert(AbathurClearcastDB.brightness==.45 and not AbathurClearcastDB.leaves)
""")
print('Native aura slot, filter, click-through, animation groups, combat settings and preview separation passed')
