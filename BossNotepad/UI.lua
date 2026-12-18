-- Boss Notepad: the window, its tabs and the slash command.
--
-- Rules this file keeps (Blizzard UI add-on policy, Hardcore safety):
--  * It only draws text. It reads nothing about the fight, never acts for
--    the character and sends no chat or addon messages.
--  * You switch tabs yourself; nothing reacts to the boss.
--  * It may stay open in combat, but the text box for your own notes lets
--    go of the keyboard when a fight starts and can't take it until the
--    fight is over, so your keys always reach the game.
local ADDON, ns = ...
local BOSSES = ns.BOSSES

local WIDTH = 700
local PAD = 10
local INNER = WIDTH - 2 * PAD
local TITLE_H, TAB_H = 26, 22
local CELL_X, CELL_Y = 6, 4         -- space between cell border and text
local OWN_H = 54                    -- height of the box for own notes
local MAX_LETTERS = 600

-- Two tables per boss. Column widths add up to INNER.
local ABILITY_COLS = { 150, 250, 280 }
local JOB_COLS = { 150, 530 }
local ABILITY_HEAD = { "Ability", "What it does", "What to do" }
local JOB_HEAD = { "Who", "Job" }

local JOB_COLORS = {
    Tanks = "ff6fa8ff", Healers = "ff55dd88", Melee = "ffff7766",
    Ranged = "ffffb040", Position = "ffd0d0d0",
}

local db, win
local tabs, rows = {}, {}

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cffffd100Boss Notepad|r: " .. msg)
end

local function Fill(frame, r, g, b, a)
    local t = frame:CreateTexture(nil, "BACKGROUND")
    t:SetAllPoints()
    t:SetColorTexture(r, g, b, a)
    return t
end

local function Text(parent, font)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetJustifyH("LEFT")
    fs:SetJustifyV("TOP")
    return fs
end

local function TextButton(parent, width, height, label)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width, height)
    b.bg = Fill(b, 0.15, 0.15, 0.2, 1)
    b.text = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    b.text:SetPoint("CENTER")
    b.text:SetText(label)
    local hover = b:CreateTexture(nil, "HIGHLIGHT")
    hover:SetAllPoints()
    hover:SetColorTexture(1, 1, 1, 0.1)
    return b
end

-- Rows are reused when the tab changes. Each has up to three cells.
local function GetRow(i)
    local row = rows[i]
    if row then return row end
    row = CreateFrame("Frame", nil, win)
    row.cells = {}
    for c = 1, 3 do
        local cell = CreateFrame("Frame", nil, row)
        cell.bg = Fill(cell, 0, 0, 0, 1)
        cell.text = Text(cell, "GameFontHighlightSmall")
        cell.text:SetPoint("TOPLEFT", CELL_X, -CELL_Y)
        row.cells[c] = cell
    end
    rows[i] = row
    return row
end

-- Puts one table row at height y and returns the y below it. The 1-pixel
-- gaps between cells show the window behind them as grid lines.
local function PlaceRow(index, y, widths, texts, isHead)
    local row = GetRow(index)
    local height = 0
    for c = 1, 3 do
        local cell, width = row.cells[c], widths[c]
        cell:SetShown(width ~= nil)
        if width then
            cell.text:SetWidth(width - 2 * CELL_X)
            cell.text:SetText((isHead and "|cffffd100" or "|cffffffff") .. texts[c] .. "|r")
            height = math.max(height, cell.text:GetStringHeight())
        end
    end
    height = math.ceil(height) + 2 * CELL_Y
    local shade = isHead and 0.2 or (index % 2 == 0 and 0.1 or 0.07)
    local x = 0
    for c = 1, #widths do
        local cell = row.cells[c]
        cell:ClearAllPoints()
        cell:SetPoint("TOPLEFT", row, "TOPLEFT", x, 0)
        cell:SetSize(widths[c] - 1, height)
        cell.bg:SetColorTexture(shade, shade, shade + 0.03, 1)
        x = x + widths[c]
    end
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", win, "TOPLEFT", PAD, -y)
    row:SetSize(INNER, height)
    row:Show()
    return y + height + 1
