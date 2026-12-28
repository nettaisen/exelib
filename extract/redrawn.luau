--!strict
-- The chips' pictures redrawn at a high resolution (`ChipArt.redrawn`): the game's own files, the Legacy Collection's
-- chip gallery's, and those of the chips neither has, which are another chip's in other colors.

local redrawn = {}

-- Each game's chips in the gallery: the CRC-32 of the name of its picture 000 (`art.gallery`).
redrawn.CHIPS = { exe4 = 0x95E9_BCE6, exe5 = 0x8292_A8A5, exe6 = 0xBB1F_9460 }

-- Give each of `chips` its picture redrawn, where there is one: its file; else the gallery's, which `gallery` finds by
-- its key and its place in the list (from 0); else another chip's, one of those two, in its colors: the one whose key
-- `like` has for it (a picture like it, not pixel for pixel), or the first that is the same but for its colors.
function redrawn.fill(chips: { ChipArt }, gallery: (key: string, place: number) -> Art?, like: { [string]: string })
    local drawn: { ChipArt } = {}
    local by_key: { [string]: ChipArt } = {}
    for i, chip in chips do
        local found = art.file(chip.key) or gallery(chip.key, i - 1)
        if found ~= nil then
            chip.redrawn = found
            table.insert(drawn, chip)
            by_key[chip.key] = chip
        end
    end
    for _, chip in chips do
        local picture = chip.picture
        if chip.redrawn ~= nil or picture == nil then
            continue
        end
        local source: ChipArt? = nil
        if like[chip.key] ~= nil then
            source = by_key[like[chip.key]]
        else
            for _, other in drawn do
                if art.recolors(other.picture :: Picture, picture) then
                    source = other
                    break
                end
            end
        end
        if source ~= nil then
            chip.redrawn = (source.redrawn :: Art):recolored(source.picture :: Picture, picture)
        end
    end
end

return redrawn
