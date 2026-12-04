-- F1Data2027.lua
-- Shared Lua 5.1 telemetry engine for F1 Schedule 2027 Rainmeter Suite.
-- Compatible with Rainmeter 4.5+ embedded Lua 5.1.

local TrackPaths = nil
local SkinMode = "NextRace"
local ApiRacesOverride = {}
local ApiStatusText = "BAKED 2027"
local IsApiSynced = false
local CachedVars = {}
local LastRenderSec = -1

-- 6 Official & Team Color Presets
local THEME_PRESETS = {
    { name = "F1 RED",        color = "225,6,0",    glow = "225,6,0,55",    sec = "255,184,0" },
    { name = "FERRARI ROSSO", color = "220,0,0",    glow = "220,0,0,55",    sec = "255,210,0" },
    { name = "MCLAREN",       color = "255,128,0",  glow = "255,128,0,55",  sec = "71,199,252" },
    { name = "PETRONAS",      color = "0,210,190",  glow = "0,210,190,55",  sec = "205,216,224" },
    { name = "RED BULL",      color = "42,108,224", glow = "42,108,224,65", sec = "255,211,0" },
    { name = "ASTON MARTIN",  color = "0,148,118",  glow = "0,148,118,55",  sec = "206,220,0" }
}

-- Pre-Season Testing (Bahrain International Circuit, 24-27 Feb 2027)
local TESTING_EVENT = {
    round = -1,
    code = "TST",
    gp = "PRE-SEASON TESTING",
    shortGp = "Bahrain Testing",
    circuit = "Bahrain International Circuit",
    location = "Sakhir, BHR",
    trackId = "bahrain",
    startDate = "2027-02-24",
    endDate = "2027-02-27",
    dateRange = "24-27 FEB",
    raceDate = "2027-02-27",
    raceTimeUtc = "07:00",
    targetUtc = { y = 2027, m = 2, d = 24, hh = 7, mm = 0 },
    endUtc    = { y = 2027, m = 2, d = 27, hh = 16, mm = 0 },
    sprint = false,
    note = "4-DAY TEST",
    lengthKm = "5.412 km",
    laps = "TEST",
    turns = "15",
    distKm = "4 DAYS",
    sessions = {
        { label = "DAY 1", d = { y=2027, m=2, d=24, hh=7, mm=0 }, est = true },
        { label = "DAY 2", d = { y=2027, m=2, d=25, hh=7, mm=0 }, est = true },
        { label = "DAY 3", d = { y=2027, m=2, d=26, hh=7, mm=0 }, est = true },
        { label = "DAY 4", d = { y=2027, m=2, d=27, hh=7, mm=0 }, est = true }
    }
}

