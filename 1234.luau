-- KeyLib 1.0.0 : key system window in the same visual language as the polar library
-- Client-side check is bypassable by design. Keep the real gate on your server.

local cloneref = cloneref or function(instance)
    return instance
end
local getgenv = getgenv or getfenv
local env = getgenv()

local function svc(name)
    return cloneref(game:GetService(name))
end

local Players = svc("Players")
local UIS = svc("UserInputService")
local TweenService = svc("TweenService")
local HttpService = svc("HttpService")
local RunService = svc("RunService")
local Lighting = svc("Lighting")
local Analytics = svc("RbxAnalyticsService")

local LocalPlayer = Players.LocalPlayer
local hiddenGui = gethui or get_hidden_gui or function()
    return LocalPlayer:WaitForChild("PlayerGui")
end
local request = request or http_request or (syn and syn.request) or (http and http.request)
local clipSet = setclipboard or toclipboard or (syn and syn.write_clipboard)
local clipGet = getclipboard

local rgb = Color3.fromRGB
local udim2 = UDim2.new
local offset = UDim2.fromOffset
local scale = UDim2.fromScale
local udim = UDim.new
local vec2 = Vector2.new
local clamp = math.clamp
local floor = math.floor
local max = math.max
local min = math.min

local MB1 = Enum.UserInputType.MouseButton1
local TOUCH = Enum.UserInputType.Touch
local MOVE = Enum.UserInputType.MouseMovement
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)

local Theme = {
    bg = rgb(7, 7, 9),
    pop = rgb(19, 19, 23),
    txt = rgb(230, 230, 236),
    sub = rgb(170, 170, 178),
    dim = rgb(112, 112, 122),
    faint = rgb(68, 68, 76),
    acc = rgb(200, 148, 232),
    ok = rgb(128, 214, 156),
    bad = rgb(255, 112, 118),
    warn = rgb(255, 198, 96),
}

local Alpha = {
    card = 0.958,
    edge = 0.935,
    hov = 0.972,
    ctl = 0.952,
    ctle = 0.925,
    ctlh = 0.932,
}

local FamilyPath = "rbxasset://fonts/families/BuilderSans.json"
local Fonts = {
    r = Font.new(FamilyPath, Enum.FontWeight.Regular),
    m = Font.new(FamilyPath, Enum.FontWeight.Medium),
    s = Font.new(FamilyPath, Enum.FontWeight.SemiBold),
    b = Font.new(FamilyPath, Enum.FontWeight.Bold),
    h = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold),
}

local Icons = {
    logo = 106124864132557,
    x = 116396312853810,
    check = 86817768619372,
    copy = 116378866141355,
    keyboard = 121978468376124,
    shield = 106509993556171,
    refresh = 106497040962250,
    clock = 136533241128438,
    load = 109698732019071,
    import = 87776530532335,
}

local function icon(name)
    local id = Icons[name]
    if id then
        return "rbxassetid://" .. id
    end
    if type(name) == "number" then
        return "rbxassetid://" .. name
    end
    return tostring(name or "")
end

local ThemeProps = { "BackgroundColor3", "TextColor3", "ImageColor3", "Color", "PlaceholderColor3" }

local ClassDefaults = {
    Frame = { BorderSizePixel = 0, BackgroundTransparency = 1 },
    CanvasGroup = { BorderSizePixel = 0, BackgroundTransparency = 1 },
    TextLabel = { BorderSizePixel = 0, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextSize = 14, Text = "", AutoLocalize = false },
    TextButton = { BorderSizePixel = 0, BackgroundTransparency = 1, AutoButtonColor = false, Text = "", TextSize = 14, AutoLocalize = false },
    TextBox = { BorderSizePixel = 0, BackgroundTransparency = 1, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, TextSize = 14, Text = "", AutoLocalize = false },
    ImageLabel = { BorderSizePixel = 0, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit },
    ImageButton = { BorderSizePixel = 0, BackgroundTransparency = 1, AutoButtonColor = false, ScaleType = Enum.ScaleType.Fit },
}

local TextClasses = { TextLabel = true, TextButton = true, TextBox = true }

local function New(class, props, themed)
    local object = Instance.new(class)
    local defaults = ClassDefaults[class]
    if defaults then
        for key, value in pairs(defaults) do
            object[key] = value
        end
    end
    if TextClasses[class] then
        object.FontFace = Fonts.s
        object.TextColor3 = Theme.txt
    end
    local parent
    if props then
        for key, value in pairs(props) do
            if key == "Parent" then
                parent = value
            else
                object[key] = value
            end
        end
    end
    if themed then
        for key, name in pairs(themed) do
            object[key] = Theme[name]
            object:SetAttribute("t_" .. key, name)
        end
    end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    return New("UICorner", { CornerRadius = udim(0, radius or 6), Parent = parent })
end

local function pill(parent)
    return New("UICorner", { CornerRadius = udim(1, 0), Parent = parent })
end