end

local function Draw()
    local boss = BOSSES[db.tab]
    for i, tab in ipairs(tabs) do
        if i == db.tab then
            tab.bg:SetColorTexture(0.45, 0.33, 0.08, 1)
        else
            tab.bg:SetColorTexture(0.15, 0.15, 0.2, 1)
        end
    end

    win.name:SetText(db.tab .. ". " .. boss.name)
    win.key:SetText(boss.key)
    local y = TITLE_H + TAB_H + 14
    win.name:SetPoint("TOPLEFT", PAD, -y)
    y = y + 20
    win.key:SetPoint("TOPLEFT", PAD, -y)
    y = y + math.ceil(win.key:GetStringHeight()) + 8

    local n = 1
    y = PlaceRow(n, y, ABILITY_COLS, ABILITY_HEAD, true)
    for _, line in ipairs(boss.abilities) do
        n = n + 1
        y = PlaceRow(n, y, ABILITY_COLS, line)
    end
    y = y + 8
    n = n + 1
    y = PlaceRow(n, y, JOB_COLS, JOB_HEAD, true)
    for _, line in ipairs(boss.jobs) do
        n = n + 1
        y = PlaceRow(n, y, JOB_COLS, { "|c" .. JOB_COLORS[line[1]] .. line[1], line[2] })
    end
    for i = n + 1, #rows do rows[i]:Hide() end

    y = y + 8
    win.ownLabel:SetPoint("TOPLEFT", PAD, -y)
    y = y + 16
    win.own:SetPoint("TOPLEFT", PAD, -y)
    win.edit:SetText(db.notes[boss.id] or "")
    win:SetHeight(y + OWN_H + PAD)
end

local function SelectTab(i)
    win.edit:ClearFocus()
    db.tab = i
    Draw()
end

local function ApplyLayout()
    win:SetScale(db.scale)
    win:ClearAllPoints()
    if db.x then
        win:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", db.x, db.y)
    else
        win:SetPoint("TOP", UIParent, "TOP", 0, -100)
    end
end

local function CreateOwnNotes()
    win.ownLabel = Text(win, "GameFontNormalSmall")
    win.ownLabel:SetText("My notes for this boss (click to type, saved by itself)")

    -- A scroll frame clips long notes and follows the cursor.
    local scroll = CreateFrame("ScrollFrame", nil, win)
    scroll:SetSize(INNER, OWN_H)
    scroll:EnableMouse(true)
    Fill(scroll, 0.12, 0.11, 0.07, 1)
    local edit = CreateFrame("EditBox", nil, scroll)
    edit:SetMultiLine(true)
    edit:SetAutoFocus(false)
    edit:SetFontObject("GameFontHighlightSmall")
    edit:SetTextInsets(CELL_X, CELL_X, CELL_Y, CELL_Y)
    edit:SetSize(INNER, OWN_H)
    edit:SetMaxLetters(MAX_LETTERS)
    scroll:SetScrollChild(edit)
    scroll:SetScript("OnMouseDown", function()
        if not InCombatLockdown() then edit:SetFocus() end
    end)
    edit:SetScript("OnEditFocusGained", function(self)
        if InCombatLockdown() then self:ClearFocus() end
    end)
    edit:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    edit:SetScript("OnTextChanged", function(self, byUser)
        if not byUser then return end
        local text = self:GetText()
        db.notes[BOSSES[db.tab].id] = text ~= "" and text or nil
    end)
    edit:SetScript("OnCursorChanged", function(_, _, cursorY, _, cursorH)
        local top, offset = -cursorY, scroll:GetVerticalScroll()
        if top < offset then
            scroll:SetVerticalScroll(math.max(0, top))
        elseif top + cursorH > offset + OWN_H - CELL_Y then
            scroll:SetVerticalScroll(top + cursorH - OWN_H + CELL_Y)
        end
    end)
    win.own, win.edit = scroll, edit
end

