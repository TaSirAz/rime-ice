-- 記住一簡對多繁時實際選用的字形
-- Rime 的用戶詞典只記錄轉換前的「发」，不知道選的是「發」還是「髮」，
-- 因此第二個以後的字形永遠學不會。本濾鏡在上屏時記下字形，下次排到同組最前。
-- 須放在 simplifier@traditionalize 之後；記錄存於用戶資料夾的 tw_form_memory.txt。

local M = {}

-- 同一行程的所有輸入視窗共用
local preferred -- 原文 -> 上次選用的字形
local default = {} -- 有多個字形的原文 -> 預設字形
local path

local function load_memory()
    preferred = {}
    path = rime_api.get_user_data_dir() .. "/tw_form_memory.txt"
    local file = io.open(path, "r")
    if not file then
        return
    end
    for line in file:lines() do
        local source, form = line:match("^([^\t]+)\t([^\t\r]+)")
        if source then
            preferred[source] = form -- 後面的紀錄較新
        end
    end
    file:close()
end

local function remember(source, form)
    if not default[source] or (preferred[source] or default[source]) == form then
        return
    end
    preferred[source] = form
    local file = io.open(path, "a")
    if file then
        file:write(source, "\t", form, "\n")
        file:close()
    end
end

-- 排除 Emoji 等字數不同或非漢字的候選
local function is_form(source, text)
    local length = utf8.len(text)
    if not length or length ~= utf8.len(source) then
        return false
    end
    for _, code in utf8.codes(text) do
        if code < 0x3400 or (code > 0x9FFF and code < 0x20000) or code > 0x3FFFF then
            return false
        end
    end
    return true
end

function M.init(env)
    if not preferred then
        load_memory()
    end
    env.commit_connection = env.engine.context.commit_notifier:connect(function(context)
        for _, segment in ipairs(context.composition:toSegmentation():get_segments()) do
            local cand = segment:get_selected_candidate()
            if cand then
                local source = cand:get_genuine().text
                if is_form(source, cand.text) then
                    remember(source, cand.text)
                end
            end
        end
    end)
end

function M.func(input, env)
    local held, held_source = {}, nil
    local last_source, last_form

    local function flush()
        for _, cand in ipairs(held) do
            yield(cand)
        end
        held, held_source = {}, nil
    end

    for cand in input:iter() do
        local source, text = cand:get_genuine().text, cand.text
        if held_source and source ~= held_source then
            flush()
        end

        if is_form(source, text) then
            if source == last_source and text ~= last_form then
                default[source] = default[source] or last_form
            elseif source ~= last_source then
                last_source, last_form = source, text
            end
        end

        local want = preferred[source]
        if held_source then
            if text == want then
                yield(cand)
                flush()
            else
                held[#held + 1] = cand
            end
        elseif want and text ~= want and source == last_source and text == last_form then
            held, held_source = { cand }, source
        else
            yield(cand)
        end
    end
    flush()
end

function M.fini(env)
    env.commit_connection:disconnect()
end

return M