-- Official 2027 FIA Formula One World Championship Calendar (24 Grands Prix, 10 Sprints)
local CALENDAR_2027 = {
    {
        round = 1, code = "BHR", gp = "BAHRAIN GRAND PRIX", shortGp = "Bahrain GP",
        circuit = "Bahrain International Circuit", location = "Sakhir, BHR", trackId = "bahrain",
        startDate = "2027-03-12", endDate = "2027-03-14", dateRange = "12-14 MAR",
        raceUtc = { y=2027, m=3, d=14, hh=15, mm=0 }, sprint = true, note = "1ST BHR SPRINT",
        lengthKm = "5.412 km", laps = "57", turns = "15", distKm = "308.2 km"
    },
    {
        round = 2, code = "KSA", gp = "SAUDI ARABIAN GRAND PRIX", shortGp = "Saudi Arabian GP",
        circuit = "Jeddah Corniche Circuit", location = "Jeddah, KSA", trackId = "jeddah",
        startDate = "2027-03-19", endDate = "2027-03-21", dateRange = "19-21 MAR",
        raceUtc = { y=2027, m=3, d=21, hh=17, mm=0 }, sprint = false, note = "NIGHT RACE",
        lengthKm = "6.174 km", laps = "50", turns = "27", distKm = "308.5 km"
    },
    {
        round = 3, code = "AUS", gp = "AUSTRALIAN GRAND PRIX", shortGp = "Australian GP",
        circuit = "Albert Park Circuit", location = "Melbourne, AUS", trackId = "albert_park",
        startDate = "2027-04-02", endDate = "2027-04-04", dateRange = "02-04 APR",
        raceUtc = { y=2027, m=4, d=4, hh=5, mm=0 }, sprint = true, note = "1ST AUS SPRINT",
        lengthKm = "5.278 km", laps = "58", turns = "14", distKm = "306.1 km"
    },
    {
        round = 4, code = "JPN", gp = "JAPANESE GRAND PRIX", shortGp = "Japanese GP",
        circuit = "Suzuka International Racing Course", location = "Suzuka, JPN", trackId = "suzuka",
        startDate = "2027-04-09", endDate = "2027-04-11", dateRange = "09-11 APR",
        raceUtc = { y=2027, m=4, d=11, hh=5, mm=0 }, sprint = true, note = "1ST JPN SPRINT",
        lengthKm = "5.807 km", laps = "53", turns = "18", distKm = "307.5 km"
    },
    {
        round = 5, code = "CHN", gp = "CHINESE GRAND PRIX", shortGp = "Chinese GP",
        circuit = "Shanghai International Circuit", location = "Shanghai, CHN", trackId = "shanghai",
        startDate = "2027-04-16", endDate = "2027-04-18", dateRange = "16-18 APR",
        raceUtc = { y=2027, m=4, d=18, hh=7, mm=0 }, sprint = false, note = "",
        lengthKm = "5.451 km", laps = "56", turns = "16", distKm = "305.1 km"
    },
    {
        round = 6, code = "MIA", gp = "MIAMI GRAND PRIX", shortGp = "Miami GP",
        circuit = "Miami International Autodrome", location = "Miami, USA", trackId = "miami",
        startDate = "2027-04-30", endDate = "2027-05-02", dateRange = "30 APR-02 MAY",
        raceUtc = { y=2027, m=5, d=2, hh=20, mm=0 }, sprint = false, note = "",
        lengthKm = "5.412 km", laps = "57", turns = "19", distKm = "308.3 km"
    },
    {
        round = 7, code = "CAN", gp = "CANADIAN GRAND PRIX", shortGp = "Canadian GP",
        circuit = "Circuit Gilles Villeneuve", location = "Montreal, CAN", trackId = "villeneuve",
        startDate = "2027-05-21", endDate = "2027-05-23", dateRange = "21-23 MAY",
        raceUtc = { y=2027, m=5, d=23, hh=20, mm=0 }, sprint = true, note = "SPRINT",
        lengthKm = "4.361 km", laps = "70", turns = "14", distKm = "305.3 km"
    },
    {
        round = 8, code = "MCO", gp = "MONACO GRAND PRIX", shortGp = "Monaco GP",
        circuit = "Circuit de Monaco", location = "Monte Carlo, MCO", trackId = "monaco",
        startDate = "2027-06-04", endDate = "2027-06-06", dateRange = "04-06 JUN",
        raceUtc = { y=2027, m=6, d=6, hh=13, mm=0 }, sprint = true, note = "1ST MCO SPRINT",
        lengthKm = "3.337 km", laps = "78", turns = "19", distKm = "260.3 km"
    },
    {
        round = 9, code = "PRT", gp = "PORTUGUESE GRAND PRIX", shortGp = "Portuguese GP",
        circuit = "Algarve International Circuit", location = "Portimao, PRT", trackId = "portimao",
        startDate = "2027-06-18", endDate = "2027-06-20", dateRange = "18-20 JUN",
        raceUtc = { y=2027, m=6, d=20, hh=14, mm=0 }, sprint = false, note = "RETURN VENUE",
        lengthKm = "4.653 km", laps = "66", turns = "15", distKm = "306.8 km"
    },
    {
        round = 10, code = "GBR", gp = "BRITISH GRAND PRIX", shortGp = "British GP",
        circuit = "Silverstone Circuit", location = "Silverstone, GBR", trackId = "silverstone",
        startDate = "2027-07-02", endDate = "2027-07-04", dateRange = "02-04 JUL",
        raceUtc = { y=2027, m=7, d=4, hh=14, mm=0 }, sprint = true, note = "SPRINT",
        lengthKm = "5.891 km", laps = "52", turns = "18", distKm = "306.2 km"
    },
    {
        round = 11, code = "AUT", gp = "AUSTRIAN GRAND PRIX", shortGp = "Austrian GP",
        circuit = "Red Bull Ring", location = "Spielberg, AUT", trackId = "red_bull_ring",
        startDate = "2027-07-09", endDate = "2027-07-11", dateRange = "09-11 JUL",
        raceUtc = { y=2027, m=7, d=11, hh=13, mm=0 }, sprint = false, note = "",
        lengthKm = "4.318 km", laps = "71", turns = "10", distKm = "306.5 km"
    },
    {
        round = 12, code = "BEL", gp = "BELGIAN GRAND PRIX", shortGp = "Belgian GP",
        circuit = "Circuit de Spa-Francorchamps", location = "Spa, BEL", trackId = "spa",
        startDate = "2027-07-23", endDate = "2027-07-25", dateRange = "23-25 JUL",
        raceUtc = { y=2027, m=7, d=25, hh=13, mm=0 }, sprint = false, note = "",
        lengthKm = "7.004 km", laps = "44", turns = "19", distKm = "308.1 km"
    },
    {
        round = 13, code = "HUN", gp = "HUNGARIAN GRAND PRIX", shortGp = "Hungarian GP",
        circuit = "Hungaroring", location = "Budapest, HUN", trackId = "hungaroring",
        startDate = "2027-07-30", endDate = "2027-08-01", dateRange = "30 JUL-01 AUG",
        raceUtc = { y=2027, m=8, d=1, hh=13, mm=0 }, sprint = false, note = "",
        lengthKm = "4.381 km", laps = "70", turns = "14", distKm = "306.6 km"
    },
    {
        round = 14, code = "ITA", gp = "ITALIAN GRAND PRIX", shortGp = "Italian GP",
        circuit = "Autodromo Nazionale Monza", location = "Monza, ITA", trackId = "monza",
        startDate = "2027-09-03", endDate = "2027-09-05", dateRange = "03-05 SEP",
        raceUtc = { y=2027, m=9, d=5, hh=13, mm=0 }, sprint = true, note = "SPRINT",
        lengthKm = "5.793 km", laps = "53", turns = "11", distKm = "306.7 km"
    },
    {
        round = 15, code = "ESP", gp = "SPANISH GRAND PRIX", shortGp = "Spanish GP",
        circuit = "Madring", location = "Madrid, ESP", trackId = "madring",
        startDate = "2027-09-10", endDate = "2027-09-12", dateRange = "10-12 SEP",
        raceUtc = { y=2027, m=9, d=12, hh=13, mm=0 }, sprint = false, note = "MADRING",
        lengthKm = "5.414 km", laps = "57", turns = "22", distKm = "308.4 km"
    },
    {
        round = 16, code = "AZE", gp = "AZERBAIJAN GRAND PRIX", shortGp = "Azerbaijan GP",
        circuit = "Baku City Circuit", location = "Baku, AZE", trackId = "baku",
        startDate = "2027-09-24", endDate = "2027-09-26", dateRange = "24-26 SEP",
        raceUtc = { y=2027, m=9, d=26, hh=11, mm=0 }, sprint = false, note = "",
        lengthKm = "6.003 km", laps = "51", turns = "20", distKm = "306.0 km"
    },
    {
        round = 17, code = "TUR", gp = "TURKISH GRAND PRIX", shortGp = "Turkish GP",
        circuit = "Istanbul Park", location = "Istanbul, TUR", trackId = "istanbul",
        startDate = "2027-10-01", endDate = "2027-10-03", dateRange = "01-03 OCT",
        raceUtc = { y=2027, m=10, d=3, hh=12, mm=0 }, sprint = false, note = "RETURN VENUE",
        lengthKm = "5.338 km", laps = "58", turns = "14", distKm = "309.4 km"
    },
    {
        round = 18, code = "SGP", gp = "SINGAPORE GRAND PRIX", shortGp = "Singapore GP",
        circuit = "Marina Bay Street Circuit", location = "Singapore, SGP", trackId = "marina_bay",
        startDate = "2027-10-08", endDate = "2027-10-10", dateRange = "08-10 OCT",
        raceUtc = { y=2027, m=10, d=10, hh=12, mm=0 }, sprint = false, note = "NIGHT RACE",
        lengthKm = "4.927 km", laps = "62", turns = "19", distKm = "305.5 km"
    },
    {
        round = 19, code = "USA", gp = "UNITED STATES GRAND PRIX", shortGp = "United States GP",
        circuit = "Circuit of the Americas", location = "Austin, USA", trackId = "americas",
        startDate = "2027-10-22", endDate = "2027-10-24", dateRange = "22-24 OCT",
        raceUtc = { y=2027, m=10, d=24, hh=19, mm=0 }, sprint = false, note = "",
        lengthKm = "5.513 km", laps = "56", turns = "20", distKm = "308.4 km"
    },
    {
        round = 20, code = "MEX", gp = "MEXICO CITY GRAND PRIX", shortGp = "Mexico City GP",
        circuit = "Autodromo Hermanos Rodriguez", location = "Mexico City, MEX", trackId = "rodriguez",
        startDate = "2027-10-29", endDate = "2027-10-31", dateRange = "29-31 OCT",
        raceUtc = { y=2027, m=10, d=31, hh=20, mm=0 }, sprint = false, note = "",
        lengthKm = "4.304 km", laps = "71", turns = "17", distKm = "305.4 km"
    },
    {
        round = 21, code = "BRA", gp = "SAO PAULO GRAND PRIX", shortGp = "Sao Paulo GP",
        circuit = "Interlagos Circuit", location = "Sao Paulo, BRA", trackId = "interlagos",
        startDate = "2027-11-05", endDate = "2027-11-07", dateRange = "05-07 NOV",
        raceUtc = { y=2027, m=11, d=7, hh=17, mm=0 }, sprint = true, note = "SPRINT",
        lengthKm = "4.309 km", laps = "71", turns = "15", distKm = "305.9 km"
    },
    {
        round = 22, code = "LVS", gp = "LAS VEGAS GRAND PRIX", shortGp = "Las Vegas GP",
        circuit = "Las Vegas Strip Circuit", location = "Las Vegas, USA", trackId = "vegas",
        startDate = "2027-11-18", endDate = "2027-11-20", dateRange = "18-20 NOV",
        raceUtc = { y=2027, m=11, d=21, hh=4, mm=0 }, sprint = false, note = "SAT NIGHT",
        lengthKm = "6.201 km", laps = "50", turns = "17", distKm = "310.0 km"
    },
    {
        round = 23, code = "QAT", gp = "QATAR GRAND PRIX", shortGp = "Qatar GP",
        circuit = "Lusail International Circuit", location = "Lusail, QAT", trackId = "losail",
        startDate = "2027-12-03", endDate = "2027-12-05", dateRange = "03-05 DEC",
        raceUtc = { y=2027, m=12, d=5, hh=16, mm=0 }, sprint = true, note = "NIGHT SPRINT",
        lengthKm = "5.419 km", laps = "57", turns = "16", distKm = "308.6 km"
    },
    {
        round = 24, code = "UAE", gp = "ABU DHABI GRAND PRIX", shortGp = "Abu Dhabi GP",
        circuit = "Yas Marina Circuit", location = "Abu Dhabi, UAE", trackId = "yas_marina",
        startDate = "2027-12-10", endDate = "2027-12-12", dateRange = "10-12 DEC",
        raceUtc = { y=2027, m=12, d=12, hh=13, mm=0 }, sprint = true, note = "FINALE SPRINT",
        lengthKm = "5.281 km", laps = "58", turns = "16", distKm = "306.2 km"
    }
}

