local M = MOCK
local slash = SlashCmdList.BOSSNOTEPAD
local function check(c, m) if not c then error("check failed: " .. m, 2) end end
M.Event("ADDON_LOADED", "SomethingElse")
check(BossNotepadDB == nil, "ignores other addons")
M.Event("ADDON_LOADED", "BossNotepad")
local db = BossNotepadDB
check(db.tab == 1 and db.scale == 1, "defaults")

slash("")
local win = BossNotepadFrame
check(win:IsShown() and win.name:GetText() == "1. Chillhowl", "opens on boss 1")
check(UISpecialFrames[1] == "BossNotepadFrame", "Esc closes it")

-- Every tab draws and stays on the screen.
for i, b in ipairs(NS.BOSSES) do
    slash(tostring(i))
    check(win.name:GetText() == i .. ". " .. b.name, "tab " .. i)
    check(win.__h > 250 and win.__h < 560, b.id .. " window height " .. win.__h)
end
-- Clicking a real tab button.
local clicked
for _, w in ipairs(M.created) do
    if w.text and w.text.__text == "Well" then M.Fire(w, "OnClick") clicked = true end
end
check(clicked and db.tab == 4, "click on a tab")
slash("ARRAX") check(db.tab == 4, "unknown word keeps the tab")
slash("Khalith") check(db.tab == 3, "by name")
slash("99") check(db.tab == 3, "unknown number keeps the tab")

-- Own notes are kept per boss.
M.Type(win.edit, "I kick")
slash("5")
check(M.focus == nil and win.edit:GetText() == "", "other boss has empty notes")
slash("3")
check(win.edit:GetText() == "I kick" and db.notes.khalith == "I kick", "note came back")
check(db.notes.amethrax == nil, "no note leaked")

-- Combat: the box gives the keyboard back, the window still works.
win.edit:SetFocus()
M.combat = false
M.Event("PLAYER_REGEN_DISABLED")
check(M.focus == nil, "focus dropped when the fight starts")
M.combat = true
M.Type(win.edit, "oops")
check(M.focus == nil and db.notes.khalith == "I kick", "no typing in combat")
slash("7") check(db.tab == 7 and win:IsShown(), "tabs work in combat")
slash("") check(not win:IsShown(), "closes in combat")
BossNotepad_OnAddonCompartmentClick() check(win:IsShown(), "opens in combat")
M.combat = false

-- Position and size.
M.Fire(win, "OnDragStop")
check(db.x == 50 and db.y == 600, "corner saved")
slash("size 0,8") check(win.__scale == 0.8 and math.abs(db.x - 62.5) < 0.01, "size keeps the corner")
slash("size 9") check(db.scale == 0.8, "bad size ignored")
slash("reset") check(db.x == nil and db.scale == 1 and db.notes.khalith == "I kick", "reset keeps notes")
M.Type(win.edit, "x") win:Hide()
check(M.focus == nil, "closing drops focus")
