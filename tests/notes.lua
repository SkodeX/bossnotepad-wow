-- The notes are complete and short.
local known = { Tanks = true, Healers = true, Melee = true, Ranged = true, Position = true }
assert(#NS.BOSSES == 9, "nine bosses")
local ids = {}
for _, b in ipairs(NS.BOSSES) do
    assert(b.id and not ids[b.id], "unique id " .. tostring(b.id))
    ids[b.id] = true
    assert(b.name and #b.tab <= 10, b.id .. ": tab name fits")
    assert(#b.key <= 90, b.id .. ": key line is short")
    assert(#b.abilities >= 4 and #b.abilities <= 7, b.id .. ": abilities")
    for _, a in ipairs(b.abilities) do
        assert(#a == 3, b.id .. ": three columns")
        for _, t in ipairs(a) do assert(#t > 0 and #t <= 60, b.id .. ": too long: " .. t) end
    end
    for _, j in ipairs(b.jobs) do
        assert(#j == 2 and known[j[1]], b.id .. ": job")
        assert(#j[2] <= 150, b.id .. ": too long: " .. j[2])
    end
end