-- Convert a UTC date table {y,m,d,hh,mm} to Unix epoch seconds accurately
local function utcToEpoch(t)
    local approx = os.time({ year = t.y, month = t.m, day = t.d, hour = t.hh, min = t.mm, sec = 0 })
    local utcTbl = os.date("!*t", approx)
    utcTbl.isdst = os.date("*t", approx).isdst
    local localFromUtc = os.time(utcTbl)
    local diff = os.difftime(approx, localFromUtc)
    local res = approx + diff
    -- Exact calendar-field correction for DST transition boundaries
    local check = os.date("!*t", res)
    local dDiff = 0
    if check.year ~= t.y or check.month ~= t.m or check.day ~= t.d then
        local cNum = os.time({ year = check.year, month = check.month, day = check.day, hour = 12, min = 0, sec = 0 })
        local tNum = os.time({ year = t.y, month = t.m, day = t.d, hour = 12, min = 0, sec = 0 })
        dDiff = os.difftime(tNum, cNum)
    end
    local hmDiff = ((t.hh - check.hour) * 3600) + ((t.mm - check.min) * 60) - check.sec
    return res + dDiff + hmDiff
end

local function parseIsoDateTime(dateStr, timeStr)
    if not dateStr then return nil end
    local y, m, d = string.match(dateStr, "(%d+)%-(%d+)%-(%d+)")
    if not y then return nil end
    local hh, mm = 14, 0
    if timeStr then
        local th, tm = string.match(timeStr, "(%d+):(%d+)")
        if th then hh, mm = tonumber(th), tonumber(tm) end
    end
    return { y = tonumber(y), m = tonumber(m), d = tonumber(d), hh = hh, mm = mm }
end

local function formatEpoch(epoch, showUtc)
    if showUtc then
        return string.upper(os.date("!%a %d %b  %H:%M UTC", epoch))
    else
        return string.upper(os.date("%a %d %b  %H:%M", epoch))
    end
end

local function formatShortTime(epoch, showUtc)
    if showUtc then
        return string.upper(os.date("!%a %H:%M", epoch))
    else
        return string.upper(os.date("%a %H:%M", epoch))
    end
end

local function getLocalTzLabel()
    local now = os.time()
    local utcT = os.date("!*t", now)
    utcT.isdst = os.date("*t", now).isdst
    local diff = math.floor(os.difftime(now, os.time(utcT)) + 0.5)
    local sign = "+"
    if diff < 0 then
        sign = "-"
        diff = -diff
    end
    local hrs = math.floor(diff / 3600)
    local mins = math.floor((diff % 3600) / 60)
    if mins == 0 then
        return string.format("LOCAL UTC%s%d", sign, hrs)
    else
        return string.format("LOCAL UTC%s%d:%02d", sign, hrs, mins)
    end
