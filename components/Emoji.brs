function Emoji_Uri(file as string) as string
    return "https://cdn.jsdelivr.net/gh/jdecked/twemoji@15.1.0/assets/72x72/" + file + ".png"
end function

function Emoji_Cps(text as string) as object
    cps = []
    n = Len(text)
    i = 1
    while i <= n
        cp = Asc(Mid(text, i, 1))
        if cp >= 55296 and cp <= 56319 and i < n
            low = Asc(Mid(text, i + 1, 1))
            if low >= 56320 and low <= 57343
                cp = 65536 + (cp - 55296) * 1024 + (low - 56320)
                i = i + 1
            end if
        end if
        cps.Push(cp)
        i = i + 1
    end while
    return cps
end function

function Emoji_IsSkin(cp as integer) as boolean
    return cp >= 127995 and cp <= 127999
end function

function Emoji_IsRegional(cp as integer) as boolean
    return cp >= 127462 and cp <= 127487
end function

function Emoji_SetAll() as object
    return [
        169, 169, 174, 174, 8252, 8252, 8265, 8265, 8482, 8482, 8505, 8505,
        8596, 8601, 8617, 8618, 8986, 8987, 9000, 9000, 9167, 9167, 9193, 9203,
        9208, 9210, 9410, 9410, 9642, 9643, 9654, 9654, 9664, 9664, 9723, 9726,
        9728, 9732, 9742, 9742, 9745, 9745, 9748, 9749, 9752, 9752, 9757, 9757,
        9760, 9760, 9762, 9763, 9766, 9766, 9770, 9770, 9774, 9775, 9784, 9786,
        9792, 9792, 9794, 9794, 9800, 9811, 9823, 9824, 9827, 9827, 9829, 9830,
        9832, 9832, 9851, 9851, 9854, 9855, 9874, 9879, 9881, 9881, 9883, 9884,
        9888, 9889, 9895, 9895, 9898, 9899, 9904, 9905, 9917, 9918, 9924, 9925,
        9928, 9928, 9934, 9935, 9937, 9937, 9939, 9940, 9961, 9962, 9968, 9973,
        9975, 9978, 9981, 9981, 9986, 9986, 9989, 9989, 9992, 9997, 9999, 9999,
        10002, 10002, 10004, 10004, 10006, 10006, 10013, 10013, 10017, 10017, 10024, 10024,
        10035, 10036, 10052, 10052, 10055, 10055, 10060, 10060, 10062, 10062, 10067, 10069,
        10071, 10071, 10083, 10084, 10133, 10135, 10145, 10145, 10160, 10160, 10175, 10175,
        10548, 10549, 11013, 11015, 11035, 11036, 11088, 11088, 11093, 11093, 12336, 12336,
        12349, 12349, 12951, 12951, 12953, 12953, 126980, 126980, 127183, 127183, 127344, 127345,
        127358, 127359, 127374, 127374, 127377, 127386, 127489, 127490, 127514, 127514, 127535, 127535,
        127538, 127546, 127568, 127569, 127744, 127777, 127780, 127891, 127894, 127895, 127897, 127899,
        127902, 127984, 127987, 127989, 127991, 127994, 128000, 128253, 128255, 128317, 128329, 128334,
        128336, 128359, 128367, 128368, 128371, 128378, 128391, 128391, 128394, 128397, 128400, 128400,
        128405, 128406, 128420, 128421, 128424, 128424, 128433, 128434, 128444, 128444, 128450, 128452,
        128465, 128467, 128476, 128478, 128481, 128481, 128483, 128483, 128488, 128488, 128495, 128495,
        128499, 128499, 128506, 128591, 128640, 128709, 128715, 128722, 128725, 128727, 128732, 128741,
        128745, 128745, 128747, 128748, 128752, 128752, 128755, 128764, 128992, 129003, 129008, 129008,
        129292, 129338, 129340, 129349, 129351, 129535, 129648, 129660, 129664, 129672, 129680, 129725,
        129727, 129733, 129742, 129755, 129760, 129768, 129776, 129784
    ]
end function

