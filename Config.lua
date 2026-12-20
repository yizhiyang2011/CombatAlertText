-----------------------------------
-- CombatAlertText - 设置面板
-- 原插件: TinyUntitled | 原作者: M
-- 重写作者: yizhiyang
-----------------------------------

local addonName, ns = ...
local locale = GetLocale()

local LABELS = locale == "zhTW" and {
    title = "CombatAlertText 戰鬥提示",
    subtitle = "自訂進入與離開戰鬥大文字的偏移、縮放與顏色（原插件：TinyUntitled / 作者：M）",
    offsetX = "水平偏移 (X)",
    offsetY = "垂直偏移 (Y)",
    scale = "文字縮放",
    enterColor = "進入戰鬥文字顏色",
    leaveColor = "離開戰鬥文字顏色",
    previewEnter = "預覽進入戰鬥",
    previewLeave = "預覽離開戰鬥",
} or locale == "zhCN" and {
    title = "CombatAlertText 战斗提示",
    subtitle = "自定义进入与离开战斗大文字的偏移、缩放与颜色（原插件：TinyUntitled / 作者：M）",
    offsetX = "水平偏移 (X)",
    offsetY = "垂直偏移 (Y)",
    scale = "文字缩放",
    enterColor = "进入战斗文字颜色",
    leaveColor = "离开战斗文字颜色",
    previewEnter = "预览进入战斗",
    previewLeave = "预览离开战斗",
} or {
    title = "CombatAlertText",
    subtitle = "Customize offset, scale, and colors for combat alerts (Original: TinyUntitled by M)",
    offsetX = "Horizontal Offset (X)",
    offsetY = "Vertical Offset (Y)",
    scale = "Text Scale",
    enterColor = "Enter Combat Color",
    leaveColor = "Leave Combat Color",
    previewEnter = "Preview Enter",
    previewLeave = "Preview Leave",
}

local function CreateSlider(parent, name, label, minVal, maxVal, step, fmt, onChange)
    local slider = CreateFrame("Slider", name, parent, "OptionsSliderTemplate")
    slider:SetWidth(260)
    slider:SetMinMaxValues(minVal, maxVal)
    slider:SetValueStep(step)
    slider:SetObeyStepOnDrag(true)

    local text = _G[name .. "Text"]
    local low = _G[name .. "Low"]
    local high = _G[name .. "High"]
    text:SetText(label)
    low:SetText(string.format(fmt, minVal))
    high:SetText(string.format(fmt, maxVal))

    local valLabel = slider:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    valLabel:SetPoint("TOP", slider, "BOTTOM", 0, -2)
    slider.valLabel = valLabel
    slider.fmt = fmt

    slider:SetScript("OnValueChanged", function(self, value)
        local rounded = tonumber(string.format("%.2f", value))
        self.valLabel:SetText(string.format(self.fmt, rounded))
        if not self._updating and onChange then
            onChange(rounded)
        end
    end)
    return slider
end

local function CreateColorRow(parent, label, dbKey, onApplied)
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(320, 32)

    local swatch = CreateFrame("Button", nil, row)
    swatch:SetSize(24, 24)
    swatch:SetPoint("LEFT", 0, 0)

    local bg = swatch:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0, 0, 0, 1)

    local tex = swatch:CreateTexture(nil, "OVERLAY")
    tex:SetPoint("TOPLEFT", 2, -2)
    tex:SetPoint("BOTTOMRIGHT", -2, 2)
    tex:SetColorTexture(1, 1, 1, 1)
    swatch.tex = tex

    local text = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    text:SetPoint("LEFT", swatch, "RIGHT", 10, 0)
    text:SetText(label)

    local function RefreshSwatch()
        local c = ns.GetDB()[dbKey]
        tex:SetColorTexture(c[1], c[2], c[3], c[4] or 1)
    end

    swatch:SetScript("OnClick", function()
        local db = ns.GetDB()
        local c = db[dbKey]
        local prev = { c[1], c[2], c[3], c[4] or 1 }

        local function ApplyPickerColor()
            local r, g, b = ColorPickerFrame:GetColorRGB()
            local a = ColorPickerFrame.GetColorAlpha and ColorPickerFrame:GetColorAlpha() or (c[4] or 1)
            db[dbKey] = { r, g, b, a }
            RefreshSwatch()
            if onApplied then onApplied() end
        end

        ColorPickerFrame:SetupColorPickerAndShow({
            r = prev[1],
            g = prev[2],
            b = prev[3],
            opacity = 1 - prev[4],
            hasOpacity = true,
            swatchFunc = ApplyPickerColor,
            opacityFunc = ApplyPickerColor,
            cancelFunc = function()
                db[dbKey] = prev
                RefreshSwatch()
                if onApplied then onApplied() end
            end,
        })
    end)

    row.Refresh = RefreshSwatch
    return row
