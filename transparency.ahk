#Requires AutoHotkey v2.0

global _wnd_flags := Map()  ; используем Map вместо {} для v2

GWL_EXSTYLE := -20
WS_EX_LAYERED := 0x80000
WS_EX_TRANSPARENT := 0x20
LWA_ALPHA := 0x2
SWP_NOMOVE := 0x2
SWP_NOSIZE := 0x1
SWP_FLAGS := SWP_NOMOVE | SWP_NOSIZE

SetTransparency(alpha) {
    hwnd := WinExist("A")
    if !hwnd
        return
    global GWL_EXSTYLE, WS_EX_LAYERED, LWA_ALPHA
    ex := DllCall("GetWindowLongPtr", "Ptr", hwnd, "Int", GWL_EXSTYLE, "Ptr")
    if !(ex & WS_EX_LAYERED)
        DllCall("SetWindowLongPtr", "Ptr", hwnd, "Int", GWL_EXSTYLE, "Ptr", ex | WS_EX_LAYERED, "Ptr")
    DllCall("SetLayeredWindowAttributes", "Ptr", hwnd, "UInt", 0, "UInt", alpha, "UInt", LWA_ALPHA)
}

ToggleTopmost() {
    hwnd := WinExist("A")
    if !hwnd
        return
    global _wnd_flags, SWP_FLAGS
    if !_wnd_flags.Has(hwnd)
        _wnd_flags[hwnd] := Map("topmost", false, "click_through", false)
    if !_wnd_flags[hwnd]["topmost"] {
        DllCall("SetWindowPos", "Ptr", hwnd, "Ptr", -1, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", SWP_FLAGS)
        _wnd_flags[hwnd]["topmost"] := true
    } else {
        DllCall("SetWindowPos", "Ptr", hwnd, "Ptr", -2, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", SWP_FLAGS)
        _wnd_flags[hwnd]["topmost"] := false
    }
}

ToggleClickThrough() {
    hwnd := WinExist("A")
    if !hwnd
        return
    global GWL_EXSTYLE, WS_EX_TRANSPARENT, _wnd_flags
    ex := DllCall("GetWindowLongPtr", "Ptr", hwnd, "Int", GWL_EXSTYLE, "Ptr")
    if !_wnd_flags.Has(hwnd)
        _wnd_flags[hwnd] := Map("topmost", false, "click_through", false)
    if !_wnd_flags[hwnd]["click_through"] {
        new := ex | WS_EX_TRANSPARENT
        DllCall("SetWindowLongPtr", "Ptr", hwnd, "Int", GWL_EXSTYLE, "Ptr", new, "Ptr")
        _wnd_flags[hwnd]["click_through"] := true
    } else {
        new := ex & ~WS_EX_TRANSPARENT
        DllCall("SetWindowLongPtr", "Ptr", hwnd, "Int", GWL_EXSTYLE, "Ptr", new, "Ptr")
        _wnd_flags[hwnd]["click_through"] := false
    }
    ; Обновить окно, чтобы изменения вступили в силу
    DllCall("SetWindowPos", "Ptr", hwnd, "Ptr", 0, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x27)
}

; Привязки
^!1:: SetTransparency(255)
^!2:: SetTransparency(200)
^!3:: SetTransparency(150)
^!4:: SetTransparency(120)
^!5:: SetTransparency(80)
^!0:: SetTransparency(255)

^!p:: ToggleTopmost()
^!c:: ToggleClickThrough()

; Безопасное восстановление состояний при выходе
OnExit(RestoreAll)
RestoreAll(*) {
    global _wnd_flags, GWL_EXSTYLE, WS_EX_TRANSPARENT, SWP_FLAGS, LWA_ALPHA
    for hwnd, flags in _wnd_flags {
        ; Проверяем, что окно всё ещё существует
        if !WinExist("ahk_id " hwnd)
            continue

        ; Убираем click-through (если ставили)
        if flags["click_through"] {
            ; Получаем стили
            ex := DllCall("GetWindowLongPtr", "Ptr", hwnd, "Int", GWL_EXSTYLE, "Ptr")
            new := ex & ~WS_EX_TRANSPARENT
            DllCall("SetWindowLongPtr", "Ptr", hwnd, "Int", GWL_EXSTYLE, "Ptr", new, "Ptr")
        }

        ; Убираем topmost (если ставили)
        if flags["topmost"] {
            DllCall("SetWindowPos", "Ptr", hwnd, "Ptr", -2, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", SWP_FLAGS)
        }
    }
}
