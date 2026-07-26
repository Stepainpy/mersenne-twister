local mt19937 = require "src.lua.mt19937"

local tvfn_discard    <const> = "tests/assets/test-vector-i64-discard.txt"
local tvfn_seed_array <const> = "tests/assets/test-vector-i64-seed-array.txt"

local function test_discard()
    local tvf_discard <close> = assert(io.open(tvfn_discard, 'r'), "Couldn't open discard file")
    local seed  = assert(tvf_discard:read('n'), "Couldn't read seed")
    local skip  = assert(tvf_discard:read('n'), "Couldn't read skip")
    local after = assert(tvf_discard:read('n'), "Couldn't read after skip")

    local eng = mt19937.new(seed); eng:skip(skip)
    return eng:rand64() == after
end

local function test_seed_array()
    local tvf_seed_array <close> = assert(io.open(tvfn_seed_array, 'r'), "Couldn't open seed array file")
    local n = assert(tvf_seed_array:read('n'), "Couldn't read count of seeds")
    local seeds = {}
    for i = 1, n do
        seeds[i] = assert(tvf_seed_array:read('n'), "Couldn't read seed")
    end

    local eng = mt19937.new(seeds)
    local p, n = 0, 0
    ::getnext::
    local exp = tvf_seed_array:read('n')
    if exp then
        if exp == eng:rand64() then p = p + 1 end
        n = n + 1
        goto getnext
    end

    return n > 0 and n == p
end

if test_discard() and test_seed_array() then
    print "All tests passed"
end