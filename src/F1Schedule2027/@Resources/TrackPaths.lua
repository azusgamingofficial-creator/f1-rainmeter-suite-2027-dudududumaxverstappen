-- TrackPaths.lua
-- Vector silhouettes for all 24 circuits of the 2027 FIA Formula 1 Calendar.
-- Coordinate space: 152 x 96 px (safe inner margin: X in [10,142], Y in [10,86]).
-- Rainmeter Path syntax: "startX,startY | LineTo x,y | CurveTo endX,endY,c1x,c1y,c2x,c2y | ClosePath 1"

local TrackPaths = {}

-- 1. Bahrain International Circuit (Sakhir)
TrackPaths["bahrain"] = {
    sfx = 54, sfy = 82,
    path = "24,82 | LineTo 114,82 | CurveTo 124,74,124,82,124,78 | LineTo 116,58 | LineTo 84,58 | CurveTo 78,48,76,58,74,50 | LineTo 114,42 | CurveTo 120,26,126,38,128,28 | LineTo 82,18 | CurveTo 62,28,72,18,66,22 | LineTo 68,48 | LineTo 42,60 | CurveTo 26,44,32,62,24,52 | LineTo 36,22 | CurveTo 18,18,28,12,18,14 | LineTo 14,72 | CurveTo 24,82,14,82,18,82 | ClosePath 1"
}

-- 2. Jeddah Corniche Circuit (Saudi Arabia)
TrackPaths["jeddah"] = {
    sfx = 104, sfy = 76,
    path = "116,84 | LineTo 96,70 | CurveTo 78,56,88,66,84,58 | LineTo 64,42 | CurveTo 48,32,58,36,52,32 | LineTo 26,16 | CurveTo 16,20,18,10,12,16 | LineTo 32,34 | LineTo 52,46 | CurveTo 68,58,58,52,64,54 | LineTo 88,74 | CurveTo 104,84,94,82,98,86 | LineTo 126,86 | CurveTo 128,74,134,86,134,78 | LineTo 116,84 | ClosePath 1"
}

-- 3. Albert Park Circuit (Melbourne)
TrackPaths["albert_park"] = {
    sfx = 62, sfy = 82,
    path = "36,82 | LineTo 96,82 | CurveTo 112,72,106,82,112,78 | LineTo 124,48 | CurveTo 116,24,128,34,126,24 | LineTo 90,14 | CurveTo 64,20,76,14,70,18 | LineTo 44,30 | LineTo 26,28 | CurveTo 14,44,16,30,12,38 | LineTo 22,72 | CurveTo 36,82,24,80,30,82 | ClosePath 1"
}

-- 4. Suzuka International Racing Course (Figure-8)
TrackPaths["suzuka"] = {
    sfx = 104, sfy = 78,
    path = "122,82 | LineTo 88,68 | LineTo 96,48 | CurveTo 134,36,106,46,126,44 | CurveTo 114,16,142,26,130,14 | LineTo 88,28 | LineTo 76,22 | CurveTo 54,48,66,22,60,36 | LineTo 40,68 | CurveTo 16,66,28,80,12,78 | CurveTo 36,48,18,52,26,46 | LineTo 68,54 | LineTo 104,64 | CurveTo 122,82,126,68,132,78 | ClosePath 1"
}

-- 5. Shanghai International Circuit (China)
TrackPaths["shanghai"] = {
    sfx = 72, sfy = 82,
    path = "42,82 | LineTo 108,82 | CurveTo 124,62,130,80,132,68 | CurveTo 102,48,118,46,106,52 | LineTo 94,64 | LineTo 80,54 | LineTo 98,32 | CurveTo 88,14,102,20,96,14 | LineTo 52,18 | LineTo 20,56 | CurveTo 18,74,12,66,14,74 | LineTo 34,64 | LineTo 42,82 | ClosePath 1"
}

-- 6. Miami International Autodrome (USA)
TrackPaths["miami"] = {
    sfx = 64, sfy = 78,
    path = "30,78 | LineTo 114,78 | LineTo 134,62 | LineTo 126,34 | CurveTo 106,20,122,22,114,20 | LineTo 34,20 | CurveTo 16,32,20,20,16,26 | LineTo 16,58 | LineTo 34,54 | LineTo 42,66 | LineTo 22,68 | LineTo 30,78 | ClosePath 1"
}

