-- 臺灣字形：簡轉繁、臺灣慣用寫法、記住選過的字形。取代 simplifier@traditionalize。
-- 原文已是繁體就不轉，其餘用小狼毫內建的 OpenCC。選過的字形存在用戶資料夾 tw_form_memory.txt。

-- 慣用字（前字改後字）；原字形仍列在後面可選
local CHARS = "臺台溼濕汙污祕秘蝨虱佈布瞭了巖岩樑梁痴癡僱雇揹背孃娘絃弦捱挨癥症黴霉慼戚"
-- 只用於詞庫沒有收錄的詞
local LOOSE = "贊讚鍾鐘"
-- 上面兩行的例外，以及整個詞才成立的慣用寫法（前半改後半）
local WORDS = [[了如瞭如 了若瞭若 了望瞭望 了哨瞭哨 症結癥結 霉菌黴菌 霉素黴素 青霉青黴 霉毒黴毒 讚成贊成 讚同贊同 讚助贊助 鐘愛鍾愛 鐘情鍾情 鐘靈鍾靈 鐘離鍾離 鐘子鍾子
傢俱家具 衚衕胡同 想象想像 藉助借助 註定注定 釐米厘米 剋制克制 景緻景致 籤的簽的 籤了簽了 籤合簽合 遊擊游擊
唸佛念佛 紮根扎根 迴音回音 迴流回流 排洩排泄 小夥子小伙子 方便麵方便面 徐彙徐匯 家彙家匯 複發復發 鍊鋼煉鋼 鍊鐵煉鐵 熔鍊熔煉
鐘理鍾理 鐘肇鍾肇 鐘漢鍾漢 會里會裡 怪里怪裡 傻里傻裡 慌里慌裡 寶里寶裡 窩里窩裡
容幷容並 收幷收並 幹炒乾炒 遊標游標 遊離游離 遊資游資 遊牧游牧 衝床沖床 鍊鋁煉鋁 后街後街 剷土鏟土 單明了單明瞭]]
-- 轉換會改寫的正體詞，保留原寫法：KEEP 排第一，ALSO 排在轉換結果後面
local KEEP = [[ 不准 黑面 范振宗 酸痛 念完 小伙 念了 名表 陳冲 拐杖 蒙蔽 腰酸 水表 彩球 翁岳生 船夫 游牧 喫茶 行凶 哄堂大笑 客家庄 山岳 晒穀 腰酸背痛
凶徒 凶悍 征露丸 合家 拉升 晒黑 升天 哄笑 晒穀場 涂阿玉 一哄而散 余玲雅 恤金 林玉体 洗手台 球台 蒙住 顏寬恒 南庄鄉 控制台 神祕性 余政道 侵占罪 全彩
地方志 拐棍 洒家 豆腐干 郁郁 余秋雨 凶案 拐子 散伙 散兵游勇 水源里 疱疹 雇佣 困乏 小港庄 神祕兮兮 脣槍舌戰 蔡明里 跳表 雷米金杯 香榭里榭 下寮里 八三么 凶犯
刮去 半屏里 南和里 喫藕粉 喫藥去 困倦 射雕英雄 岳武穆 念咒 操作台 晒衣服 林岳平 林育羣 機要祕書 每周二 每周六 泄殖腔 游牧民族 烤豆干 爬百岳 疲困 祖傳祕方 竹里茶 聊以糊口
里程表 高周波 三棱 二老板 于君君 余孟勤 借端生事 元素周期 冬冬的假期 凶巴巴 凶相 制酸性 反脣相攻 口燥脣乾 口脣 同心并力 周期律 回心改念 土霉素 塘后道 奴脣婢舌 子丑寅卯 屯里 岳州
川流不舍 巧舌花脣 帘子布 干物女 庄稼院 張啓楷 彩棚 托巴哥 捷足先占 推挽 旨酒佳肴 旭日初升 晒種 有目咸睹 查找周期 殘肴 水泄不漏 泄泄汨汨 泄泄沓沓 温世政 游光掠影 游刃恢恢 游思妄想 游淑慧
游移不定 烤晒 熏蒸 男佣人 皇皇巨著 秀里蚵嗲 純喫茶 義联集團 肴肉 胡士托 脣形 脣紅齒白 腰酸背疼 舌乾脣焦 舌敝脣焦 舍本事末 舍本即末 舍本理末 芹菜炒豆干 行尸坐肉 行尸走骨 赤霉素 跳梁小丑 酒瓮飯囊
電子祕書 鼓舌搖脣 齒白脣紅 二条城 ]]
local ALSO = [[ 托福 方志 底里 回文 佣人 念到 游移 市占率 折合 注疏 回天 豆干 家私 巨著 刮起 后座 咨文 南庄 糊口 市里 集注 彩衣 祕辛 蒙昧
默念 回心 凶暴 划到 托著 刮得 合眼 巨富 么喝 伙委 低回 借借 哄然 手托 改念 晒圖 卷曲 不吊 六欲 凶具 划去 刮了 包准 回游
官庄 批回 搭伙 旁注 沈水植物 洋面 照准 肴饌 蔘茸 搜括 不傳之祕 么壽 于美人 倒念 克扣 划了 占著茅坑不拉屎 反脣相稽 吳克羣 嗜欲 巨奸 帘布 徼幸 晒圖紙
暗然 枕席 林郁婷 栖栖皇皇 棱柱 棱錐 水疱 沮泄 泄沓 玩忽 珍祕 珍肴異饌 男佣 痒疹 皮裏陽秋 硬面 祕要 窒欲 竈門 精覈 脣吻 脣脂 腿酸 膿疱
舌劍脣鎗 芬郁 苦裏 軟齶 退伙 ]]
-- 轉換會蓋掉的正體字，單打時保留在最後
local SELF = "儿扑并听肴晒与气圣宁优庄异忏机网体吨怀扰沄岭怜构泞炖肮虮复昵洼洒洁瓮凄栖茧蚕赶惊痒离羡蒏触蔂篱秘霉虱坏泄祕脣喫檐纔皁棱痹睾踊蔘鍼覈齶祢"

