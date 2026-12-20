-----------------------------------
-- CombatAlertText - 离开和进入战斗大文字提示
-- 原插件: TinyUntitled | 原作者: M
-- 重写作者: yizhiyang
-----------------------------------

local addonName, ns = ...
local locale = GetLocale()

ns.DEFAULTS = {
    offsetX = 0,
    offsetY = -160,
    scale = 0.75,
    enterColor = { 1, 0.25, 0.25, 1 },
    leaveColor = { 0.25, 1, 0.25, 1 },
}

local ALERTS = {
    enterCombat = {
        text = { default = "Enter Combat", zhTW = "進入戰鬥", zhCN = "进入战斗" },
        key = "enterColor",
    },
    leaveCombat = {
        text = { default = "Leave Combat", zhTW = "離開戰鬥", zhCN = "离开战斗" },
        key = "leaveColor",
    },
}

local function CopyDefaults(src, dst)
    if type(dst) ~= "table" then dst = {} end
    for k, v in pairs(src) do
        if type(v) == "table" then
            dst[k] = CopyDefaults(v, dst[k])
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
    return dst
end

function ns.GetDB()
    CombatAlertTextDB = CopyDefaults(ns.DEFAULTS, CombatAlertTextDB)
    return CombatAlertTextDB
end

-- 创建提示框架
local alertFrame = CreateFrame("Frame", "CombatAlertTextFrame", UIParent)
alertFrame:SetSize(400, 65)
alertFrame:SetPoint("TOP", UIParent, "TOP", 0, -160)
alertFrame:SetScale(0.75)
alertFrame:SetFrameStrata("HIGH")
alertFrame:Hide()

-- 创建背景纹理
alertFrame.Bg = alertFrame:CreateTexture(nil, "BACKGROUND")
alertFrame.Bg:SetTexture("Interface\\LevelUp\\MinorTalents")
alertFrame.Bg:SetPoint("TOP")
alertFrame.Bg:SetSize(400, 67)
alertFrame.Bg:SetTexCoord(0, 400 / 512, 341 / 512, 407 / 512)
alertFrame.Bg:SetVertexColor(1, 1, 1, 0.45)

-- 创建提示文本
alertFrame.text = alertFrame:CreateFontString(nil, "ARTWORK", "GameFont_Gigantic")
alertFrame.text:SetPoint("CENTER", 0, 2)

-- 动画参数配置
local FADE_IN_TIME = 0.35
local HOLD_TIME = 1.65
local FADE_OUT_TIME = 0.8
local TOTAL_TIME = FADE_IN_TIME + HOLD_TIME + FADE_OUT_TIME

local currentAlertType = "enterCombat"

-- 应用偏移与缩放
function ns.ApplySettings()
    local db = ns.GetDB()
    alertFrame:ClearAllPoints()
    alertFrame:SetPoint("TOP", UIParent, "TOP", db.offsetX, db.offsetY)
    alertFrame:SetScale(db.scale)
end

-- 触发提示的统一函数
function ns.ShowAlert(alertType)
    local info = ALERTS[alertType or currentAlertType]
    if not info then return end

    local db = ns.GetDB()
    local color = db[info.key] or ns.DEFAULTS[info.key]

    currentAlertType = alertType or currentAlertType
    ns.ApplySettings()

    alertFrame:Hide()
    alertFrame.text:SetText(info.text[locale] or info.text.default)
    alertFrame.text:SetTextColor(color[1], color[2], color[3], color[4] or 1)
    alertFrame:SetAlpha(0)
    alertFrame.timer = 0
    alertFrame:Show()
end

-- 平滑淡入淡出
alertFrame:SetScript("OnUpdate", function(self, elapsed)
    self.timer = (self.timer or 0) + elapsed
    if self.timer >= TOTAL_TIME then
        self:Hide()
        return
    end

    if self.timer <= FADE_IN_TIME then
        self:SetAlpha(self.timer / FADE_IN_TIME)
    elseif self.timer <= FADE_IN_TIME + HOLD_TIME then
        self:SetAlpha(1)
    else
        local fadeProgress = (self.timer - FADE_IN_TIME - HOLD_TIME) / FADE_OUT_TIME
        self:SetAlpha(math.max(0, 1 - fadeProgress))
    end
end)

-- 事件与初始化
alertFrame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == addonName then
        ns.GetDB()
        ns.ApplySettings()
        self:UnregisterEvent("ADDON_LOADED")
    elseif event == "PLAYER_REGEN_DISABLED" then
        ns.ShowAlert("enterCombat")
    elseif event == "PLAYER_REGEN_ENABLED" then
        ns.ShowAlert("leaveCombat")
    end
end)

alertFrame:RegisterEvent("ADDON_LOADED")
alertFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
alertFrame:RegisterEvent("PLAYER_REGEN_DISABLED")

-- 预览命令：/combat
SLASH_COMBATALERTTEXT1 = "/combat"
SlashCmdList["COMBATALERTTEXT"] = function()
    if alertFrame:IsShown() and currentAlertType == "enterCombat" then
        ns.ShowAlert("leaveCombat")
    else
        ns.ShowAlert("enterCombat")
    end
end