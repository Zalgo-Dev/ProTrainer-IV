local function rgba(c, a)
    return a * 0x1000000 + c[1] * 0x10000 + c[2] * 0x100 + c[3]
end

local function textOf(v)
    if type(v) == "function" then return v() end
    return v
end

local function uiScale()
    if not Draw.ScreenSize then return 1 end
    local _, h = Draw.ScreenSize()
    if not h or h <= 0 then return 1 end
    return h / UI_REF_H
end

local scale = 1
local function px(v)
    return math.floor(v * scale + 0.5)
end

local fontApi = (Draw.TextSize ~= nil)

local function textSize(str, size, font)
    if fontApi then
        local w, h = Draw.TextSize(str, px(size), font)
        if w then return w, h end
    end
    return #str * CHAR_W, CHAR_H
end

local function drawText(x, y, str, color, size, font)
    if fontApi then
        Draw.Text(x, y, str, color, px(size), font)
    else
        Draw.Text(x, y, str, color)
    end
end

local function drawTextV(x, y, h, str, color, size, font)
    local _, th = textSize(str, size, font)
    drawText(x, y + math.floor((h - th) / 2), str, color, size, font)
end

local function drawTextRightV(right, y, h, str, color, size, font)
    local tw, th = textSize(str, size, font)
    drawText(right - tw, y + math.floor((h - th) / 2), str, color, size, font)
end

local titleFont = nil

local function ensureTitleFont()
    if titleFont then return titleFont end
    titleFont = TITLE_FONT_FALLBACK
    if fontApi and Draw.LoadFont and Draw.LoadFont(TITLE_FONT_FILE) then
        titleFont = TITLE_FONT
    end
    return titleFont
end

local function scrollWindow(count, cursor)
    if count <= MAX_VISIBLE then
        TrainerState.scrollTop = 1
        return 1, count
    end
    local top = TrainerState.scrollTop or 1
    if cursor < top then top = cursor end
    if cursor > top + MAX_VISIBLE - 1 then top = cursor - MAX_VISIBLE + 1 end
    if top > count - MAX_VISIBLE + 1 then top = count - MAX_VISIBLE + 1 end
    if top < 1 then top = 1 end
    TrainerState.scrollTop = top
    return top, top + MAX_VISIBLE - 1
end

local function layout()
    scale = uiScale()
    local s = TrainerState.settings
    local menu = TrainerState.currentMenu
    local items = menu.items
    local count = #items
    local title = textOf(menu.title) or ROOT_TITLE

    local first, last = scrollWindow(count, TrainerState.cursor)
    local shown = (count > 0) and (last - first + 1) or 0
    local scrolls = count > MAX_VISIBLE

    local x, y, w = px(s.menuX), px(s.menuY), px(s.menuW)
    local titleH, subH, itemH = px(MENU_TITLE_H), px(MENU_SUBTITLE_H), px(ITEM_H)
    local footerH = scrolls and px(MENU_FOOTER_H) or 0
    local rowsY = y + titleH + subH

    return {
        x = x, y = y, w = w, alpha = s.bgAlpha, pad = px(MENU_PAD_X),
        menu = menu, items = items, count = count, title = title,
        first = first, last = last, shown = shown, scrolls = scrolls,
        titleH = titleH, subH = subH, itemH = itemH, footerH = footerH,
        rowsY = rowsY,
        totalH = titleH + subH + shown * itemH + footerH,
    }
end

local hoverIndex = nil

local function mouseEnabled()

    return TrainerState.settings.mouse == 1
           and Input.MousePos ~= nil and Draw.Clicked ~= nil
end

local mouseCaptured = false

local function syncMouseCapture()
    local want = TrainerState.menuOpen and mouseEnabled()
    if want == mouseCaptured then return end
    mouseCaptured = want
    if Input.SetMouseCapture then Input.SetMouseCapture(want) end
end

function setMenuOpen(open)
    TrainerState.menuOpen = open
    Input.SetMenuOpen(open)
    syncMouseCapture()
end

function openMenu()
    TrainerState.currentMenu = mainMenuDef
    TrainerState.cursor = 1
    TrainerState.scrollTop = 1
    TrainerState.menuHistory = {}
    TrainerState.cursorHistory = {}
    TrainerState.scrollHistory = {}
    setMenuOpen(true)
end

local function activate(menu, item)
    if not item then return end
    if item.subMenu then
        table.insert(TrainerState.menuHistory, menu)
        table.insert(TrainerState.cursorHistory, TrainerState.cursor)
        table.insert(TrainerState.scrollHistory, TrainerState.scrollTop or 1)
        local sub = item.subMenu
        if type(sub) == "function" then sub = sub() end
        TrainerState.currentMenu = sub
        TrainerState.cursor = 1
        TrainerState.scrollTop = 1
    elseif item.action then
        item.action()
    end
