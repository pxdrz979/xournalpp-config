-- Plugin FitWidthCenter para Xournal++
-- Adapta automaticamente o zoom proporcionalmente a largura do monitor/janela atual
-- (em qualquer PC, resolucao ou escala DPI) e centraliza a pagina horizontalmente.

local zoomApiIsRelative = nil
local fallbackZoom100ByViewport = {}

function initUi()
    app.registerUi({
        ["menu"] = "Centralizar e Ajustar à Tela",
        ["callback"] = "fitAndCenter",
        ["toolbarId"] = "FIT_WIDTH_CENTER",
        ["iconName"] = "zoom-fit-best-symbolic",
        ["accelerator"] = "<Control><Shift>0"
    })
end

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

-- Determina dinamicamente a escala do monitor atual (sem depender de valores fixos)
local function getZoomCalibration(view, pageW, pageH)
    local zApi = app.getZoom and app.getZoom() or nil
    local zAct = app.getActionState and app.getActionState("zoom") or nil

    -- 1) Se getZoom() e getActionState("zoom") tiverem escalas diferentes,
    --    a razao entre eles fornece o zoom100 exato do monitor atual em tempo real.
    if zApi and zAct and zApi > 0 and zAct > 0 then
        local ratio = zApi / zAct
        if math.abs(ratio - 1.0) > 0.05 then
            if ratio > 1.0 then
                zoomApiIsRelative = false
                return false, ratio
            else
                zoomApiIsRelative = true
                return true, 1.0 / ratio
            end
        end
    end

    -- 2) Descobre uma unica vez se a API do Xournal++ usa px/pt (absoluto) ou relativo (1.0 = 100%)
    if zoomApiIsRelative == nil then
        app.activateAction("zoom-100")
        local z100 = readCurrentZoom() or 1.0
        if math.abs(z100 - 1.0) > 0.01 then
            zoomApiIsRelative = false
            return false, z100
        else
            zoomApiIsRelative = true
        end
    end

    -- 3) Se a API usa px/pt (absoluto), nao depende de DPI nenhum!
    if not zoomApiIsRelative then
        local dpi = app.getDisplayDpi and app.getDisplayDpi() or -1
        local z100 = (dpi and dpi >= 36 and dpi <= 600) and (dpi / 72.0) or (96.0 / 72.0)
        return false, z100
    end

    -- 4) API relativa: le o DPI atual do monitor a cada clique
    local dpi = app.getDisplayDpi and app.getDisplayDpi() or -1
    if dpi and dpi >= 36 and dpi <= 600 then
        return true, dpi / 72.0
    end

    -- 5) Fallback caso getDisplayDpi() retorne -1 (automatico):
    --    Recalibra automaticamente se o tamanho do monitor/janela mudar.
    local key = tostring(math.floor(view.width)) .. "x" .. tostring(math.floor(view.height))
    if fallbackZoom100ByViewport[key] then
        return true, fallbackZoom100ByViewport[key]
    end

    app.activateAction("zoom-fit")
    local zFit = readCurrentZoom() or 1.0
    local zoom100 = 96.0 / 72.0

    if zFit > 0.05 then
        local rawFitW = math.max(100, view.width - 20) / pageW
        local rawFitH = math.max(100, view.height - 20) / pageH
        local candW = rawFitW / zFit
        local candH = rawFitH / zFit

        -- Verifica qual candidato cai em uma faixa real de DPI (60 a 360 DPI -> 0.83 a 5.0)
        local validW = (candW >= 0.83 and candW <= 5.0)
        local validH = (candH >= 0.83 and candH <= 5.0)

        if validW and not validH then
            zoom100 = candW
        elseif validH and not validW then
            zoom100 = candH
        elseif validW and validH then
            -- Se ambos forem plausiveis, confere se no zoom-fit a pagina ja preenche a largura
            -- ou se sobrou espaco (ajuste pela altura)
            local distW = math.abs(candW - (96.0 / 72.0))
            local distH = math.abs(candH - (96.0 / 72.0))
            zoom100 = (distW <= distH) and candW or candH
        end
    end

    fallbackZoom100ByViewport[key] = zoom100
    return true, zoom100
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

    local view = app.getScrollPos()
    if not view or not view.width or view.width <= 0 then
        return
    end

    local pageW = page.pageWidth
    local pageH = page.pageHeight or pageW

    -- Margem lateral proporcional a largura da tela/janela (~2.6% total, ~1.3% de cada lado).
    -- No notebook (~1520px uteis) resulta em ~157%, e adapta proporcionalmente
    -- a qualquer outro monitor, resolucao, escala DPI ou janela dividida.
    local horizontalMargin = clamp(view.width * 0.026, 16, 64)
    local targetPixelWidth = math.max(100, view.width - horizontalMargin)
    local targetRawZoom = targetPixelWidth / pageW

    local isRelative, zoom100 = getZoomCalibration(view, pageW, pageH)

    local targetZoom
    if isRelative then
        targetZoom = clamp(targetRawZoom / zoom100, 0.3, 7.0)
    else
        targetZoom = clamp(targetRawZoom, 0.3 * zoom100, 7.0 * zoom100)
    end

    if app.setZoom then
        app.setZoom(targetZoom)
    elseif app.changeActionState then
        app.changeActionState("zoom", targetZoom)
    end

    -- Mantem a posicao vertical atual e centraliza horizontalmente no layout
    local afterZoom = app.getScrollPos()
    local currentY = (afterZoom and afterZoom.y) or view.y or 0

    app.scrollToPos(100000, currentY, false)
    local maxScroll = app.getScrollPos()
    local maxX = (maxScroll and maxScroll.x) or 0
    local centerX = maxX / 2.0

    app.scrollToPos(centerX, currentY, false)
end