function Emoji_SetPres() as object
    return [
        8986, 8987, 9193, 9196, 9200, 9200, 9203, 9203, 9725, 9726, 9748, 9749,
        9800, 9811, 9855, 9855, 9875, 9875, 9889, 9889, 9898, 9899, 9917, 9918,
        9924, 9925, 9934, 9934, 9940, 9940, 9962, 9962, 9970, 9971, 9973, 9973,
        9978, 9978, 9981, 9981, 9989, 9989, 9994, 9995, 10024, 10024, 10060, 10060,
        10062, 10062, 10067, 10069, 10071, 10071, 10133, 10135, 10160, 10160, 10175, 10175,
        11035, 11036, 11088, 11088, 11093, 11093, 126980, 126980, 127183, 127183, 127374, 127374,
        127377, 127386, 127489, 127489, 127514, 127514, 127535, 127535, 127538, 127542, 127544, 127546,
        127568, 127569, 127744, 127776, 127789, 127797, 127799, 127868, 127870, 127891, 127904, 127946,
        127951, 127955, 127968, 127984, 127988, 127988, 127992, 127994, 128000, 128062, 128064, 128064,
        128066, 128252, 128255, 128317, 128331, 128334, 128336, 128359, 128378, 128378, 128405, 128406,
        128420, 128420, 128507, 128591, 128640, 128709, 128716, 128716, 128720, 128722, 128725, 128727,
        128732, 128735, 128747, 128748, 128756, 128764, 128992, 129003, 129008, 129008, 129292, 129338,
        129340, 129349, 129351, 129535, 129648, 129660, 129664, 129672, 129680, 129725, 129727, 129733,
        129742, 129755, 129760, 129768, 129776, 129784
    ]
end function

function Emoji_SetMod() as object
    return [
        9757, 9757, 9977, 9977, 9994, 9997, 127877, 127877, 127938, 127940, 127943, 127943,
        127946, 127948, 128066, 128067, 128070, 128080, 128102, 128105, 128107, 128110, 128112, 128120,
        128124, 128124, 128129, 128131, 128133, 128135, 128143, 128143, 128145, 128145, 128170, 128170,
        128372, 128373, 128378, 128378, 128400, 128400, 128405, 128406, 128581, 128583, 128587, 128591,
        128675, 128675, 128692, 128694, 128704, 128704, 128716, 128716, 129292, 129292, 129295, 129295,
        129304, 129311, 129318, 129318, 129328, 129337, 129341, 129342, 129399, 129399, 129461, 129462,
        129464, 129465, 129467, 129467, 129485, 129487, 129489, 129501, 129731, 129733, 129776, 129784
    ]
end function

function Emoji_InSet(tbl as object, cp as integer) as boolean
    lo = 0
    hi = Int(tbl.Count() / 2) - 1
    while lo <= hi
        md = Int((lo + hi) / 2)
        if cp < tbl[md * 2]
            hi = md - 1
        else if cp > tbl[md * 2 + 1]
            lo = md + 1
        else
            return true
        end if
    end while
    return false
end function

' Any code point with the Unicode Emoji property (digits, #, *, regional indicators and skin tones excluded)
function Emoji_IsAny(cps as object, i as integer) as boolean
    if i >= cps.Count() then return false
    if m.emoAll = invalid then m.emoAll = Emoji_SetAll()
    return Emoji_InSet(m.emoAll, cps[i])
end function

' True when the code point at index i starts an emoji: Emoji_Presentation, or Emoji followed by U+FE0F
function Emoji_IsBase(cps as object, i as integer) as boolean
    if i >= cps.Count() then return false
    cp = cps[i]
    if cp < 169 then return false
    if m.emoPres = invalid then m.emoPres = Emoji_SetPres()
    if Emoji_InSet(m.emoPres, cp) then return true
    if i + 1 < cps.Count()
        nxt = cps[i + 1]
        if nxt = 65039 then return Emoji_IsAny(cps, i)
        if Emoji_IsSkin(nxt)
            if m.emoMod = invalid then m.emoMod = Emoji_SetMod()
            if Emoji_InSet(m.emoMod, cp) then return true
        end if
    end if
    ' Pictographs in the supplementary plane (except the enclosed letters 1F170-1F17F) need no FE0F
    if cp >= 126976 and not (cp >= 127344 and cp <= 127359) then return Emoji_IsAny(cps, i)
    return false
