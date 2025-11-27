require "ISUI/ISPanel"
require "ISUI/ISButton"
require "ISUI/ISTickBox"
require "ISUI/ISLabel"
require "ISUI/ISTextEntryBox"

MS_GlobalCircularSizePanel = ISPanel:derive("MS_GlobalCircularSizePanel")

local FONT_HGT_SMALL = getTextManager():getFontHeight(UIFont.Small)

function MS_GlobalCircularSizePanel:new(x, y, width, height, player)
    local o = ISPanel:new(x, y, width, height)
    setmetatable(o, self)
    self.__index = self
    o.player = player
    o.borderColor = {r=0.4, g=0.4, b=0.4, a=1}
    o.backgroundColor = {r=0, g=0, b=0, a=0.8}
    o.moveWithMouse = true

    o.rowHeight = math.floor(FONT_HGT_SMALL*1.5)
    o.padding = math.floor(FONT_HGT_SMALL*0.2)
    o.buttonSize = math.floor(FONT_HGT_SMALL*1.2)

    o.MinusButton = getTexture("media/ui/ModernStatus/SettingPanel/Icon_Minus.png")
    o.PlusButton = getTexture("media/ui/ModernStatus/SettingPanel/Icon_Plus.png")

    return o
end

function MS_GlobalCircularSizePanel:initialise()
    ISPanel.initialise(self)
end

function MS_GlobalCircularSizePanel:close()
    self:setVisible(false)
    self:removeFromUIManager()
end

function MS_GlobalCircularSizePanel:createChildren()
    local closeSize = FONT_HGT_SMALL
    self.closeButton = MS_SquareButton:new(50 - closeSize - self.padding, (50 - FONT_HGT_SMALL) / 2, closeSize, getTexture("media/ui/ModernStatus/SettingPanel/Icon_Close.png"), self, MS_GlobalCircularSizePanel.close)
    self.closeButton:setActive(true)
    self.closeButton:setActiveColor(0.8, 0.2, 0.2)
    self.closeButton:initialise()

    self:addChild(self.closeButton)
    local y = 50
    local middleX = self.width / 2
    local controlX = middleX + self.padding
    self.xPositionControls = self:createStepperControl(controlX, y, "Size",
        function()
            local config = MSConfig.getGlobalConfig(self.player)
            return config.circularSize
        end,
        function(value)
            MSConfig.updateGlobalConfig(self.player, "circularSize", value)
            MSConfig.updateAllIndicatorsSize(self.player, value)
            StatusWidget.resetAllIndicatorSizes(self.player)
        end, 0, getCore():getScreenWidth(), 1, false)
end

function MS_GlobalCircularSizePanel:createStepperControl(x, y, labelText, getValue, setValue, minValue, maxValue, step, isPercentage)

    self:createLabel(self.padding, y + ((self.rowHeight-FONT_HGT_SMALL)/2), labelText, 1, 1, 1, 1, UIFont.Small)

    -- textBox
    local textBoxWidth = getTextManager():MeasureStringX(UIFont.Small, "9") * 4 + self.padding*2
    local currentValue = isPercentage and math.floor(getValue() * 100) or getValue()
    local textBox = ISTextEntryBox:new(tostring(currentValue), x + self.buttonSize + self.padding, y + ((self.rowHeight-self.buttonSize)/2), textBoxWidth, self.buttonSize)
    textBox:initialise()
    textBox:instantiate()
    textBox:setOnlyNumbers(true)
    
    local function updateFromText()
        local text = textBox:getText()
        if text == "" then return end
        local value = tonumber(text)
        if not value then return end
        
        if isPercentage then
            value = math.max(minValue * 100, math.min(maxValue * 100, value))
            textBox:setText(tostring(value))
            setValue(value / 100)
        else
            value = math.max(minValue, math.min(maxValue, value))
            textBox:setText(tostring(value))
            setValue(value)
        end
    end
    
    local function updateTextBox()
        local newValue = getValue()
        local displayValue = isPercentage and math.floor(newValue * 100) or newValue
        textBox:setText(tostring(displayValue))
    end
    
    textBox.onCommandEntered = updateFromText
    textBox.onOtherKey = function(key) if key == 28 then updateFromText() end end
    textBox.onMouseDownOutside = updateFromText
    textBox.borderColor = {r = 0.4, g = 0.4, b = 0.4, a = 0.0}
    textBox.backgroundColor = {r = 0.1, g = 0.1, b = 0.1, a = 0.0}
    self:addChild(textBox)

    -- decBtn
    local decBtn = MS_SquareButton:new(x, y + ((self.rowHeight-self.buttonSize)/2), self.buttonSize, self.MinusButton, self, 
        function() 
            setValue(math.max(minValue, getValue() - step))
            updateTextBox()
        end)
    decBtn:initialise()
    decBtn:instantiate()
    self:addChild(decBtn)
    
    -- incBtn
    local incBtn = MS_SquareButton:new(x + self.buttonSize + self.padding + textBoxWidth + self.padding, y + ((self.rowHeight-self.buttonSize)/2), self.buttonSize, self.PlusButton, self,
        function() 
            setValue(math.min(maxValue, getValue() + step))
            updateTextBox()
        end)
    incBtn:initialise()
    incBtn:instantiate()
    self:addChild(incBtn)
    
    return {decBtn = decBtn, textBox = textBox, incBtn = incBtn}
end

function MS_GlobalCircularSizePanel:createLabel(x, y, text, r, g, b, a, font)
    local label = ISLabel:new(x, y, 0, text, r, g, b, a, font, true)
    label:initialise()
    label:instantiate()
    self:addChild(label)
    return label
end