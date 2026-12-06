sub init()
    m.meas = m.top.createChild("Label")
    m.meas.opacity = 0
    m.labels = []
    m.posters = []
    m.labUsed = 0
    m.posUsed = 0
    m.wcache = {}
    m.wcache.SetModeCaseSensitive()
    m.uris = {}
    m.spaceW = -1.0
    m.sig = ""
    m.fontSig = ""
    m.pSig = ""
    m.pl = []
    m.line = 0
    m.x = 0.0
    m.trunc = false
    m.width = 400.0
    m.maxLines = 3
    m.es = 24
    m.ellipsis = Chr(8230)
    m.ready = true
end sub

sub onColorChange()
    if m.ready <> true then return
    for each lab in m.labels
        lab.color = m.top.color
    end for
end sub

sub onLayoutChange()
    if m.ready <> true then return
    relayout()
end sub

sub applyFont(lab as object, fs as integer, bold as boolean)
    if bold
        lab.font = "font:SmallBoldSystemFont"
    else
        lab.font = "font:SmallestSystemFont"
    end if
    lab.font.size = fs
end sub

function measureText(s as string) as float
    m.meas.text = s
    return m.meas.boundingRect().width
end function

function wordW(s as string) as float
    if m.wcache.DoesExist(s) then return m.wcache[s]
    w = measureText(s)
    if m.wcache.Count() > 2000
        m.wcache = {}
        m.wcache.SetModeCaseSensitive()
    end if
    m.wcache[s] = w
    return w
end function

sub relayout()
    tp = m.top
    txt = tp.text
    fs = tp.fontSize
    if fs <= 0 then fs = 24
    es = tp.emojiSize
    if es <= 0 then es = fs
    lh = tp.lineHeight
    if lh <= 0 then lh = 30
    bold = tp.bold
    boldKey = "0"
    if bold then boldKey = "1"
    m.width = tp.width
    m.maxLines = tp.maxLines
    if m.maxLines < 1 then m.maxLines = 1
    sig = [txt, m.width.ToStr(), m.maxLines.ToStr(), lh.ToStr(), fs.ToStr(), boldKey, es.ToStr()].Join("|")
    if sig = m.sig then return
    m.sig = sig

    fontSig = fs.ToStr() + boldKey
    if fontSig <> m.fontSig
        m.fontSig = fontSig
        applyFont(m.meas, fs, bold)
        for each lab in m.labels
            applyFont(lab, fs, bold)
        end for
        m.wcache = {}
        m.wcache.SetModeCaseSensitive()
        m.spaceW = -1.0
    end if
    if m.spaceW < 0 then m.spaceW = measureText("a a") - measureText("aa")
    if m.spaceW < 2 then m.spaceW = 2
    if es.ToStr() <> m.pSig
        m.pSig = es.ToStr()
        for each p in m.posters
            setupPoster(p, es)
        end for
    end if
    m.es = es

    m.pl = []
    m.line = 0
    m.x = 0.0
    m.trunc = false
    if txt <> ""
        tokens = Emoji_Tokens(txt)
        pending = false
        for each tok in tokens
            if m.trunc then exit for
            if tok.kind = "nl"
                if lineHasItems() then newLine()
                pending = false
            else if tok.kind = "emoji"
                placeEmoji(tok.file, pending)
                pending = false
            else
                parts = tok.s.Replace(chr(9), " ").Split(" ")
                for k = 0 to parts.Count() - 1
                    if m.trunc then exit for
                    if k > 0 then pending = true
                    if parts[k] <> ""
                        placeWord(parts[k], pending)
                        pending = false
                    end if
                end for
            end if
        end for
        if m.trunc then addEllipsis()
    end if
    render(lh, es)
end sub

function lineHasItems() as boolean
    cnt = m.pl.Count()
    if cnt = 0 then return false
    return m.pl[cnt - 1].line = m.line
end function

sub newLine()
    if m.line + 1 >= m.maxLines
        m.trunc = true
        return
    end if
    m.line = m.line + 1
    m.x = 0.0
end sub

