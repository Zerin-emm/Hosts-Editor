#Requires AutoHotkey v2.0
#SingleInstance Off
#NoTrayIcon
;@Ahk2Exe-SetName        Hosts Editor
;@Ahk2Exe-SetVersion     1.0.0
;@Ahk2Exe-SetCompanyName Zerin
;@Ahk2Exe-SetCopyright   Copyright © 2026 Zerin
;@Ahk2Exe-SetDescription Hosts 文件编辑器
;@Ahk2Exe-SetLanguage    0x0804
DllCall("SetProcessDPIAware")

if (!A_IsAdmin) {
    Run Format('*RunAs "{1}"', A_ScriptFullPath)
    ExitApp
}

global hostsFile := "C:\Windows\System32\drivers\etc\hosts"
global lastHostsSize := 0
global AddGuiOpened := false
global hasUnsavedChanges := false

MainGui := Gui(, "Hosts Editor")
MainGui.BackColor := "0xF8FBFD"
MainGui.SetFont("s14", "Microsoft YaHei")
MainGui.Add("Text", "x10 y10 w460 h25", "Hosts 文件编辑器")
MainGui.SetFont("s12", "Microsoft YaHei")
MainGui.Add("Text", "x10 y42 w60 h20", "状态:")
statusText := MainGui.Add("Text", "x55 y42 w120 h20", "就绪")
MainGui.Add("Text", "x200 y42 w60 h20", "版本:")
MainGui.Add("Text", "x245 y42 w120 h20", "V1.0.0")
MainGui.Add("Text", "x325 y42 w60 h20", "GitHub:")
MainGui.Add("Text", "x392 y42 w80 h20 cBlue", "网页链接").OnEvent("Click", (*) => Run("https://github.com/Zerin-emm/Hosts-Editor"))
MainGui.Add("Text", "x10 y70 w60 h20", "内容:")
MainGui.SetFont("s11", "Microsoft YaHei")
hostsContent := MainGui.Add("Edit", "x10 y99 w440 h200 +Multi VScroll Background0xFDFDFD")
hostsContent.OnEvent("Change", OnHostsChange)
MainGui.Add("Button", "x460 y99 w100 h50", "添加映射").OnEvent("Click", AddHost)
MainGui.Add("Button", "x460 y174 w100 h50", "刷新显示").OnEvent("Click", RefreshDisplay)
MainGui.Add("Button", "x460 y249 w100 h50", "保存更改").OnEvent("Click", SaveHosts)

MainGui.Show("w570 h310")

OnHostsChange(*) {
    global hasUnsavedChanges
    hasUnsavedChanges := true
}

ReadHostsFile()

ReadHostsFile() {
    global hostsFile, hostsContent
    
    try {
        hostsContentValue := FileRead(hostsFile, "UTF-8")
    } catch {
        return
    }
    
    hostsContent.Value := hostsContentValue
    
    hostsContent.SelStart := StrLen(hostsContent.Value)
    hostsContent.SelLength := 0
}

AddHost(*) {
    global AddGui, ipInput, hostInput, AddGuiOpened, MainGui
    
    MainGui.Opt("-Disabled")
    MainGui.Opt("+Disabled")
    AddGui := Gui("+Owner" . MainGui.Hwnd . " -MaximizeBox -MinimizeBox", "添加映射")
    AddGui.BackColor := "0xF8FBFD"
    AddGui.SetFont("s10", "Microsoft YaHei")
    AddGui.Add("Text", "x20 y20 w80 h20", "IP地址:")
    ipInput := AddGui.Add("Edit", "x100 y20 w200 h20")
    AddGui.Add("Text", "x20 y50 w80 h20", "主机名:")
    hostInput := AddGui.Add("Edit", "x100 y50 w200 h20")
    AddGui.Add("Button", "x100 y90 w80 h25", "添加").OnEvent("Click", AddButtonClick)
    AddGui.Add("Button", "x200 y90 w80 h25", "取消").OnEvent("Click", CancelButtonClick)
    AddGui.OnEvent("Close", (*) => (AddGuiOpened := false, MainGui.Opt("-Disabled"), WinActivate("ahk_id " . MainGui.Hwnd)))
    AddGuiOpened := true
    AddGui.Show("w350 h130")
}

AddButtonClick(*) {
    global AddGui, ipInput, hostInput, hostsContent, AddGuiOpened, hasUnsavedChanges, MainGui
    ip := ipInput.Value
    host := hostInput.Value
    currentContent := hostsContent.Value

    if (SubStr(currentContent, -1) != "`n" && currentContent != "") {
        currentContent .= "`n"
    }
    newEntry := ip . " " . host . "`n"
    hostsContent.Value := currentContent . newEntry
    
    hasUnsavedChanges := true
    
    hostsContent.SelStart := StrLen(hostsContent.Value)
    hostsContent.SelLength := 0
    SendMessage(0x0115, 7, 0, hostsContent)
    
    AddGuiOpened := false
    AddGui.Destroy()
    MainGui.Opt("-Disabled")
    WinActivate("ahk_id " . MainGui.Hwnd)
}

CancelButtonClick(*) {
    global AddGui, AddGuiOpened, MainGui
    AddGuiOpened := false
    AddGui.Destroy()
    MainGui.Opt("-Disabled")
    WinActivate("ahk_id " . MainGui.Hwnd)
}

RefreshDisplay(*) {
    global hostsFile, hostsContent
    hostsContent.Value := ""
    Sleep(100)
    
    try {
        hostsContentValue := FileRead(hostsFile, "UTF-8")
    } catch {
        return
    }
    
    hostsContent.Value := hostsContentValue
}

SaveHosts(*) {
    global hostsFile, hostsContent, statusText, hasUnsavedChanges
    
    try {
        FileDelete(hostsFile)
        FileAppend(hostsContent.Value, hostsFile, "UTF-8")
        RefreshDisplay()

        hasUnsavedChanges := false
        
        statusText.Value := "保存更改成功"
        Sleep(500)
        statusText.Value := "就绪"
    } catch as e {
        statusText.Value := "保存更改失败"
        Sleep(500)
        statusText.Value := "就绪"
        DllCall("user32\MessageBox", "Ptr", MainGui.Hwnd, "Str", "保存更改失败`n`n错误信息: " . e.Message, "Str", "错误", "UInt", 0x10)
    }
}

SaveHostsSilently() {
    global hostsFile, hostsContent, hasUnsavedChanges
    
    try {
        FileDelete(hostsFile)
        FileAppend(hostsContent.Value, hostsFile, "UTF-8")
        hasUnsavedChanges := false
    } catch {
    }
}

MainGui.OnEvent("Close", CloseGui)

CloseGui(*) {
    global hasUnsavedChanges
    
    if (hasUnsavedChanges) {
        result := DllCall("user32\MessageBox", "Ptr", MainGui.Hwnd, "Str", "有未保存的更改，是否保存？", "Str", "确认退出", "UInt", 0x44)
        
        if (result = 6) {
            SaveHostsSilently()
            ExitApp()
        } else if (result = 7) {
            ExitApp()
        }
    } else {
        ExitApp()
    }
}