end

local function formatCountdown(sec)
    if sec <= 0 then
        return "00", "00", "00", "00"
    end
    local d = math.floor(sec / 86400)
    local r = sec % 86400
    local h = math.floor(r / 3600)
    r = r % 3600
    local m = math.floor(r / 60)
    local s = math.floor(r % 60)
    return string.format("%02d", d), string.format("%02d", h), string.format("%02d", m), string.format("%02d", s)
end

-- Build 4 key weekend session entries for a GP
local function getGpSessions(gp)
    local ov = ApiRacesOverride[gp.round]
    local raceDt = (ov and ov.race) or gp.raceUtc
    local raceEpoch = utcToEpoch(raceDt)
    local official = (ov and ov.official) or false

    if ov and ov.sessions and #ov.sessions >= 4 then
        return ov.sessions, raceEpoch, true
    end

    if gp.sprint then
        -- Sprint weekend: Fri FP1, Fri Sprint Quali, Sat Sprint, Sat Quali, Sun GP
        local fp1 = raceEpoch - (48 * 3600) - (3.5 * 3600)
        local sq  = raceEpoch - (48 * 3600)
        local spr = raceEpoch - (24 * 3600) - (3 * 3600)
        local q   = raceEpoch - (24 * 3600)
        return {
            { label = "FP1",   epoch = fp1, est = not official },
            { label = "SPRINT Q", epoch = sq, est = not official },
            { label = "SPRINT", epoch = spr, est = not official },
            { label = "QUALI", epoch = q,   est = not official },
            { label = "RACE",  epoch = raceEpoch, est = not official }
        }, raceEpoch, official
    else
        -- Standard weekend: Fri FP1/FP2, Sat FP3/Quali, Sun GP
        local fp1 = raceEpoch - (48 * 3600) - (3.5 * 3600)
        local fp2 = raceEpoch - (48 * 3600)
        local fp3 = raceEpoch - (24 * 3600) - (3.5 * 3600)
        local q   = raceEpoch - (24 * 3600)
        return {
            { label = "FP1",   epoch = fp1, est = not official },
            { label = "FP2",   epoch = fp2, est = not official },
            { label = "QUALI", epoch = q,   est = not official },
            { label = "RACE",  epoch = raceEpoch, est = not official }
        }, raceEpoch, official
    end
end

-- Pure Lua 5.1 JSON parser for Jolpica / Ergast 2027 schedule response
local function parseJolpicaJson(raw)
    if not raw or raw == "" then return 0 end
    local racesBlock = string.match(raw, '"Races"%s*:%s*(%b[])')
    if not racesBlock then return 0 end

    local count = 0
    local parsed = {}
    for obj in string.gmatch(racesBlock, "%b{}") do
        local roundStr = string.match(obj, '"round"%s*:%s*"(%d+)"')
        local rNum = tonumber(roundStr)
        if rNum and rNum >= 1 and rNum <= 24 then
            local dateStr = string.match(obj, '"date"%s*:%s*"(%d%d%d%d%-%d%d%-%d%d)"')
            local timeStr = string.match(obj, '"time"%s*:%s*"([%d:]+Z?)"')
            local raceDt = parseIsoDateTime(dateStr, timeStr)
            if raceDt then
                local entry = {
                    race = raceDt,
                    official = (timeStr ~= nil and timeStr ~= ""),
                    sessions = {}
                }
                local function extractSess(key, label)
                    local sub = string.match(obj, '"' .. key .. '"%s*:%s*(%b{})')
                    if sub then
                        local sd = string.match(sub, '"date"%s*:%s*"(%d%d%d%d%-%d%d%-%d%d)"')
                        local st = string.match(sub, '"time"%s*:%s*"([%d:]+Z?)"')
                        local dt = parseIsoDateTime(sd, st)
                        if dt then
                            table.insert(entry.sessions, { label = label, epoch = utcToEpoch(dt), est = false })
                        end
                    end
                end
                extractSess("FirstPractice", "FP1")
                extractSess("SprintQualifying", "SPRINT Q")
                extractSess("SprintShootout", "SPRINT Q")
                extractSess("SecondPractice", "FP2")
                extractSess("Sprint", "SPRINT")
                extractSess("Qualifying", "QUALI")
                table.insert(entry.sessions, { label = "RACE", epoch = utcToEpoch(raceDt), est = (not entry.official) })
                parsed[rNum] = entry
                count = count + 1
            end
        end
    end

    if count > 0 then
        ApiRacesOverride = parsed
        IsApiSynced = true
        ApiStatusText = string.format("API SYNCED (%d/24)", count)
    end
    return count
end

local function loadCachedApiJson()
    local cachePath = SKIN:GetVariable('@') .. 'f1_2027_cache.json'
    local f = io.open(cachePath, 'r')
    if not f then return end
    local content = f:read('*a')
    f:close()
    parseJolpicaJson(content)
end

-- Determine season stats and next upcoming GP index (1..24, or 25 if season finished)
local function getSeasonState(now)
    local completed = 0
    local nextIdx = 25
    for i = 1, 24 do
        local gp = CALENDAR_2027[i]
        local ov = ApiRacesOverride[i]
        local rDt = (ov and ov.race) or gp.raceUtc
        local rEp = utcToEpoch(rDt)
        if now > (rEp + 7200) then
            completed = completed + 1
        elseif nextIdx == 25 then
            nextIdx = i
        end
    end
    if nextIdx == 25 then nextIdx = 24 end
    return completed, nextIdx
end

local function getVarNum(name, defaultVal)
    local v = tonumber(SKIN:GetVariable(name, tostring(defaultVal)))
    if not v then return defaultVal end
    return v
end

local function incPath()
    return SKIN:GetVariable('@') .. 'Variables.inc'
end

local function reloadCachedVars()
    CachedVars = {}
    local f = io.open(incPath(), 'r')
    if not f then return end
    for line in f:lines() do
        local k, v = string.match(line, "^([%w_]+)=([^\r\n]*)")
        if k then
            CachedVars[k] = v
        end
    end
    f:close()
end

local function readVarFromInc(key, fallback)
    if CachedVars[key] ~= nil and CachedVars[key] ~= "" then
        return CachedVars[key]
    end
    return fallback
end

