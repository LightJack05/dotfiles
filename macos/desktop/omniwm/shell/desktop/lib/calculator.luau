--!strict
-- + - * / % ^, brackets, a few functions and constants. Nothing like qalc on
-- Linux, but there is no way to run programs from the shell.

local calculator = {}

local functions: { [string]: (number) -> number } = {
    sqrt = math.sqrt, abs = math.abs, sin = math.sin, cos = math.cos, tan = math.tan, asin = math.asin, acos = math.acos,
    atan = math.atan, exp = math.exp, ln = function(value) return math.log(value) end, log = math.log10, floor = math.floor,
        ceil = math.ceil, round = math.round,
}
local constants: { [string]: number } = { pi = math.pi, e = math.exp(1), tau = 2 * math.pi }

local function evaluate(text: string): number
    local position = 1
    local sum: () -> number

    -- Skips spaces and takes one of these characters, if it is next.
    local function take(characters: string): string?
        position = string.find(text, "%S", position) or #text + 1
        local character = string.sub(text, position, position)
        if character ~= "" and string.find(characters, character, 1, true) then
            position += 1
            return character
        end
        return nil
    end
    local power: () -> number
    local function atom(): number
        if take("(") then
            local value = sum()
            assert(take(")"), "bracket")
            return value
        end
        local digits = string.match(text, "^%d*%.?%d+[eE][+-]?%d+", position) or string.match(text, "^%d+%.?%d*", position)
            or string.match(text, "^%.%d+", position)
        if digits then
            position += #digits
            return tonumber(digits) :: number
        end
        local name = assert(string.match(text, "^%a+%d*", position), "value")
        position += #name
        name = string.lower(name)
        if constants[name] then
            return constants[name]
        end
        return assert(functions[name], "name")(atom())
    end
    local function sign(): number
        if take("-") then
            return -sign()
        end
        take("+")
        return power()
    end
    function power(): number
        local base = atom()
        -- 2^3^2 is 2^9, and 2^-1 works.
        return if take("^") then base ^ sign() else base
    end
    local function product(): number
        local value = sign()
        while true do
            local operator = take("*/%")
            if not operator then
                return value
            end
            local other = sign()
            value = if operator == "*" then value * other elseif operator == "/" then value / other else value % other
        end
    end
    function sum(): number
        local value = product()
        while true do
            local operator = take("+-")
            if not operator then
                return value
            end
            local other = product()
            value = if operator == "+" then value + other else value - other
        end
    end
    local value = sum()
    take("")
    assert(position > #text, "rest")
    return value
end

-- The result as text, or nothing if it isn't finished yet
function calculator.run(expression: string): string?
    if #expression > 200 or not string.find(expression, "%S") then
        return nil
    end
    local plain = string.gsub(string.gsub(expression, "×", "*"), "÷", "/")
    local fine, value = pcall(evaluate, plain)
    if not fine or type(value) ~= "number" or value ~= value or math.abs(value) == math.huge then
        return nil
    end
    -- Without the noise of floating point, like 0.1 + 0.2
    return string.format("%.12g", value)
end

return table.freeze(calculator)