local function CreateWindow()
    win = CreateFrame("Frame", "BossNotepadFrame", UIParent)
    win:Hide()
    win:SetSize(WIDTH, 400)
    win:SetFrameStrata("HIGH")
    win:SetClampedToScreen(true)
    win:EnableMouse(true)
    win:SetMovable(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        -- Remember the top left corner, so tabs of different height
        -- don't make the window jump.
        db.x, db.y = self:GetLeft(), self:GetTop()
        ApplyLayout()
    end)
    win:SetScript("OnHide", function() win.edit:ClearFocus() end)
    Fill(win, 0.03, 0.03, 0.05, 0.94)
    table.insert(UISpecialFrames, "BossNotepadFrame")   -- Esc closes it

    local title = Text(win, "GameFontNormal")
    title:SetPoint("TOPLEFT", PAD, -7)
    title:SetText("Boss Notepad: " .. ns.RAID)
    local close = TextButton(win, 22, 20, "X")
    close:SetPoint("TOPRIGHT", -3, -3)
    close:SetScript("OnClick", function() win:Hide() end)

    local tabWidth = INNER / #BOSSES
    for i, boss in ipairs(BOSSES) do
        local tab = TextButton(win, tabWidth - 2, TAB_H, boss.tab)
        tab:SetPoint("TOPLEFT", PAD + (i - 1) * tabWidth, -(TITLE_H + 4))
        tab:SetScript("OnClick", function() SelectTab(i) end)
        tabs[i] = tab
    end

    win.name = Text(win, "GameFontNormalLarge")
    win.key = Text(win, "GameFontHighlight")
    win.key:SetWidth(INNER)
    CreateOwnNotes()
    ApplyLayout()
end

local function Open(tab)
    if not win then CreateWindow() end
    win:Show()
    SelectTab(tab or db.tab)
end

local function Toggle()
    if win and win:IsShown() then win:Hide() else Open() end
end

-- "3" or part of a name -> tab number
local function FindBoss(text)
    local number = tonumber(text)
    if number then return BOSSES[number] and number end
    for i, boss in ipairs(BOSSES) do
        if (boss.name .. " " .. boss.tab):lower():find(text, 1, true) then return i end
    end
end

-- Click on the addon button next to the minimap.
function BossNotepad_OnAddonCompartmentClick()
    Toggle()
end

SLASH_BOSSNOTEPAD1 = "/bossnotepad"
SLASH_BOSSNOTEPAD2 = "/boss"
SlashCmdList.BOSSNOTEPAD = function(msg)
    msg = strtrim(msg or ""):lower()
    local cmd, arg = msg:match("^(%S*)%s*(.-)$")
    if msg == "" then
        Toggle()
    elseif cmd == "size" then
        local value = tonumber((arg:gsub(",", ".")))
        if value and value >= 0.6 and value <= 2 then
            -- The saved corner is in window units, so convert it.
            if db.x then
                db.x, db.y = db.x * db.scale / value, db.y * db.scale / value
            end
            db.scale = value
            if win then ApplyLayout() end
            Print("Size: " .. value)
        else
            Print("Size from 0.6 to 2, for example /boss size 0.8")
        end
    elseif cmd == "reset" then
        db.x, db.y, db.scale = nil, nil, 1
        if win then ApplyLayout() end
        Print("Window position and size reset. Your notes are kept.")
    else
        local tab = FindBoss(msg)
        if tab then
            Open(tab)
        else
            Print("/boss: open or close | /boss 3 or /boss khalith: open that boss | /boss size 0.8 | /boss reset")
        end
    end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:SetScript("OnEvent", function(self, event, name)
    if event == "PLAYER_REGEN_DISABLED" then
        if win then win.edit:ClearFocus() end
    elseif name == ADDON then
        BossNotepadDB = BossNotepadDB or {}
        db = BossNotepadDB
        db.notes = db.notes or {}
        db.scale = db.scale or 1
        if not BOSSES[db.tab] then db.tab = 1 end
        self:UnregisterEvent("ADDON_LOADED")
    end
end)
