require "import"
import "android.app.*"
import "android.os.*"
import "android.widget.*"
import "android.view.*"
import "android.graphics.*"
import "android.graphics.drawable.*"
import "android.content.pm.*"
import "android.content.*"
import "http"
import "cjson"

activity.setTitle("清河邨往來上水")
-- 鎖定直屏，避免轉橫屏後看不到下面
activity.setRequestedOrientation(ActivityInfo.SCREEN_ORIENTATION_PORTRAIT)

local isReturn = false

-- 一個路線區塊：路線號 + 上車站 + 首班/下一班到站時間
local function routeBlock(route, locId, eta1Id, eta2Id, blockId, visible)
    return {
        LinearLayout,
        id = blockId,
        orientation = "vertical",
        layout_width = "fill",
        layout_height = "wrap",
        visibility = visible and "visible" or "gone",
        {
            View,
            layout_width = "fill",
            layout_height = "2dp",
            backgroundColor = "#FFCC00",
            layout_marginTop = "16dp",
            layout_marginBottom = "16dp",
        },
        {
            LinearLayout,
            orientation = "horizontal",
            layout_width = "fill",
            layout_height = "wrap",
            gravity = "center_vertical",
            layout_marginBottom = "6dp",
            {
                LinearLayout,
                orientation = "vertical",
                layout_width = "0dp",
                layout_weight = "1",
                layout_height = "wrap",
                {
                    TextView,
                    text = route,
                    textSize = "32dp",
                    textColor = "#FFFFFF",
                    singleLine = "true",
                },
                {
                    TextView,
                    id = locId,
                    text = "",
                    textSize = "17dp",
                    textColor = "#888888",
                    layout_marginTop = "2dp",
                    singleLine = "true",
                }
            },
            {
                TextView,
                id = eta1Id,
                text = "查詢中",
                textSize = "34dp",
                textColor = "#00FF00",
                gravity = "center_vertical|right",
                singleLine = "true",
            }
        },
        {
            LinearLayout,
            orientation = "horizontal",
            layout_width = "fill",
            layout_height = "wrap",
            gravity = "center_vertical",
            {
                TextView,
                text = "下一班",
                textSize = "22dp",
                textColor = "#AAAAAA",
                layout_weight = "1",
                singleLine = "true",
            },
            {
                TextView,
                id = eta2Id,
                text = "--",
                textSize = "29dp",
                textColor = "#88FF88",
                gravity = "center_vertical|right",
                singleLine = "true",
            }
        }
    }
end

layout = {
    FrameLayout,
    layout_width = "fill",
    layout_height = "fill",
    backgroundColor = "#000000",
    {
        ScrollView,
        layout_width = "fill",
        layout_height = "fill",
        {
        LinearLayout,
        orientation = "vertical",
        layout_width = "fill",
        layout_height = "wrap",
        padding = "15dp",
        paddingBottom = "110dp",
        {
            LinearLayout,
            orientation = "horizontal",
            layout_width = "fill",
            layout_height = "wrap",
            gravity = "center_horizontal|center_vertical",
            layout_marginTop = "10dp",
            layout_marginBottom = "6dp",
            {
                TextView,
                id = "tv_arrow",
                text = "往",
                textSize = "22dp",
                textColor = "#AAAAAA",
                textStyle = "bold",
                layout_marginRight = "8dp",
                layout_marginBottom = "4dp",
            },
            {
                TextView,
                id = "tv_title_dest",
                text = "上水/天平",
                textSize = "38dp",
                textColor = "#FFFFFF",
                textStyle = "bold",
                singleLine = "true",
            }
        },
        -- 270：全日雙向，翠麗花園 <-> 太平，經清河邨、上水站
        routeBlock("270", "tv_loc_270", "tv_eta_270_1", "tv_eta_270_2", "layout_270", true),
        -- 277E：去程專用，清河邨總站往天平
        routeBlock("277E", "tv_loc_277e", "tv_eta_277e_1", "tv_eta_277e_2", "layout_277e", true),
        -- 70K：回程專用，龍豐花園往清河
        routeBlock("70K", "tv_loc_70k", "tv_eta_70k_1", "tv_eta_70k_2", "layout_70k", false),
        -- 273B 放最底：只限平日繁忙時間單向
        routeBlock("273B", "tv_loc_273b", "tv_eta_273b_1", "tv_eta_273b_2", "layout_273b", true),
        {
            LinearLayout,
            orientation = "vertical",
            layout_width = "fill",
            layout_height = "wrap",
            gravity = "center",
            layout_marginTop = "28dp",
            {
                TextView,
                id = "tv_status",
                text = "",
                textSize = "18dp",
                textColor = "#888888",
                gravity = "center",
                layout_width = "fill",
                layout_marginBottom = "12dp",
                singleLine = "true",
            },
            {
                TextView,
                id = "tv_hint",
                text = "*建議還有6至7分鐘時落樓。",
                textSize = "18dp",
                textColor = "#FFD700",
                gravity = "center",
                layout_width = "fill",
                singleLine = "true",
            }
        }
        }
    },
    {
        TextView,
        id = "btn_toggle",
        text = "返",
        layout_width = "75dp",
        layout_height = "75dp",
        layout_gravity = "bottom|right",
        layout_marginRight = "14dp",
        layout_marginBottom = "18dp",
        gravity = "center",
        textColor = "#FFFFFF",
        textSize = "30dp",
        textStyle = "bold",
    }
}
activity.setContentView(loadlayout(layout))