-- 「隻」只接在這些字後面或前面，其他情況是「只」
local COUNTED, ZHI = "一二兩三四五六七八九十百千萬億幾每這那整半多船數", "身字言手眼"
-- 打長句時，第一頁從第幾個位置起放幾個單字，方便逐字選
local SINGLE_AT, SINGLES = 6, 3

local HAN = utf8.charpattern
local s2tw, t2s, usual, loose, words, keep, also, chosen, path

local function halves(text, pattern)
    local list = {}
    for item in text:gmatch(pattern) do
        local middle = utf8.offset(item, utf8.len(item) // 2 + 1)
        list[#list + 1] = { item:sub(1, middle - 1), item:sub(middle) }
    end
    return list
end

local function set(list)
    local result = {}
    for word in list:gmatch("%S+") do result[word] = true end
    return result
end

local function setup()
    local function map(text)
        local result = {}
        for _, pair in ipairs(halves(text, HAN .. HAN)) do
            result[pair[1]] = pair[2]
        end
        return result
    end
    s2tw, t2s = Opencc("s2tw.json"), Opencc("t2s.json")
    usual, loose, words, chosen = map(CHARS), map(LOOSE), halves(WORDS, "%S+"), { ["明了"] = "明瞭" }
    keep, also = set(KEEP), set(ALSO)
    path = rime_api.get_user_data_dir() .. "/tw_form_memory.txt"
    local file = io.open(path)
    for line in file and file:lines() or function() end do
        local source, form = line:match("^(.-)\t([^\r]+)")
        if source then chosen[source] = form end
    end
    if file then file:close() end
end

local function has(list, text)
    for _, v in ipairs(list) do
        if v == text then return true end
    end
end

local function add(list, text)
    if not has(list, text) then list[#list + 1] = text end
end

local function is_traditional(text)
    if t2s:convert_text(text) == text then return false end
    for char in text:gmatch(HAN) do
        local forms = s2tw:convert_word(char)
        if forms and not has(forms, char) then return false end
    end
    return true
end

-- 一段文字的所有寫法，第一個是預設
local function forms_of(text)
    if is_traditional(text) then return { text } end
    local known, forms = s2tw:convert_word(text), { keep[text] and text or nil }
    local single = utf8.len(text) == 1
    for _, form in ipairs(known or { s2tw:convert_text(text) }) do
        local better = form:gsub(HAN, usual)
        if single or not known then better = better:gsub(HAN, loose) end
        for _, pair in ipairs(words) do better = better:gsub(pair[1], pair[2]) end
        if not known then
            better = better:gsub("(" .. HAN .. ")隻", function(before)
                return not COUNTED:find(before, 1, true) and before .. "只" or nil
            end)
            local after = better:match("^隻(" .. HAN .. ")")
            if after and not ZHI:find(after, 1, true) then better = better:gsub("^隻", "只") end
        end
        add(forms, better)
        add(forms, form)
    end
    if also[text] or SELF:find(text, 1, true) then add(forms, text) end
    return forms
end

local function remember(source, form)
    if (chosen[source] or forms_of(source)[1]) == form then return end
    chosen[source] = form
    local file = io.open(path, "a")
    if file then
        file:write(source, "\t", form, "\n")
        file:close()
    end
end

local M = { setup = setup, forms_of = forms_of }

function M.init(env)
    if not chosen then setup() end
    env.connection = env.engine.context.commit_notifier:connect(function(context)
        if not context:get_option("traditionalization") then return end
        local source, form = "", ""
        for _, segment in ipairs(context.composition:toSegmentation():get_segments()) do
            local cand = segment:get_selected_candidate()
            if cand then
                local text = cand:get_genuine().text
                if cand.text ~= chosen[text] and not has(forms_of(text), cand.text) then return end -- Emoji 等
                remember(text, cand.text)
                source, form = source .. text, form .. cand.text
            end
        end
        -- 逐字選出的詞，整個記住
        if source ~= "" and utf8.len(source) <= 10 then remember(source, form) end
    end)
end

-- 送出一個候選的所有寫法，回傳個數
local function offer(cand, on)
    local text, forms = cand.text, {}
    if on then
        forms[1] = chosen[text]
        for _, form in ipairs(forms_of(text)) do add(forms, form) end
    end
    if #forms < 2 and (forms[1] or text) == text then
        yield(cand)
        return 1
    end
    for _, form in ipairs(forms) do yield(ShadowCandidate(cand, cand.type, form, "")) end
    return #forms
end

function M.func(input, env)
    local on = env.engine.context:get_option("traditionalization")
    local count, long, singles, waiting = 0, nil, 0, {}
    for cand in input:iter() do
        local length = utf8.len(cand.text)
        if long == nil then long = length > 2 end
        if not long or count < SINGLE_AT - 1 or singles >= SINGLES then
            count = count + offer(cand, on)
            if length == 1 then singles = SINGLES end -- 單字已經自然出現
        elseif length == 1 and cand.text:byte() >= 0xE3 then
            singles = singles + 1
            offer(cand, on)
        else
            waiting[#waiting + 1] = cand
        end
        if #waiting > 0 and (singles >= SINGLES or #waiting >= 300) then
            singles = SINGLES
            for _, held in ipairs(waiting) do offer(held, on) end
            waiting = {}
        end
    end
    for _, held in ipairs(waiting) do offer(held, on) end
end

function M.fini(env)
    env.connection:disconnect()
end

return M
