local _, ns = ...

-- The notes. Each boss is one tab:
--   id         key for your own saved notes, never change it
--   tab        short name on the tab
--   key        the one thing to remember
--   abilities  { ability, what it does, what to do }
--   jobs       { Tanks | Healers | Melee | Ranged | Position, job }
-- Source: "Barrow Deeps Raid Guide" by Ctrl Alt Flex, December 2026
-- (https://www.youtube.com/watch?v=yUXAcWyDEYg), in our own short words.
ns.RAID = "Barrow Deeps"

ns.BOSSES = {
    {
        id = "chillhowl", name = "Chillhowl", tab = "Chillhowl",
        key = "Run out of every Squall: be more than 20 yards away when it ends.",
        abilities = {
            { "Frigid Squall", "Every 50 s: pulls you in for 10 s", "Run against the pull" },
            { "Blizzard", "Falls during the pull", "Keep moving out" },
            { "Furious Smash", "Hits everyone within 20 yards", "Be past 20 yards" },
            { "Snowdrift", "Each smash leaves ice on the floor", "Move the boss along the wall" },
            { "Stalagmite Upheaval", "Bursts under a player, 5 yards", "Step away" },
            { "Rime Slam", "Bitter Cold stacks on the tank, never drop", "Tank swap" },
        },
        jobs = {
            { "Tanks", "From about 10 stacks: swap on every smash" },
            { "Healers", "Cooldowns for every Squall" },
            { "Melee", "Stay at his back" },
            { "Ranged", "Cast from outside 20 yards" },
            { "Position", "Start on the wall by the entrance, boss faces away from the raid. After each smash walk along the wall, always the same way" },
        },
    },
    {
        id = "tangleclaw", name = "Elder Tangleclaw", tab = "Tangleclaw",
        key = "Totems: Fire > Water > Wind > Earth. Save cooldowns for 30%.",
        abilities = {
            { "Totems", "Two of four at a time", "Kill in order" },
            { "1. Fire Totem", "Raid damage that keeps growing", "Kill first" },
            { "2. Water Totem", "Locks a player in a bubble", "Pop every bubble" },
            { "3. Wind Totem", "Boss hits the tank faster", "Kill third" },
            { "4. Earth Totem", "Calls Raging Rumblers", "Tank picks them up" },
            { "Chain Lightning", "Jumps between players", "5 yards apart" },
            { "At 30%", "All four totems come back", "All cooldowns, push him down" },
        },
        jobs = {
            { "Tanks", "One tank holds boss and Rumblers, best a paladin" },
            { "Healers", "Keep cooldowns for 30%" },
            { "Melee", "Swap to the called totem" },
            { "Ranged", "Single-target spells only" },
            { "Position", "Raid behind him, 5 yards apart" },
        },
    },
    {
        id = "khalith", name = "Khalith the Dreadspinner", tab = "Khalith",
        key = "Two spiders, Khalith and Arrax: they must die together.",
        abilities = {
            { "Two spiders", "One dies: the other enrages 10 s later", "Keep their health even" },
            { "Ruinous Blight", "Poisons the raid, 2/3 of all damage", "Full health before it, cleanse fast" },
            { "Dreadful Pierce", "Arrax hits the tank hard", "Defensive on every Pierce" },
            { "Fixate", "Khalith chases one player", "Loop her around Arrax" },
            { "Coiled Gallows", "Webs up whoever she catches", "Break the cocoon at once" },
        },
        jobs = {
            { "Tanks", "Never move Arrax. Defensive on every Pierce" },
            { "Healers", "Top everyone before Blight, cleanse the poison" },
            { "Melee", "One player keeps Khalith slowed all fight" },
            { "Ranged", "Break every cocoon" },
            { "Position", "Arrax in the middle of the cave. Ranged together 25-35 yards south, off the webs" },
        },
    },
    {
        id = "well", name = "The Well of Sorrow", tab = "Well",
        key = "Damage race: 5-minute enrage. Someone must always be in melee.",
        abilities = {
            { "Enrage", "At 5 minutes, almost always a wipe", "Push damage" },
            { "Power Overwhelming", "Free, faster spells, but burns allies within 8 yards", "Keep 8 yards apart, clear at about 18 stacks" },
            { "Violent Swell", "Nobody in melee: raid is hit 4x a second", "Never leave melee empty" },
            { "Corrupted Tears", "Three spawn every 40 s", "Kill each on its own marker" },
            { "Green puddle", "Left by a dead Tear", "Step in to clear your stacks" },
        },
        jobs = {
            { "Tanks", "Never leave melee, gather every Tear" },
            { "Healers", "Call names to clear stacks. Cooldowns for the late floods" },
            { "Melee", "8 yards apart while carrying stacks" },
            { "Ranged", "Push damage" },
            { "Position", "Tank on the pool's edge. Ranged 20-35 yards west" },
        },
    },
    {
        id = "amethrax", name = "Amethrax", tab = "Amethrax",
        key = "Taunt on every Crystal Breaker. Crystals fill the room, so kill him fast.",
        abilities = {
            { "60-second loop", "The same order all fight", "Learn it once" },
            { "Geode Pulse", "Hits everyone, about half of all damage", "Full health before the first Pulse" },
            { "Crystal Breaker", "Knocks the tank back, next punch hits harder", "Swap on each, defensive on the 3rd" },
            { "Amethyst Attunement", "Leaves a huge crystal for good", "Walk him clockwise past them" },
        },
        jobs = {
            { "Tanks", "Taunt on every Breaker, defensive on the 3rd" },
            { "Healers", "Raid full before the first Pulse, shield the tank" },
            { "Melee", "Stay behind him" },
            { "Ranged", "Push damage early" },
            { "Position", "Tank's back to the outer wall, raid behind the boss" },
        },
    },
    {
        id = "songwood", name = "Del'lynar Songwood", tab = "Songwood",
        key = "Two groups, one tank each. The active tank's group soaks the orb.",
        abilities = {
            { "Arcane Images", "Four on the pull, can't be hurt, explode", "Stay away from them" },
            { "Arcane Orb", "Flies at a tank, hits everyone on the way", "4 players in front of him soak it" },
            { "Runic Tempest", "Heavy damage on one player for 12 s", "Heal the target" },
            { "Blink", "After the 2nd orb he blinks to a wall", "Run to the other wall" },
            { "At 10%", "He leaves through a portal", "That is the kill" },
        },
        jobs = {
            { "Tanks", "Swap after every orb. The next group waits on its marker" },
            { "Healers", "Keep the rune target alive" },
            { "Melee", "Stay away from the images" },
            { "Ranged", "Stay away from the images" },
            { "Position", "Group 1 on square, group 2 on circle" },
        },
    },
    {
        id = "ravus", name = "Ravus and Darlissa", tab = "Ravus",
        key = "Keep the two apart. Charmed players must never reach the boss.",
        abilities = {
            { "Eternal Bondage", "Too close: they turn red and hit far harder", "Keep them apart" },
            { "Pink Bomb", "Stays on the floor where it drops", "Carry it out, short runs" },
            { "Primal Attraction", "Each boss charms a player and drags them in", "Stun, slow, trap. Burst to 50% to free them" },
            { "Love Crazed", "A charmed player reached the boss", "Don't let it happen" },
        },
        jobs = {
            { "Tanks", "One boss each, best defense gear" },
            { "Healers", "Bring 3" },
            { "Melee", "No damage over time on charmed players" },
            { "Ranged", "No damage over time on charmed players" },
            { "Position", "Both bosses at the back of the room. Charm likes the farthest player: park one chosen player there, never a healer or tank" },
        },
    },
    {
        id = "sonya", name = "Sonya Darkhallow", tab = "Sonya",
        key = "Light: spread. Dark: stack tight.",
        abilities = {
            { "Shadowstep", "Blinks to the group, 3 times", "Run forward, then stop" },
            { "Fan of Knives", "Bleed on everyone it hits", "Stay spread in the light" },
            { "Tank hit", "Slams the tank into the wall, strips armor", "Tank swap" },
            { "Enveloping Shadows", "75%, 50%, 25%: lights go out", "Stack tight" },
            { "Owl beam", "Statue beam follows one player", "Kite it away from everyone" },
            { "Add", "After the 3rd dark phase: she takes almost no damage", "Everyone on the add" },
        },
        jobs = {
            { "Tanks", "Swap on every armor hit" },
            { "Melee", "On the boss. After the 3rd dark phase: add" },
            { "Ranged", "Outer ring, spread. After the 3rd dark phase: add" },
            { "Position", "Nobody near walls or pillars, traps can hide there" },
        },
    },
    {
        id = "umbrinoth", name = "Umbrinoth (secret boss)", tab = "Umbrinoth",
        key = "Doom: step away, then dispel. Chaos: run to a drop spot. Appears after Sonya.",
        abilities = {
            { "Mark of Doom", "Kills if not dispelled, dispel blasts 3 yards", "Step away, then get dispelled" },
            { "Mark of Chaos", "Fire under the player, then an Infernal", "Run to a drop spot" },
            { "Rain of Chaos", "Fire on an area for 6 s", "Move out" },
            { "Nether Portal", "Keeps calling Fel Imps", "Kill the imps" },
            { "Infernal Slash", "Frontal hit", "Only the tank in front" },
        },
        jobs = {
            { "Tanks", "Face him away from the raid" },
            { "Healers", "Dispel Doom fast, once the target is clear" },
            { "Melee", "Never in front. Kill imps and Infernals" },
            { "Ranged", "Never in front. Kill imps and Infernals" },
            { "Position", "Stack on the leader's marker, drop spots out at the edge" },
        },
    },
}