local function stroke(parent, transparency, color, themedName)
    local object = New("UIStroke", {
        Color = color or WHITE,
        Transparency = transparency or Alpha.edge,
        Thickness = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
    if themedName then
        object.Color = Theme[themedName]
        object:SetAttribute("t_Color", themedName)
    end
    return object
end

local function padding(parent, left, right, top, bottom)
    return New("UIPadding", {
        PaddingLeft = udim(0, left or 0),
        PaddingRight = udim(0, right or 0),
        PaddingTop = udim(0, top or 0),
        PaddingBottom = udim(0, bottom or 0),
        Parent = parent,
    })
end

local function vlist(parent, gap, align)
    return New("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = udim(0, gap or 0),
        HorizontalAlignment = align or Enum.HorizontalAlignment.Left,
        Parent = parent,
    })
end

local function hlist(parent, gap, align)
    return New("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = udim(0, gap or 0),
        HorizontalAlignment = align or Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Parent = parent,
    })
end

local tweenCache = {}
local function tween(object, props, time, style)
    time = time or 0.16
    style = style or Enum.EasingStyle.Quint
    local cacheKey = style.Name .. time
    local info = tweenCache[cacheKey]
    if not info then
        info = TweenInfo.new(time, style, Enum.EasingDirection.Out)
        tweenCache[cacheKey] = info
    end
    local created = TweenService:Create(object, info, props)
    created:Play()
    return created
end

local function trim(value)
    local text = tostring(value or "")
    text = text:gsub("[%c]", "")
    text = text:gsub("^%s+", "")
    text = text:gsub("%s+$", "")
    return text
end

local function parseColor(value)
    if typeof(value) == "Color3" then
        return value
    end
    if type(value) ~= "string" then
        return nil
    end
    local hex = value:gsub("[^%x]", "")
    if #hex ~= 6 then
        return nil
    end
    return rgb(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16))
end

local function getHwid()
    if type(gethwid) == "function" then
        local ok, value = pcall(gethwid)
        if ok and type(value) == "string" and value ~= "" then
            return value
        end
    end
    local ok, value = pcall(function()
        return Analytics:GetClientId()
    end)
    if ok and type(value) == "string" and value ~= "" then
        return value
    end
    return tostring(LocalPlayer.UserId)
end

local function jsonEncode(value)
    local ok, result = pcall(HttpService.JSONEncode, HttpService, value)
    return ok and result or nil
end

local function jsonDecode(value)
    if type(value) ~= "string" or value == "" then
        return nil
    end
    local ok, result = pcall(HttpService.JSONDecode, HttpService, value)
    if ok and type(result) == "table" then
        return result
    end
    return nil
end

local fs = {}

function fs.dir(path)
    local current = ""
    for part in string.gmatch(path, "[^/\\]+") do
        current = current == "" and part or (current .. "/" .. part)
        local ok, has = pcall(isfolder, current)
        if ok and not has then
            pcall(makefolder, current)
        end
    end
end

function fs.has(path)
    local ok, has = pcall(isfile, path)
    return ok and has == true
end

function fs.read(path)
    if not fs.has(path) then
        return nil
    end
    local ok, data = pcall(readfile, path)
    if ok and type(data) == "string" then
        return data
    end
    return nil
end

function fs.write(path, data)
    return (pcall(writefile, path, data))
end

function fs.del(path)
    if fs.has(path) then
        pcall(delfile, path)
    end
end

local Maid = {}
Maid.__index = Maid

function Maid.new()
    return setmetatable({}, Maid)
end

