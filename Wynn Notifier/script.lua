-- Set rendering information for tags
models.model.root.TagPivots:setPrimaryRenderType("CUTOUT_EMISSIVE_SOLID")
models.model.root.TagPivots:setParentType("BILLBOARD")
models.model.root.TagHUD:setParentType("HUD")


-- Tags that have associated textures
-- Textures need to be in the model.bbmodel file for it to be valid
--[[ 
  TEMPLATE = {
    ACTIVE = false, 
    TEXT = textures["Tex.TEMPLATEText"], 
    ICON = textures["Tex.TEMPLATEIcon"], 
    WIDTH = 0, 
    NAME = "TEMPLATE"},
]]
local ValidTags = {

  GUARDIAN = {
    ACTIVE = false, 
    TEXT = textures["Tex.GuardianText"], 
    ICON = textures["Tex.GuardianIcon"], 
    WIDTH = 49,
    NAME = "Guardian"},

  ALTRUISM = {
    ACTIVE = false, 
    TEXT = textures["Tex.AltruismText"], 
    ICON = textures["Tex.AltruismIcon"], 
    WIDTH = 49,
    NAME = "Altruism"},

  SAVIOURS_SACRIFICE = {
    ACTIVE = false, 
    TEXT = textures["Tex.Saviours_SacrificeText"], 
    ICON = textures["Tex.Saviours_SacrificeIcon"], 
    WIDTH = 107,
    NAME = "Saviour's Sacrifice"},

  DIVINE_HONOR = {
    ACTIVE = false, 
    TEXT = textures["Tex.Divine_HonorText"], 
    ICON = textures["Tex.Divine_HonorIcon"],
    WIDTH = 71,
    NAME = "Divine Honour"}
}

-- Easy references to the physical tags in the model
local TagSlots = {}
TagSlots[1] = {HEAD = models.model.root.TagPivots.Tag1, HUD = models.model.root.TagHUD.Tag1HUD}
TagSlots[2] = {HEAD = models.model.root.TagPivots.Tag2, HUD = models.model.root.TagHUD.Tag2HUD}
TagSlots[3] = {HEAD = models.model.root.TagPivots.Tag3, HUD = models.model.root.TagHUD.Tag3HUD}

local TotalTagSlots = 3 -- Variable has to be manually updated as lua has no easy way of getting the length of a table

local IconTags = false
local VectorToTag = vec(0, 0, 0)
local DistanceToTag = 0.0

local actionWheel_Main = action_wheel:newPage()
local actionWheel_Tags = action_wheel:newPage()

action_wheel:setPage(actionWheel_Main)


-- In Figura, pings are functions that get executed on all clients. Figura is designed this way to avoid
-- overstressing networks that are being sent every piece of information that other players just don't need.
function pings.UpdateDisplayedTags()
  
  -- Reset all tags to be empty
  local CurrentTagSlot = 1
  TagSlots[1].HEAD:setPrimaryTexture("CUSTOM", textures["Tex.nullTex"])
  TagSlots[2].HEAD:setPrimaryTexture("CUSTOM", textures["Tex.nullTex"])
  TagSlots[3].HEAD:setPrimaryTexture("CUSTOM", textures["Tex.nullTex"])
  TagSlots[1].HEAD:setScale(0, 0, 0)
  TagSlots[2].HEAD:setScale(0, 0, 0)
  TagSlots[3].HEAD:setScale(0, 0, 0)
  TagSlots[1].HUD:setPrimaryTexture("CUSTOM", textures["Tex.nullTex"])
  TagSlots[2].HUD:setPrimaryTexture("CUSTOM", textures["Tex.nullTex"])
  TagSlots[3].HUD:setPrimaryTexture("CUSTOM", textures["Tex.nullTex"])

  if IconTags == false then

    for index in pairs(ValidTags) do
      
      if ValidTags[index].ACTIVE == true and CurrentTagSlot <= TotalTagSlots then
        
        TagSlots[CurrentTagSlot].HEAD:setPrimaryTexture("CUSTOM", ValidTags[index].TEXT)
        TagSlots[CurrentTagSlot].HUD:setPrimaryTexture("CUSTOM", ValidTags[index].TEXT)

        TagSlots[CurrentTagSlot].HEAD:setScale(128, 1, 1) -- Multiplies the scale by the numbers used in the Block Bench editor, effectively making the tags 128 x 0 x 9 in size
        TagSlots[CurrentTagSlot].HUD:setScale(128, 1, 1)

        TagSlots[CurrentTagSlot].HEAD:setUVPixels( (128 - ValidTags[index].WIDTH) / -2 +1 , 0) -- Adjusts the texture's position so that its centered
        TagSlots[CurrentTagSlot].HUD:setPos(0, 0, 0)

        CurrentTagSlot = CurrentTagSlot + 1

      end
    end

  elseif IconTags == true then

    for index in pairs(ValidTags) do

      if ValidTags[index].ACTIVE == true and CurrentTagSlot <= TotalTagSlots then

        TagSlots[CurrentTagSlot].HEAD:setPrimaryTexture("CUSTOM", ValidTags[index].ICON)
        TagSlots[CurrentTagSlot].HUD:setPrimaryTexture("CUSTOM", ValidTags[index].ICON)

        TagSlots[CurrentTagSlot].HEAD:setScale(30, 1, 2)
        TagSlots[CurrentTagSlot].HUD:setScale(15, 1, 1)

        TagSlots[CurrentTagSlot].HEAD:setUVPixels(0, 0) -- Default UVs to fix offset from text version
        TagSlots[CurrentTagSlot].HUD:setPos(85, 0, 0)

        CurrentTagSlot = CurrentTagSlot + 1

      end
    end
  end
