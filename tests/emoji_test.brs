' Run with: npx brs tests/emoji_test.brs components/Emoji.brs components/Util.brs
' Notation in test strings: {1F525} is replaced by the code point 0x1F525.

function X(s as string) as string
    out = ""
    i = 1
    n = Len(s)
    while i <= n
        c = Mid(s, i, 1)
        if c = "{"
            j = Instr(i, s, "}")
            hex = UCase(Mid(s, i + 1, j - i - 1))
            v = 0
            for k = 1 to Len(hex)
                d = Asc(Mid(hex, k, 1))
                if d >= 65 then v = v * 16 + d - 55 else v = v * 16 + d - 48
            end for
            ' The brs CLI's Chr() truncates code points above 0xFFFF; fall back
            ' to a UTF-16 surrogate pair there. On a Roku, Chr(v) round-trips.
            ch = Chr(v)
            if v > 65535 and Asc(ch) <> v
                u = v - 65536
                ch = Chr(55296 + Int(u / 1024)) + Chr(56320 + (u mod 1024))
            end if
            out = out + ch
            i = j + 1
        else
            out = out + c
            i = i + 1
        end if
    end while
    return out
end function

function Sig(text as string) as string
    parts = []
    for each t in Emoji_Tokens(text)
        if t.kind = "emoji"
            parts.Push("E:" + t.file)
        else if t.kind = "nl"
            parts.Push("NL")
        else
            parts.Push("T:" + t.s)
        end if
    end for
    return parts.Join("|")
end function

function Files(text as string) as string
    parts = []
    for each t in Emoji_Tokens(text)
        if t.kind = "emoji" then parts.Push(t.file)
    end for
    return parts.Join(",")
end function

sub Check(name as string, actual as string, expected as string)
    if actual = expected
        print "PASS " + name
        m.pass = m.pass + 1
    else
        print "FAIL " + name + " expected [" + expected + "] got [" + actual + "]"
        m.fail = m.fail + 1
    end if
end sub