end

local panel = CreateFrame("Frame", "CombatAlertTextConfigPanel", UIParent)
panel.name = addonName

local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
title:SetPoint("TOPLEFT", 16, -16)
title:SetText(LABELS.title)

local subtitle = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
subtitle:SetText(LABELS.subtitle)

local sliderX = CreateSlider(panel, "CombatAlertTextSliderX", LABELS.offsetX, -600, 600, 10, "%.0f", function(v)
    ns.GetDB().offsetX = v
    ns.ApplySettings()
end)
sliderX:SetPoint("TOPLEFT", subtitle, "BOTTOMLEFT", 4, -28)

local sliderY = CreateSlider(panel, "CombatAlertTextSliderY", LABELS.offsetY, -600, 200, 10, "%.0f", function(v)
    ns.GetDB().offsetY = v
    ns.ApplySettings()
end)
sliderY:SetPoint("TOPLEFT", sliderX, "BOTTOMLEFT", 0, -44)

local sliderScale = CreateSlider(panel, "CombatAlertTextSliderScale", LABELS.scale, 0.4, 2.0, 0.05, "%.2f", function(v)
    ns.GetDB().scale = v
    ns.ApplySettings()
end)
sliderScale:SetPoint("TOPLEFT", sliderY, "BOTTOMLEFT", 0, -44)

local enterColorRow = CreateColorRow(panel, LABELS.enterColor, "enterColor", function()
    ns.ShowAlert("enterCombat")
end)
enterColorRow:SetPoint("TOPLEFT", sliderScale, "BOTTOMLEFT", -4, -42)

local leaveColorRow = CreateColorRow(panel, LABELS.leaveColor, "leaveColor", function()
    ns.ShowAlert("leaveCombat")
end)
leaveColorRow:SetPoint("TOPLEFT", enterColorRow, "BOTTOMLEFT", 0, -8)

local btnEnter = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
btnEnter:SetSize(130, 26)
btnEnter:SetPoint("TOPLEFT", leaveColorRow, "BOTTOMLEFT", 0, -18)
btnEnter:SetText(LABELS.previewEnter)
btnEnter:SetScript("OnClick", function()
    ns.ShowAlert("enterCombat")
end)

local btnLeave = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
btnLeave:SetSize(130, 26)
btnLeave:SetPoint("LEFT", btnEnter, "RIGHT", 12, 0)
btnLeave:SetText(LABELS.previewLeave)
btnLeave:SetScript("OnClick", function()
    ns.ShowAlert("leaveCombat")
end)

local function SyncUI()
    local db = ns.GetDB()
    for _, s in ipairs({ sliderX, sliderY, sliderScale }) do
        s._updating = true
    end
    sliderX:SetValue(db.offsetX)
    sliderY:SetValue(db.offsetY)
    sliderScale:SetValue(db.scale)
    for _, s in ipairs({ sliderX, sliderY, sliderScale }) do
        s._updating = false
    end
    enterColorRow.Refresh()
    leaveColorRow.Refresh()
end

panel:SetScript("OnShow", SyncUI)

local categoryID

-- 注册到现代设置面板（选项 -> 插件）
local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_LOGIN")
    ns.GetDB()

    if Settings and Settings.RegisterCanvasLayoutCategory then
        local category = Settings.RegisterCanvasLayoutCategory(panel, addonName)
        categoryID = category:GetID()
        Settings.RegisterAddOnCategory(category)
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(panel)
    end

    ns.ApplySettings()
    SyncUI()
end)

-- 打开设置面板命令：/cat
SLASH_COMBATALERTTEXTCONFIG1 = "/cat"
SlashCmdList["COMBATALERTTEXTCONFIG"] = function()
    if Settings and Settings.OpenToCategory and categoryID then
        Settings.OpenToCategory(categoryID)
    end
end