end function

' Returns the exclusive end index of the emoji sequence starting at i, or i when there is none
function Emoji_End(cps as object, i as integer) as integer
    n = cps.Count()
    cp = cps[i]
    if Emoji_IsRegional(cp)
        if i + 1 < n and Emoji_IsRegional(cps[i + 1]) then return i + 2
        return i
    end if
    if cp = 35 or cp = 42 or (cp >= 48 and cp <= 57)
        j = i + 1
        if j < n and cps[j] = 65039 then j = j + 1
        if j < n and cps[j] = 8419 then return j + 1
        return i
    end if
    if not Emoji_IsBase(cps, i) then return i
    j = i + 1
    while true
        if j < n and cps[j] = 65039 then j = j + 1
        if j < n and Emoji_IsSkin(cps[j]) then j = j + 1
        if j < n and cps[j] >= 917536 and cps[j] <= 917630
            while j < n and cps[j] >= 917536 and cps[j] <= 917630
                j = j + 1
            end while
            if j < n and cps[j] = 917631 then j = j + 1
        end if
        if j + 1 < n and cps[j] = 8205 and Emoji_IsAny(cps, j + 1)
            j = j + 2
        else
            exit while
        end if
    end while
    return j
end function

function Emoji_File(cps as object, i as integer, j as integer) as string
    zwj = false
    for k = i to j - 1
        if cps[k] = 8205 then zwj = true
    end for
    parts = []
    for k = i to j - 1
        if zwj or cps[k] <> 65039 then parts.Push(LCase(StrI(cps[k], 16)))
    end for
    return parts.Join("-")
end function

function Emoji_Tokens(text as string) as object
    tokens = []
    cps = Emoji_Cps(text)
    n = cps.Count()
    buf = ""
    i = 0
    while i < n
        cp = cps[i]
        if cp = 10 or cp = 13
            if buf <> ""
                tokens.Push({ kind: "text", s: buf, file: "" })
                buf = ""
            end if
            tokens.Push({ kind: "nl", s: Chr(10), file: "" })
            if cp = 13 and i + 1 < n and cps[i + 1] = 10 then i = i + 1
            i = i + 1
        else
            j = Emoji_End(cps, i)
            if j > i
                if buf <> ""
                    tokens.Push({ kind: "text", s: buf, file: "" })
                    buf = ""
                end if
                glyph = ""
                for k = i to j - 1
                    glyph = glyph + Chr(cps[k])
                end for
                tokens.Push({ kind: "emoji", s: glyph, file: Emoji_File(cps, i, j) })
                i = j
            else
                if cp <> 65039 and cp <> 8205 and cp <> 8419 and not Emoji_IsSkin(cp) and cp > 0 and Emoji_GlyphOk(cp) then buf = buf + Chr(cp)
                i = i + 1
            end if
        end if
    end while
    if buf <> "" then tokens.Push({ kind: "text", s: buf, file: "" })
    return tokens
end function

' True when the text has at least one emoji or non-blank visible character
function Emoji_Displayable(text as string) as boolean
    if text = "" then return false
    if m.emoAlnum = invalid then m.emoAlnum = CreateObject("roRegex", "[0-9A-Za-z]", "")
    if m.emoAlnum.IsMatch(text) then return true
    for each t in Emoji_Tokens(text)
        if t.kind = "emoji" then return true
        if t.kind = "text" and t.s.Trim() <> "" then return true
    end for
    return false
end function

' Same keep/drop rule for plain characters as Str_Glyphs
function Emoji_GlyphOk(cp as integer) as boolean
    if Str_IsForeign(cp) then return false
    if cp < 8192 then return true
    return cp = 8211 or cp = 8212 or cp = 8216 or cp = 8217 or cp = 8220 or cp = 8221 or cp = 8226 or cp = 8230
end function