-- 全畫面字體改用 NIKE.ttf（放喺工程根目錄）
local okFont, nikeFont = pcall(function()
    return Typeface.createFromFile(activity.getLuaDir() .. "/NIKE.ttf")
end)
if okFont and nikeFont then
    local function applyFont(view)
        if luajava.instanceof(view, TextView) then
            local style = 0
            if view.getTypeface() then style = view.getTypeface().getStyle() end
            view.setTypeface(nikeFont, style)
        end
        if luajava.instanceof(view, ViewGroup) then
            for i = 0, view.getChildCount() - 1 do
                applyFont(view.getChildAt(i))
            end
        end
    end
    applyFont(activity.getWindow().getDecorView())
end

-- 「返／去」按鈕加白色圓圈
local toggleBg = GradientDrawable()
toggleBg.setShape(GradientDrawable.OVAL)
toggleBg.setColor(Color.parseColor("#44FFFFFF"))
toggleBg.setStroke(9, Color.WHITE)
btn_toggle.setBackground(toggleBg)

-- 字體本身無粗體，用假粗體令標題變粗
tv_arrow.getPaint().setFakeBoldText(true)
tv_title_dest.getPaint().setFakeBoldText(true)

-- 273B站名左右來回移動：向左移到盡頭，再向右移回來，循環不停
labelHandler = Handler(Looper.getMainLooper())
local labelRunnable = nil
local function animate273bLabel()
    if labelRunnable then labelHandler.removeCallbacks(labelRunnable) end
    tv_loc_273b.setHorizontallyScrolling(true)
    tv_loc_273b.scrollTo(0, 0)
    local pos = 0
    local dir = 1
    local pause = 75
    labelRunnable = Runnable{
        run = function()
            local textWidth = tv_loc_273b.getPaint().measureText(tostring(tv_loc_273b.getText()))
            local maxScroll = math.ceil(textWidth - tv_loc_273b.getWidth())
            if maxScroll > 0 then
                if pause > 0 then
                    pause = pause - 1
                else
                    pos = pos + dir * 3
                    if pos >= maxScroll then
                        pos = maxScroll
                        dir = -1
                        pause = 75
                    elseif pos <= 0 then
                        pos = 0
                        dir = 1
                        pause = 75
                    end
                    tv_loc_273b.scrollTo(pos, 0)
                end
            end
            labelHandler.postDelayed(labelRunnable, 40)
        end
    }
    labelHandler.postDelayed(labelRunnable, 40)
end

local function setLabels()
    if isReturn then
        activity.setTitle("上水返清河邨")
        tv_arrow.setText("返")
        tv_title_dest.setText("清河邨")
        tv_loc_270.setText("上水站")
        tv_loc_273b.setText("上水站 17:30-20:00")
        tv_loc_70k.setText("龍豐花園")
        layout_277e.setVisibility(View.GONE)
        layout_70k.setVisibility(View.VISIBLE)
        tv_hint.setVisibility(View.GONE)
        btn_toggle.setText("去")
    else
        activity.setTitle("清河邨去上水站")
        tv_arrow.setText("往")
        tv_title_dest.setText("上水/天平")
        tv_loc_270.setText("清河邨總站")
        tv_loc_273b.setText("清河邨總站 06:30-09:00")
        tv_loc_277e.setText("清河邨總站")
        layout_277e.setVisibility(View.VISIBLE)
        layout_70k.setVisibility(View.GONE)
        tv_hint.setVisibility(View.VISIBLE)
        btn_toggle.setText("返")
    end
    animate273bLabel()
end

