-- RedBullPlayer.lua
-- Catches media playing from any browser/website/app via F1MediaCatcher.exe (Windows SMTC)
-- and displays random MV33 & F1 radio meme quotes.

local QuoteMode = "ALL" -- "ALL", "MV33", "FUNNY"
local QuoteIdx = 0
local QuoteTicks = 0
local TickMs = 500
local RotateTicks = 50 -- ~25s at 500ms update
local LastCoverShown = ""
local LastStatusShown = ""
local QuoteHistory = {}

local QUOTES = {
    -- MV33 / Red Bull Racing
    { cat = "MV33",  text = "\"Simply lovely.\"",                                                  author = "~ Max Verstappen" },
    { cat = "MV33",  text = "\"Haha, yes boys! Dis feels good.\"",                                 author = "~ Max Verstappen" },
    { cat = "MV33",  text = "\"No risk, full push.\"",                                             author = "~ Max Verstappen" },
    { cat = "MV33",  text = "\"If my mom had balls, she'd be my dad.\"",                           author = "~ Max Verstappen" },
    { cat = "MV33",  text = "\"I am not here to finish fourth.\"",                                 author = "~ Max Verstappen" },
    { cat = "MV33",  text = "\"Just keep pushing. Du du du du...\"",                               author = "~ Max Verstappen" },
    { cat = "MV33",  text = "\"Lovely pit stop, boys. Absolute rocket ship.\"",                    author = "~ Max Verstappen" },
    { cat = "MV33",  text = "\"Is the engine good? Because I'm flying.\"",                         author = "~ Max Verstappen" },
    { cat = "MV33",  text = "\"I'm not going to lift. Full send.\"",                               author = "~ Max Verstappen" },
    { cat = "MV33",  text = "\"Max Verstappen, you are the World Champion!\"",                     author = "~ Christian Horner" },

    -- Funny F1 Radio & Memes
    { cat = "FUNNY", text = "\"Nothing, just an inchident on the race.\"",                         author = "~ Charles Leclerc" },
    { cat = "FUNNY", text = "\"I am stupid. I switch off everything.\"",                           author = "~ Charles Leclerc" },
    { cat = "FUNNY", text = "\"Must be the water.\"",                                              author = "~ Ferrari Pit Wall" },
    { cat = "FUNNY", text = "\"We are checking... Question.\"",                                    author = "~ Ferrari Pit Wall" },
    { cat = "FUNNY", text = "\"Bono, my tyres are gone.\"",                                        author = "~ Lewis Hamilton" },
    { cat = "FUNNY", text = "\"Leave me alone, I know what I'm doing.\"",                          author = "~ Kimi Raikkonen" },
    { cat = "FUNNY", text = "\"FOR WHAT?! Gloves and steering wheel!\"",                           author = "~ Kimi Raikkonen" },
    { cat = "FUNNY", text = "\"GP2 engine! GP2! Aargh!\"",                                         author = "~ Fernando Alonso" },
    { cat = "FUNNY", text = "\"All the time you have to leave a space!\"",                         author = "~ Fernando Alonso" },
    { cat = "FUNNY", text = "\"I'm hanging here like a cow!\"",                                    author = "~ Nico Hulkenberg" },
    { cat = "FUNNY", text = "\"No Michael, no! That was so not right!\"",                          author = "~ Toto Wolff" },
    { cat = "FUNNY", text = "\"Smooth operator~\"",                                                author = "~ Carlos Sainz" },
    { cat = "FUNNY", text = "\"I'm moving up and down, side to side like a rollercoaster!\"",      author = "~ Lando Norris" },
    { cat = "FUNNY", text = "\"To whom it may concern...\"",                                       author = "~ Valtteri Bottas" },
    { cat = "FUNNY", text = "\"Box, box... stay out, stay out! IN IN IN!\"",                       author = "~ Race Engineer" },
    { cat = "FUNNY", text = "\"Gentlemen, a short view back to the past...\"",                     author = "~ Walter Koster" }
}

local function fmtTime(sec)
    sec = math.max(0, math.floor(tonumber(sec) or 0))
    local h = math.floor(sec / 3600)
    local m = math.floor((sec % 3600) / 60)
    local s = sec % 60
    if h > 0 then
        return string.format("%d:%02d:%02d", h, m, s)
    end
    return string.format("%02d:%02d", m, s)
end