-- 7. Circuit Gilles Villeneuve (Montreal)
TrackPaths["villeneuve"] = {
    sfx = 86, sfy = 66,
    path = "128,74 | LineTo 92,68 | LineTo 58,52 | LineTo 24,38 | CurveTo 14,22,12,34,12,24 | LineTo 34,18 | LineTo 54,32 | LineTo 86,44 | LineTo 118,54 | LineTo 134,60 | CurveTo 136,74,142,64,138,74 | LineTo 128,74 | ClosePath 1"
}

-- 8. Circuit de Monaco (Monte Carlo)
TrackPaths["monaco"] = {
    sfx = 32, sfy = 70,
    path = "20,82 | LineTo 40,56 | LineTo 68,26 | CurveTo 96,16,80,14,92,14 | LineTo 126,24 | CurveTo 136,36,138,26,138,34 | LineTo 112,38 | LineTo 118,50 | LineTo 88,52 | LineTo 62,60 | LineTo 56,74 | LineTo 38,76 | LineTo 32,86 | LineTo 20,82 | ClosePath 1"
}

-- 9. Algarve International Circuit (Portimao)
TrackPaths["portimao"] = {
    sfx = 72, sfy = 82,
    path = "24,82 | LineTo 114,82 | CurveTo 132,64,130,80,136,70 | LineTo 116,42 | LineTo 126,22 | CurveTo 106,14,122,12,112,14 | LineTo 86,32 | LineTo 66,26 | LineTo 50,52 | LineTo 32,46 | LineTo 18,64 | CurveTo 24,82,14,76,18,82 | ClosePath 1"
}

-- 10. Silverstone Circuit (Great Britain)
TrackPaths["silverstone"] = {
    sfx = 54, sfy = 78,
    path = "32,80 | LineTo 76,82 | LineTo 94,66 | LineTo 126,64 | CurveTo 136,42,138,58,138,48 | LineTo 108,16 | CurveTo 84,18,96,12,88,16 | LineTo 68,36 | LineTo 46,32 | LineTo 32,48 | LineTo 18,46 | LineTo 16,66 | LineTo 32,80 | ClosePath 1"
}

-- 11. Red Bull Ring (Spielberg)
TrackPaths["red_bull_ring"] = {
    sfx = 76, sfy = 82,
    path = "34,82 | LineTo 118,78 | LineTo 134,54 | LineTo 102,44 | LineTo 92,16 | LineTo 24,22 | CurveTo 16,38,14,24,14,32 | LineTo 48,48 | LineTo 28,66 | LineTo 34,82 | ClosePath 1"
}

-- 12. Circuit de Spa-Francorchamps (Belgium)
TrackPaths["spa"] = {
    sfx = 28, sfy = 70,
    path = "18,82 | LineTo 38,58 | CurveTo 54,28,44,44,48,32 | LineTo 96,14 | LineTo 132,28 | CurveTo 134,54,142,40,138,50 | LineTo 104,58 | LineTo 88,44 | LineTo 68,58 | LineTo 48,74 | LineTo 26,84 | LineTo 18,82 | ClosePath 1"
}

-- 13. Hungaroring (Budapest)
TrackPaths["hungaroring"] = {
    sfx = 64, sfy = 82,
    path = "24,82 | LineTo 112,82 | CurveTo 130,66,128,82,134,74 | LineTo 112,48 | LineTo 124,26 | LineTo 92,16 | LineTo 68,32 | LineTo 44,24 | LineTo 22,40 | LineTo 34,58 | LineTo 16,68 | CurveTo 24,82,14,78,18,82 | ClosePath 1"
}

-- 14. Autodromo Nazionale Monza (Italy)
TrackPaths["monza"] = {
    sfx = 64, sfy = 82,
    path = "26,82 | LineTo 110,82 | LineTo 114,74 | LineTo 124,72 | CurveTo 134,30,136,56,138,40 | LineTo 106,14 | LineTo 86,20 | LineTo 80,30 | LineTo 42,36 | LineTo 22,52 | CurveTo 26,82,14,68,16,82 | ClosePath 1"
}

-- 15. Madring (Madrid, Spain)
TrackPaths["madring"] = {
    sfx = 64, sfy = 82,
    path = "24,82 | LineTo 104,82 | CurveTo 134,56,128,82,138,70 | CurveTo 118,22,136,36,128,24 | LineTo 84,18 | LineTo 64,34 | LineTo 40,22 | LineTo 18,38 | LineTo 30,58 | LineTo 18,68 | CurveTo 24,82,14,76,18,82 | ClosePath 1"
}