local function calculate_minutes(eta_str)
    local year = tonumber(string.sub(eta_str, 1, 4))
    local month = tonumber(string.sub(eta_str, 6, 7))
    local day = tonumber(string.sub(eta_str, 9, 10))
    local hour = tonumber(string.sub(eta_str, 12, 13))
    local minute = tonumber(string.sub(eta_str, 15, 16))
    local second = tonumber(string.sub(eta_str, 18, 19))
    local eta_timestamp = os.time({year = year, month = month, day = day, hour = hour, min = minute, sec = second})
    local diff_minutes = math.floor((eta_timestamp - os.time()) / 60)
    if diff_minutes <= 0 then
        return "即將到站"
    else
        return diff_minutes .. " 分鐘"
    end
end

-- 273B 是否在服務時段（星期一至五，去程06:30-09:00／回程17:30-20:00）
local function is273BServiceTime()
    local t = os.date("*t")
    if t.wday == 1 or t.wday == 7 then return false end
    local mins = t.hour * 60 + t.min
    if isReturn then
        return mins >= 17 * 60 + 30 and mins <= 20 * 60
    else
        return mins >= 6 * 60 + 30 and mins <= 9 * 60
    end
end

-- 6分鐘或以內轉黃色，其餘綠色；無班次灰色
local function etaTextColor(text, normalColor)
    if text == "即將到站" then return "#FFD700" end
    local mins = tonumber(string.match(text, "^(%d+)"))
    if mins then
        if mins <= 6 then return "#FFD700" end
        return normalColor
    end
    return "#888888"
end

