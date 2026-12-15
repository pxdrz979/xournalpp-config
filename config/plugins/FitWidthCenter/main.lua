-- Plugin FitWidthCenter para Xournal++
-- Adapta automaticamente o zoom proporcionalmente a largura do monitor/janela atual
-- (em qualquer PC, resolucao ou escala DPI) e centraliza a pagina horizontalmente.
-- Compativel com Xournal++ 1.3.x (sem app.getScrollPos) e builds 1.4+ (com app.getScrollPos).

local function clamp(val, minVal, maxVal)
    if val < minVal then return minVal end
    if val > maxVal then return maxVal end
    return val
end

local function readCurrentZoom()
    if app.getZoom then
        return app.getZoom()
    elseif app.getActionState then
        return app.getActionState("zoom")
    end
    return nil
end

local function getSettingsPath()
    local sep = package.config:sub(1, 1)
    if sep == "\\" then
        local localAppData = os.getenv("LOCALAPPDATA")
        if localAppData and localAppData ~= "" then
            return localAppData .. "\\xournalpp\\settings.xml"
        end
    else
        local xdg = os.getenv("XDG_CONFIG_HOME")
        if xdg and xdg ~= "" then
            return xdg .. "/xournalpp/settings.xml"
        end
        local home = os.getenv("HOME")
        if home and home ~= "" then
            return home .. "/.config/xournalpp/settings.xml"
        end
    end
    return nil
end

local function readHorizontalLayoutSettings()
    local path = getSettingsPath()
    if not path then
        return false, false, 0, 0
    end

    local f = io.open(path, "r")
    if not f then
        return false, false, 0, 0
    end

    local content = f:read("*a")
    f:close()
    if not content or content == "" then
        return false, false, 0, 0
    end

    local function readProp(name)
        return content:match('<property%s+name="' .. name .. '"%s+value="([^"]*)"')
    end

    local unlimited = (readProp("unlimitedScrolling") == "true")
    local addHoriz = (readProp("addHorizontalSpace") == "true")
    local leftAmt = tonumber(readProp("addHorizontalSpaceAmountLeft")) or 0
    local rightAmt = tonumber(readProp("addHorizontalSpaceAmountRight")) or 0

    return unlimited, addHoriz, leftAmt, rightAmt
end

function initUi()
    app.registerUi({
        ["menu"] = "Centralizar e Ajustar à Tela",
        ["callback"] = "fitAndCenter",
        ["toolbarId"] = "FIT_WIDTH_CENTER",
        ["iconName"] = "zoom-fit-best-symbolic",
        ["accelerator"] = "<Control><Shift>0"
    })
end

function fitAndCenter()
    local doc = app.getDocumentStructure()
    if not doc or not doc.pages or #doc.pages == 0 then
        return
    end

    local pageIndex = doc.currentPage or 1
    local page = doc.pages[pageIndex]
    if not page or not page.pageWidth or page.pageWidth <= 0 then
        return
    end

    local pageW = page.pageWidth
    local dpi = app.getDisplayDpi and app.getDisplayDpi() or -1
    local zoom100 = (dpi and dpi >= 36 and dpi <= 600) and (dpi / 72.0) or (96.0 / 72.0)

    local hasGetScrollPos = (type(app.getScrollPos) == "function")
    local view = nil
    local viewW = nil

    if hasGetScrollPos then
        view = app.getScrollPos()
        if not view or not view.width or view.width <= 0 then
            return
        end
        viewW = view.width
    else
        -- Fallback para Xournal++ 1.3.x onde app.getScrollPos nao existe:
        -- Em ZoomControl::updateZoomFitValue: zoomFitValue = widget_rect.width / (pageW + 20.0)
        if app.changeActionState then
            app.changeActionState("zoom-fit", true)
        elseif app.activateAction then
            app.activateAction("zoom-fit")
        end

        local zFit = readCurrentZoom()
        if not zFit or zFit <= 0.05 then
            return
        end
        viewW = zFit * zoom100 * (pageW + 20.0)
    end

    -- Margem lateral proporcional a largura da tela/janela (~2.6% total, ~1.3% de cada lado)
    local horizontalMargin = clamp(viewW * 0.026, 16, 64)
    local targetPixelWidth = math.max(100, viewW - horizontalMargin)
    local targetZoom = clamp((targetPixelWidth / pageW) / zoom100, 0.3, 7.0)

    if app.setZoom then
        app.setZoom(targetZoom)
    elseif app.changeActionState then
        app.changeActionState("zoom", targetZoom)
    end

    -- Centraliza horizontalmente preservando a posicao vertical (Y)
    if hasGetScrollPos then
        local afterZoom = app.getScrollPos()
        local currentY = (afterZoom and afterZoom.y) or (view and view.y) or 0

        app.scrollToPos(1000000, currentY, false)
        local maxScroll = app.getScrollPos()
        local maxX = (maxScroll and maxScroll.x) or 0
        local centerX = maxX / 2.0

        app.scrollToPos(centerX, currentY, false)
    elseif app.scrollToPos then
        local XOURNAL_PADDING = 10
        local unlimited, addHoriz, leftAmt, rightAmt = readHorizontalLayoutSettings()

        local paddingLeft = XOURNAL_PADDING
        local paddingRight = XOURNAL_PADDING
        if unlimited then
            paddingLeft = paddingLeft + viewW
            paddingRight = paddingRight + viewW
        elseif addHoriz then
            paddingLeft = paddingLeft + leftAmt
            paddingRight = paddingRight + rightAmt
        end

        local pagePx = pageW * targetZoom * zoom100
        local totalW = pagePx + paddingLeft + paddingRight
        local centerX = 0
        if totalW > viewW then
            centerX = math.max(0, paddingLeft + (pagePx - viewW) / 2.0)
        end

        -- Zera o scroll horizontal mantendo o scroll vertical intacto (relative = true, dy = 0)
        app.scrollToPos(-1000000, 0, true)
        if centerX > 0 then
            app.scrollToPos(centerX, 0, true)
        end
    end
end
