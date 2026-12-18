-- Small WoW API mock for BossNotepad. Widgets accept only methods that
-- Blizzard documents (methods.lua), so a typo fails the test. Any global
-- the addon reads that is not mocked here is nil and fails when called.
local METHODS = METHODS
local M = { combat = false, messages = {}, events = {}, focus = nil }
MOCK = M
local special = {}
local meta = { __index = function(_, key)
    if special[key] then return special[key] end
    if METHODS[key] then return function() end end
    if type(key) == "string" and key:match("^%u") then error("unknown widget method '" .. key .. "'", 2) end
end }
local function New(kind, parent)
    return setmetatable({ __kind = kind, __parent = parent, __scripts = {}, __shown = true, __scroll = 0 }, meta)
end
function M.Fire(w, script, ...) local fn = w.__scripts[script] if fn then return fn(w, ...) end end
function M.Event(event, ...)
    local list = {}
    for i, f in ipairs(M.events[event] or {}) do list[i] = f end
    for _, f in ipairs(list) do M.Fire(f, "OnEvent", event, ...) end
end
-- The player clicks into the box and types.
function M.Type(edit, text)
    edit:SetFocus()
    if M.focus ~= edit then return end
    edit.__text = text
    M.Fire(edit, "OnTextChanged", true)
end
function special.SetScript(s, n, fn) s.__scripts[n] = fn end
function special.Show(s) if not s.__shown then s.__shown = true M.Fire(s, "OnShow") end end
function special.Hide(s) if s.__shown then s.__shown = false M.Fire(s, "OnHide") end end
function special.SetShown(s, v) if v then s:Show() else s:Hide() end end
function special.IsShown(s) return s.__shown end
function special.CreateTexture(s) return New("Texture", s) end
function special.CreateFontString(s) return New("FontString", s) end
function special.SetText(s, t)
    assert(type(t) == "string", "SetText needs a string")
    s.__text = t
    if s.__kind == "EditBox" then M.Fire(s, "OnTextChanged", false) end
end
function special.GetText(s) return s.__text or "" end
function special.SetWidth(s, w) s.__w = w end
function special.SetHeight(s, h) s.__h = h end
function special.SetSize(s, w, h) s.__w, s.__h = w, h end
-- About 5.5 pixels per letter, 12 per line.
function special.GetStringHeight(s)
    local plain = (s.__text or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    return 12 * math.max(1, math.ceil(#plain * 5.5 / (s.__w or 1000)))
end
function special.SetPoint(s, ...) s.__point = { ... } end
function special.SetScale(s, v) s.__scale = v end
function special.GetLeft() return 50 end
function special.GetTop() return 600 end
function special.GetVerticalScroll(s) return s.__scroll end
function special.SetVerticalScroll(s, v) s.__scroll = v end
function special.SetFocus(s) M.focus = s M.Fire(s, "OnEditFocusGained") end
function special.ClearFocus(s) if M.focus == s then M.focus = nil end end
function special.RegisterEvent(s, e) M.events[e] = M.events[e] or {} table.insert(M.events[e], s) end
function special.UnregisterEvent(s, e)
    for i, f in ipairs(M.events[e] or {}) do if f == s then table.remove(M.events[e], i) break end end
end
M.created = {}
function CreateFrame(kind, name, parent)
    local w = New(kind, parent)
    if name then _G[name] = w end
    M.created[#M.created + 1] = w
    return w
end
UIParent = New("Frame")
DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) M.messages[#M.messages + 1] = m end }
UISpecialFrames, SlashCmdList = {}, {}
function GetLocale() return M.locale end
function InCombatLockdown() return M.combat end
function strtrim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