-- ============================================================================
-- RENDER: NextRace Skin
-- ============================================================================
local function renderNextRace()
    local now = os.time()
    local completed, autoNextIdx = getSeasonState(now)
    local sel = tonumber(readVarFromInc("SelectedRound", "0")) or 0
    local showUtc = (tonumber(readVarFromInc("ShowUTC", "0")) or 0) == 1
    local accentColor = SKIN:GetVariable("AccentColor", "225,6,0")

    local isTesting = (sel == -1)
    local gpIdx = (sel >= 1 and sel <= 24) and sel or autoNextIdx
    local isAuto = (sel == 0)

    local ev = isTesting and TESTING_EVENT or CALENDAR_2027[gpIdx]
    local track = TrackPaths and TrackPaths[ev.trackId] or TrackPaths["bahrain"]

    -- Determine countdown target
    local targetEpoch, targetLabel, sessions, raceEpoch, isOfficial
    if isTesting then
        targetEpoch = utcToEpoch(TESTING_EVENT.targetUtc)
        local endEp = utcToEpoch(TESTING_EVENT.endUtc)
        if now >= targetEpoch and now <= endEp then
            targetEpoch = endEp
            targetLabel = "TESTING LIVE - ENDS IN"
        elseif now > endEp then
            targetLabel = "TESTING COMPLETED"
        else
            targetLabel = "COUNTDOWN TO DAY 1 GREEN FLAG"
        end
        isOfficial = false
        sessions = {}
        for _, s in ipairs(TESTING_EVENT.sessions) do
            table.insert(sessions, { label = s.label, epoch = utcToEpoch(s.d), est = true })
        end
    else
        sessions, raceEpoch, isOfficial = getGpSessions(ev)
        -- Find next session in this GP weekend, or Race Lights Out
        targetEpoch = raceEpoch
        targetLabel = "LIGHTS OUT IN"
        if now > raceEpoch + 7200 then
            targetLabel = "RACE COMPLETED"
        elseif now >= raceEpoch - 600 and now <= raceEpoch + 7200 then
            targetLabel = "GRAND PRIX LIVE"
        else
            for _, s in ipairs(sessions) do
                if s.epoch > now then
                    targetEpoch = s.epoch
                    if s.label == "RACE" then
                        targetLabel = "LIGHTS OUT IN"
                    else
                        targetLabel = "NEXT SESSION (" .. s.label .. ") IN"
                    end
                    break
                end
            end
        end
    end

    local diff = targetEpoch - now
    local dd, hh, mm, ss = formatCountdown(diff)

    -- Header Round Pill & Mode
    local roundBadge = isTesting and "PRE-SEASON" or string.format("ROUND %02d / 24", ev.round)
    if not isTesting and ev.round == autoNextIdx and completed < 24 then
        roundBadge = roundBadge .. "  * NEXT"
    elseif not isAuto and not isTesting then
        roundBadge = roundBadge .. "  * PREVIEW"
    end
    SKIN:Bang('!SetOption', 'MeterRoundBadge', 'Text', roundBadge)
    SKIN:Bang('!SetOption', 'MeterDateRange', 'Text', ev.dateRange .. " 2027")

    -- Sprint / Note Badge
    if ev.sprint then
        SKIN:Bang('!SetOption', 'MeterSprintBadgeBg', 'Hidden', '0')
        SKIN:Bang('!SetOption', 'MeterSprintBadgeText', 'Hidden', '0')
        SKIN:Bang('!SetOption', 'MeterSprintBadgeText', 'Text', ev.note ~= "" and ev.note or "SPRINT")
    elseif ev.note ~= "" then
        SKIN:Bang('!SetOption', 'MeterSprintBadgeBg', 'Hidden', '0')
        SKIN:Bang('!SetOption', 'MeterSprintBadgeText', 'Hidden', '0')
        SKIN:Bang('!SetOption', 'MeterSprintBadgeText', 'Text', ev.note)
    else
        SKIN:Bang('!SetOption', 'MeterSprintBadgeBg', 'Hidden', '1')
        SKIN:Bang('!SetOption', 'MeterSprintBadgeText', 'Hidden', '1')
    end

    -- Pre-Season Testing Quick Pill (shown in auto mode before testing ends)
    local testEnd = utcToEpoch(TESTING_EVENT.endUtc)
    if isAuto and now < testEnd then
        local tDiff = utcToEpoch(TESTING_EVENT.targetUtc) - now
        local td = math.max(0, math.floor(tDiff / 86400))
        SKIN:Bang('!SetOption', 'MeterTestingPillBg', 'Hidden', '0')
        SKIN:Bang('!SetOption', 'MeterTestingPillText', 'Hidden', '0')
        SKIN:Bang('!SetOption', 'MeterTestingPillText', 'Text', string.format("TEST: 24-27 FEB (%dD)", td))
    else
        SKIN:Bang('!SetOption', 'MeterTestingPillBg', 'Hidden', '1')
        SKIN:Bang('!SetOption', 'MeterTestingPillText', 'Hidden', '1')
    end

    -- Jump to Next button visibility
    SKIN:Bang('!SetOption', 'MeterResetBtnBg', 'Hidden', isAuto and '1' or '0')
    SKIN:Bang('!SetOption', 'MeterResetBtnText', 'Hidden', isAuto and '1' or '0')

    -- Grand Prix & Circuit Titles
    SKIN:Bang('!SetOption', 'MeterGPTitle', 'Text', ev.gp)
    SKIN:Bang('!SetOption', 'MeterCircuitSub', 'Text', ev.circuit .. "  |  " .. ev.location)

    -- Countdown Digits & Label
    SKIN:Bang('!SetOption', 'MeterCountdownLabel', 'Text', targetLabel)
    SKIN:Bang('!SetOption', 'MeterValDays', 'Text', dd)
    SKIN:Bang('!SetOption', 'MeterValHours', 'Text', hh)
    SKIN:Bang('!SetOption', 'MeterValMins', 'Text', mm)
    SKIN:Bang('!SetOption', 'MeterValSecs', 'Text', ss)

    -- Timezone Toggle Pill
    SKIN:Bang('!SetOption', 'MeterTzPillText', 'Text', showUtc and "UTC / GMT" or getLocalTzLabel())

    -- Vector Circuit Path & Start/Finish Marker
    if track then
        SKIN:Bang('!SetOption', 'MeterTrackShape', 'TrackPath', track.path)
        SKIN:Bang('!SetOption', 'MeterTrackShape', 'Shape3', string.format(
            'Ellipse %d,%d,4.2,4.2 | Fill Color 255,255,255,255 | StrokeWidth 2 | Stroke Color %s,255',
            track.sfx, track.sfy, accentColor
        ))
    end

    -- Circuit Telemetry Specs
    SKIN:Bang('!SetOption', 'MeterStatLenVal', 'Text', ev.lengthKm)
    SKIN:Bang('!SetOption', 'MeterStatLapsVal', 'Text', ev.laps)
    SKIN:Bang('!SetOption', 'MeterStatTurnsVal', 'Text', ev.turns)

    -- Session Timetable (Display up to 4 most relevant rows)
    local displaySess = {}
    if #sessions == 5 then
        -- Sprint weekend: show FP1, SPRINT Q, SPRINT, RACE (or QUALI + RACE)
        displaySess = { sessions[2], sessions[3], sessions[4], sessions[5] }
    else
        displaySess = { sessions[1], sessions[2], sessions[3], sessions[4] }
    end

    for idx = 1, 4 do
        local s = displaySess[idx]
        if s then
            SKIN:Bang('!SetOption', 'MeterSessLabel' .. idx, 'Text', s.label)
            local lblCol = '154,164,182,255'
            if s.label == "RACE" then
                lblCol = accentColor .. ',255'
            elseif s.label == "SPRINT" or s.label == "SPRINT Q" then
                lblCol = '255,184,0,255'
            end
            SKIN:Bang('!SetOption', 'MeterSessLabel' .. idx, 'FontColor', lblCol)
            SKIN:Bang('!SetOption', 'MeterSessTime' .. idx, 'Text', formatShortTime(s.epoch, showUtc))
        end
    end

    -- Official vs Estimated Time Tag
    local timeFlag = isOfficial and "OFFICIAL TIMES" or "EST. TIMES (FIA TBC)"
    SKIN:Bang('!SetOption', 'MeterTimeStatus', 'Text', timeFlag)

    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