end



-- Tag functions
function pings.IconTagsToggle()
  IconTags = not IconTags
  pings.UpdateDisplayedTags()
end

function pings.resetTags() -- Toggles all tags to off, syncs clients
  for index in pairs(ValidTags) do
    ValidTags[index].ACTIVE = false
  end
  IconTags = false
  pings.UpdateDisplayedTags()
end


-- Previously this toggle tag function was seperated into 1 function per tag which, whilst working, didn't lend itself
-- to a modular design. I decided to compress all those functions into a single function that would then easily be able
-- to be called by the actions to toggle the tag. Unfortunately it ended up being a bulkier solution than I would've liked
-- and now definitely performs worse (though by an insignificant amount at this scale) due to it using a linear search
-- as opposed to directly changing the variables. In the future though this would speed up implementation speed, and a
-- faster searching method may be possible to implement if the number of tags ever becomes too much.
function pings.ToggleTag(TAG)
  
  for index in pairs(ValidTags) do
    if TAG == ValidTags[index].NAME then
      ValidTags[index].ACTIVE = not ValidTags[index].ACTIVE
    end
  end

  pings.UpdateDisplayedTags()
end


------------------
-- ACTION WHEEL --
------------------

-- Submenu travel
local toTags = actionWheel_Main:newAction()
  :title("Tags")
  :item("minecraft:name_tag")
  :onLeftClick(function()action_wheel:setPage(actionWheel_Tags)end)

local returnFromTags = actionWheel_Tags:newAction()
  :title("Back")
  :item("minecraft:barrier")
  :onLeftClick(function()action_wheel:setPage(actionWheel_Main)end)


-- Main Wheel
local IconTagsAction = actionWheel_Main:newAction()
  :title("Use Tag Icons")
  :item("minecraft:oak_sign")
  :onLeftClick(pings.IconTagsToggle)

local resetTagsAction = actionWheel_Main:newAction()
  :title("Reset Tags")
  :item("minecraft:arrow")
  :onLeftClick(pings.resetTags)


-- Tags Wheel
local toggleGuardianTagAction = actionWheel_Tags:newAction()
  :title("Guardian")
  :texture(ValidTags.GUARDIAN.ICON)
  :onLeftClick(function() pings.ToggleTag(ValidTags.GUARDIAN.NAME) end) -- Have to use a function in order to send arguments

local toggleAltruismTagAction = actionWheel_Tags:newAction()
  :title("Altruism")
  :texture(ValidTags.ALTRUISM.ICON)
  :onLeftClick(function() pings.ToggleTag(ValidTags.ALTRUISM.NAME) end)

local toggleSavioursSacrificeTagAction = actionWheel_Tags:newAction()
  :title("Saviour's Sacrifice")
  :texture(ValidTags.SAVIOURS_SACRIFICE.ICON)
  :onLeftClick(function() pings.ToggleTag(ValidTags.SAVIOURS_SACRIFICE.NAME) end)

local toggleDivineHonorTagAction = actionWheel_Tags:newAction()
  :title("Divine Honor")
  :texture(ValidTags.DIVINE_HONOR.ICON)
  :onLeftClick(function() pings.ToggleTag(ValidTags.DIVINE_HONOR.NAME) end)



function events.render(delta, context)
  
  -- Scales text based on camera's distance to the tags
  VectorToTag = (client:getCameraPos() - models.model.root.TagPivots:partToWorldMatrix():apply())

  if IconTags == false then
    DistanceToTag = math.clamp(VectorToTag:length()*0.075, 0.4, 1.75)
  elseif IconTags == true then
    DistanceToTag = math.clamp(VectorToTag:length()*0.05, 0.2, 0.8)
  end

  for index in pairs(TagSlots) do
    TagSlots[index].HEAD:setOffsetScale(DistanceToTag)
  end

end