function Maid:add(item)
    self[#self + 1] = item
    return item
end

function Maid:clean()
    for index = #self, 1, -1 do
        local item = self[index]
        self[index] = nil
        local kind = typeof(item)
        if kind == "RBXScriptConnection" then
            item:Disconnect()
        elseif kind == "Instance" then
            item:Destroy()
        elseif kind == "function" then
            pcall(item)
        elseif kind == "thread" then
            pcall(task.cancel, item)
        end
    end
end

local TRUE_WORDS = { ["true"] = true, valid = true, ok = true, ["1"] = true, success = true, yes = true }

local function defaultParse(body)
    local decoded = jsonDecode(body)
    if decoded then
        local flag = decoded.valid
        if flag == nil then
            flag = decoded.success
        end
        if flag == nil then
            flag = decoded.ok
        end
        if type(flag) == "string" then
            flag = TRUE_WORDS[flag:lower()] == true
        end
        local message = decoded.message or decoded.msg or decoded.error
        local expires = tonumber(decoded.expires or decoded.expiry or decoded.expires_at)
        return flag == true, message ~= nil and tostring(message) or nil, { expires = expires, raw = decoded }
    end
    return TRUE_WORDS[trim(body):lower()] == true, nil, nil
end

local Lib = { version = "1.0.0", theme = Theme }
local Win = {}
Win.__index = Win

local WIDTH = 380

-- verification -------------------------------------------------------------

function Win:_verify(key)
    local opts = self.opts

    if opts.validate then
        local ok, result, message, info = pcall(opts.validate, key)
        if not ok then
            return false, "Validation error", nil
        end
        if type(message) == "table" then
            info, message = message, nil
        end
        return result == true, type(message) == "string" and message or nil, type(info) == "table" and info or nil
    end

    if opts.keys then
        local insensitive = opts.casesensitive == false
        local want = insensitive and key:lower() or key
        for _, entry in ipairs(opts.keys) do
            local candidate = tostring(entry)
            if insensitive then
                candidate = candidate:lower()
            end
            if candidate == want then
                return true, nil, nil
            end
        end
        return false, "Invalid key", nil
    end

    local http = opts.http
    if not request then
        return false, "Executor has no request function", nil
    end

    local hwid = self.hwid
    local function sub(text)
        if type(text) ~= "string" then
            return text
        end
        text = text:gsub("{key}", function()
            return key
        end)
        text = text:gsub("{hwid}", function()
            return hwid
        end)
        return text
    end

    local url = http.url:gsub("{key}", function()
        return HttpService:UrlEncode(key)
    end)
    url = url:gsub("{hwid}", function()
        return HttpService:UrlEncode(hwid)
    end)

    local headers = {}
    if type(http.headers) == "table" then
        for name, value in pairs(http.headers) do
            headers[name] = sub(value)
        end
    end

    local body = http.body
    if type(body) == "function" then
        body = body(key, hwid)
    end
    if type(body) == "table" then
        body = jsonEncode(body)
        if headers["Content-Type"] == nil then
            headers["Content-Type"] = "application/json"
        end
    else
        body = sub(body)
    end

    local method = (http.method or (body and "POST" or "GET")):upper()
    local payload = { Url = url, Method = method, Headers = headers }
    if body and method ~= "GET" then
        payload.Body = body
    end

    local ok, response = pcall(request, payload)
    if not ok or type(response) ~= "table" then
        return false, "Server is not responding", nil
    end

    local status = tonumber(response.StatusCode or response.Status)
    if status == 429 then
        return false, "Too many requests, try later", nil
    end
    if status and status >= 500 then
        return false, "Server error (" .. status .. ")", nil
    end

    local parse = http.parse or defaultParse
    local parsed, result, message, info = pcall(parse, response.Body, status)
    if not parsed then
        return false, "Bad server response", nil
    end
    if type(message) == "table" then
        info, message = message, nil
    end
    return result == true, type(message) == "string" and message or nil, type(info) == "table" and info or nil
end

function Win:_check(key)
    local timeout = tonumber(self.opts.timeout) or 10
    local result
    local worker = task.spawn(function()
        result = table.pack(self:_verify(key))
    end)
    local started = os.clock()
    while result == nil and os.clock() - started < timeout and not self.dead do
        task.wait(0.05)
    end
    if result == nil then
        pcall(task.cancel, worker)
        return false, "Request timed out", nil
    end
    local ok, message, info = result[1], result[2], result[3]
    if ok and info and tonumber(info.expires) and tonumber(info.expires) <= os.time() then
        return false, "Key expired", nil
    end
    return ok == true, message, info
end

-- storage ------------------------------------------------------------------

function Win:_path()
    return self.dir .. "/" .. (self.opts.file or "key.json")
end

function Win:_loadsaved()
    local data = jsonDecode(fs.read(self:_path()))
    if not data or type(data.key) ~= "string" or data.key == "" then
        return nil
    end
    if data.hwid ~= self.hwid then
        return nil
    end
    if tonumber(data.expires) and tonumber(data.expires) <= os.time() then
        return nil
    end
    return data
end

function Win:_save(key, info)
    local encoded = jsonEncode({
        key = key,
        hwid = self.hwid,
        saved = os.time(),
        expires = info and tonumber(info.expires) or nil,
    })
    if encoded then
        fs.write(self:_path(), encoded)
    end
end

function Win:_forget()
    fs.del(self:_path())
end

-- ui helpers ---------------------------------------------------------------

function Win:status(text, kind)
    if self.dead then
        return
    end
    local label = self.ui.status
    label.Text = tostring(text or "")
    tween(label, { TextColor3 = Theme[kind or "dim"] or Theme.dim }, 0.14, Enum.EasingStyle.Quad)
end

function Win:_setbtn(iconName, text, colorName)
    if self.dead then
        return
    end
    local ui = self.ui
    ui.btnIcon.Image = icon(iconName)
    ui.btnText.Text = text
    local color = Theme[colorName or "acc"] or Theme.acc
    tween(ui.btnText, { TextColor3 = color }, 0.14, Enum.EasingStyle.Quad)
    tween(ui.btnIcon, { ImageColor3 = color }, 0.14, Enum.EasingStyle.Quad)
end

function Win:notify(text, kind, duration)
    if self.dead then
        return
    end
    local toasts = self.ui.toasts
    local colorName = (kind == "ok" or kind == "bad" or kind == "warn") and kind or "acc"
    local iconName = kind == "ok" and "check" or (kind == "bad" and "x" or (kind == "warn" and "shield" or "logo"))

    local group = New("CanvasGroup", {
        Size = offset(0, 0),
        AutomaticSize = Enum.AutomaticSize.XY,
        GroupTransparency = 1,
        LayoutOrder = self.toastN,
        Parent = toasts,
    })
    self.toastN = self.toastN + 1
    local bar = New("Frame", {
        Size = offset(0, 0),
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = rgb(12, 20, 25),
        BackgroundTransparency = 0.12,
        Parent = group,
    })
    pill(bar)
    stroke(bar, 0.9)
    padding(bar, 12, 14, 8, 8)
    hlist(bar, 8)
    New("ImageLabel", {
        Size = offset(16, 16),
        Image = icon(iconName),
        ImageColor3 = Theme[colorName],
        LayoutOrder = 1,
        Parent = bar,
    })
    New("TextLabel", {
        Size = offset(0, 18),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = tostring(text),
        TextSize = 13,
        LayoutOrder = 2,
        Parent = bar,
    })

    local live = self.toastList
    live[#live + 1] = group
    while #live > 5 do
        local oldest = table.remove(live, 1)
        oldest:Destroy()
    end

    tween(group, { GroupTransparency = 0 }, 0.22, Enum.EasingStyle.Quad)
    task.delay(duration or 3, function()
        if group.Parent == nil then
            return
        end
        local fade = tween(group, { GroupTransparency = 1 }, 0.3, Enum.EasingStyle.Quad)
        fade.Completed:Once(function()
            local index = table.find(live, group)
            if index then
                table.remove(live, index)
            end
            group:Destroy()
        end)
    end)
end

function Win:_shake()
    if self.dead or self.shaking then
        return
    end
    self.shaking = true
    local cv = self.ui.cv
    task.spawn(function()
        local steps = { 8, -8, 5, -5, 2, 0 }
        for _, x in ipairs(steps) do
            if self.dead then
                return
            end
            tween(cv, { Position = udim2(0.5, x, 0.5, 0) }, 0.05, Enum.EasingStyle.Sine)
            task.wait(0.05)
        end
        self.shaking = false
    end)
end

function Win:show()
    if self.shown or self.dead then
        return
    end
    self.shown = true
    local ui = self.ui
    ui.holder.Visible = true
    ui.dim.Visible = true
    ui.modal.Visible = true
    tween(ui.dim, { BackgroundTransparency = 0.5 }, 0.25, Enum.EasingStyle.Quad)
    tween(ui.cv, { GroupTransparency = 0 }, 0.22, Enum.EasingStyle.Quad)
    tween(ui.pop, { Scale = 1 }, 0.28)
    if ui.shadow then
        tween(ui.shadow, { Transparency = 0.5 }, 0.25, Enum.EasingStyle.Quad)
    end
    if self.blur then
        tween(self.blur, { Size = 14 }, 0.3, Enum.EasingStyle.Quad)
    end
    task.delay(0.3, function()
        if not self.dead and not self.valid and not UIS.TouchEnabled then
            ui.box:CaptureFocus()
        end
    end)
end

function Win:_hide()
    if self.dead or not self.shown or self.hidden then
        return
    end
    self.hidden = true
    local ui = self.ui
    local focused = UIS:GetFocusedTextBox()
    if focused == ui.box then
        ui.box:ReleaseFocus()
    end
    ui.cv.Interactable = false
    tween(ui.dim, { BackgroundTransparency = 1 }, 0.25, Enum.EasingStyle.Quad)
    tween(ui.cv, { GroupTransparency = 1 }, 0.2, Enum.EasingStyle.Quad)
    tween(ui.pop, { Scale = 0.96 }, 0.22)
    if ui.shadow then
        tween(ui.shadow, { Transparency = 1 }, 0.2, Enum.EasingStyle.Quad)
    end
    if self.blur then
        tween(self.blur, { Size = 0 }, 0.25, Enum.EasingStyle.Quad)
    end
    task.delay(0.28, function()
        if self.dead then
            return
        end
        ui.holder.Visible = false
        ui.dim.Visible = false
        ui.modal.Visible = false
    end)
end

-- state --------------------------------------------------------------------

function Win:_resolve(key)
    if self.finished then
        return
    end
    self.finished = true
    local waiters = self.waiters
    self.waiters = {}
    for _, thread in ipairs(waiters) do
        task.spawn(thread, key)
    end
end

function Win:wait()
    if self.finished then
        return self.valid and self.key or nil
    end
    self.waiters[#self.waiters + 1] = coroutine.running()
    return coroutine.yield()
end

function Win:onsuccess(callback)
    if type(callback) ~= "function" then
        return self
    end
    if self.valid then
        task.spawn(callback, self.key, self.info)
    else
        self.cbs[#self.cbs + 1] = callback
    end
    return self
end

function Win:_accept(key, info, silent)
    if self.valid or self.dead then
        return
    end
    self.valid = true
    self.key = key
    self.info = info
    self.busy = false

    if self.opts.remember ~= false then
        self:_save(key, info)
    end

    self:status("Key accepted", "ok")
    self:_setbtn("check", "Key accepted", "ok")
    self:notify(silent and "Saved key accepted" or "Key accepted", "ok", 2.5)
    if info and tonumber(info.expires) then
        self:notify("Valid until " .. os.date("%Y-%m-%d %H:%M", tonumber(info.expires)), nil, 3.5)
    end

    self:_resolve(key)

    local callbacks = self.cbs
    self.cbs = {}
    if type(self.opts.onsuccess) == "function" then
        task.spawn(self.opts.onsuccess, key, info)
    end
    for _, callback in ipairs(callbacks) do
        task.spawn(callback, key, info)
    end

    local delay = silent and 0 or (tonumber(self.opts.closedelay) or 0.7)
    task.delay(delay, function()
        self:_hide()
    end)
    task.delay(delay + 4, function()
        self:destroy()
    end)
end

function Win:_lockout()
    local cooldown = tonumber(self.opts.cooldown) or 30
    local untilTime = os.clock() + cooldown
    self.locked = true
    self.ui.box.TextEditable = false
    task.spawn(function()
        while not self.dead and os.clock() < untilTime do
            self:status("Too many attempts, wait " .. math.ceil(untilTime - os.clock()) .. "s", "bad")
            task.wait(0.25)
        end
        if self.dead then
            return
        end
        self.locked = false
        self.attempts = 0
        self.ui.box.TextEditable = true
        self:status("You can try again", "dim")
    end)
end

function Win:submit(raw)
    if self.dead or self.valid or self.busy or self.locked then
        return
    end
    local key = trim(raw ~= nil and raw or self.ui.box.Text)
    if key == "" then
        self:status("Enter a key first", "warn")
        self:_shake()
        return
    end

    self.busy = true
    self:status("Checking key", "sub")
    self:_setbtn("refresh", "Checking", "sub")

    task.spawn(function()
        local ok, message, info = self:_check(key)
        if self.dead then
            return
        end
        self.busy = false
        if ok then
            self:_accept(key, info, false)
            return
        end

        self.attempts = self.attempts + 1
        self:_setbtn("keyboard", "Check key", "acc")
        self:status(message or "Invalid key", "bad")
        self:_shake()
        if type(self.opts.onfail) == "function" then
            task.spawn(self.opts.onfail, key, message)
        end
        if self.attempts >= (tonumber(self.opts.attempts) or 5) then
            self:_lockout()
        end
    end)
end

function Win:close()
    if self.dead or self.valid then
        return
    end
    self:_hide()
    if type(self.opts.onclose) == "function" then
        task.spawn(self.opts.onclose)
    end
    task.delay(0.3, function()
        self:destroy()
    end)
end

function Win:destroy()
    if self.dead then
        return
    end
    self.dead = true
    self:_resolve(self.valid and self.key or nil)
    self.md:clean()
    if self.blur then
        self.blur:Destroy()
        self.blur = nil
    end
    if self.gui then
        self.gui:Destroy()
        self.gui = nil
    end
    if env.polar_keylib_win == self then
        env.polar_keylib_win = nil
    end
end

function Win:settheme(name, color)
    if Theme[name] == nil or typeof(color) ~= "Color3" then
        return
    end
    Theme[name] = color
    local gui = self.gui
    if not gui then
        return
    end
    for _, object in ipairs(gui:GetDescendants()) do
        for _, prop in ipairs(ThemeProps) do
            if object:GetAttribute("t_" .. prop) == name then
                object[prop] = color
            end
        end
    end
end

-- window -------------------------------------------------------------------

local function button(parent, height, order)
    local object = New("TextButton", {
        Size = udim2(1, 0, 0, height),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = Alpha.card,
        LayoutOrder = order or 0,
        Parent = parent,
    })
    corner(object, 7)
    local edge = stroke(object, Alpha.edge)
    local content = New("Frame", {
        AnchorPoint = vec2(0.5, 0.5),
        Position = scale(0.5, 0.5),
        Size = offset(0, 20),
        AutomaticSize = Enum.AutomaticSize.X,
        Parent = object,
    })
    hlist(content, 7, Enum.HorizontalAlignment.Center)
    return object, edge, content
end

function Lib:window(opts)
    opts = type(opts) == "table" and opts or {}
    assert(opts.validate or opts.keys or (opts.http and opts.http.url), "KeyLib: pass validate, keys or http.url")

    local previous = env.polar_keylib_win
    if previous and type(previous.destroy) == "function" then
        pcall(previous.destroy, previous)
    end

    local accent = parseColor(opts.accent)
    if accent then
        Theme.acc = accent
    end

    local self = setmetatable({
        opts = opts,
        md = Maid.new(),
        waiters = {},
        cbs = {},
        toastList = {},
        toastN = 0,
        attempts = 0,
        hwid = getHwid(),
        dir = opts.folder or "polar/keys",
        ui = {},
    }, Win)
    env.polar_keylib_win = self
    fs.dir(self.dir)

    local ui = self.ui
    local brand = opts.title or "polar"

    local gui = New("ScreenGui", {
        Name = HttpService:GenerateGUID(false),
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 10001,
        AutoLocalize = false,
    })
    self.gui = gui

    if opts.blur ~= false then
        self.blur = New("BlurEffect", { Name = HttpService:GenerateGUID(false), Size = 0, Parent = Lighting })
    end

    ui.dim = New("TextButton", {
        Size = scale(1, 1),
        BackgroundColor3 = BLACK,
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = 1,
        Parent = gui,
    })
    ui.modal = New("TextButton", { Modal = true, Size = offset(0, 0), Visible = false, Parent = gui })

    local holder = New("Frame", {
        AnchorPoint = vec2(0.5, 0.5),
        Position = scale(0.5, 0.5),
        Size = offset(WIDTH, 220),
        Visible = false,
        ZIndex = 5,
        Parent = gui,
    })
    local fit = New("UIScale", { Parent = holder })
    ui.holder = holder

    local shadowHost = New("Frame", {
        Size = scale(1, 1),
        ZIndex = 0,
        Parent = holder,
    })
    corner(shadowHost, 10)
    local madeShadow, shadow = pcall(Instance.new, "UIShadow")
    if madeShadow and shadow then
        shadow.Color = BLACK
        shadow.Transparency = 1
        shadow.BlurRadius = udim(0, 26)
        shadow.Offset = offset(0, 6)
        shadow.Spread = offset(2, 2)
        shadow.ShowBehindParent = false
        shadow.Parent = shadowHost
        ui.shadow = shadow
    end

    local cv = New("CanvasGroup", {
        AnchorPoint = vec2(0.5, 0.5),
        Position = scale(0.5, 0.5),
        Size = scale(1, 1),
        GroupTransparency = 1,
        Parent = holder,
    })
    ui.cv = cv
    ui.pop = New("UIScale", { Scale = 0.94, Parent = cv })

    local root = New("Frame", {
        Size = scale(1, 1),
        BackgroundTransparency = 0.06,
        Parent = cv,
    }, { BackgroundColor3 = "bg" })
    corner(root, 10)
    stroke(root, Alpha.edge)

    -- top bar
    local top = New("Frame", { Size = udim2(1, 0, 0, 40), ClipsDescendants = true, Parent = root })
    local sheen = New("Frame", {
        Size = udim2(1, 0, 1, 12),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = 0.976,
        Parent = top,
    })
    corner(sheen, 10)
    New("Frame", {
        Position = offset(0, 40),
        Size = udim2(1, 0, 0, 1),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = 0.94,
        Parent = root,
    })
    local drag = New("TextButton", { Size = scale(1, 1), Parent = top })

    local brandRow = New("Frame", {
        Position = offset(14, 0),
        Size = offset(0, 40),
        AutomaticSize = Enum.AutomaticSize.X,
        Parent = top,
    })
    hlist(brandRow, 8)
    if opts.logo then
        New("ImageLabel", {
            Size = offset(opts.logow or 24, 24),
            Image = icon(opts.logo),
            LayoutOrder = 1,
            Parent = brandRow,
        })
    else
        New("TextLabel", {
            Size = offset(0, 40),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = brand,
            FontFace = Fonts.b,
            TextSize = 15,
            LayoutOrder = 1,
            Parent = brandRow,
        })
    end
    New("TextLabel", {
        Size = offset(0, 40),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = "key system",
        TextSize = 12,
        LayoutOrder = 2,
        Parent = brandRow,
    }, { TextColor3 = "dim" })

    local closeBtn = New("ImageButton", {
        AnchorPoint = vec2(1, 0.5),
        Position = udim2(1, -10, 0, 20),
        Size = offset(22, 22),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = 1,
        Parent = top,
    })
    corner(closeBtn, 5)
    local closeIcon = New("ImageLabel", {
        AnchorPoint = vec2(0.5, 0.5),
        Position = scale(0.5, 0.5),
        Size = offset(13, 13),
        Image = icon("x"),
        Parent = closeBtn,
    }, { ImageColor3 = "dim" })
    self.md:add(closeBtn.MouseEnter:Connect(function()
        tween(closeBtn, { BackgroundTransparency = Alpha.ctl }, 0.1)
        tween(closeIcon, { ImageColor3 = Theme.txt }, 0.1)
    end))
    self.md:add(closeBtn.MouseLeave:Connect(function()
        tween(closeBtn, { BackgroundTransparency = 1 }, 0.1)
        tween(closeIcon, { ImageColor3 = Theme.dim }, 0.1)
    end))
    self.md:add(closeBtn.MouseButton1Click:Connect(function()
        self:close()
    end))

    -- body
    local body = New("Frame", {
        Position = offset(0, 41),
        Size = udim2(1, 0, 1, -41),
        Parent = root,
    })
    padding(body, 16, 16, 16, 16)
    local list = vlist(body, 10)

    local head = New("Frame", {
        Size = udim2(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = 1,
        Parent = body,
    })
    vlist(head, 4)
    New("TextLabel", {
        Size = udim2(1, 0, 0, 22),
        Text = opts.heading or "Enter your key",
        FontFace = Fonts.h,
        TextSize = 17,
        LayoutOrder = 1,
        Parent = head,
    })
    New("TextLabel", {
        Size = udim2(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = opts.subtitle or "A valid key is required to load the script.",
        FontFace = Fonts.m,
        TextSize = 13,
        TextWrapped = true,
        LayoutOrder = 2,
        Parent = head,
    }, { TextColor3 = "dim" })

    -- input
    local inputRow = New("Frame", {
        Size = udim2(1, 0, 0, 38),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = Alpha.ctl,
        LayoutOrder = 2,
        Parent = body,
    })
    corner(inputRow, 7)
    local inputEdge = stroke(inputRow, Alpha.ctle)
    New("ImageLabel", {
        AnchorPoint = vec2(0, 0.5),
        Position = udim2(0, 12, 0.5, 0),
        Size = offset(14, 14),
        Image = icon("keyboard"),
    }, { ImageColor3 = "dim" }).Parent = inputRow

    local canPaste = type(clipGet) == "function"
    local box = New("TextBox", {
        Position = offset(34, 0),
        Size = udim2(1, -(34 + (canPaste and 40 or 12)), 1, 0),
        Text = "",
        PlaceholderText = opts.placeholder or "Paste your key here",
        TextSize = 13,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ClipsDescendants = true,
        Parent = inputRow,
    }, { PlaceholderColor3 = "dim" })
    ui.box = box

    if canPaste then
        local paste = New("ImageButton", {
            AnchorPoint = vec2(1, 0.5),
            Position = udim2(1, -7, 0.5, 0),
            Size = offset(24, 24),
            BackgroundColor3 = WHITE,
            BackgroundTransparency = 1,
            Parent = inputRow,
        })
        corner(paste, 5)
        local pasteIcon = New("ImageLabel", {
            AnchorPoint = vec2(0.5, 0.5),
            Position = scale(0.5, 0.5),
            Size = offset(13, 13),
            Image = icon("import"),
            Parent = paste,
        }, { ImageColor3 = "dim" })
        self.md:add(paste.MouseEnter:Connect(function()
            tween(paste, { BackgroundTransparency = Alpha.ctl }, 0.1)
            tween(pasteIcon, { ImageColor3 = Theme.txt }, 0.1)
        end))
        self.md:add(paste.MouseLeave:Connect(function()
            tween(paste, { BackgroundTransparency = 1 }, 0.1)
            tween(pasteIcon, { ImageColor3 = Theme.dim }, 0.1)
        end))
        self.md:add(paste.MouseButton1Click:Connect(function()
            if self.locked or self.valid then
                return
            end
            local ok, text = pcall(clipGet)
            text = ok and trim(text) or ""
            if text == "" then
                self:notify("Clipboard is empty", "warn")
                return
            end
            box.Text = text
            self:status("Key pasted", "sub")
        end))
    end

    self.md:add(box.Focused:Connect(function()
        tween(inputEdge, { Color = Theme.acc, Transparency = 0.5 }, 0.14, Enum.EasingStyle.Quad)
    end))
    self.md:add(box.FocusLost:Connect(function(enterPressed)
        tween(inputEdge, { Color = WHITE, Transparency = Alpha.ctle }, 0.14, Enum.EasingStyle.Quad)
        if enterPressed then
            self:submit(box.Text)
        end
    end))

    -- status
    ui.status = New("TextLabel", {
        Size = udim2(1, 0, 0, 16),
        Text = opts.hint or "Waiting for key",
        FontFace = Fonts.m,
        TextSize = 12,
        TextTruncate = Enum.TextTruncate.AtEnd,
        LayoutOrder = 3,
        Parent = body,
    }, { TextColor3 = "dim" })

    -- check button
    local checkBtn, checkEdge, checkContent = button(body, 34, 4)
    checkBtn.BackgroundColor3 = Theme.acc
    checkBtn.BackgroundTransparency = 0.88
    checkBtn:SetAttribute("t_BackgroundColor3", "acc")
    checkEdge.Color = Theme.acc
    checkEdge.Transparency = 0.6
    checkEdge:SetAttribute("t_Color", "acc")
    ui.btnIcon = New("ImageLabel", {
        Size = offset(14, 14),
        Image = icon("keyboard"),
        LayoutOrder = 1,
        Parent = checkContent,
    }, { ImageColor3 = "acc" })
    ui.btnText = New("TextLabel", {
        Size = offset(0, 20),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = "Check key",
        TextSize = 13,
        LayoutOrder = 2,
        Parent = checkContent,
    }, { TextColor3 = "acc" })
    self.md:add(checkBtn.MouseEnter:Connect(function()
        if not self.valid then
            tween(checkBtn, { BackgroundTransparency = 0.78 }, 0.12)
        end
    end))
    self.md:add(checkBtn.MouseLeave:Connect(function()
        if not self.valid then
            tween(checkBtn, { BackgroundTransparency = 0.88 }, 0.12)
        end
    end))
    self.md:add(checkBtn.MouseButton1Click:Connect(function()
        self:submit(box.Text)
    end))

    -- links
    local links = type(opts.links) == "table" and opts.links or {}
    if #links > 0 then
        local row = New("Frame", { Size = udim2(1, 0, 0, 30), LayoutOrder = 5, Parent = body })
        local count = #links
        local gap = 6
        hlist(row, gap)
        for index, link in ipairs(links) do
            local linkBtn, _, linkContent = button(row, 30, index)
            linkBtn.Size = udim2(1 / count, -gap * (count - 1) / count, 0, 30)
            New("ImageLabel", {
                Size = offset(12, 12),
                Image = icon(link.icon or "copy"),
                LayoutOrder = 1,
                Parent = linkContent,
            }, { ImageColor3 = "sub" })
            New("TextLabel", {
                Size = offset(0, 20),
                AutomaticSize = Enum.AutomaticSize.X,
                Text = tostring(link.name or "Link"),
                TextSize = 13,
                LayoutOrder = 2,
                Parent = linkContent,
            }, { TextColor3 = "sub" })
            self.md:add(linkBtn.MouseEnter:Connect(function()
                tween(linkBtn, { BackgroundTransparency = Alpha.ctlh }, 0.12)
            end))
            self.md:add(linkBtn.MouseLeave:Connect(function()
                tween(linkBtn, { BackgroundTransparency = Alpha.card }, 0.12)
            end))
            self.md:add(linkBtn.MouseButton1Click:Connect(function()
                local url = tostring(link.url or "")
                if url == "" then
                    return
                end
                if clipSet and pcall(clipSet, url) then
                    self:notify(tostring(link.name or "Link") .. " link copied", "ok")
                else
                    self:notify(url, "warn", 8)
                end
            end))
        end
    end

    -- toasts
    ui.toasts = New("Frame", {
        AnchorPoint = vec2(0.5, 0),
        Position = udim2(0.5, 0, 0, 18),
        Size = offset(0, 0),
        AutomaticSize = Enum.AutomaticSize.XY,
        ZIndex = 20,
        Parent = gui,
    })
    vlist(ui.toasts, 8, Enum.HorizontalAlignment.Center)

    -- layout fitting
    local function refit()
        local factor = fit.Scale * ui.pop.Scale
        if factor <= 0 then
            factor = 1
        end
        local height = 41 + 32 + floor(list.AbsoluteContentSize.Y / factor + 0.5)
        holder.Size = offset(WIDTH, height)
    end

    local function rescale()
        local view = gui.AbsoluteSize
        if view.X <= 0 or view.Y <= 0 then
            local camera = workspace.CurrentCamera
            view = camera and camera.ViewportSize or vec2(1280, 720)
        end
        local byWidth = (view.X - 24) / WIDTH
        local byHeight = (view.Y - 24) / max(holder.Size.Y.Offset, 1)
        fit.Scale = clamp(min(byWidth, byHeight, 1), 0.5, 1)
    end

    self.md:add(list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(refit))
    self.md:add(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        rescale()
        refit()
    end))
    rescale()
    refit()

    -- spinner
    self.md:add(RunService.Heartbeat:Connect(function(dt)
        if self.busy and not self.valid then
            ui.btnIcon.Rotation = (ui.btnIcon.Rotation + 360 * dt) % 360
        elseif ui.btnIcon.Rotation ~= 0 then
            ui.btnIcon.Rotation = 0
        end
    end))

    -- dragging
    self.md:add(drag.InputBegan:Connect(function(input)
        local kind = input.UserInputType
        if kind ~= MB1 and kind ~= TOUCH then
            return
        end
        local start = vec2(input.Position.X, input.Position.Y)
        local origin = holder.Position
        local moveCon, endCon
        moveCon = UIS.InputChanged:Connect(function(moved)
            if moved.UserInputType == MOVE or (kind == TOUCH and moved == input) then
                local delta = vec2(moved.Position.X, moved.Position.Y) - start
                local view = gui.AbsoluteSize
                local x = clamp(origin.X.Offset + delta.X, -view.X / 2 + 60, view.X / 2 - 60)
                local y = clamp(origin.Y.Offset + delta.Y, -view.Y / 2 + 40, view.Y / 2 - 40)
                holder.Position = udim2(origin.X.Scale, x, origin.Y.Scale, y)
            end
        end)
        endCon = UIS.InputEnded:Connect(function(ended)
            if ended == input or (kind == MB1 and ended.UserInputType == MB1) then
                moveCon:Disconnect()
                endCon:Disconnect()
            end
        end)
        self.md:add(moveCon)
        self.md:add(endCon)
    end))

    if protect_gui then
        pcall(protect_gui, gui)
    end
    gui.Parent = hiddenGui()

    -- start: silent check of a remembered key, window only when it fails
    local saved = opts.remember ~= false and self:_loadsaved() or nil
    if saved then
        self.busy = true
        task.spawn(function()
            local ok, message, info = self:_check(saved.key)
            if self.dead then
                return
            end
            self.busy = false
            if ok then
                self:_accept(saved.key, info, true)
            else
                self:_forget()
                self:show()
                self:status(message and ("Saved key rejected: " .. message) or "Saved key is no longer valid", "warn")
            end
        end)
    else
        self:show()
    end

    return self
end

return Lib