end

-- ============================================================================
-- RENDER: SeasonCalendar Skin
-- ============================================================================
local function renderSeasonCalendar()
    local now = os.time()
    local _, autoNextIdx = getSeasonState(now)
    local sel = tonumber(readVarFromInc("SelectedRound", "0")) or 0
    local page = tonumber(readVarFromInc("CalendarPage", "1")) or 1
    local offset = tonumber(readVarFromInc("ScrollOffset", "0")) or 0
    local accentColor = SKIN:GetVariable("AccentColor", "225,6,0")

    local activeRound = (sel >= 1 and sel <= 24) and sel or autoNextIdx

    -- Build filtered list (All 24 or 10 Sprints)
    local list = {}
    for i = 1, 24 do
        local gp = CALENDAR_2027[i]
        if page ~= 0 or gp.sprint then
            table.insert(list, gp)
        end
    end

    local maxOffset = math.max(0, #list - 8)
    if offset < 0 then offset = 0 end
    if offset > maxOffset then offset = maxOffset end

    -- Highlight active filter tab
    local tabs = { { id = "Tab1", p = 1 }, { id = "Tab2", p = 2 }, { id = "Tab3", p = 3 }, { id = "TabS", p = 0 } }
    for _, t in ipairs(tabs) do
        local isAct = (page == t.p)
        local shapeDef = string.format('Rectangle 0,0,74,22,4 | Fill Color %s | StrokeWidth 0',
            isAct and (accentColor .. ',255') or '255,255,255,14')
        if t.id == "TabS" then
            shapeDef = string.format('Rectangle 0,0,104,22,4 | Fill Color %s | StrokeWidth 0',
                isAct and '255,184,0,220' or '255,255,255,14')
        end
        SKIN:Bang('!SetOption', 'Meter' .. t.id .. 'Bg', 'Shape', shapeDef)
        SKIN:Bang('!SetOption', 'Meter' .. t.id .. 'Txt', 'FontColor',
            isAct and (t.id == "TabS" and '12,14,19,255' or '255,255,255,255') or '154,164,182,255')
    end

    -- Render 8 visible rows
    for slot = 1, 8 do
        local gp = list[offset + slot]
        if gp then
            local ov = ApiRacesOverride[gp.round]
            local rEp = utcToEpoch((ov and ov.race) or gp.raceUtc)
            local isDone = (now > rEp + 7200)
            local isNext = (gp.round == autoNextIdx)
            local isSel  = (gp.round == activeRound)

            SKIN:Bang('!SetOption', 'MeterRowBg' .. slot, 'Hidden', '0')
            SKIN:Bang('!SetOption', 'MeterRowAccent' .. slot, 'Hidden', isSel and '0' or '1')
            SKIN:Bang('!SetOption', 'MeterRowRound' .. slot, 'Hidden', '0')
            SKIN:Bang('!SetOption', 'MeterRowCode' .. slot, 'Hidden', '0')
            SKIN:Bang('!SetOption', 'MeterRowName' .. slot, 'Hidden', '0')
            SKIN:Bang('!SetOption', 'MeterRowDate' .. slot, 'Hidden', '0')

            local bgFill = isSel and '34,40,56,255' or (isNext and '26,30,42,245' or '20,24,33,220')
            local rowStroke = isSel and (accentColor .. ',180') or '255,255,255,14'
            SKIN:Bang('!SetOption', 'MeterRowBg' .. slot, 'Shape',
                string.format('Rectangle 0,0,416,36,6 | Fill Color %s | StrokeWidth 1 | Stroke Color %s', bgFill, rowStroke))
            SKIN:Bang('!SetOption', 'MeterRowHit' .. slot, 'Hidden', '0')
            SKIN:Bang('!SetOption', 'MeterRowHit' .. slot, 'LeftMouseUpAction',
                string.format('[!CommandMeasure MeasureScript "OnClickRow(%d)"]', gp.round))
            SKIN:Bang('!SetOption', 'MeterRowHit' .. slot, 'MouseOverAction',
                string.format('[!SetOption MeterRowBg%d Shape "Rectangle 0,0,416,36,6 | Fill Color 38,45,62,255 | StrokeWidth 1 | Stroke Color %s,200"][!UpdateMeter MeterRowBg%d][!Redraw]', slot, accentColor, slot))
            SKIN:Bang('!SetOption', 'MeterRowHit' .. slot, 'MouseLeaveAction',
                string.format('[!SetOption MeterRowBg%d Shape "Rectangle 0,0,416,36,6 | Fill Color %s | StrokeWidth 1 | Stroke Color %s"][!UpdateMeter MeterRowBg%d][!Redraw]', slot, bgFill, rowStroke, slot))

            SKIN:Bang('!SetOption', 'MeterRowRound' .. slot, 'Text', string.format('%02d', gp.round))
            SKIN:Bang('!SetOption', 'MeterRowRound' .. slot, 'FontColor',
                isSel and (accentColor .. ',255') or (isDone and '96,106,126,255' or '154,164,182,255'))

            SKIN:Bang('!SetOption', 'MeterRowCode' .. slot, 'Text', gp.code)
            SKIN:Bang('!SetOption', 'MeterRowCode' .. slot, 'FontColor', isDone and '96,106,126,255' or '244,246,250,255')

            SKIN:Bang('!SetOption', 'MeterRowName' .. slot, 'Text', gp.shortGp)
            SKIN:Bang('!SetOption', 'MeterRowName' .. slot, 'FontColor', isDone and '110,120,140,255' or '230,234,242,255')

            SKIN:Bang('!SetOption', 'MeterRowDate' .. slot, 'Text', gp.dateRange)
            SKIN:Bang('!SetOption', 'MeterRowDate' .. slot, 'FontColor', isDone and '96,106,126,255' or '154,164,182,255')

            if gp.sprint then
                SKIN:Bang('!SetOption', 'MeterRowSprintBg' .. slot, 'Hidden', '0')
                SKIN:Bang('!SetOption', 'MeterRowSprintTxt' .. slot, 'Hidden', '0')
            else
                SKIN:Bang('!SetOption', 'MeterRowSprintBg' .. slot, 'Hidden', '1')
                SKIN:Bang('!SetOption', 'MeterRowSprintTxt' .. slot, 'Hidden', '1')
            end

            if isNext then
                SKIN:Bang('!SetOption', 'MeterRowStatus' .. slot, 'Hidden', '0')
                SKIN:Bang('!SetOption', 'MeterRowStatus' .. slot, 'Text', 'NEXT')
                SKIN:Bang('!SetOption', 'MeterRowStatus' .. slot, 'FontColor', accentColor .. ',255')
            elseif isDone then
                SKIN:Bang('!SetOption', 'MeterRowStatus' .. slot, 'Hidden', '0')
                SKIN:Bang('!SetOption', 'MeterRowStatus' .. slot, 'Text', 'DONE')
                SKIN:Bang('!SetOption', 'MeterRowStatus' .. slot, 'FontColor', '96,106,126,255')
            else
                SKIN:Bang('!SetOption', 'MeterRowStatus' .. slot, 'Hidden', '1')
            end
        else
            SKIN:Bang('!SetOption', 'MeterRowBg' .. slot, 'Hidden', '1')
            SKIN:Bang('!SetOption', 'MeterRowHit' .. slot, 'Hidden', '1')
            SKIN:Bang('!SetOption', 'MeterRowAccent' .. slot, 'Hidden', '1')
            SKIN:Bang('!SetOption', 'MeterRowRound' .. slot, 'Hidden', '1')
            SKIN:Bang('!SetOption', 'MeterRowCode' .. slot, 'Hidden', '1')
            SKIN:Bang('!SetOption', 'MeterRowName' .. slot, 'Hidden', '1')
            SKIN:Bang('!SetOption', 'MeterRowDate' .. slot, 'Hidden', '1')
            SKIN:Bang('!SetOption', 'MeterRowSprintBg' .. slot, 'Hidden', '1')
            SKIN:Bang('!SetOption', 'MeterRowSprintTxt' .. slot, 'Hidden', '1')
            SKIN:Bang('!SetOption', 'MeterRowStatus' .. slot, 'Hidden', '1')
        end
    end

    local rangeText = string.format("SHOWING %d-%d OF %d", offset + 1, math.min(offset + 8, #list), #list)
    SKIN:Bang('!SetOption', 'MeterFooterRange', 'Text', rangeText)

    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
end

-- ============================================================================
-- RENDER: SeasonProgress Skin
-- ============================================================================
local function renderSeasonProgress()
    local now = os.time()
    local completed, autoNextIdx = getSeasonState(now)
    local gp = CALENDAR_2027[autoNextIdx]
    local ov = ApiRacesOverride[autoNextIdx]
    local raceEpoch = utcToEpoch((ov and ov.race) or gp.raceUtc)
    local dd, hh, mm, ss = formatCountdown(raceEpoch - now)

    local accentColor = SKIN:GetVariable("AccentColor", "225,6,0")
    local accentName = readVarFromInc("AccentName", "F1 RED")

    SKIN:Bang('!SetOption', 'MeterProgCount', 'Text', string.format("%02d / 24 ROUNDS  |  10 SPRINTS", completed))
    if completed >= 24 then
        SKIN:Bang('!SetOption', 'MeterProgNext', 'Text', "2027 SEASON COMPLETE  (24 / 24)")
    else
        SKIN:Bang('!SetOption', 'MeterProgNext', 'Text', string.format("NEXT: R%02d %s  (%sD %s:%s:%s)", gp.round, gp.code, dd, hh, mm, ss))
    end
    SKIN:Bang('!SetOption', 'MeterThemeName', 'Text', accentName)
    SKIN:Bang('!SetOption', 'MeterSyncStatus', 'Text', ApiStatusText)

    -- Progress fill width (total bar 416px)
    local pct = math.max(0.02, completed / 24.0)
    local fillW = math.floor(416 * pct)
    if completed == 0 then fillW = 10 end
    SKIN:Bang('!SetOption', 'MeterProgBar', 'Shape2',
        string.format('Rectangle 0,0,%d,5,2.5 | Fill Color %s,255 | StrokeWidth 0', fillW, accentColor))

    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
end

-- ============================================================================
-- RAINMETER LIFECYCLE & INTERACTIVE HANDLERS
-- ============================================================================
function Initialize()
    SkinMode = SELF:GetOption('SkinMode', 'NextRace')
    local resPath = SKIN:GetVariable('@')
    TrackPaths = dofile(resPath .. 'TrackPaths.lua')
    reloadCachedVars()
    loadCachedApiJson()
    Update()
end

function Update()
    if SkinMode == "NextRace" then
        renderNextRace()
    elseif SkinMode == "SeasonCalendar" then
        renderSeasonCalendar()
    elseif SkinMode == "SeasonProgress" then
        renderSeasonProgress()
    end
    return 0
end

function RefreshView()
    reloadCachedVars()
    loadCachedApiJson()
    Update()
end

function SelectRound(roundNum)
    local r = tonumber(roundNum) or 0
    CachedVars["SelectedRound"] = tostring(r)
    SKIN:Bang('!WriteKeyValue', 'Variables', 'SelectedRound', tostring(r), incPath())
    Update()
    SKIN:Bang('!CommandMeasure', 'MeasureScript', 'RefreshView()', 'F1Schedule2027\\SeasonCalendar')
end

function StepRound(delta)
    local now = os.time()
    local _, autoNextIdx = getSeasonState(now)
    local sel = tonumber(readVarFromInc("SelectedRound", "0")) or 0
    local cur = (sel >= 1 and sel <= 24) and sel or (sel == -1 and 0 or autoNextIdx)
    local nextR = cur + (tonumber(delta) or 1)
    if nextR < 1 then nextR = 24 end
    if nextR > 24 then nextR = 1 end
    CachedVars["SelectedRound"] = tostring(nextR)
    SKIN:Bang('!WriteKeyValue', 'Variables', 'SelectedRound', tostring(nextR), incPath())
    Update()
    SKIN:Bang('!CommandMeasure', 'MeasureScript', 'RefreshView()', 'F1Schedule2027\\SeasonCalendar')
end

function OnClickRow(roundNum)
    local r = tonumber(roundNum) or 0
    CachedVars["SelectedRound"] = tostring(r)
    SKIN:Bang('!WriteKeyValue', 'Variables', 'SelectedRound', tostring(r), incPath())
    Update()
    SKIN:Bang('!CommandMeasure', 'MeasureScript', 'RefreshView()', 'F1Schedule2027\\NextRace')
end

function SetCalendarPage(pageNum)
    local p = tonumber(pageNum) or 1
    local offset = 0
    if p == 2 then offset = 8
    elseif p == 3 then offset = 16
    end
    CachedVars["CalendarPage"] = tostring(p)
    CachedVars["ScrollOffset"] = tostring(offset)
    SKIN:Bang('!WriteKeyValue', 'Variables', 'CalendarPage', tostring(p), incPath())
    SKIN:Bang('!WriteKeyValue', 'Variables', 'ScrollOffset', tostring(offset), incPath())
    Update()
end

function ScrollCalendar(delta)
    local page = tonumber(readVarFromInc("CalendarPage", "1")) or 1
    local offset = tonumber(readVarFromInc("ScrollOffset", "0")) or 0
    local maxOff = (page == 0) and 2 or 16
    local nextOff = offset + (tonumber(delta) or 0)
    if nextOff < 0 then nextOff = 0 end
    if nextOff > maxOff then nextOff = maxOff end
    CachedVars["ScrollOffset"] = tostring(nextOff)
    SKIN:Bang('!WriteKeyValue', 'Variables', 'ScrollOffset', tostring(nextOff), incPath())
    Update()
end

function ToggleTimezone()
    local cur = tonumber(readVarFromInc("ShowUTC", "0")) or 0
    local nxt = (cur == 1) and 0 or 1
    CachedVars["ShowUTC"] = tostring(nxt)
    SKIN:Bang('!WriteKeyValue', 'Variables', 'ShowUTC', tostring(nxt), incPath())
    Update()
    SKIN:Bang('!CommandMeasure', 'MeasureScript', 'RefreshView()', 'F1Schedule2027\\NextRace')
end

function CycleTheme()
    local cur = tonumber(readVarFromInc("AccentIndex", "1")) or 1
    local nxt = (cur % #THEME_PRESETS) + 1
    local preset = THEME_PRESETS[nxt]
    local path = incPath()
    SKIN:Bang('!WriteKeyValue', 'Variables', 'AccentIndex', tostring(nxt), path)
    SKIN:Bang('!WriteKeyValue', 'Variables', 'AccentName', preset.name, path)
    SKIN:Bang('!WriteKeyValue', 'Variables', 'AccentColor', preset.color, path)
    SKIN:Bang('!WriteKeyValue', 'Variables', 'AccentGlow', preset.glow, path)
    SKIN:Bang('!WriteKeyValue', 'Variables', 'AccentSecondary', preset.sec, path)
    SKIN:Bang('!Refresh', 'F1Schedule2027\\NextRace')
    SKIN:Bang('!Refresh', 'F1Schedule2027\\SeasonCalendar')
    SKIN:Bang('!Refresh', 'F1Schedule2027\\SeasonProgress')
end

function OnApiDownloaded()
    local m = SKIN:GetMeasure('MeasureF1Api')
    if not m then return end
    local dlFile = m:GetStringValue()
    if not dlFile or dlFile == "" then return end

    local f = io.open(dlFile, 'r')
    if not f then return end
    local raw = f:read('*a')
    f:close()

    local cnt = parseJolpicaJson(raw)
    if cnt > 0 then
        -- Persist local copy into @Resources\f1_2027_cache.json
        local cachePath = SKIN:GetVariable('@') .. 'f1_2027_cache.json'
        local out = io.open(cachePath, 'w')
        if out then
            out:write(raw)
            out:close()
        end
        SKIN:Bang('!WriteKeyValue', 'Variables', 'LastApiSync', ApiStatusText, incPath())
        Update()
        SKIN:Bang('!CommandMeasure', 'MeasureScript', 'RefreshView()', 'F1Schedule2027\\NextRace')
        SKIN:Bang('!CommandMeasure', 'MeasureScript', 'RefreshView()', 'F1Schedule2027\\SeasonCalendar')
    else
        ApiStatusText = "BAKED 2027"
        Update()
    end
end

function OnApiError()
    ApiStatusText = "OFFLINE 2027"
    Update()
end