end

local function goBack()
    if #TrainerState.menuHistory > 0 then
        TrainerState.currentMenu = table.remove(TrainerState.menuHistory)
        TrainerState.cursor = table.remove(TrainerState.cursorHistory)
        TrainerState.scrollTop = table.remove(TrainerState.scrollHistory) or 1
    else
        setMenuOpen(false)
    end
end

local function pressed(key, held)
    local was = TrainerState.edges[key]
    TrainerState.edges[key] = held
    return held and not was
end

local function handleMouse()
    if not mouseEnabled() then
        hoverIndex = nil
        return
    end

    local L = layout()
    if L.count == 0 then
        hoverIndex = nil
        return
    end

    local wheel = Input.MouseWheel()
    if wheel ~= 0 then
        local step = math.floor(math.abs(wheel) / 120)
        if step < 1 then step = 1 end
        if wheel > 0 then step = -step end
        TrainerState.cursor = TrainerState.cursor + step
        if TrainerState.cursor < 1 then TrainerState.cursor = L.count end
        if TrainerState.cursor > L.count then TrainerState.cursor = 1 end
        L = layout()
    end

    hoverIndex = nil
    for i = L.first, L.last do
        local rowY = L.rowsY + (i - L.first) * L.itemH
        if Draw.IsHovered(L.x, rowY, L.w, L.itemH) then hoverIndex = i end
        if Draw.Clicked(L.x, rowY, L.w, L.itemH) then
            TrainerState.cursor = i
            activate(L.menu, L.items[i])
            hoverIndex = nil
            return
        end
    end

    if Input.MouseClicked(2) then goBack() end
end

function handleInput()

    local padLB, padB = Gamepad.IsButtonDown(PAD_LB), Gamepad.IsButtonDown(PAD_B)
    local toggleNow = pressed("f4", Input.IsKeyDown(VK_F4))
                      or pressed("padToggle", padLB and padB)
    if toggleNow then
        if TrainerState.menuOpen then setMenuOpen(false) else openMenu() end
    end

    syncMouseCapture()

    if not TrainerState.menuOpen then return end

    local menu = TrainerState.currentMenu
    if menu.update then menu:update() end

    local items = menu.items
    local count = #items
    if count == 0 then return end
    if TrainerState.cursor > count then TrainerState.cursor = count end
    if TrainerState.cursor < 1 then TrainerState.cursor = 1 end

    if pressed("up", Input.IsKeyDown(VK_UP) or Gamepad.IsButtonDown(PAD_DPAD_UP)) then
        TrainerState.cursor = TrainerState.cursor - 1
        if TrainerState.cursor < 1 then TrainerState.cursor = count end
    end
    if pressed("down", Input.IsKeyDown(VK_DOWN) or Gamepad.IsButtonDown(PAD_DPAD_DOWN)) then
        TrainerState.cursor = TrainerState.cursor + 1
        if TrainerState.cursor > count then TrainerState.cursor = 1 end
    end

    local current = items[TrainerState.cursor]

    if pressed("left", Input.IsKeyDown(VK_LEFT) or Gamepad.IsButtonDown(PAD_DPAD_LEFT)) then
        if current and current.onLeft then current.onLeft() end
    end
    if pressed("right", Input.IsKeyDown(VK_RIGHT) or Gamepad.IsButtonDown(PAD_DPAD_RIGHT)) then
        if current and current.onRight then current.onRight() end
    end

    if pressed("enter", Input.IsKeyDown(VK_RETURN) or Gamepad.IsButtonDown(PAD_A)) and current then
        activate(menu, current)
    end

    if pressed("back", Input.IsKeyDown(VK_BACK) or (padB and not padLB)) then
        goBack()
    end

    handleMouse()
end

local CURSOR_H = 13

local function drawCursor()
    if not mouseEnabled() then return end
    local mx, my = Input.MousePos()
    local outline = rgba({ 0, 0, 0 }, 255)
    local fill = rgba(COLOR_TEXT, 255)
    for i = 0, CURSOR_H - 1 do
        Draw.Rect(mx, my + i, i + 3, 1, outline)
    end
    for i = 1, CURSOR_H - 2 do
        Draw.Rect(mx + 1, my + i, i, 1, fill)
    end
end

local HEADER_STEPS = 8
local ACCENT_LINE_H = 2

local function lerpColor(a, b, t)
    return {
        math.floor(a[1] + (b[1] - a[1]) * t + 0.5),
        math.floor(a[2] + (b[2] - a[2]) * t + 0.5),
        math.floor(a[3] + (b[3] - a[3]) * t + 0.5),
    }
