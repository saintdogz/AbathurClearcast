Abathur Clearcast 1.2.0 | WoW Forever 16001
Created by Botanical Saintdogz and ChatGPT

Close WoW and replace the AbathurClearcast folder under _forever_\Interface\AddOns.
On a Druid with Omen of Clarity, run /abacc on outside combat.
Blizzard controls the live display for Clearcasting (16870) and Innervate (29166) on you,
including Innervate from another druid. There is no polling,
combat log reader, key binding change or companion app. Settings are per character.
Changes made in combat wait until combat ends.

/abacc test     Preview for five seconds independently of the live buff.
/abacc inner    Preview blue Innervate for five seconds.
/abacc both     Preview both effects together.
/abacc status   Check native slot configuration and animation setup errors.
/abacc 60       Adjust brightness from 10 to 100. Default 85.
/abacc leaves   Toggle leaves. Glow and motes remain.
/abacc off      Disable automatic alerts.
/abacc on       Enable automatic alerts.

The status command cannot count protected combat procs. The old trace and log
commands are retired. The live effect disappears when WoW hides the aura.
The preview verifies the artwork only. Test a real proc separately.

Implementation references
https://www.curseforge.com/wow/addons/clarityproc
https://github.com/BenYtt/wow-forever-addons/blob/main/ForeverAuras/BlizzardAuraDisplay.lua
https://github.com/BenYtt/wow-forever-addons/blob/main/ForeverAuras/SecretAuraGlow.lua