-- 16. Baku City Circuit (Azerbaijan)
TrackPaths["baku"] = {
    sfx = 84, sfy = 82,
    path = "24,82 | LineTo 124,82 | LineTo 128,62 | LineTo 106,62 | LineTo 106,40 | LineTo 126,40 | LineTo 126,20 | LineTo 52,18 | LineTo 28,26 | LineTo 16,44 | LineTo 30,62 | LineTo 24,82 | ClosePath 1"
}

-- 17. Istanbul Park (Turkey)
TrackPaths["istanbul"] = {
    sfx = 72, sfy = 80,
    path = "30,82 | LineTo 114,82 | LineTo 128,62 | LineTo 100,48 | LineTo 118,22 | CurveTo 54,16,96,12,72,12 | CurveTo 18,46,32,20,18,34 | LineTo 42,60 | LineTo 24,72 | LineTo 30,82 | ClosePath 1"
}

-- 18. Marina Bay Street Circuit (Singapore)
TrackPaths["marina_bay"] = {
    sfx = 62, sfy = 78,
    path = "26,80 | LineTo 98,78 | LineTo 116,66 | LineTo 130,68 | LineTo 132,38 | LineTo 102,24 | LineTo 76,20 | LineTo 56,34 | LineTo 32,26 | LineTo 18,48 | LineTo 34,62 | LineTo 26,80 | ClosePath 1"
}

-- 19. Circuit of the Americas (Austin)
TrackPaths["americas"] = {
    sfx = 54, sfy = 80,
    path = "22,82 | LineTo 88,82 | LineTo 132,48 | LineTo 128,22 | LineTo 106,36 | LineTo 96,24 | LineTo 84,36 | LineTo 74,24 | LineTo 62,38 | LineTo 50,26 | LineTo 36,42 | LineTo 20,24 | LineTo 14,70 | LineTo 22,82 | ClosePath 1"
}

-- 20. Autodromo Hermanos Rodriguez (Mexico City)
TrackPaths["rodriguez"] = {
    sfx = 64, sfy = 82,
    path = "22,82 | LineTo 114,82 | LineTo 126,64 | LineTo 102,52 | LineTo 108,32 | LineTo 84,18 | LineTo 42,24 | LineTo 20,44 | LineTo 34,58 | LineTo 16,68 | LineTo 22,82 | ClosePath 1"
}

-- 21. Interlagos Circuit (Sao Paulo)
TrackPaths["interlagos"] = {
    sfx = 64, sfy = 78,
    path = "28,82 | LineTo 106,72 | CurveTo 132,48,126,68,134,58 | LineTo 112,22 | CurveTo 64,16,90,14,76,14 | LineTo 34,32 | LineTo 56,50 | LineTo 82,42 | LineTo 74,60 | LineTo 42,60 | LineTo 22,72 | LineTo 28,82 | ClosePath 1"
}

-- 22. Las Vegas Strip Circuit (USA)
TrackPaths["vegas"] = {
    sfx = 92, sfy = 76,
    path = "116,80 | LineTo 68,78 | LineTo 48,60 | LineTo 20,58 | LineTo 20,24 | LineTo 104,18 | CurveTo 132,32,126,18,134,24 | LineTo 124,54 | LineTo 106,56 | LineTo 116,80 | ClosePath 1"
}

-- 23. Lusail International Circuit (Qatar)
TrackPaths["losail"] = {
    sfx = 62, sfy = 82,
    path = "24,82 | LineTo 114,82 | CurveTo 130,66,128,82,134,74 | LineTo 112,48 | LineTo 122,22 | CurveTo 78,16,108,14,90,14 | LineTo 44,24 | LineTo 20,44 | LineTo 38,60 | LineTo 18,70 | LineTo 24,82 | ClosePath 1"
}

-- 24. Yas Marina Circuit (Abu Dhabi)
TrackPaths["yas_marina"] = {
    sfx = 54, sfy = 80,
    path = "22,82 | LineTo 96,80 | LineTo 128,58 | LineTo 122,24 | LineTo 94,16 | LineTo 68,36 | LineTo 42,18 | LineTo 20,30 | LineTo 30,52 | LineTo 16,66 | LineTo 22,82 | ClosePath 1"
}

return TrackPaths