sub placeWord(word as string, sp as boolean)
    guard = 0
    while word <> "" and not m.trunc and guard < 400
        guard = guard + 1
        ww = wordW(word)
        gap = 0.0
        if sp and m.x > 0 then gap = m.spaceW
        if m.x + gap + ww <= m.width + 0.5
            appendWord(word, ww, gap)
            word = ""
        else if m.x > 0
            newLine()
            sp = false
        else
            lo = 1
            hi = Len(word)
            while lo < hi
                md = Int((lo + hi + 1) / 2)
                if measureText(Left(word, md)) <= m.width
                    lo = md
                else
                    hi = md - 1
                end if
            end while
            n = lo
            piece = Left(word, n)
            appendWord(piece, measureText(piece), 0.0)
            word = Mid(word, n + 1)
            if word <> "" then newLine()
            sp = false
        end if
    end while
end sub

sub appendWord(word as string, ww as float, gap as float)
    cnt = m.pl.Count()
    if cnt > 0
        last = m.pl[cnt - 1]
        if last.k = "t" and last.line = m.line
            if gap > 0
                last.text = last.text + " " + word
            else
                last.text = last.text + word
            end if
            last.w = last.w + gap + ww
            m.x = last.x + last.w
            return
        end if
    end if
    m.pl.Push({ k: "t", text: word, file: "", x: m.x + gap, w: ww, line: m.line })
    m.x = m.x + gap + ww
end sub

sub placeEmoji(file as string, sp as boolean)
    es = m.es
    gap = 0.0
    if sp and m.x > 0 then gap = m.spaceW
    if m.x > 0 and m.x + gap + es > m.width + 0.5
        newLine()
        if m.trunc then return
        gap = 0.0
    end if
    m.pl.Push({ k: "e", text: "", file: file, x: m.x + gap, w: es + 4, line: m.line })
    m.x = m.x + gap + es + 4
end sub

sub addEllipsis()
    ew = measureText(m.ellipsis)
    guard = 0
    while guard < 300
        guard = guard + 1
        if m.x + ew <= m.width + 0.5 then exit while
        cnt = m.pl.Count()
        if cnt = 0 then exit while
        last = m.pl[cnt - 1]
        if last.line <> m.line then exit while
        if last.k = "t" and Len(last.text) > 1
            t = Left(last.text, Len(last.text) - 1)
            while Len(t) > 1 and Right(t, 1) = " "
                t = Left(t, Len(t) - 1)
            end while
            last.text = t
            last.w = measureText(t)
            m.x = last.x + last.w
        else
            m.pl.Pop()
            m.x = last.x
        end if
    end while
    cnt = m.pl.Count()
    if cnt > 0 and m.pl[cnt - 1].line = m.line and m.pl[cnt - 1].k = "t"
        last = m.pl[cnt - 1]
        last.text = last.text + m.ellipsis
        last.w = last.w + ew
    else
        m.pl.Push({ k: "t", text: m.ellipsis, file: "", x: m.x, w: ew, line: m.line })
    end if
end sub

sub setupPoster(p as object, es as integer)
    p.width = es
    p.height = es
    p.loadWidth = es
    p.loadHeight = es
    p.loadDisplayMode = "scaleToFit"
end sub

function posterUri(file as string) as string
    if not m.uris.DoesExist(file) then m.uris[file] = Emoji_Uri(file)
    return m.uris[file]
end function

sub render(lh as float, es as integer)
    li = 0
    pj = 0
    color = m.top.color
    bold = m.top.bold
    fs = m.top.fontSize
    if fs <= 0 then fs = 24
    for each it in m.pl
        y = it.line * lh
        if it.k = "t"
            if li >= m.labels.Count()
                nl = m.top.createChild("Label")
                nl.vertAlign = "center"
                applyFont(nl, fs, bold)
                m.labels.Push(nl)
            end if
            lab = m.labels[li]
            lab.color = color
            lab.height = lh
            lab.text = it.text
            lab.translation = [it.x, y]
            lab.visible = true
            li = li + 1
        else
            if pj >= m.posters.Count()
                np = m.top.createChild("Poster")
                setupPoster(np, es)
                m.posters.Push(np)
            end if
            p = m.posters[pj]
            p.uri = posterUri(it.file)
            p.translation = [it.x, y + (lh - es) / 2]
            p.visible = true
            pj = pj + 1
        end if
    end for
    for k = li to m.labUsed - 1
        m.labels[k].visible = false
    end for
    for k = pj to m.posUsed - 1
        m.posters[k].visible = false
    end for
    m.labUsed = li
    m.posUsed = pj
end sub
