-----------------------------------------------------------
-- Implementation of Mersenne Twister with 64-bit output --
-- on Lua 5.4 and later                                  --
-----------------------------------------------------------

local UPPER <const>, LOWER <const> = 0xffffffff80000000, 0x7fffffff
local chA <const> = { [0] = 0, [1] = 0xb5026f5aa96619e9 }
local N <const>, M <const> = 312, 156

---64-bit version of Mersenne Twister
---@class mt19937
---@field state integer[]
---@field index integer
local mt19937 = {}
mt19937.__index = mt19937

---Twist function
---@param self mt19937
local function twist(self)
    for i = 1, N - M do
        local x = (self.state[i] & UPPER) | (self.state[i+1] & LOWER)
        self.state[i] = self.state[i + M] ~ (x >> 1) ~ chA[x & 1]
    end
    for i = N - M + 1, N - 1 do
        local x = (self.state[i] & UPPER) | (self.state[i+1] & LOWER)
        self.state[i] = self.state[i+M-N] ~ (x >> 1) ~ chA[x & 1]
    end
    do
        local x = (self.state[N] & UPPER) | (self.state[ 1 ] & LOWER)
        self.state[N] = self.state[  M  ] ~ (x >> 1) ~ chA[x & 1]
    end
    self.index = 1
end

---Seed from integer
---@param self mt19937
---@param seed integer
local function seed_int(self, seed)
    self.state[1] = seed
    for i = 2, N do
        local x = self.state[i - 1] ~ (self.state[i - 1] >> 62)
        self.state[i] = x * 0x5851f42d4c957f2d + (i - 1)
    end
    self.index = N + 1
end

---Seed from array
---@param self mt19937
---@param seeds integer[]
local function seed_arr(self, seeds)
    seed_int(self, 19650218)

    local scount <const> = #seeds
    local i, j, k = 2, 1, N > scount and N or scount

    for _ = 1, k do
        local x = (self.state[i - 1] ~ (self.state[i - 1] >> 62)) * 0x369dea0f31a53f85
        self.state[i] = (self.state[i] ~ x) + seeds[j] + (j - 1)

        i, j = i + 1, j + 1
        if i > N then self.state[1], i = self.state[N], 2 end
        if j > scount then j = 1 end
    end

    for _ = 1, N - 1 do
        local x = (self.state[i - 1] ~ (self.state[i - 1] >> 62)) * 0x27bb2ee687b0b0fd
        self.state[i] = (self.state[i] ~ x) - (i - 1)

        i = i + 1
        if i > N then self.state[1], i = self.state[N], 2 end
    end

    self.state[1] = 1 << 63
end

---Constructor of Mersenne Twister
---@param seed (integer | integer[])? initial seed
---@return mt19937
function mt19937.new(seed)
    local obj = {
        state = _VERSION > "Lua 5.4" and table.create(N) or {},
        index = 0
    }

    for i = 1, N do obj.state[i] = 0 end
    setmetatable(obj, mt19937)
    obj:seed(seed)

    return obj
end

---Setup Mersenne Twister by `seed` or `seeds`
---@param seed (integer | integer[])?
function mt19937:seed(seed)
    local t = type(seed)
        if t == "nil"    then seed_int(self, 5489)
    elseif t == "number" then seed_int(self, seed)
    elseif t == "table"  then seed_arr(self, seed)
    else error "Incorrect value for seed" end
end

---Discard `count` output values
---@param count integer
function mt19937:skip(count)
    if count < 0 then error "Negative value for skip count" end
    while count > N - self.index + 1 do
        count = count - (N - self.index + 1)
        twist(self)
    end
    self.index = self.index + count
end

---Generate random integer value in range [0, 2^64-1]
---@return integer
function mt19937:rand64()
    if self.index > N then twist(self) end

    local x = self.state[self.index]
    self.index = self.index + 1

    x = x ~ (x >> 29 & 0x5555555555555555)
    x = x ~ (x << 17 & 0x71d67fffeda60000)
    x = x ~ (x << 37 & 0xfff7eee000000000)
    x = x ~ (x >> 43                     )

    return x
end

---Generate random float value in range [0, 1]
---@return number
function mt19937:rand01_closed()
    return (self:rand64() >> 11) * (1.0 / 9007199254740991.0)
end

---Generate random float value in range [0, 1)
---@return number
function mt19937:rand01_closed_open()
    return (self:rand64() >> 11) * (1.0 / 9007199254740992.0)
end

---Generate random float value in range (0, 1)
---@return number
function mt19937:rand01_open()
    return ((self:rand64() >> 12) + 0.5) * (1.0 / 4503599627370496.0);
end

return mt19937