local function readMediaState()
    local path = SKIN:GetVariable('@') .. 'media_state.txt'
    local f = io.open(path, 'r')
    local data = {
        STATUS = "IDLE",
        SOURCE = "STANDBY",
        TITLE = "",
        ARTIST = "",
        ALBUM = "",
        POS = 0,
        DUR = 0,
        COVER_FILE = ""
    }
    if not f then return data end
    for line in f:lines() do
        local k, v = string.match(line, "^([A-Z_]+)=([^\r\n]*)")
        if k then data[k] = v end
    end
    f:close()
    return data
end

local function getFilteredIndices()
    local idxs = {}
    for i = 1, #QUOTES do
        if QuoteMode == "ALL" or QUOTES[i].cat == QuoteMode then
            table.insert(idxs, i)
        end
    end
    return idxs
end

local function pickRandomQuote()
    local pool = getFilteredIndices()
    if #pool == 0 then return end
    if #pool == 1 then
        QuoteIdx = pool[1]
    else
        local tries = 0
        local pick = pool[math.random(1, #pool)]
        while pick == QuoteIdx and tries < 8 do
            pick = pool[math.random(1, #pool)]
            tries = tries + 1
        end
        QuoteIdx = pick
    end
    QuoteTicks = 0
    local q = QUOTES[QuoteIdx]
    SKIN:Bang('!SetOption', 'MeterQuoteText', 'Text', q.text)
    SKIN:Bang('!SetOption', 'MeterQuoteAuthor', 'Text', q.author)
    local modeLabel = (QuoteMode == "ALL") and "ALL F1" or QuoteMode
    SKIN:Bang('!SetOption', 'MeterQuoteModeTxt', 'Text', modeLabel)
end

local function renderMedia()
    local s = tonumber(SKIN:GetVariable('Scale', '1')) or 1
    local st = readMediaState()
    local status = st.STATUS or "IDLE"
    local source = st.SOURCE or "STANDBY"
    local title  = st.TITLE or ""
    local artist = st.ARTIST or ""
    local album  = st.ALBUM or ""
    local pos    = tonumber(st.POS) or 0
    local dur    = tonumber(st.DUR) or 0
    local cov    = st.COVER_FILE or ""

    if title == "" then
        title  = "STANDBY // PLAY ANY WEB OR APP AUDIO"
        artist = "Catches YouTube, Chrome, Firefox, Spotify & Music Apps"
        status = "IDLE"
    elseif artist == "" then
        artist = (album ~= "") and album or ("Playing on " .. source)
    elseif album ~= "" and album ~= artist and album ~= title then
        artist = artist .. "  |  " .. album
    end

    SKIN:Bang('!SetOption', 'MeterTrackTitle', 'Text', title)
    SKIN:Bang('!SetOption', 'MeterTrackArtist', 'Text', artist)
    SKIN:Bang('!SetOption', 'MeterSourceText', 'Text', source)

    -- Status pill color & label
    local dotC = math.max(2, math.floor(5 * s))
    local dotR = math.max(2, math.floor(4 * s))
    if status == "PLAYING" then
        SKIN:Bang('!SetOption', 'MeterStatusDot', 'Shape', string.format('Ellipse %d,%d,%d,%d | Fill Color 0,218,140,255 | StrokeWidth 0', dotC, dotC, dotR, dotR))
        SKIN:Bang('!SetOption', 'MeterStatusText', 'Text', 'LIVE')
        SKIN:Bang('!SetOption', 'MeterStatusText', 'FontColor', '0,218,140,255')
    elseif status == "PAUSED" then
        SKIN:Bang('!SetOption', 'MeterStatusDot', 'Shape', string.format('Ellipse %d,%d,%d,%d | Fill Color 255,210,0,255 | StrokeWidth 0', dotC, dotC, dotR, dotR))
        SKIN:Bang('!SetOption', 'MeterStatusText', 'Text', 'PAUSED')
        SKIN:Bang('!SetOption', 'MeterStatusText', 'FontColor', '255,210,0,255')
    else
        SKIN:Bang('!SetOption', 'MeterStatusDot', 'Shape', string.format('Ellipse %d,%d,%d,%d | Fill Color 154,168,194,160 | StrokeWidth 0', dotC, dotC, dotR, dotR))
        SKIN:Bang('!SetOption', 'MeterStatusText', 'Text', 'IDLE')
        SKIN:Bang('!SetOption', 'MeterStatusText', 'FontColor', '154,168,194,255')
    end

    -- Play/Pause glyph inside MeterBtnPlay
    if status ~= LastStatusShown then
        if status == "PLAYING" then
            -- Twin pause bars
            SKIN:Bang('!SetOption', 'MeterBtnPlay', 'Shape2',
                string.format('Rectangle %d,%d,%d,%d,1 | Fill Color 255,255,255,255 | StrokeWidth 0',
                    math.floor(13*s), math.floor(8*s), math.max(2, math.floor(4*s)), math.floor(14*s)))
            SKIN:Bang('!SetOption', 'MeterBtnPlay', 'Shape3',
                string.format('Rectangle %d,%d,%d,%d,1 | Fill Color 255,255,255,255 | StrokeWidth 0',
                    math.floor(21*s), math.floor(8*s), math.max(2, math.floor(4*s)), math.floor(14*s)))
        else
            -- Play triangle
            SKIN:Bang('!SetOption', 'MeterBtnPlay', 'Shape2', 'Path TriPlay | Fill Color 255,255,255,255 | StrokeWidth 0')
            SKIN:Bang('!SetOption', 'MeterBtnPlay', 'Shape3', 'Rectangle 0,0,0,0 | Fill Color 0,0,0,0 | StrokeWidth 0')
        end
        LastStatusShown = status
    end

    -- Cover art swap
    local covPath = (cov ~= "") and ('#@#' .. cov) or '#@#rbr_vinyl.png'
    if covPath ~= LastCoverShown then
        SKIN:Bang('!SetOption', 'MeterCoverArt', 'ImageName', covPath)
        LastCoverShown = covPath
    end

    -- Progress bar (256px * scale)
    SKIN:Bang('!SetOption', 'MeterTimePos', 'Text', fmtTime(pos))
    SKIN:Bang('!SetOption', 'MeterTimeDur', 'Text', dur > 0 and fmtTime(dur) or "--:--")
    local pct = 0
    if dur > 0 then
        pct = math.max(0, math.min(1, pos / dur))
    elseif status == "PLAYING" then
        pct = 1
    end
    local barH = math.max(2, math.floor(4 * s))
    local barR = math.max(1, math.floor(2 * s))
    local fillW = math.max(barH, math.floor(256 * s * pct))
    SKIN:Bang('!SetOption', 'MeterProgBar', 'Shape2',
        string.format('Rectangle 0,0,%d,%d,%d | Fill Color 225,6,0,255 | StrokeWidth 0', fillW, barH, barR))
end

function Initialize()
    math.randomseed(os.time())
    local varPath = SKIN:GetVariable('@') .. 'Variables.inc'
    QuoteMode = SKIN:GetVariable('QuoteMode', 'ALL')
    local sec = tonumber(SKIN:GetVariable('QuoteIntervalSec', '25')) or 25
    RotateTicks = math.max(6, math.floor((sec * 1000) / TickMs))

    -- Auto-center dead-middle on first launch without touching existing skins
    if tostring(SKIN:GetVariable('FirstRun', '0')) == '1' then
        local sw = tonumber(SKIN:GetVariable('SCREENAREAWIDTH', '1920')) or 1920
        local cx = math.max(20, math.floor((sw - 480) / 2))
        SKIN:Bang('!Move', tostring(cx), '124')
        SKIN:Bang('!WriteKeyValue', 'Variables', 'FirstRun', '0', varPath)
    end

    pickRandomQuote()
    renderMedia()
    local s = tonumber(SKIN:GetVariable('Scale', '1')) or 1
    SKIN:Bang('!SetOption', 'MeterScaleTxt', 'Text', string.format('%d%%', math.floor(s * 100 + 0.5)))
    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
end

function SetScale(delta)
    local s = tonumber(SKIN:GetVariable('Scale', '1')) or 1
    s = math.floor((s + (tonumber(delta) or 0)) * 100 + 0.5) / 100
    if s < 0.70 then s = 0.70 end
    if s > 1.40 then s = 1.40 end
    SKIN:Bang('!WriteKeyValue', 'Variables', 'Scale', string.format('%.2f', s), SKIN:GetVariable('@') .. 'Variables.inc')
    SKIN:Bang('!Refresh')
end

function Update()
    renderMedia()
    QuoteTicks = QuoteTicks + 1
    if QuoteTicks >= RotateTicks then
        pickRandomQuote()
    end
    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
    return 0
end

function NextQuote()
    pickRandomQuote()
    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
end

function CycleQuoteMode()
    if QuoteMode == "ALL" then QuoteMode = "MV33"
    elseif QuoteMode == "MV33" then QuoteMode = "FUNNY"
    else QuoteMode = "ALL"
    end
    SKIN:Bang('!WriteKeyValue', 'Variables', 'QuoteMode', QuoteMode, SKIN:GetVariable('@') .. 'Variables.inc')
    pickRandomQuote()
    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
end