-- 查一條路線某方向某站的到站時間；dir："O"去程／"I"回程
local function fetchEta(route, dir, seq, tv1, tv2, emptyText)
    local url = "https://data.etabus.gov.hk/v1/transport/kmb/route-eta/" .. route .. "/1"
    Http.get(url, nil, "utf8", nil, function(status, data)
        local first, second = emptyText, ""
        if status == 200 then
            local success, response = pcall(cjson.decode, data)
            if success and response and response.data then
                local valid = {}
                for i = 1, #response.data do
                    local item = response.data[i]
                    if item.dir == dir and item.seq == seq and item.eta and item.eta ~= "" then
                        table.insert(valid, item.eta)
                    end
                end
                if #valid > 0 then
                    table.sort(valid)
                    first = calculate_minutes(valid[1])
                    second = (#valid >= 2) and calculate_minutes(valid[2]) or "--"
                end
            end
        end
        activity.runOnUiThread(function()
            tv1.setText(first)
            tv1.setTextColor(Color.parseColor(etaTextColor(first, "#00FF00")))
            tv2.setText(second)
            tv2.setTextColor(Color.parseColor(etaTextColor(second, "#88FF88")))
            tv_status.setText("更新於: " .. os.date("%H:%M:%S"))
        end)
    end)
end

function refreshBusData()
    activity.runOnUiThread(function() tv_status.setText("正在更新...") end)
    local empty273b = is273BServiceTime() and "暫無班次" or "暫無班次"

    if not isReturn then
        -- 去程：清河邨 -> 上水站/天平
        fetchEta("270", "I", 4, tv_eta_270_1, tv_eta_270_2, "暫無班次")   -- 太平往翠麗，清河邨總站上車
        if is273BServiceTime() then
            fetchEta("273B", "O", 1, tv_eta_273b_1, tv_eta_273b_2, empty273b) -- 清河邨總站往上水站
        else
            tv_eta_273b_1.setText("暫無班次")
            tv_eta_273b_1.setTextColor(Color.parseColor("#888888"))
            tv_eta_273b_2.setText("")
        end
        fetchEta("277E", "I", 12, tv_eta_277e_1, tv_eta_277e_2, "暫無班次") -- 清河邨總站往天平
    else
        -- 回程：上水站 -> 清河邨
        fetchEta("270", "O", 6, tv_eta_270_1, tv_eta_270_2, "暫無班次")   -- 翠麗往太平，上水站上車
        if is273BServiceTime() then
            fetchEta("273B", "I", 1, tv_eta_273b_1, tv_eta_273b_2, empty273b) -- 上水站往清河邨
        else
            tv_eta_273b_1.setText("暫無班次")
            tv_eta_273b_1.setTextColor(Color.parseColor("#888888"))
            tv_eta_273b_2.setText("")
        end
        fetchEta("70K", "O", 18, tv_eta_70k_1, tv_eta_70k_2, "暫無班次")  -- 龍豐花園往清河
    end
end

btn_toggle.onClick = function()
    isReturn = not isReturn
    setLabels()
    refreshBusData()
end

activity.getWindow().getDecorView().setOnClickListener(function() refreshBusData() end)

setLabels()
refreshBusData()

handler = Handler(Looper.getMainLooper())
runnable = Runnable{
    run = function()
        pcall(refreshBusData)
        handler.postDelayed(runnable, 60000)
    end
}
handler.postDelayed(runnable, 1000)

-- ===== 遠程更新 =====
local APP_VERSION = 1.34
-- 把下面網址改成您放 version.json 的位置（例如 GitHub raw 連結）
local UPDATE_URL = "https://raw.githubusercontent.com/zkzk-play/-/main/version.json"

local function downloadUpdate(url)
    Http.get(url, nil, "utf8", nil, function(status, data)
        if status == 200 and data and #data > 100 then
            local path = activity.getLuaDir() .. "/main.lua"
            local f = io.open(path, "w")
            if f then
                f:write(data)
                f:close()
                activity.runOnUiThread(function()
                    Toast.makeText(activity, "更新完成，請重新開啟程式", Toast.LENGTH_LONG).show()
                    activity.finish()
                end)
            end
        else
            activity.runOnUiThread(function()
                Toast.makeText(activity, "下載更新失敗", Toast.LENGTH_SHORT).show()
            end)
        end
    end)
end

local function checkUpdate()
    Http.get(UPDATE_URL, nil, "utf8", nil, function(status, data)
        if status ~= 200 then return end
        local ok, info = pcall(cjson.decode, data)
        if not ok or not info or not info.version or not info.url then return end
        if tonumber(info.version) > APP_VERSION then
            activity.runOnUiThread(function()
                local function roundBg(color, radius, stroke)
                    local g = GradientDrawable()
                    g.setColor(Color.parseColor(color))
                    g.setCornerRadius(radius)
                    if stroke then g.setStroke(4, Color.WHITE) end
                    return g
                end
                local dialogLayout = {
                    LinearLayout,
                    orientation = "vertical",
                    layout_width = "fill",
                    layout_height = "wrap",
                    padding = "24dp",
                    {
                        TextView,
                        id = "tv_update_title",
                        text = "有新版本 " .. info.version,
                        textSize = "24dp",
                        textColor = "#FFCC00",
                        textStyle = "bold",
                        layout_marginBottom = "12dp",
                    },
                    {
                        TextView,
                        id = "tv_update_msg",
                        text = info.message or "新版本已推出，是否更新？",
                        textSize = "18dp",
                        textColor = "#FFFFFF",
                        layout_marginBottom = "24dp",
                    },
                    {
                        LinearLayout,
                        orientation = "horizontal",
                        layout_width = "fill",
                        layout_height = "wrap",
                        {
                            TextView,
                            id = "btn_update_later",
                            text = "稍後",
                            textSize = "18dp",
                            textColor = "#AAAAAA",
                            gravity = "center",
                            layout_width = "0dp",
                            layout_weight = "1",
                            layout_height = "52dp",
                            layout_marginRight = "12dp",
                        },
                        {
                            TextView,
                            id = "btn_update_now",
                            text = "立即更新",
                            textSize = "18dp",
                            textColor = "#000000",
                            textStyle = "bold",
                            gravity = "center",
                            layout_width = "0dp",
                            layout_weight = "1",
                            layout_height = "52dp",
                        }
                    }
                }
                local view = loadlayout(dialogLayout)
                view.setBackground(roundBg("#CC1C1C1C", 48))
                if okFont and nikeFont then
                    tv_update_title.setTypeface(nikeFont)
                    tv_update_msg.setTypeface(nikeFont)
                    btn_update_later.setTypeface(nikeFont)
                    btn_update_now.setTypeface(nikeFont)
                end
                btn_update_later.setBackground(roundBg("#333333", 36))
                btn_update_now.setBackground(roundBg("#FFCC00", 36))
                local overlayLayout = {
                    FrameLayout,
                    id = "update_overlay",
                    layout_width = "fill",
                    layout_height = "fill",
                    backgroundColor = "#88000000",
                    padding = "28dp",
                }
                local overlay = loadlayout(overlayLayout)
                local cardParams = FrameLayout.LayoutParams(-1, -2)
                cardParams.gravity = Gravity.CENTER
                overlay.addView(view, cardParams)
                activity.addContentView(overlay, ViewGroup.LayoutParams(-1, -1))
                btn_update_later.onClick = function() overlay.setVisibility(View.GONE) end
                btn_update_now.onClick = function()
                    overlay.setVisibility(View.GONE)
                    downloadUpdate(info.url)
                end
            end)
        end
    end)
end

checkUpdate()