sub Main()
    m.pass = 0
    m.fail = 0
    Check("empty", Sig(""), "")
    Check("ascii", Sig("Hello World 4K"), "T:Hello World 4K")
    Check("start", Sig(X("{26A1}Ready")), "E:26a1|T:Ready")
    Check("end", Sig(X("Ready {1F525}")), "T:Ready |E:1f525")
    Check("fe0f stripped", Sig(X("{23F1}{FE0F} 2h")), "E:23f1|T: 2h")
    Check("info", Sig(X("{2139}{FE0F} Some message")), "E:2139|T: Some message")
    Check("heart", Sig(X("I {2764}{FE0F} it")), "T:I |E:2764|T: it")
    Check("flag", Sig(X("{1F1EC}{1F1E7}")), "E:1f1ec-1f1e7")
    Check("flag pair", Sig(X("{1F1EC}{1F1E7} / {1F1EE}{1F1F9}")), "E:1f1ec-1f1e7|T: / |E:1f1ee-1f1f9")
    Check("lone regional", Sig(X("A{1F1EC}B")), "T:AB")
    Check("zwj family", Sig(X("{1F468}{200D}{1F469}{200D}{1F467}")), "E:1f468-200d-1f469-200d-1f467")
    Check("keycap", Sig(X("{31}{FE0F}{20E3}")), "E:31-20e3")
    Check("digit not keycap", Sig("1 2"), "T:1 2")
    Check("skin tone", Sig(X("{1F44D}{1F3FD}")), "E:1f44d-1f3fd")
    Check("stray fe0f", Sig(X("a{FE0F}b")), "T:ab")
    Check("stray skin", Sig(X("a{1F3FD}b")), "T:ab")
    Check("copyright bare", Sig(X("a{A9}b")), "T:a" + Chr(169) + "b")
    Check("copyright emoji", Sig(X("a{A9}{FE0F}b")), "T:a|E:a9|T:b")
    Check("newline", Sig("a" + Chr(10) + "b"), "T:a|NL|T:b")
    Check("crlf", Sig("a" + Chr(13) + Chr(10) + "b"), "T:a|NL|T:b")
    Check("foreign dropped", Sig("ab" + Chr(20013) + "cd"), "T:abcd")
    Check("name", Sig(X("{26A1}{1F525}4K UHD")), "E:26a1|E:1f525|T:4K UHD")

    Check("check mark dropped", Sig(X("{2713}")), "")
    Check("star dropped", Sig(X("{2605}{2606}")), "")
    Check("arrow dropped", Sig(X("a {2192} b")), "T:a  b")
    Check("bullet dropped", Sig(X("{25CF}{25A0}{25C6}{25BA}{266A}{2116}{279C}")), "")
    Check("check in text", Sig(X("a {2713} b")), "T:a  b")
    Check("bolt no fe0f", Sig(X("{26A1}")), "E:26a1")
    Check("sparkles no fe0f", Sig(X("{2728}")), "E:2728")
    Check("cross no fe0f", Sig(X("{274C}")), "E:274c")
    Check("hourglass no fe0f", Sig(X("{23F3}")), "E:23f3")
    Check("smiley bare dropped", Sig(X("a{263A}b")), "T:ab")
    Check("smiley fe0f", Sig(X("a{263A}{FE0F}b")), "T:a|E:263a|T:b")
    Check("1F170 bare dropped", Sig(X("a{1F170}b")), "T:ab")
    Check("1F170 fe0f", Sig(X("{1F170}{FE0F}")), "E:1f170")
    Check("england flag", Sig(X("{1F3F4}{E0067}{E0062}{E0065}{E006E}{E0067}{E007F}")), "E:1f3f4-e0067-e0062-e0065-e006e-e0067-e007f")
    Check("displayable dropped", Emoji_Displayable(X("{2713} {2605}")).ToStr(), "false")
    Check("displayable emoji", Emoji_Displayable(X("{26A1}")).ToStr(), "true")
    Check("displayable text", Emoji_Displayable("abc").ToStr(), "true")

    Check("speaking no fe0f", Sig(X("{1F5E3}")), "E:1f5e3")
    Check("tag price no fe0f", Sig(X("{1F3F7}")), "E:1f3f7")
    Check("victory skin", Sig(X("{270C}{1F3FB}")), "E:270c-1f3fb")
    Check("point up skin", Sig(X("{261D}{1F3FD}")), "E:261d-1f3fd")
    Check("stopwatch bare dropped", Sig(X("a{23F1}b")), "T:ab")
    Check("info bare dropped", Sig(X("a{2139}b")), "T:ab")
    Check("tm bare dropped", Sig(X("a{2122}b")), "T:ab")
    Check("1F170 still dropped", Sig(X("a{1F170}b")), "T:ab")
    Check("alnum displayable", Emoji_Displayable("x").ToStr(), "true")

    nl = Chr(10)
    desc = X("{1F3AC} Dune Part Two (2024) {1F39A}{FE0F} Best") + nl
    desc = desc + X("{1F3A5} BluRay {1F4FA} HDR10 | DV {1F39E}{FE0F} HEVC {23F1}{FE0F} 2h 46m") + nl
    desc = desc + X("{1F3A7} Atmos {1F50A} 7.1 {1F5E3}{FE0F} {1F1EC}{1F1E7} / {1F1EE}{1F1F9} {1F4DD} {1F1EC}{1F1E7}") + nl
    desc = desc + X("{1F4E6} 62.3 GB {1F4CA} 50 Mbps {1F331} 120") + nl
    desc = desc + X("{1F3F7}{FE0F} FraMeSToR {1F4E1} Torrentio") + nl
    desc = desc + X("{26A1}Ready (RD) {1F50D}AIOStreams") + nl
    desc = desc + X("{2139}{FE0F} Some message")
    Check("desc files", Files(desc), "1f3ac,1f39a,1f3a5,1f4fa,1f39e,23f1,1f3a7,1f50a,1f5e3,1f1ec-1f1e7,1f1ee-1f1f9,1f4dd,1f1ec-1f1e7,1f4e6,1f4ca,1f331,1f3f7,1f4e1,26a1,1f50d,2139")
    nls = 0
    for each t in Emoji_Tokens(desc)
        if t.kind = "nl" then nls = nls + 1
    end for
    Check("desc newlines", nls.ToStr(), "6")
    Check("uri flame", Emoji_Uri("1f525"), "https://cdn.jsdelivr.net/gh/jdecked/twemoji@15.1.0/assets/72x72/1f525.png")
    Check("uri flag", Emoji_Uri("1f1ec-1f1e7"), "https://cdn.jsdelivr.net/gh/jdecked/twemoji@15.1.0/assets/72x72/1f1ec-1f1e7.png")

    print "passed: " + m.pass.ToStr() + " failed: " + m.fail.ToStr()
end sub
