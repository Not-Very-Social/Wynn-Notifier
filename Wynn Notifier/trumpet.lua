-- Sections of the main script "script.lua" contained scripting for the trumpet particle effect
-- The trumpet particle effect was never completed and never got upgraded to a modular design so
-- I've seperated it into its own script for now, so that the code isn't lost, but also doesn't
-- make the main script file cluttered with code for a completely seperate and unpolished system.

-- Uses the Confetti library by manuel_2867

--[[

-- Variables for the Trumpet particle
local CastingTime = 6
local TrumpetToggle = true
local TrumpetCasting = false
local TrumpetDelta = 0
local TrumpetCooldown = 0
local TrumpetCooldownMax = 395

--Keybinds
local sneakKey = keybinds:fromVanilla("key.sneak")
local spell1key = keybinds:newKeybind("1st Spell Keybind", "key.mouse.4", false)
local spell2key = keybinds:newKeybind("2nd Spell Keybind", "key.keyboard.p", false)
local spell3key = keybinds:newKeybind("3rd Spell Keybind", "key.keyboard.p", false)
local spell4key = keybinds:newKeybind("4th Spell Keybind", "key.mouse.5", false)

-- Register Particles
local confetti = require("lib.confetti")

confetti.registerSprite("TrumpetText", textures["Tex.TrumpetText"], vec(0,0,99,9), 50)

function pings.trumpetParticle()
  confetti.newParticle(
    "TrumpetText",
    player:getPos() + vec(0, 2, 0), vec(0, 1.5, 0),
    {
      --acceleration=vec(0,-0.0025,0),
      friction=0.6,
      billboard=true,
      emissive=true,
      scale=1,
      --scaleOverTime=0.02
    }
  )
end

function spell4key.press()
  if sneakKey:isPressed() and TrumpetCooldown == 0 and TrumpetToggle == true then
    TrumpetCasting = true
  end
end


function resetCooldowns()
  TrumpetCooldown = 0
end

function pings.toggleTrumpet()
  TrumpetToggle = not TrumpetToggle
end

local ResetCooldownsAction = actionWheel_Main:newAction()
  :title("Reset Cooldowns")
  :item("minecraft:barrier")
  :onLeftClick(pings.resetCooldowns)

local toggleTrumpetAction = actionWheel_Main:newAction()
  :title("Toggle Trumpet Text")
  :item("minecraft:goat_horn")
  :onLeftClick(toggleTrumpet)

function events.tick()
  
  if TrumpetCasting == true then
    TrumpetDelta = TrumpetDelta + 1
    
    if TrumpetDelta >= CastingTime then
      pings.trumpetParticle()
      TrumpetCasting = false
      TrumpetDelta = 0
      TrumpetCooldown = TrumpetCooldownMax
    end
  
  end

  if TrumpetCooldown > 0 then
    TrumpetCooldown = TrumpetCooldown - 1
  end

end
]]