#Requires AutoHotkey v2.0

SetTitleMatchMode 2
CoordMode "Mouse", "Screen"
CoordMode "Pixel", "Screen"
CoordMode "ToolTip", "Screen"

; ---------- VARIABLES GLOBALES ----------
global WinTitle := "PokeXGames"
global imagesPath := A_ScriptDir . "\Pokes\"
global InitFile := A_ScriptDir "\config.ini"
global SearchRegion := "SearchRegion" ;  
global HotkeySection := "Hotkeys"
global running := false
global paused := false

; ---------- DEBUGGING ----------
global logLines := []
global logMax := 20
global debugging := false


; ---------- CONFIG ----------
global loopSleep := 1000
global KeyHoldMs := 30
global BetweenKeysMs := 520
global UseControlSend := false   
global searchRegionWindow := {x1: 2360, y1: 300, x2: 2560, y2: 410}  
global pokemonMap := LoadPokemonMap()
global triggerKey := IniRead(InitFile, HotkeySection, "TriggerCombo", "|") ; default value is "|"


; ---------- HOTKEYS ----------

; | Trigger combo for all pokemons in map 
; |::TriggerCombo(pokemonMap)
Hotkey(triggerKey, (*) => TriggerCombo(pokemonMap))

; Alt+Shift+S -> Assistant to calibrate search area
!+s::
{
    MsgBox "Calibration mode: " 
        . "`n1) Place the mouse on the TOP-LEFT CORNER and press F1"
        . "`n2) Then place the mouse on the BOTTOM-RIGHT CORNER and press F2"
        . "`n(The preview lasts ~1s).", "Calibrate area", "OK Iconi"
    rect := SelectSearchArea()
    SaveSearchArea(rect)
    PreviewRect(rect)
    ToolTip "Area saved: " rect.x1 "," rect.y1 " - " rect.x2 "," rect.y2, 20, 20, 2
    SetTimer(() => ToolTip("",,,2), -1200)
}

; Alt+Shift+P -> Preview search area
!+p::
{
    rect := LoadSearchArea()
    PreviewRect(rect)
}

; ---------- UTILITIES -----------

LoadSearchArea() {
    global InitFile, SearchRegion, searchRegionWindow
    r := {x1: IniRead(InitFile, SearchRegion, "x1", ""), 
          y1: IniRead(InitFile, SearchRegion, "y1", ""), 
          x2: IniRead(InitFile, SearchRegion, "x2", ""), 
          y2: IniRead(InitFile, SearchRegion, "y2", "")}
    if (r.x1 = "" || r.y1 = "" || r.x2 = "" || r.y2 = "") {        
        SaveSearchArea(searchRegionWindow)
        return searchRegionWindow
    }
    return r
}

SaveSearchArea(r) {
    global InitFile, SearchRegion
    IniWrite(r.x1, InitFile, SearchRegion, "x1")
    IniWrite(r.y1, InitFile, SearchRegion, "y1")
    IniWrite(r.x2, InitFile, SearchRegion, "x2")
    IniWrite(r.y2, InitFile, SearchRegion, "y2")
}

SelectSearchArea() {
    ToolTip "Place the mouse on the TOP-LEFT CORNER and press F1", 20, 20, 1
    KeyWait "F1", "D"
    MouseGetPos &x1, &y1
    ToolTip "Now place the mouse on the BOTTOM-RIGHT CORNER and press F2", 20, 50, 1
    KeyWait "F2", "D"
    MouseGetPos &x2, &y2
    ToolTip "",,,1
    
    xL := Min(x1, x2), yT := Min(y1, y2), xR := Max(x1, x2), yB := Max(y1, y2)
    return {x1: xL, y1: yT, x2: xR, y2: yB}
}

PreviewRect(r) {
    thickness := 3
    color := "Red"
    options := "+AlwaysOnTop -Caption +ToolWindow +E0x20"

    left   := Gui(options), left.BackColor := color
    right  := Gui(options), right.BackColor := color
    top    := Gui(options), top.BackColor := color
    bottom := Gui(options), bottom.BackColor := color

    left.Show(   "x" r.x1 " y" r.y1 " w" thickness " h" (r.y2 - r.y1 + 1))
    right.Show(  "x" (r.x2 - thickness + 1) " y" r.y1 " w" thickness " h" (r.y2 - r.y1 + 1))
    top.Show(    "x" r.x1 " y" r.y1 " w" (r.x2 - r.x1 + 1) " h" thickness)
    bottom.Show( "x" r.x1 " y" (r.y2 - thickness + 1) " w" (r.x2 - r.x1 + 1) " h" thickness)

    SetTimer(() => (
        left.Destroy(),
        right.Destroy(),
        top.Destroy(),
        bottom.Destroy()
    ), -1000)
}