end

local function drawTitle(L)
    local lineH = px(ACCENT_LINE_H)
    local bandH = L.titleH - lineH

    for i = 0, HEADER_STEPS - 1 do
        local t = i / (HEADER_STEPS - 1)
        local y0 = L.y + math.floor(bandH * i / HEADER_STEPS)
        local y1 = L.y + math.floor(bandH * (i + 1) / HEADER_STEPS)
        Draw.Rect(L.x, y0, L.w, y1 - y0,
                  rgba(lerpColor(COLOR_TITLE_TOP, COLOR_TITLE_BOT, t), 255))
    end

    Draw.Rect(L.x, L.y + bandH, L.w, lineH, rgba(COLOR_ACCENT, 255))

    local font = ensureTitleFont()
    local accent = TITLE_ACCENT or ""
    local tw, th = textSize(ROOT_TITLE, TITLE_FONT_SIZE, font)
    local aw, gap = 0, 0
    if accent ~= "" then
        aw = textSize(accent, TITLE_FONT_SIZE, font)
        gap = px(6)
    end
    local tx = L.x + math.floor((L.w - tw - gap - aw) / 2)
    local ty = L.y + math.floor((bandH - th) / 2)
    drawText(tx, ty, ROOT_TITLE, rgba(COLOR_TEXT, 255), TITLE_FONT_SIZE, font)
    if aw > 0 then
        drawText(tx + tw + gap, ty, accent, rgba(COLOR_ACCENT, 255), TITLE_FONT_SIZE, font)
    end
end

local function drawSubtitle(L)
    local y = L.y + L.titleH
    Draw.Rect(L.x, y, L.w, L.subH, rgba(COLOR_BAND, L.alpha))
    drawTextV(L.x + L.pad, y, L.subH, string.upper(L.title),
              rgba(COLOR_TEXT, 255), SUBTITLE_FONT_SIZE, ITEM_FONT)
    if L.count > 0 then
        drawTextRightV(L.x + L.w - L.pad, y, L.subH, TrainerState.cursor .. "/" .. L.count,
                       rgba(COLOR_TEXT_2, 255), COUNTER_FONT_SIZE, ITEM_FONT)
    end
end

local function drawFooter(L)
    if L.footerH == 0 then return end
    local y = L.rowsY + L.shown * L.itemH
    Draw.Rect(L.x, y, L.w, L.footerH, rgba(COLOR_BAND, L.alpha))
    local arrows = (L.first > 1 and "^" or " ") .. " " .. (L.last < L.count and "v" or " ")
    local tw = textSize(arrows, COUNTER_FONT_SIZE, ITEM_FONT)
    drawTextV(L.x + math.floor((L.w - tw) / 2), y, L.footerH, arrows,
              rgba(COLOR_TEXT_2, 255), COUNTER_FONT_SIZE, ITEM_FONT)
end

function drawMenu()
    if not TrainerState.menuOpen then return end

    local L = layout()

    Draw.Rect(L.x, L.y, L.w, L.totalH, rgba(COLOR_BG, L.alpha))
    drawTitle(L)
    drawSubtitle(L)

    if L.count == 0 then
        drawCursor()
        return
    end

    if hoverIndex and hoverIndex >= L.first and hoverIndex <= L.last
       and hoverIndex ~= TrainerState.cursor then
        local hoverY = L.rowsY + (hoverIndex - L.first) * L.itemH
        Draw.Rect(L.x, hoverY, L.w, L.itemH, rgba(COLOR_HOVER, L.alpha))
    end

    local selY = L.rowsY + (TrainerState.cursor - L.first) * L.itemH
    Draw.Rect(L.x, selY, L.w, L.itemH, rgba(COLOR_SEL, 200))

    for i = L.first, L.last do
        local item = L.items[i]
        if item then
            local rowY = L.rowsY + (i - L.first) * L.itemH
            local selected = (i == TrainerState.cursor)
            local left = rgba(selected and COLOR_TEXT or COLOR_TEXT_2, 255)
            drawTextV(L.x + L.pad, rowY, L.itemH, textOf(item.name) or "", left,
                      ITEM_FONT_SIZE, ITEM_FONT)

            local right = textOf(item.rightText)
            if right == nil and item.subMenu then right = ">" end
            if right then
                local col = textOf(item.rightColor)
                local rightCol = col and rgba(col, 255)
                            or rgba(selected and COLOR_TEXT or COLOR_TEXT_2, 255)
                drawTextRightV(L.x + L.w - L.pad, rowY, L.itemH, right, rightCol,
                               ITEM_FONT_SIZE, ITEM_FONT)
            end
        end
    end

    drawFooter(L)

    drawCursor()
end
