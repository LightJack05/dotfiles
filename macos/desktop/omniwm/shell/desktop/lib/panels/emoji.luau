--!strict
-- The emoji picker, like pickers/EmojiGrid.qml. Copies the picked one, as
-- OmniWM can't type. The arrow keys are the mode "emoji" of init.luau.

local all = require("../data/emojis")
local kit = require("../kit")
local theme = require("../theme")

local emoji = {}

type Emoji = { char: string, name: string, words: string }

local cell, columns, rows = 46, 8, 9
local list: { Emoji } = {}

local function load(): { Emoji }
    if #list == 0 then
        for char, name, words in string.gmatch(all, "([^|\n]+)|([^|\n]*)|([^\n]*)") do
            list[#list + 1] = { char = char :: string, name = name :: string, words = words :: string }
        end
    end
    return list
end

-- Higher is better, -1 is no match.
local function score(word: string, text: string): number
    local at = string.find(text, word, 1, true)
    if not at then
        return -1
    end
    local start = at == 1 or string.sub(text, at - 1, at - 1) == " "
    return 100 + (if at == 1 then 40 elseif start then 25 else 0) + 30 * #word / #text
end

local function search(query: string, uses: { [string]: number }): { Emoji }
    local parts = {}
    for part in string.gmatch(string.lower(query), "%S+") do
        parts[#parts + 1] = part
    end
    local found: { { item: Emoji, total: number, order: number } } = {}
    for order, item in load() do
        local total = math.min(30, 4 * (uses[item.char] or 0))
        for _, part in parts do
            local best = math.max(score(part, item.name), 0.6 * score(part, item.words))
            if best < 0 then
                total = -1
                break
            end
            total += best
        end
        if total >= 0 then
            found[#found + 1] = { item = item, total = total, order = order }
        end
    end
    table.sort(found, function(a: any, b: any): boolean
        return if a.total ~= b.total then a.total > b.total else a.order < b.order
    end)
    local result: any = table.create(#found)
    for index, entry in found do
        result[index] = entry.item
    end
    return result
end

local function state(ctx: any): any
    local s = ctx.state
    if not s.emoji then
        s.emoji = { query = "", index = 1, top = 0, found = search("", omniwm.store.get("emojis") or {}) }
    end
    return s.emoji
end

local function select(s: any, index: number)
    s.index = math.clamp(index, 1, math.max(1, #s.found))
    -- Keep it on screen.
    local row = (s.index - 1) // columns
    s.top = math.clamp(s.top, row - rows + 1, row)
end

function emoji.open(ctx: any)
    ctx.state.emoji = nil
    state(ctx)
end

function emoji.move(ctx: any, dx: number, dy: number)
    local s = state(ctx)
    local index = s.index + dx + dy * columns
    if index >= 1 and index <= #s.found then
        select(s, index)
    end
end

function emoji.pick(ctx: any)
    local s = state(ctx)
    local item = s.found[s.index]
    if not item then
        return
    end
    local uses = table.clone(omniwm.store.get("emojis") or {})
    uses[item.char] = (uses[item.char] or 0) + 1
    omniwm.store.set("emojis", uses)
    omniwm.clipboard.copy(item.char)
    omniwm.run("exit-keyboard-mode")
end

-- For Pip, who makes the face of the selected one
local moods = {
    { "dizzy", { "dizzy", "sick", "vomit", "nause", "dead", "skull", "knocked", "woozy", "spiral", "poison" } },
    { "sleepy", { "sleep", "tired", "zzz", "yawn", "snor", "night" } },
    { "surprised", { "surpris", "shock", "scream", "fear", "astonish", "gasp", "explod", "flushed", "ghost", "scared" } },
    { "love", { "heart", "love", "kiss", "hug", "adore", "romance", "valentine", "blush" } },
    { "happy", { "smil", "grin", "joy", "laugh", "happy", "party", "celebrat", "haha", "tada", "cool", "thumbs up", "star" } },
}

local function face(item: Emoji): string?
    local text = string.lower(item.name .. " " .. item.words)
    for _, entry in moods do
        for _, word in entry[2] :: { string } do
            if string.find(text, word, 1, true) then
                return entry[1] :: string
            end
        end
    end
    return nil
end

function emoji.surface(ctx: any, g: any): any
    local s = ctx.state.emoji or { query = "", index = 1, top = 0, found = {} }
    local width, gridHeight = columns * cell, rows * cell
    local items = {
        { { node = ui.stack({
            key = "field", w = width, h = 40, radius = theme.radiusSmall, fill = theme.raised,
            ui.stack({ align = "leading", dx = 10, w = 22, h = 40, kit.icon(0xf01f2, { size = 18, color = theme.textDim }).node }),
            ui.input({
                key = "query", align = "leading", dx = 42, w = width - 54, h = 24, focus = true, placeholder = "Search emojis",
                text = s.query, font = theme.font, size = 15, weight = "semibold", color = theme.text, maxLength = 60,
                onChange = function(next, event)
                    local now = state(next)
                    now.query, now.top = event.text or "", 0
                    now.found = search(now.query, omniwm.store.get("emojis") or {})
                    now.index = 1
                end,
                onCommit = function(next) emoji.pick(next) end,
                onCancel = function() omniwm.run("exit-keyboard-mode") end,
            } :: any),
        }), w = width, h = 40 }, 0, 0 },
    }
    local grid: { [any]: any } = {
        key = "grid", w = width, h = gridHeight,
        onScroll = function(next, event)
            local now = state(next)
            now.scrolled = (now.scrolled or 0) - kit.steps(event) * 2
            local whole = if now.scrolled >= 0 then math.floor(now.scrolled) else math.ceil(now.scrolled)
            now.scrolled -= whole
            now.top = math.clamp(now.top + whole, 0, math.max(0, math.ceil(#now.found / columns) - rows))
        end,
    }
    local place = s.index - 1 - s.top * columns
    if #s.found > 0 and place >= 0 and place < rows * columns then
        grid[1] = ui.box(kit.at({ key = "selected", w = cell, h = cell, radius = theme.radiusSmall, fill = theme.accent,
            animate = theme.quick },
            place % columns * cell, place // columns * cell))
    end
    for offset = 0, rows * columns - 1 do
        local index = s.top * columns + offset + 1
        local item = s.found[index]
        if not item then
            break
        end
        grid[#grid + 1] = ui.stack(kit.at({
            key = "emoji-" .. offset, w = cell, h = cell, radius = theme.radiusSmall, hover = theme.hover, cursor = "pointer",
                help = item.name,
            onClick = function(next)
                select(state(next), index)
                emoji.pick(next)
            end,
            ui.text({ text = item.char, size = 26 }),
        }, offset % columns * cell, offset // columns * cell))
    end
    items[2] = { { node = ui.stack(grid :: any), w = width, h = gridHeight }, 0, 50 }
    local current = s.found[s.index]
    items[3] = { kit.label(ctx, if current then current.name else "Nothing found",
        { w = width, h = 26, align = "center", color = theme.textDim }), 0, 58 + gridHeight }
    local part = kit.canvas({ w = width, h = 84 + gridHeight }, items)
    local w, h = part.w + 2 * theme.padding, part.h + 2 * theme.padding
    local x, y = g.inner.x + g.inner.w - w, (g.size.h - h) / 2
    if ctx.state.pip then
        -- Room for Pip on top, also on small screens
        y = math.max(y, math.min(g.bar + 66, g.inner.y + g.inner.h - h - theme.radius))
    end
    return {
        key = "emoji", edge = "right", part = part, spring = theme.softBounce,
        rect = { x = x, y = y, w = w, h = h },
        pip = { edge = "bottom", x = x + w - 84, y = y, before = 300, after = 84, topic = "emoji",
            mirror = if #s.found == 0 and s.query ~= "" then "dizzy" else if current then face(current) else nil,
            exit = { opacity = 0, dx = w, animate = theme.leave } },
    }
end

return table.freeze(emoji)