SearchImageOnScreen(imgName) {
    global searchRegionWindow
    searchCoords := LoadSearchArea()
    Log("Searching image: " . imgName)
    img := LoadImage(imgName)
    local searchTolerance := 40

    if !img
        return false

    Log("Image loaded")

    X1 := 0, Y1 := 0, X2 := A_ScreenWidth, Y2 := A_ScreenHeight
    fx := 0, fy := 0
    try {
        found := ImageSearch(&fx, &fy, searchCoords.x1, searchCoords.y1, searchCoords.x2, searchCoords.y2, "*" searchTolerance " " img)
        if (found)
            return true
        else
            Log("Image not found")
            return false
    } catch {
        Log("Error during ImageSearch for " . imgName)
        return false
    }
}

LoadImage(filename) {
    local imageExtension := ".png"
    path := imagesPath . filename . imageExtension
    if FileExist(path)
        return path
    return false
}

LoadPokemonMap() {
    global InitFile
    section := "Combos"
    comboMap := Map()
    try {
        text := IniRead(InitFile, section)
        for line in StrSplit(text, "`n", "`r") {
            if line = ""
                continue
            parts := StrSplit(line, "=")
            if parts.Length < 2
                continue
            name := Trim(parts[1])
            comboStr := Trim(parts[2])
            combo := StrSplit(comboStr, ",", " ")
            comboMap[name] := combo
        }
    }
    return comboMap
}

SendKey(key) {
    global WinTitle, UseControlSend, KeyHoldMs
    hwnd := WinExist(WinTitle)
    if (UseControlSend && hwnd) {
        ControlSend("","{" key "}", hwnd)
    } else {
        Send("{" key "}")
    }
    Sleep KeyHoldMs
}

RunCombo(keys) {
    global BetweenKeysMs
    for k in keys {
        SendKey(k)
        Sleep BetweenKeysMs
    }
}

SetPokemon(name) {
    global CurrentPokemon, pokemonMap
    if !pokemonMap.Has(name) {
        ToolTip("No combo configured for: " name, , , 1)
        SetTimer(() => ToolTip(), -1200)
        return
    }
    CurrentPokemon := name
    ToolTip("Active Pokémon: " CurrentPokemon, , , 1)
    SetTimer(() => ToolTip(), -1200)
}


;; ---------- MAIN ----------

TriggerCombo(pokemons) {
    for pokemon, combo in pokemons {
        Log("Searching " . pokemon . " in backpack...")
        if SearchImageOnScreen(pokemon) {
            Send("!1")
            Log("Found " . pokemon . ", executing combo...")
            RunCombo(combo)
            Sleep(1600)
            Send("!3")
            return
        }
    }
}

; --------- DEBUGGING / TESTING ----------

Log(s) {
    global logLines, logMax
    now := A_Now
    if debugging {        
        timestamp := SubStr(now,1,14)
        logLines.Push(timestamp . " | " . s)
        if logLines.Length > logMax
            logLines.RemoveAt(1)
        txt := ""
        for idx, line in logLines
            txt .= line . "`n"
        ToolTip(txt, 10, 10)
    }
}

DrawROI(X1, Y1, X2, Y2, durationMs := 1500) {
    width := X2 - X1
    height := Y2 - Y1
    ; colors: bg (semi) and border (solid)
    bgColor := "0x3333FF" ; color of the 'fill' (doesn't matter if semi-transparent)
    borderColor := "0xFF0000"

    ; Create 4 thin GUIs to form the border (avoids transparency issues)
    thickness := 3

    ; Top
    GuiTop := Gui("+AlwaysOnTop -Caption +ToolWindow")
    GuiTop.BackColor := borderColor
    GuiTop.Show("x" X1 " y" Y1 " w" width " h" thickness)
    ; Bottom
    GuiBottom := Gui("+AlwaysOnTop -Caption +ToolWindow")
    GuiBottom.BackColor := borderColor
    GuiBottom.Show("x" X1 " y" (Y2 - thickness) " w" width " h" thickness)
    ; Left
    GuiLeft := Gui("+AlwaysOnTop -Caption +ToolWindow")
    GuiLeft.BackColor := borderColor
    GuiLeft.Show("x" X1 " y" (Y1 + thickness) " w" thickness " h" (height - 2*thickness))
    ; Right
    GuiRight := Gui("+AlwaysOnTop -Caption +ToolWindow")
    GuiRight.BackColor := borderColor
    GuiRight.Show("x" (X2 - thickness) " y" (Y1 + thickness) " w" thickness " h" (height - 2*thickness))

    ; Optional: semi-transparent interior overlay
    GuiFill := Gui("+AlwaysOnTop -Caption +ToolWindow")
    GuiFill.BackColor := bgColor
    GuiFill.Opacity := 40  ; 0..255 (transparencia)
    GuiFill.Show("x" (X1 + thickness) " y" (Y1 + thickness) " w" (width - 2*thickness) " h" (height - 2*thickness))

    Sleep durationMs

    GuiTop.Destroy()
    GuiBottom.Destroy()
    GuiLeft.Destroy()
    GuiRight.Destroy()
    GuiFill.Destroy()
}

