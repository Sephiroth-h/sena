-- ==========================================
-- SenaHub / Steal An Egg 简体中文汉化包 v3.2
-- 修复：两行连写（SenaHub + 汉化同时执行）时汉化失效
-- 修复：快捷换服后汉化失效
-- 方案：gethui 容器 + DescendantAdded + 定时轮询 + badge 自愈
-- ==========================================

local SCRIPT_VERSION = "3.2"
local DICT_VERSION = 2
local LOAD_TAG = "SenaHub_ZH_CN_State_v3"

-- 调试开关：失效时改为 true 可看到每次挂载数量
local DEBUG = false

local Players = game:GetService("Players")

-- ==========================================
-- 容器收集：gethui / CoreGui / PlayerGui
-- gethui 是执行器的隐藏 UI 容器，protect_gui 的面板通常在里面
-- ==========================================
local function getContainerList()
	local list = {}
	local seen = setmetatable({}, { __mode = "k" })

	local function add(c)
		if typeof(c) == "Instance" and not seen[c] then
			seen[c] = true
			list[#list + 1] = c
		end
	end

	if type(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok then add(hui) end
	end

	local ok2, cg = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok2 then add(cg) end

	local lp = Players.LocalPlayer
	if lp then
		local pg = lp:FindFirstChildOfClass("PlayerGui")
		if pg then add(pg) end
	end

	return list
end

-- ==========================================
-- 全局状态（弱表，换服 / UI 重建后自动清理）
-- ==========================================
local function getState()
	if not getgenv then
		return {
			hooked = setmetatable({}, { __mode = "k" }),
			containers = setmetatable({}, { __mode = "k" }),
			badgeParents = setmetatable({}, { __mode = "k" }),
			hookedCount = 0,
		}
	end
	local s = getgenv()[LOAD_TAG]
	if type(s) ~= "table" then
		s = {
			hooked = setmetatable({}, { __mode = "k" }),
			containers = setmetatable({}, { __mode = "k" }),
			badgeParents = setmetatable({}, { __mode = "k" }),
			hookedCount = 0,
		}
		getgenv()[LOAD_TAG] = s
	else
		if type(s.hooked) ~= "table" then
			s.hooked = setmetatable({}, { __mode = "k" })
		end
		if type(s.containers) ~= "table" then
			s.containers = setmetatable({}, { __mode = "k" })
		end
		if type(s.badgeParents) ~= "table" then
			s.badgeParents = setmetatable({}, { __mode = "k" })
		end
		if type(s.hookedCount) ~= "number" then
			s.hookedCount = 0
		end
	end
	return s
end

local state = getState()

-- ==========================================
-- 完整简体中文词典
-- ==========================================
local function buildTranslations()
	return {
		-- 1. 侧边栏与通用基础词条
		["Donate"] = "赞助支持",
		["MAIN"] = "主要功能",
		["Home"] = "主页",
		["Steal"] = "偷蛋抢夺",
		["Eggs & Plot"] = "蛋与地块",
		["Pets"] = "宠物管理",
		["Events"] = "活动玩法",
		["Farm"] = "挂机刷取",
		["TOOLS"] = "辅助工具",
		["Windows"] = "窗口管理",
		["Server"] = "服务器",
		["Visual"] = "视觉伪造",
		["Monitoring"] = "性能监控",
		["Egg Finder"] = "寻蛋器",
		["Search"] = "搜索",
		["None"] = "无",
		["All"] = "全部",
		["Any"] = "全部",
		["Status"] = "状态",
		["Off"] = "未开启",
		["Find"] = "定位",
		["Common"] = "普通",
		["Uncommon"] = "优秀",
		["Rare"] = "稀有",
		["Epic"] = "史诗",
		["Legendary"] = "传说",
		["Mythic"] = "神话",
		["Cosmic"] = "星宇",
		["Secret"] = "秘密",
		["Eternal"] = "永恒",
		["Divine"] = "神圣",
		["COMMUNITY"] = "社区",
		["APP"] = "应用",
		["Live Chat"] = "实时聊天",
		["Livechat War"] = "聊天对战",
		["Forum"] = "论坛",
		["Config"] = "配置",
		["102 rods and 40 fish available"] = "可用鱼竿 102 根、鱼类 40 种",

		-- 2. Steal（偷蛋抢夺）
		["Divine & Eternal"] = "神圣与永恒",
		["Steal always prioritizes Divine, then Eternal, even outside the name, rarity, area, mutation, weight and value filters. Other eggs follow your filters. Selling filters are separate."] = "无视名称、稀有度、区域、变异、重量和收益过滤，始终优先神圣，其次永恒；其余蛋按你的过滤条件执行。出售过滤相互独立。",
		["Normal Egg"] = "常规蛋",
		["Select Area"] = "选择区域",
		["Only steal from these areas. Leave empty for every area."] = "仅偷取这些区域的蛋；留空则不限区域。",
		["Titan Temple"] = "泰坦神庙",
		["Lake"] = "湖泊",
		["Jungle"] = "丛林",
		["Desert"] = "沙漠",
		["Snow"] = "雪原",
		["Volcano"] = "火山",
		["Filter By Egg Name"] = "按蛋名筛选",
		["Only steal these eggs. Leave empty for any egg."] = "仅偷取这些蛋；留空则不限蛋名。",
		["Filter By Rarity"] = "按稀有度筛选",
		["Only steal these rarities. Leave empty for any rarity."] = "仅偷取这些稀有度的蛋；留空则不限稀有度。",
		["Area & Value"] = "区域与价值",
		["Steal By Value"] = "按价值偷取",
		["Minimum money per second. Supports k, m and b."] = "最低每秒收益。支持 k、m、b 单位。",
		["Filter By Mutation"] = "按变异筛选",
		["Only steal eggs carrying one of these mutations. Leave empty for any egg."] = "仅偷取带有以下变异之一的蛋，留空则不限变异。",
		["Abducted"] = "绑架变异",
		["Arctic"] = "极地变异",
		["Aurora"] = "极光变异",
		["Blacklisted"] = "暗黑变异",
		["Bloom"] = "绽放变异",
		["Copper"] = "铜色变异",
		["Dark Matter"] = "暗物质变异",
		["Enchanted"] = "魔法变异",
		["Fractured"] = "碎裂变异",
		["Frostbite"] = "寒霜变异",
		["Golden"] = "黄金变异",
		["Maple"] = "枫叶变异",
		["Musical"] = "音律变异",
		["Nitro"] = "氮气变异",
		["Parasite"] = "寄生变异",
		["Rainbow"] = "彩虹变异",
		["Scrambled"] = "乱序变异",
		["Silver"] = "白银变异",
		["Spectral"] = "幽灵变异",
		["Spirit Bloom"] = "灵绽变异",
		["Thunderous"] = "雷霆变异",
		["Steal By Weight"] = "按重量偷取",
		["Minimum egg weight in kilograms. 0 accepts any weight."] = "最低蛋重（千克），填 0 表示不限重量。",
		["e.g. 12000"] = "例如 12000",
		["Steal Priority"] = "偷取优先级",
		["Divine first, then Eternal, regardless of Steal filters. This setting orders the remaining eggs that pass your filters."] = "无视过滤条件优先神圣与永恒，此选项用于排列其余通过过滤的蛋。",
		["Rarity"] = "稀有度",
		["Highest Value"] = "最高价值",
		["Heaviest"] = "最重优先",
		["Auto Index"] = "自动补图鉴",
		["Also steal eggs whose pet is still missing from your Pet Index, in any area, on top of the filters above. An egg you already hold counts as covered until it hatches."] = "在上方过滤器之外，额外偷取任意区域中宠物图鉴仍缺失蛋的目标；已持有但未孵化的蛋视为已覆盖。",
		["Auto Steal"] = "自动偷蛋",
		["Auto Steal (Normal)"] = "自动偷蛋（常规）",
		["Steals normal-world eggs that match your filters and brings them home."] = "偷取符合过滤条件的常规世界蛋并将其带回基地。",
		["Open Hop UI"] = "打开跳服界面",
		["Opens the Rare Egg Hop panel. Pick Divine, Eternal or Secret, and it hops to fresh servers until one is still in the field."] = "打开稀有蛋跳服面板。选择神圣、永恒或秘密，它会不断跳服直到场上有该蛋。",
		["Help Friend"] = "帮助好友",
		["Instead of banking a stolen egg, drops it just before the safe zone line so a friend can pick it up."] = "不将偷到的蛋存入基地，而是丢在安全区边缘让好友捡取。",
		["Aura Bat"] = "光环球棒",
		["Steal Mode"] = "偷取模式",
		["If you have good speed better use High Speed User, but if you are newbie, use Low Speed User"] = "若速度较高建议使用高速模式，新手则使用低速模式。",
		["Low Speed User"] = "低速模式",
		["High Speed User Normal"] = "高速模式（常规）",
		["High Speed User (Fly)"] = "高速模式（飞行）",
		["Zig-Zag High Speed User"] = "之字形高速模式",
		["Speed Advice"] = "速度建议",
		["Current Speed: 307.9B (WS 297)"] = "当前速度：307.9B（WS 297）",
		["Low Speed Boost ON (Enchanted Tree). The Low Speed Multiplier is not used in Boost."] = "低速加速已开启（魔法树）。低速倍率在加速中不生效。",
		["Low Speed Multiplier"] = "低速倍率",
		["For Low Speed User mode. Higher = faster grab (shorter hold), lower = safer (longer). Raise it if your account speed is high; lower it if your speed is low."] = "用于低速模式。数值越高拾取越快（按住越短），越低越稳妥（按住越长）；账号速度高就调高，速度低就调低。",
		["Boost for Mode Low Speed"] = "低速模式加速",
		["Faster and steadier steals for Low Speed User."] = "让低速模式偷取更快更稳。",
		["Low Speed Profile"] = "低速档位",
		["For Low Speed User. Fast is the normal timing. Stable takes a little more care on each steal so fewer steals fail."] = "用于低速模式。快速为常规节奏；稳妥模式每次偷取更谨慎，以减少失败。",
		["Fast"] = "快速",
		["Stable"] = "稳妥",
		["Steal Other Script"] = "偷取他人脚本掉落蛋",
		["Steal Other Script Areas"] = "他人脚本掉落蛋区域",
		["Only steal dropped eggs in these areas. Leave empty for every area."] = "仅偷取这些区域内掉落的蛋；留空则不限区域。",
		["Forest"] = "森林",
		["Alien"] = "外星",
		["Enchanted Forest"] = "魔法林",
		["Light Dark"] = "明暗交界",
		["Tundra"] = "冻土",
		["Abyss Ocean"] = "深渊海",
		["Prehistoric"] = "史前",
		["Cherry Blossom"] = "樱花",
		["Egg Filter"] = "蛋过滤",
		["High Speed User"] = "高速模式",

		-- 透视设置（ESP）
		["Egg ESP"] = "蛋透视",
		["Draws a label over every egg on the field so you can read it from across the map."] = "在场上每个蛋上方绘制标签，方便跨地图查看。",
		["ESP Details"] = "透视显示详情",
		["What each label shows. Placed Eggs also labels the eggs on your plot, Icon adds the animal picture to those labels."] = "控制每个标签显示的内容；“已放置蛋”也会标记基地上的蛋，“图标”会在标签中加入动物图片。",
		["Name"] = "名称",
		["Name +4"] = "名称 + 额外4项",
		["Value"] = "价值",
		["Weight"] = "重量",
		["Mutation"] = "变异",
		["Placed Eggs"] = "已放置蛋",
		["Icon"] = "图标",
		["ESP Min Rarity"] = "透视最低稀有度",
		["Only label eggs of this rarity or rarer. Any labels every egg."] = "仅标记该稀有度或更高的蛋，选 Any 则标记所有蛋。",
		["ESP Min Value"] = "透视最低收益",
		["Only label eggs making at least this much per second. Supports k, m and b."] = "仅标记每秒收益不低于该值的蛋，支持 k、m、b 单位。",
		["e.g. 500k, 2m, 1b"] = "例如 500k, 2m, 1b",
		["Backpack Value/s"] = "背包每秒产值",
		["Shows how much money per second each egg in your backpack makes, right on its slot."] = "在背包每个蛋的槽位上直接显示其每秒收益。",
		["Other ESP"] = "其他透视",
		["Player ESP"] = "玩家透视",
		["Shows every other player's name, distance and held tool through walls."] = "穿墙显示其他玩家的昵称、距离和手持工具。",
		["Guard ESP"] = "守卫透视",
		["Shows each area guard and what it is doing (waking up, chasing and who)."] = "显示各区域守卫及其当前动作（苏醒、追击及目标）。",
		["Hide Sleeping Guards"] = "隐藏沉睡守卫",
		["Guard ESP only shows guards that are awake."] = "守卫透视仅显示处于清醒状态的守卫。",
		["My Pen Egg ESP"] = "己方栏位蛋透视",
		["Shows each egg in your pen with the time left until it can hatch (READY when it can)."] = "显示自己栏位中每个蛋的孵化剩余时间（可孵化时显示 READY）。",
		["Other Pens Egg ESP"] = "他人栏位蛋透视",
		["Shows the eggs in other players' pens, their growth time and owner. Needs Startup Boost and Boost FPS off (they remove those eggs from your screen)."] = "显示其他玩家栏位中的蛋、成长时间和主人；需关闭启动加速和帧率加速（否则会隐藏这些蛋）。",

		-- Discord 推送（Steal Webhook）
		["Steal Webhook"] = "偷蛋推送",
		["Posts a Discord embed the moment a stolen egg is banked, with its rarity, size, weight and cash per second."] = "偷到的蛋存入基地时发送 Discord 消息卡片，包含稀有度、大小、重量和每秒收益。",
		["Webhook URL"] = "推送链接",
		["Paste the Discord webhook URL for the channel you want."] = "粘贴目标频道的 Discord Webhook 链接。",
		["https://discord.com/api/webhooks/..."] = "https://discord.com/api/webhooks/...",
		["Disconnect Alert"] = "掉线提醒",
		["Posts to the same webhook when this account gets disconnected or kicked, with the reason."] = "账号断开连接或被踢出时，向同一链接推送提示及原因。",
		["Ping Role ID"] = "@身份组 ID",
		["Paste a Discord role ID to ping that role on every post. Blank = no role ping."] = "填入 Discord 身份组 ID 以便每次推送时 @ 该身份组；留空则不 @。",
		["e.g. 123456789012345678"] = "例如 123456789012345678",
		["Ping User ID"] = "@用户 ID",
		["Paste your Discord user ID to get pinged on every post. Blank = no ping."] = "填入你的 Discord 用户 ID 以便每次推送时 @ 你；留空则不 @。",
		["Notify Rarities"] = "推送稀有度",
		["Only post these rarities. Empty = every egg you steal."] = "仅推送这些稀有度的蛋；留空则推送每次偷到的蛋。",
		["Notify Minimum Value"] = "推送最低收益",
		["Only post eggs worth at least this per second. Supports k, m and b."] = "仅推送每秒收益不低于该值的蛋，支持 k、m、b 单位。",
		["Test Webhook"] = "测试推送",
		["Sends one test embed so you can confirm the URL works."] = "发送一条测试消息以确认链接是否有效。",

		-- 向玩家抢蛋与记录
		["Steal From Players"] = "向玩家抢蛋",
		["Auto Steal From Players"] = "自动向玩家抢蛋",
		["Chases anyone carrying an egg in the field, bats them until the egg drops, grabs it and banks it. Divine and Eternal bypass rarity and value filters; Divine goes first. Other eggs must clear the filters below."] = "追击场上携带蛋的玩家并击打使其掉蛋，随后拾取存回基地；神圣与永恒无视稀有度和收益过滤且神圣优先，其余蛋需满足下方过滤条件。",
		["Skip Friends"] = "跳过好友",
		["Never chases or hits your Roblox friends, unless you pick one by name."] = "默认不追击或击打 Roblox 好友，除非手动指定某位好友。",
		["Rarity Filter"] = "稀有度过滤",
		["Only chase eggs of these rarities. Empty = uses the Auto Steal rarity filter."] = "仅追击这些稀有度的蛋；留空则沿用自动偷取的稀有度过滤。",
		["Minimum Value"] = "最低收益",
		["Skip carriers holding less than this per second. Supports k, m and b."] = "跳过携带蛋每秒收益低于该值的玩家，支持 k、m、b 单位。",
		["Steal From Specific Player"] = "向指定玩家抢蛋",
		["Players in this server"] = "本服玩家列表",
		["No Egg Carried"] = "未携带蛋",
		["Steal History"] = "抢蛋记录",
		["History of stolen eggs from players"] = "向玩家抢蛋的历史记录",
		["No player steals yet."] = "暂无向玩家抢蛋记录。",
		["Clear History"] = "清空记录",
		["Wipe the list above."] = "清空上方列表。",

		-- 3. Eggs & Plot（蛋与地块）
		["Egg Automation"] = "蛋自动化",
		["Place"] = "放置设置",
		["Auto Place Egg"] = "自动放蛋",
		["Places eggs from your inventory on your plot."] = "将背包中的蛋自动放置到你的地块上。",
		["Place Egg Rarity"] = "放蛋稀有度",
		["Only place these rarities. Leave empty for all."] = "仅放置这些稀有度的蛋；留空则不限。",
		["Place Min Value (money/s)"] = "放蛋最低收益（每秒）",
		["Only place eggs that make this much money per second or more. Best eggs are placed first. Blank = no value limit. Supports k, m, b."] = "仅放置每秒收益不低于该值的蛋，优先放置收益最高的蛋；留空不限，支持 k、m、b。",
		["e.g. 100k, 2m"] = "例如 100k, 2m",
		["Hatch"] = "孵化设置",
		["Auto Hatch Egg"] = "自动孵蛋",
		["Hatches your placed eggs when they are ready."] = "在已放置的蛋可孵化时自动将其孵化。",
		["Hatch Min Value (money/s)"] = "孵蛋最低收益（每秒）",
		["Only hatch placed eggs that make this much money per second or more. Blank = hatch every egg. Supports k, m, b."] = "仅孵化每秒收益不低于该值的已放置蛋；留空则孵化所有蛋，支持 k、m、b。",
		["Mutate"] = "变异设置",
		["Select Mutation"] = "选择变异",
		["Which mutations to apply to your placed eggs. Pick more than one and they take turns on every try. The list follows the game, so new mutations show up by themselves. Each needs the matching mutation item in your bag (Enchanted Essence, Abducted from Alien Fishing, Dark Matter from Void Pearls, Thunderous from Sparks, Spirit Bloom and Blacklisted from Slick Rick, Arctic, Frostbite and Aurora from the Tundra Forge)."] = "选择要施加到已放置蛋上的变异；可多选并按每次尝试轮流使用，列表跟随游戏自动更新，每次需背包中有对应变异道具。",
		["Mutate Egg Name"] = "指定变异蛋名",
		["Only mutate these eggs by name. Leave empty for every placed egg."] = "仅对指定名称的已放置蛋施加变异；留空则对所有已放置蛋生效。",
		["Mutate Egg Rarity"] = "指定变异稀有度",
		["Only mutate placed eggs of these rarities. Leave empty for every rarity."] = "仅对指定稀有度的已放置蛋施加变异；留空则不限稀有度。",
		["Mutate Min Value (money/s)"] = "变异最低收益（每秒）",
		["Only mutate placed eggs whose money per second is this or higher. Blank = no value limit. Supports k, m, b."] = "仅对每秒收益不低于该值的已放置蛋施加变异；留空不限，支持 k、m、b。",
		["Retry Until Mutated"] = "未变异持续重试",
		["Keep applying to one egg until it mutates or charges run out (10% per use)."] = "对同一颗蛋持续施加直至变异成功或次数耗尽（每次消耗 10%）。",
		["Auto Apply Mutation"] = "自动施加变异",
		["Equips the selected mutation consumable and applies it to your placed eggs."] = "自动装备所选变异消耗品并施加到你的已放置蛋上。",
		["Your placed eggs"] = "已放置的蛋",
		["Not mutated"] = "未变异",
		["Ready to hatch"] = "可孵化",

		-- 4. Pets（宠物管理）
		["Pet Selling"] = "宠物出售",
		["Auto Sell Pet"] = "自动卖宠",
		["Runs in the background from any world. Sells matching pets; favorite, placed and equipped pets are kept."] = "在任意世界后台运行，自动出售符合条件的宠物；已收藏、已放置和已装备的宠物会保留。",
		["Keep Mutated Pets"] = "保留变异宠物",
		["Never sells a pet that has any mutation, even if it matches the filters below."] = "即使符合下方过滤条件，也绝不出售带有任何变异的宠物。",
		["Pet Name Filter"] = "宠物名称过滤",
		["Pets to sell by name. Pick All for every name."] = "按名称选择要出售的宠物；选 All 则匹配所有名称。",
		["Pet Rarity Filter"] = "宠物稀有度过滤",
		["Pets to sell by rarity. Pick All for every rarity."] = "按稀有度选择要出售的宠物；选 All 则匹配所有稀有度。",
		["Sell By Value (max money/s)"] = "最高每秒收益出售上限",
		["Only sell pets whose money per second is this or lower. Blank = no value limit. Supports k, m, b."] = "仅出售每秒收益不超过该上限的宠物；留空不限，支持 k、m、b。",
		["Egg Selling"] = "蛋出售",
		["Auto Sell Egg"] = "自动卖蛋",
		["Runs in the background from any world. Sells matching unplaced eggs; favorites are kept."] = "在任意世界后台运行，自动出售符合条件的未放置蛋；已收藏的蛋会保留。",
		["Keep Mutated Eggs"] = "保留变异蛋",
		["Never sells an egg that has any mutation, even if it matches the filters below."] = "即使符合下方过滤条件，也绝不出售带有任何变异的蛋。",
		["Sell Cheapest Egg When Bag Full"] = "背包满时出售最便宜的蛋",
		["When your egg bag is full, sells the cheapest egg so stealing can keep going. Placed, favorite, mutated, Eternal and Divine eggs are never sold."] = "背包满时出售最便宜的蛋以保证偷蛋持续进行；已放置、已收藏、已变异、永恒和神圣的蛋绝不会被出售。",
		["Egg Rarity Filter"] = "蛋稀有度过滤",
		["Egg rarities to sell. Pick All for every rarity."] = "按稀有度选择要出售的蛋；选 All 则匹配所有稀有度。",
		["Egg Name Filter"] = "蛋名称过滤",
		["Eggs to sell by pet name. An egg is sold if its rarity OR its name is picked. Pick All for every name."] = "按宠物名称选择要出售的蛋；稀有度或名称任一被选中即出售，选 All 则匹配所有名称。",
		["Never Sell These Eggs"] = "绝不出售的蛋",
		["Eggs on this list are NEVER sold, by anything (Auto Sell Egg, Sell Eggs Now, Sell Cheapest When Full), even if a sell filter picks them by mistake."] = "此列表中的蛋绝不会被任何方式出售（自动卖蛋、立即出售蛋、背包满时出售），即使出售过滤误选也不会卖。",
		["Pet Favorite"] = "宠物收藏",
		["Auto Favorite"] = "自动收藏",
		["Marks every pet that matches the rule below as a favorite, so Auto Sell and Auto Fuse leave it alone."] = "将符合下方规则的宠物自动标记为收藏，避免被自动卖宠和自动融合处理。",
		["Favorite Rule"] = "收藏匹配规则",
		["Match pets by rarity or by species."] = "按稀有度或物种匹配宠物。",
		["Species"] = "物种",
		["Only when Rule = Rarity"] = "仅当规则 = 稀有度时",
		["Rarities to Keep"] = "收藏稀有度",
		["Pets of these rarities get favorited."] = "这些稀有度的宠物会被标记为收藏。",
		["Only when Rule = Species"] = "仅当规则 = 物种时",
		["Species to Keep"] = "收藏物种",
		["Pets of these species get favorited."] = "这些物种的宠物会被标记为收藏。",
		["Unfavorite Everything"] = "取消全部收藏",
		["Clears the favorite flag on every pet you own."] = "清除你拥有的每只宠物的收藏标记。",
		["Pet Fusion"] = "宠物融合",
		["Auto Fuse"] = "自动融合",
		["Feeds three matching pets into the Fusion machine over and over. Favorited and equipped pets are never used."] = "反复将三只相匹配的宠物放入融合机；已收藏和装备的宠物绝不会被使用。",
		["Fusion Rule"] = "融合规则",
		["Fuse anything that passes the rarity filter, or only the species you pick below."] = "融合任何通过稀有度过滤的宠物，或仅融合你在下方选择的物种。",
		["Any Species"] = "任何物种",
		["Selected Species"] = "选定的物种",
		["Rarities to Fuse"] = "融合稀有度",
		["Only fuse pets of these rarities. Leave empty for any rarity."] = "仅融合这些稀有度的宠物；留空则不限。",
		["Only when Rule = Selected Species"] = "仅当规则 = 选定的物种时",
		["Species to Fuse"] = "融合物种",
		["Only these species go into the machine."] = "只有这些物种会被放入融合机。",

		-- 5. Events（活动玩法）
		["Fishing Mastery"] = "钓鱼精通",
		["Auto Claim Mastery"] = "自动领取精通奖励",
		["Claims every Fishing Mastery reward as soon as you have caught enough fish."] = "钓够鱼后立即领取每一档钓鱼精通奖励。",
		["Auto Trade Pearls"] = "自动兑换珍珠",
		["Trades your Void Pearls for Dark Matter Mutations every time you have enough (1750 pearls each)."] = "每次集齐足够虚空珍珠（每份 1750 颗）时自动兑换暗物质变异。",
		["Relic Gate"] = "遗迹之门",
		["About The Gate"] = "遗迹之门说明",
		["Fish up all 7 relics (Red, Orange, Yellow, Green, Blue, Purple, Pink) and place them in the Relic Gate to open it."] = "钓齐全部 7 枚遗物（红、橙、黄、绿、蓝、紫、粉）并放入遗迹之门以开启它。",
		["Auto Deposit Relics"] = "自动放入遗物",
		["Takes every relic you fish up to the Relic Gate, holds it and places it in its slot. Waits for its Task Order turn."] = "将钓到的每枚遗物带到遗迹之门并放入对应槽位，按任务顺序执行。",
		["Stormlands"] = "风暴之地",
		["About This Event"] = "活动说明",
		["Every 30 minutes rocks fall in the Stormlands. Smash them for Thunderstones, the lightning rock drops Stormglass. 3 Stormglass start a Storm Rush in the Stormheart Cave, where you catch Sparks."] = "每 30 分钟风暴之地会落石，砸碎可获雷石，闪电石掉落风暴玻璃；集齐 3 个风暴玻璃可在风心洞开启风暴冲刺捕捉火花。",
		["Sometimes a little star falls near you and runs around for a few minutes. Hold next to it to catch it."] = "有时一颗小星星会在你附近坠落并奔跑数分钟，靠近它并按住即可捕捉。",
		["Auto Skyfall"] = "自动砸落石",
		["Smashes the falling rocks for Thunderstones and picks up Stormglass. Waits for its Task Order turn."] = "砸碎落石获取雷石并拾取风暴玻璃，按任务顺序执行。",
		["Switch Weapons"] = "轮换切换武器",
		["Uses every weapon you own in turn, so you hit more often. New weapons join by themselves."] = "轮流使用拥有的每把武器以加快命中频率，新武器会自动加入轮换。",
		["Auto Storm Rush"] = "自动风暴冲刺",
		["Puts Stormglass in the Conductor and catches the Sparks during the Storm Rush."] = "风暴冲刺期间将风暴玻璃放入传导器并捕捉火花。",
		["Auto Trade Sparks"] = "自动兑换火花",
		["Trades your Sparks for Thunderous Mutations with Rumble after each Storm Rush (150 Sparks each)."] = "每次风暴冲刺后向 Rumble 兑换雷霆变异（每次消耗 150 火花）。",
		["Auto Buy Stormy Egg"] = "自动购买风暴蛋",
		["Buys Stormy Eggs with your Thunderstones (200 each) while you have egg space."] = "在有蛋槽位时使用雷石自动购买风暴蛋（每个 200 雷石）。",
		["Black Market"] = "黑市",
		["About Slick Rick"] = "黑市商人说明",
		["Slick Rick visits the Alien Planet every 3 hours for 4 minutes and sells rare items. You need 250B Speed to trade with him."] = "Slick Rick 每 3 小时造访外星星球 4 分钟并出售稀有道具，需达到 250B 速度才可交易。",
		["Auto Buy Black Market"] = "自动购买黑市物品",
		["Buys the Slick Rick items you pick when he visits. Waits for its Task Order turn."] = "Slick Rick 到访时自动购买你勾选的物品，按任务顺序执行。",
		["Items To Buy"] = "购买物品清单",
		["Only these items are bought."] = "仅购买选中的物品。",
		["Amount Per Item"] = "单次每种购买数量",
		["How many of each picked item to buy per visit (limited by his stock)."] = "每次到访每种选中物品的购买数量（受商人库存限制）。",
		["Max Price"] = "最高价格上限",
		["Skip an item that costs more than this. Blank = any price. Supports k, m, b and t."] = "跳过价格高于此上限的物品；留空不限价格，支持 k、m、b、t。",
		["e.g. 500b, 2t"] = "例如 500b, 2t",
		["Auto Banjo Cricket"] = "自动弹奏班卓蟋蟀",
		["Goes into the Enchanted Tree, plays the Banjo Cricket's mushroom song back for all 5 stages, then claims the secret from Jitterbug. Needs the tree unlocked."] = "进入魔法树按 5 个阶段回放班卓蟋蟀的蘑菇曲调，完成后向 Jitterbug 领取秘密奖励（需先解锁魔法树）。",
		["Butterfly Bloom"] = "蝴蝶盛开",
		["Bloom Status"] = "盛开状态",
		["Butterflies Caught"] = "已捕获蝴蝶",
		["Emerald"] = "翡翠蝶",
		["Sapphire"] = "蓝晶蝶",
		["Amethyst"] = "紫晶蝶",
		["Radiant"] = "璀璨蝶",
		["Auto Claim Net"] = "自动领取捕网",
		["Goes into the Enchanted Tree and claims your free Butterfly Net once."] = "进入魔法树领取一次免费捕网。",
		["Auto Catch"] = "自动抓蝴蝶",
		["During every Bloom (every 30 min, 5 min long) flies to the Enchanted Forest, equips the net and catches with the Catch Mode below."] = "每次盛开（每 30 分钟一次、持续 5 分钟）时飞往魔法林，装备捕网并按下方抓捕模式捕捉。",
		["Catch Mode"] = "抓捕模式",
		["Tween to Butterfly chases one butterfly at a time. Stand waits in the thickest part of the swarm, Zigzag sweeps back and forth across the forest, Circle loops around the swarm."] = "逐只追踪单只蝴蝶；原地守候在蝶群最密处；之字形在林间往返扫荡；绕圈盘旋于蝶群外围。",
		["Tween to Butterfly"] = "逐只追踪",
		["Stand"] = "原地守候",
		["Zigzag"] = "往返扫荡",
		["Circle"] = "绕圈盘旋",
		["Catch Tiers"] = "抓捕品阶",
		["Only swing at these butterflies. Leave empty to catch every tier."] = "仅捕捉这些品阶的蝴蝶；留空则捕捉所有品阶。",
		["Butterfly ESP"] = "蝴蝶透视",
		["Shows every butterfly's tier and distance while a Bloom is live."] = "盛开期间显示每只蝴蝶的品阶和距离。",
		["Trade & Craft"] = "兑换与合成",
		["Auto Trade Up"] = "自动升阶兑换",
		["After each Bloom, trades your butterflies up at the machine inside the Enchanted Tree."] = "每次盛开结束后，在魔法树内的机器上将蝴蝶向上兑换。",
		["Trade Recipe"] = "兑换配方",
		["Which trade Auto Trade Up runs. For Essence only trades up what the essence recipe is still short of."] = "选择自动升阶使用的配方；选精华补齐时仅兑换合成精华还缺的材料。",
		["All Recipes"] = "全部配方",
		["For Essence (shortfall only)"] = "仅补齐精华缺口",
		["Emerald to Sapphire"] = "翡翠升蓝晶",
		["Sapphire to Amethyst"] = "蓝晶升紫晶",
		["Amethyst to Radiant"] = "紫晶升璀璨",
		["Auto Craft Essence"] = "自动合成精华",
		["After each Bloom, crafts Enchanted Essence at the shrine once you hold the full recipe."] = "集齐完整配方后，每次盛开结束在祭坛合成魔法精华。",
		["Claim Net Now"] = "立即领取捕网",
		["Claims the Butterfly Net right now."] = "立即领取蝴蝶捕网。",
		["Trade Up Now"] = "立即升阶兑换",
		["Runs the trade recipe once, even with Auto Trade Up off."] = "即使关闭自动升阶，也立即执行一次兑换配方。",
		["Craft Essence Now"] = "立即合成精华",
		["Crafts Enchanted Essence right now if you hold the full recipe."] = "若已集齐完整配方，立即合成魔法精华。",

		-- 黑市购买清单物品
		["Fractured Mutation"] = "碎裂变异",
		["Nitro Mutation"] = "氮气变异",
		["Blacklisted Mutation"] = "暗黑变异",
		["Spirit Bloom Mutation"] = "灵绽变异",
		["Smuggled Egg"] = "走私蛋",
		["Contraband Egg"] = "违禁蛋",
		["Mushroom Sword"] = "蘑菇剑",
		["Dual Blades"] = "双刃",
		["Coral Trident"] = "珊瑚三叉戟",
		["Blossom Katana"] = "繁花武士刀",
		["Enlightened Scythe"] = "启明镰刀",
		["Mushroom Base Skin"] = "蘑菇基地皮肤",
		["Jungle Base Skin"] = "丛林基地皮肤",
		["Coral Base Skin"] = "珊瑚基地皮肤",
		["Lunar Base Skin"] = "月光基地皮肤",
		["Sakura Base Skin"] = "樱花基地皮肤",

		-- Capture The Egg & Movement
		["Capture The Egg"] = "抓蛋事件",
		["Auto Steal Capture"] = "自动抢夺抓蛋",
		["For the Capture The Egg event. Steals the event egg the Low Speed User way, then holds it high up so your time keeps going. Re-steals it if you lose it."] = "用于抓蛋事件：以低速方式夺走事件蛋，并将其高举空中以保持计时；若蛋被夺走会重新抢回。",
		["Movement"] = "移动",
		["Admin Abuse Boost"] = "管理员滥用加速",
		["Only works during Admin Abuse: Auto Steal goes straight to each egg and straight home, at full speed. Do not use it when there is no Admin Abuse."] = "仅在管理员滥用期间生效：自动偷蛋全速直线往返偷蛋并回家；无管理员滥用时请勿使用。",
		["Fly For Capture"] = "抓蛋飞天",
		["For the Capture The Egg event. After you pick up an egg, you fly up and stay still in the air so nobody can take it."] = "用于抓蛋事件：捡起蛋后飞升至空中悬停，使他人无法夺走。",
		["Instant Grab"] = "瞬间拾取",
		["Picking up an egg only needs a quick tap instead of a long hold."] = "捡蛋只需轻点，无需长按。",
		["Infinite Jump"] = "无限跳跃",
		["Jump again in mid-air, as often as you like."] = "可在空中连续跳跃，次数不限。",
		["Speed Boost"] = "速度加速",
		["Walk faster while you move the character yourself. Auto features are not affected. Very high speeds can get you pulled"] = "手动操控角色时移动更快；自动功能不受影响，速度过高可能被系统拉回。",
		["Boost Speed"] = "加速速度",
		["How fast Speed Boost walks (studs per second)."] = "速度加速的移动速度（每秒 stud 数）。",
		["Noclip"] = "穿墙",
		["Walk through walls and doors."] = "穿墙和门行走。",

		-- Ring Event, Fire Gem Meteor, Tundra Boss & Forge
		["Ring Event"] = "戒指事件",
		["Auto Ring Event"] = "自动收集戒指",
		["Collects rings along Safe Zone → Forest → Angels & Demons. Waits for its Task Order turn."] = "沿安全区 → 森林 → 天使与恶魔路线收集戒指，按任务顺序执行。",
		["Fire Gem Meteor"] = "火宝石陨石",
		["A meteor crashes into the Tundra when the eggs reset at night and stays for 4 minutes. Smash it with a bat to get a Fire Gem. Put 3 Fire Gems on the podiums to open the Tundra Frontier."] = "夜晚蛋刷新时一颗陨石坠入冻土并停留 4 分钟，用球棒砸碎可获得火宝石；将 3 颗火宝石放上祭坛即可开启冻土边境。",
		["Frontier is open"] = "边境已开启",
		["Session: 0 meteors smashed, 0 gems placed"] = "本次：砸碎陨石 0，已放置宝石 0",
		["Auto Meteor"] = "自动砸陨石",
		["Goes to the Tundra when a meteor lands and smashes it with your bats. Waits for its Task Order turn. Switch Weapons in Stormlands also applies here."] = "陨石落地后前往冻土并用球棒砸碎，按任务顺序执行；风暴之地的轮换武器在此同样生效。",
		["Auto Place Fire Gems"] = "自动放置火宝石",
		["Puts your Fire Gems on the empty podiums until all 3 are lit."] = "将火宝石放到空祭坛上，直到 3 座全部点亮。",
		["Tundra Boss"] = "冻土 Boss",
		["About The Tundra Boss"] = "冻土 Boss 说明",
		["Inside the Frozen Frontier, Frostbound monsters drop Snowflakes and sometimes a Frost Heart. Put 6 Frost Hearts on the Frozen Altar to summon a dragon. Beat it for fragments, then trade them at the Dragon Forge."] = "在冰封边境中，霜缚怪物掉落雪花，偶尔掉落霜心；将 6 颗霜心放上冰封祭坛召唤巨龙，击败后获得碎片，再到龙炉兑换。",
		["Snowflakes & Fragments"] = "雪花与碎片",
		["Frost Hearts"] = "霜心",
		["Auto Tundra Boss"] = "自动挑战冻土 Boss",
		["Smashes the Fire Gem meteor, opens the Frozen Frontier, farms Frost Hearts and summons the Tundra Boss. Fights it with your bats and throws spears at the shield, the weak spots and the crystal towers. Turn on Auto Meteor and Auto Frost Hearts too for the whole chain."] = "砸碎火宝石陨石、开启冰封边境、刷取霜心并召唤冻土 Boss；用球棒攻击并向护盾、弱点和水晶塔投掷长矛；建议同时开启自动砸陨石和自动刷霜心以完成整条流程。",
		["Auto Join Tundra Boss"] = "自动加入冻土 Boss",
		["Joins the fight when someone in your server summons the dragon, so you get the rewards too."] = "本服有人召唤巨龙时自动加入战斗，以获取奖励。",
		["Auto Frost Hearts"] = "自动刷霜心",
		["Hunts Frostbound monsters in the Frozen Frontier for Snowflakes and Frost Hearts. Stops at 6 hearts when Auto Tundra Boss is on."] = "在冰封边境猎杀霜缚怪物获取雪花和霜心；开启自动挑战冻土 Boss 时攒满 6 颗霜心即停止。",
		["Auto Dodge"] = "自动闪避",
		["Steps out of the dragon's attack rings and falling icicles before they land, so you stop dying to its skills."] = "在巨龙攻击圆环和落冰落地前移出范围，避免被技能击中。",
		["Combine With Fishing & Treadmill"] = "联动钓鱼与跑步机",
		["Priority Rotation: Frost Hearts takes turns (3 minutes hunting, 2 minutes off) so Alien Fishing and the treadmill still get time."] = "优先级轮换：刷霜心按轮次执行（猎杀 3 分钟、暂停 2 分钟），为外星钓鱼和跑步机留出时间。",
		["Forge & Flakes"] = "锻造与雪花",
		["Forge & Snowflakes"] = "锻造与雪花",
		["Auto Forge"] = "自动锻造",
		["Forges what you pick below at the Dragon Forge as soon as you have the fragments."] = "碎片足够时立即在龙炉锻造你勾选的物品。",
		["Arctic Forge"] = "极地锻造",
		["What to forge with Arctic Fragments. Weapon and Base Skin are one-time, Egg and Mutation repeat."] = "使用极地碎片锻造的物品；武器和基地皮肤为一次性，蛋和变异可重复锻造。",
		["Dragon Egg"] = "龙蛋",
		["Weapon"] = "武器",
		["Base Skin"] = "基地皮肤",
		["Frostbite Forge"] = "寒霜锻造",
		["What to forge with Frostbite Fragments. Weapon and Base Skin are one-time, Egg and Mutation repeat."] = "使用寒霜碎片锻造的物品；武器和基地皮肤为一次性，蛋和变异可重复锻造。",
		["Aurora Forge"] = "极光锻造",
		["What to forge with Aurora Fragments. Weapon and Base Skin are one-time, Egg and Mutation repeat."] = "使用极光碎片锻造的物品；武器和基地皮肤为一次性，蛋和变异可重复锻造。",
		["Auto Snowflake Exchange"] = "自动兑换雪花",
		["Trades your Snowflakes at the mammoth for the fragments you pick. More than one pick splits your snowflakes evenly."] = "在猛犸处将雪花兑换为你勾选的碎片；勾选多种时雪花平均分配。",
		["Exchange For"] = "兑换为",
		["Arctic costs 1 Snowflake, Frostbite 2, Aurora 4."] = "极地消耗 1 雪花，寒霜 2，极光 4。",
		["Auto Claim Dragon Pass"] = "自动领取龙票",
		["Claims every Dragon Pass tier you have reached (the paid track too if you own it)."] = "领取所有已达到等级的龙票奖励（已拥有付费线路时一并领取）。",
		["Abandoned Lab"] = "废弃实验室",
		["Auto Abandoned Lab"] = "自动通关废弃实验室",
		["Does the whole Abandoned Lab quest and unlocks the Cryo Drill. Picks up where you left off."] = "完成废弃实验室全部任务并解锁冰冻钻，从上次中断处继续。",

		-- Wisp Event, Shooting Star & Alien Fishing
		["Wisp Event"] = "灵火事件",
		["Wisp Companion"] = "灵火同伴",
		["Complete - the Enchanted Tree is unlocked."] = "已完成——魔法树已解锁。",
		["Auto Wisp Quest"] = "自动灵火任务",
		["Meets the Baby Wisp, hunts the quest eggs (Enchanted Forest eggs, an Eternal), fuses an Enchanted Forest animal, claims every reward and files the wisp home to unlock the Enchanted Tree. Needs 50B SpeedPower."] = "与小灵火会合，猎杀任务蛋（魔法林蛋、一只永恒），融合一只魔法林动物，领取全部奖励并送灵火回家以解锁魔法树；需 50B 速度力量。",
		["Shooting Star"] = "流星事件",
		["Star Alert"] = "流星提醒",
		["Shows a notification the moment a star starts falling."] = "流星开始坠落时立即显示提醒。",
		["Auto Catch Star"] = "自动抓流星",
		["Goes to the star when it lands and catches it. Other tasks pause until it is caught."] = "流星落地后前往捕捉，捕捉完成前暂停其他任务。",
		["Star Status"] = "流星状态",
		["Alien Fishing"] = "外星钓鱼",
		["Fish alien waters with the Alien Rod (any rod works). Catches give Void Pearls, eggs and relics."] = "使用外星鱼竿（任意鱼竿皆可）钓外星水域，可获得虚空珍珠、蛋和遗物。",
		["Auto Fish"] = "自动钓鱼",
		["Goes to your fishing spot and fishes non-stop with PERFECT casts. Waits for its Task Order turn."] = "前往钓点并以完美抛竿持续钓鱼，按任务顺序执行。",
		["Select Rod"] = "选择鱼竿",
		["Use Best Rod fishes with the rod you own that gives the most Void Pearls (Kraken > Void > Lunar > Xeno > Alien). Pick a rod to always use it; if you do not have it, your best rod is used."] = "自动选竿会使用你拥有且产出虚空珍珠最多的鱼竿（海怪 > 虚空 > 月光 > 异形 > 外星）；指定鱼竿则优先使用，无该竿时改用最佳竿。",
		["Use Best Rod"] = "自动最佳鱼竿",
		["Kraken Rod"] = "海怪鱼竿",
		["Void Rod"] = "虚空鱼竿",
		["Lunar Rod"] = "月光鱼竿",
		["Xeno Rod"] = "异形鱼竿",
		["Alien Rod"] = "外星鱼竿",
		["Haunted Rod"] = "幽魂鱼竿",
		["Fishing Area"] = "钓鱼区域",
		["Normal fishes at your normal spot. Lagoon rides the boat to the Alien Lagoon and fishes there. Lagoon During Eclipse fishes normally and rides to the Lagoon for every Cosmic Eclipse (twice an hour, countdown in Status), when the Nebuloth Kraken can bite. With Auto Steal on (above Alien Fishing in Task Order), it rides back home before every egg reset, lets Auto Steal take the new eggs, then returns to the Lagoon. The Lagoon needs 20 fish caught."] = "常规在普通钓点钓鱼；泻湖会乘船前往外星泻湖钓鱼；日蚀泻湖平时常规钓鱼，每次星宇日蚀（每小时两次，倒计时见状态）前往泻湖钓海怪；若开启自动偷蛋且优先级高于外星钓鱼，会在每次蛋刷新前返航偷蛋再回泻湖（泻湖需先钓够 20 条鱼）。",
		["Normal"] = "常规",
		["Lagoon"] = "泻湖",
		["Lagoon During Eclipse"] = "日蚀泻湖",
		["Treadmill While Waiting"] = "等咬钩时刷跑步机",
		["While each cast waits for a bite, trains on your treadmill and reels the catch from there, then goes back to fish. Also trains during the night phase."] = "等待咬钩期间前往跑步机刷属性并在那里收杆，随后返回钓鱼；夜晚阶段也会刷跑步机。",
		["Teleport To Fishing Spot"] = "传送至钓点",
		["Moves you to the fishing spot of the selected Fishing Area, facing the water."] = "将你传送至所选钓鱼区域的钓点并朝向水面。",
		["Teleport To Lagoon"] = "传送至泻湖",
		["Rides the boat to the Alien Lagoon and moves you to your Lagoon fishing spot. Needs 20 fish caught."] = "乘船前往外星泻湖并到达泻湖钓点（需先钓够 20 条鱼）。",
		["Fishing Webhook"] = "钓鱼推送",
		["Posts what Auto Fish catches to Discord, with the item icon. Eggs show rarity, cash per second, size and weight."] = "将自动钓鱼捕获的物品及图标推送到 Discord；蛋会显示稀有度、每秒收益、尺寸和重量。",
		["Fishing Webhook URL"] = "钓鱼推送链接",
		["Send Catches"] = "推送捕获类型",
		["Which catches get posted. Items are mutations, relics and other non-egg rewards. Void Pearls are caught very often, so they are off by default."] = "选择要推送的捕获内容；物品指变异、遗物等非蛋奖励，虚空珍珠因产出频繁默认不推送。",
		["Egg Rarities"] = "钓获蛋稀有度",
		["Only post fished eggs of these rarities. Empty = every rarity. A Kraken is always posted."] = "仅推送这些稀有度的钓获蛋；留空则推送所有稀有度，海怪（Kraken）始终推送。",
		["Minimum Egg Value"] = "钓获蛋最低收益",
		["Only post eggs worth at least this per second. Blank = every egg. A Kraken is always posted. Supports k, m and b."] = "仅推送每秒收益不低于该值的钓获蛋；留空则不限，海怪（Kraken）始终推送，支持 k、m、b。",

		-- 5b. Equip & Collect（装备与领取）
		["Equip & Collect"] = "装备与领取",
		["Auto Equip Best"] = "自动装备最强",
		["Keeps your strongest pets equipped as better ones hatch."] = "更强的宠物孵化后自动将其装备为最强战力。",
		["Collect Offline Income"] = "领取离线收益",
		["Claims the money your base earned while you were away, as soon as there is any."] = "一旦有离开期间基地累积的收益即自动领取。",
		["Auto Upgrade Base"] = "自动升级基地",
		["Buys the next base tier the moment you can afford it."] = "现金足够时立即购买下一级基地。",
		["Auto Claim Almanac"] = "自动领取图鉴奖励",
		["Redeems every Pet Index reward that is ready. This is the reward claim, not the steal objective."] = "领取所有已就绪的宠物图鉴奖励；此为领奖功能，不是偷蛋目标。",
		["Auto Claim Limited Egg Reward"] = "自动领取限定蛋奖励",
		["When you finish a limited egg set in the Pet Index, claims its gear reward (Gravity Disruptor, Bee Launcher)."] = "完成图鉴中的限定蛋套装后，自动领取对应装备奖励（重力扰动器、蜜蜂发射器）。",
		["Auto Buy Trails"] = "自动购买拖尾",
		["Buys the cheapest trail you can afford and do not own yet, one after another."] = "依次购买你买得起且尚未拥有的最便宜拖尾。",
		["Upgrade Base Now"] = "立即升级基地",
		["Buys one base tier right away."] = "立即购买一级基地。",

		-- 6. Farm（挂机刷取）
		["Treadmill"] = "跑步机",
		["Auto Treadmill"] = "自动刷跑步机",
		["Walks to your treadmill and farms speed whenever nothing else is running."] = "在其他任务未运行时自动前往跑步机刷取速度。",
		["Auto Upgrade Treadmill"] = "自动升级跑步机",
		["Buys the next treadmill tier with cash as soon as you can afford it."] = "现金足够时自动购买下一级跑步机。",
		["Blocker"] = "防占用",
		["Anti Treadmill"] = "防上跑步机",
		["Never stay on a treadmill: any mount is dropped right away, and Auto Treadmill is held off while this is on."] = "绝不留在跑步机上：立即取消坐骑，开启期间暂停自动刷跑步机。",
		["Roaming"] = "漫游传送",
		["Waypoint"] = "传送路标",
		["Pick a place, then hit Teleport below."] = "选择目标位置，然后点击下方传送。",
		["Respawn Point"] = "重生点",
		["Teleport To Waypoint"] = "传送至路标",
		["Moves you straight to the waypoint you picked."] = "直接将你传送到所选路标位置。",

		-- 7. Visual（视觉伪造）
		["Rods"] = "鱼竿外观",
		["Rods and skins from Fish It. Loading list..."] = "来自 Fish It 的鱼竿与皮肤，正在加载列表...",
		["Spawn Rod"] = "生成本地鱼竿",
		["Downloads the rod and puts it in your backpack. Equip it like a bat. Only you can see it."] = "生成鱼竿并放入背包，像球棒一样装备，仅自己可见。",
		["Skin My Fishing Rod"] = "替换鱼竿皮肤",
		["Your real rod (Haunted Rod and future rods) wears the selected rod. Fishing works the same. Only you can see it."] = "让你的真实鱼竿显示所选外观，钓鱼机制不变，仅自己可见。",
		["Remove Rod Skin"] = "移除鱼竿皮肤",
		["Puts the original look back on your fishing rod."] = "恢复鱼竿原本外观。",
		["Rod Size"] = "鱼竿大小",
		["1 = the size it has in Fish It. Spawned rods update right away."] = "1 为 Fish It 原尺寸，已生成的鱼竿会立即更新。",
		["Fish"] = "鱼类伪造",
		["Select Fish"] = "选择鱼类",
		["Secret and Forgotten fish from Fish It. Loading list..."] = "来自 Fish It 的秘密与遗忘鱼类，正在加载列表...",
		["Spawn Fish"] = "生成本地鱼类",
		["Downloads the fish and puts it in your backpack under Pets. Only you can see it."] = "生成鱼类并放入背包的“宠物”栏，仅自己可见。",
		["Fish Weight"] = "鱼类重量比例",
		["0% = lightest catch, 100% = heaviest Big catch. Size follows Fish It: weight / min weight."] = "0% 为最轻，100% 为最重 Big 尺寸；大小按 Fish It 规则计算。",
		["Manage"] = "视觉管理",
		["Remove All Visual Items"] = "清除所有视觉物品",
		["Takes every spawned rod and fish out of your backpack."] = "移除背包中所有本地生成的鱼竿和鱼。",
		["Steal an Egg"] = "蛋与宠物伪造",
		["Type"] = "伪造类型",
		["Egg shows in the Eggs tab, Pet under Pets. Both are fake and local-only."] = "选 Egg 显示在蛋栏位，选 Pet 显示在宠物栏位；均为本地伪造，仅自己可见。",
		["Egg"] = "蛋",
		["Pet"] = "宠物",
		["Select Egg / Pet"] = "选择蛋或宠物",
		["Which egg or pet to spawn."] = "选择要本地生成的蛋或宠物。",
		["Size / Flex"] = "体型与展示倍率",
		["Bigger = heavier Kg & higher value (Kg = base weight x scale^3) AND a bigger egg in your hand. 50 hits the billions."] = "数值越大则显示的重量（Kg）与价值越高，手持蛋也更大；50 可达十亿级。",
		["Hold in Hand"] = "手持生成",
		["Spawns a model of it in your hand. Press again for more. (In-hand only - use the other button to also add it to All Items.)"] = "在手中生成模型，再次点击可继续生成（仅手持，需用下方按钮加入物品栏）。",
		["Add to Backpack (Kg)"] = "加入背包（高重量）",
		["Drops it in All Items (eggs) or Pets with a huge Kg for the inventory flex. Press again for more."] = "以超高重量放入背包蛋列表或宠物栏用于展示，再次点击可继续添加。",
		["Remove Egg / Pet Visuals"] = "清除蛋/宠物伪造",
		["Takes every spawned fake egg/pet and held model out."] = "移除所有本地生成的伪造蛋/宠物及手持模型。",

		-- 8. 任务排序、一键执行、监控、性能、守卫与会话
		["Task Order"] = "任务顺序",
		["Movable rows run in the order shown, including both Steal tasks. Auto Sell and Auto Hatch run independently in the background. Carried eggs are delivered before switching tasks. Treadmill stays last."] = "可移动的行按从上到下的顺序执行（包含两种偷蛋任务）。自动卖宠和自动孵蛋作为独立后台任务运行。切换任务前会先送达携带的蛋。跑步机始终排在最后。",
		["Reset"] = "重置",
		["No matching eggs"] = "无符合条件的蛋",
		["No eggs to place"] = "没有可放置的蛋",
		["Active • Gain ticking"] = "运行中 • 收益递增中",
		["Run Once"] = "立即执行一次",
		["Place Everything Now"] = "立即放置所有",
		["Runs one pass of Auto Place, even while the toggle is off."] = "即使“自动放蛋”开关处于关闭状态，也立即执行一次放置。",
		["Hatch Everything Ready"] = "立即孵化所有",
		["Runs one pass of Auto Hatch, even while the toggle is off."] = "即使“自动孵蛋”开关处于关闭状态，也立即执行一次孵化。",
		["Sell Pets Now"] = "立即出售宠物",
		["Runs one pass of Auto Sell Pet using the filters above."] = "根据上方过滤条件，立即执行一次自动卖宠。",
		["Sell Eggs Now"] = "立即出售蛋",
		["Runs one pass of Auto Sell Egg using the filters above."] = "根据上方过滤条件，立即执行一次自动卖蛋。",
		["Web Monitoring"] = "网络监控",
		["Shows this account on senahub.xyz (My Accounts) while it is online: stats, eggs, pets and gears, and lets you change Sena settings from the website. Donator keys only. Off = nothing is sent."] = "账号在线时在 senahub.xyz（我的账号）展示：属性、蛋、宠物和装备，并可在网页端修改 Sena 设置；仅赞助密钥可用。关闭则不发送任何数据。",
		["Donator"] = "赞助者",
		["Off. Turn it on to see this account on senahub.xyz."] = "未开启。开启后可在 senahub.xyz 查看本账号。",
		["Category"] = "查找类别",
		["What to look for. Pick one or more."] = "要查找的内容，可多选。",
		["Big Egg"] = "大蛋",
		["High Value"] = "高价值",
		["Minimum Value ($/s)"] = "最低收益（$/秒）",
		["High Value servers must earn at least this per second. Floor is 10B."] = "高价值服务器每秒收益至少达到此值，下限为 10B。",
		["Egg Finder is for donors."] = "寻蛋器为赞助者功能。",
		["Donators only"] = "仅限赞助者",
		["Redeem a donator key in the Donate tab to see the servers with rare eggs."] = "在赞助页面兑换赞助密钥后，即可查看含稀有蛋的服务器。",
		["Performance"] = "性能",
		["Startup Boost"] = "启动加速",
		["Lowers graphics when the script starts. Turn it off to get the graphics back; hidden pets and eggs return after a rejoin."] = "脚本启动时降低画质；关闭后恢复画质，重进后隐藏的宠物和蛋会重新显示。",
		["Boost FPS"] = "帧率加速",
		["Removes extra map details and other players' plots for more FPS."] = "移除多余地图细节和他人地块以提升帧率。",
		["Uncap FPS"] = "解除帧率上限",
		["Raises the FPS cap to 1000."] = "将帧率上限提升至 1000。",
		["Hide My Pets & Eggs"] = "隐藏我的宠物与蛋",
		["Stops drawing your own pets and placed eggs for more FPS. They keep earning; turn it off to see them again."] = "不再绘制自己的宠物和已放置蛋以提升帧率；它们仍在收益，关闭后重新显示。",
		["Hide Other Players' Pets & Eggs"] = "隐藏他人宠物与蛋",
		["Stops drawing other players' pets and placed eggs. Turn it off to see them again."] = "不再绘制其他玩家的宠物和已放置蛋；关闭后重新显示。",
		["Hide Game UI"] = "隐藏游戏界面",
		["Hides the game's own buttons, menus and chat. The Sena window stays. Turn it off to bring everything back."] = "隐藏游戏自带的按钮、菜单和聊天框，Sena 窗口保留；关闭后恢复全部界面。",
		["Guard"] = "守卫",
		["Anti Guard Knockback"] = "免疫守卫击退",
		["Cancels the knockback the Forest guard puts on you, so a hit never throws you off the lane."] = "抵消森林守卫对你的击退，使被击打时不会被撞离路线。",
		["Anti Hit Guard"] = "防被守卫抓",
		["For eggs you pick up by hand. Pins you in the safe zone behind a look-alike clone until the guard goes back to sleep. Auto Steal has its own guard handling and always wins."] = "用于手动拾取的蛋：将你固定在安全区内的分身后方，直到守卫重新入睡；自动偷蛋有独立的守卫处理逻辑，始终优先脱困。",
		["Session"] = "会话",
		["Player"] = "玩家",
		["Botting Mode"] = "挂机模式",
		["Turns off 3D rendering and covers the screen in black. Everything keeps running, your GPU does not."] = "关闭 3D 渲染并以黑屏覆盖，后台继续运行，显卡停止渲染。",
		["Anti Cutscene"] = "跳过剧情动画",
		["Closes event cutscenes and the intro as soon as the game opens them, so nothing locks your camera."] = "游戏一打开活动剧情或开场动画即自动关闭，避免镜头被锁定。",
		["Rejoin This Server"] = "重进当前服务器",
		["Teleports you back into the exact server you are in now."] = "将你传送回当前所在的同一服务器。",
		["Stop & Unload"] = "停止并卸载",
		["Turns every loop off and closes the hub. Run the script again to bring it back."] = "关闭所有循环并关闭面板；重新运行脚本即可恢复。",

		-- 9. 玩家功能、配置管理与通知弹窗
		["Anti AFK"] = "防挂机踢出",
		["Blocks the game's idle kick while the script runs."] = "脚本运行时阻止游戏因挂机超时踢出。",
		["Auto Reconnect"] = "自动重连",
		["Automatically reconnects you back to the server upon kick or disconnect."] = "被踢出或断开连接时自动重新连接回服务器。",
		["Auto Execute (Rejoin)"] = "自动执行（重进）",
		["Prepares the bootstrapper so the script runs automatically after teleport or reconnect."] = "准备引导程序，在传送或重连后自动运行脚本。",
		["Config Configuration"] = "配置管理设置",
		["Config Manager"] = "配置管理器",
		["Save: None"] = "存档：无",
		["Config Name"] = "配置名称",
		["Write config name here"] = "在此输入配置名称",
		["Select Config"] = "选择配置",
		["Save Config"] = "保存配置",
		["Load Config"] = "加载配置",
		["Delete Config"] = "删除配置",
		["Override Config"] = "覆盖配置",
		["Auto-Load Configuration"] = "自动加载设置",
		["Auto Load Status"] = "自动加载状态",
		["Auto Load: None"] = "自动加载：无",
		["Set Auto Load"] = "设为自动加载",
		["Clear Auto Load"] = "清除自动加载",
		["Folder Management"] = "文件夹管理",
		["Export Config"] = "导出配置",
		["External Config"] = "外部配置",
		["Paste raw JSON config here"] = "在此粘贴原始 JSON 配置",
		["Import Config"] = "导入配置",
		["Reset Configuration"] = "重置配置",
		["Reset All To Default"] = "全部恢复默认",
		["External config JSON kosong"] = "外部配置 JSON 为空",
		["All elements reset to default"] = "所有选项已恢复默认",

		-- 10. 宠物/蛋名称汉化
		["Abyssjaw"] = "深渊颚",
		["Ankylosaurus"] = "甲龙",
		["ArchAngel"] = "大天使",
		["Astral Jackalope"] = "星界鹿角兔",
		["Aurora Stag"] = "极光雄鹿",
		["Axolotl"] = "六角恐龙",
		["Bear"] = "熊",
		["Beluga Whale"] = "白鲸",
		["Bird"] = "鸟",
		["Bladehide"] = "刃皮兽",
		["Bloomfin"] = "绽鳍兽",
		["Bloomspire"] = "绽冠兽",
		["Bronto"] = "雷龙",
		["Brr Brr Patapim"] = "布鲁布鲁·帕塔皮姆",
		["Burrowing Owl"] = "穴鸮",
		["Camel"] = "骆驼",
		["Catfish"] = "鲶鱼",
		["Celestial Sunlion"] = "星穹日狮",
		["Centapede"] = "百足兽",
		["Centaur"] = "半人马",
		["Cerberus"] = "地狱犬",
		["Chicken"] = "鸡",
		["Chillin Chilli"] = "酷辣椒",
		["Chimpanzee"] = "黑猩猩",
		["Cosmic Dragon"] = "星宇龙",
		["Cosmic Gecko"] = "星宇壁虎",
		["Cosmic Gorilla"] = "星宇大猩猩",
		["Cosmic Skeleton Boss"] = "星宇骷髅首领",
		["Crane"] = "仙鹤",
		["Crocodile"] = "鳄鱼",
		["Crustacia"] = "甲壳兽",
		["Demon Hound"] = "恶魔猎犬",
		["Dodo"] = "渡渡鸟",
		["Dog"] = "狗",
		["Duckling"] = "小鸭",
		["El Maja"] = "埃尔马哈",
		["Enchanted Bluejay"] = "魔法蓝鸦",
		["Eternal Lunar Dragon"] = "永恒月龙",
		["Fennec"] = "耳廓狐",
		["Flame Sprite"] = "焰灵",
		["Flaming Bull"] = "烈焰公牛",
		["Flarefish"] = "耀鱼",
		["Flurry Hare"] = "疾风野兔",
		["Fox"] = "狐狸",
		["Frog"] = "青蛙",
		["Frostwing Owl"] = "霜翼鸮",
		["Gargoyle"] = "石像鬼",
		["Glacier Elk"] = "冰川麋鹿",
		["Glacier Walrus"] = "冰川海象",
		["Glacierhorn Rhino"] = "冰川角犀",
		["Glacigon"] = "冰川龙",
		["Gorilla"] = "大猩猩",
		["Gorilla King"] = "猩猩王",
		["Holy Peacock"] = "神圣孔雀",
		["Ice Dragon"] = "冰龙",
		["Imp"] = "小恶魔",
		["Jellynova"] = "晶星水母",
		["Jerboa"] = "跳鼠",
		["King Mammoth"] = "猛犸王",
		["King Snake"] = "蛇王",
		["Kitsune"] = "九尾狐",
		["Koi"] = "锦鲤",
		["Kraken"] = "海怪",
		["La Vacca Saturno Saturnita"] = "土星奶牛·萨图尼塔",
		["Lava Dragon"] = "熔岩龙",
		["Lava Gecko"] = "熔岩壁虎",
		["Lava Iguana"] = "熔岩鬣蜥",
		["Lava frog"] = "熔岩蛙",
		["Leviathan"] = "利维坦",
		["Light Dove"] = "光鸽",
		["Mammoth"] = "猛犸",
		["Mantaris"] = "曼塔里斯",
		["Mosasaurus"] = "沧龙",
		["Mutant Shark"] = "变异鲨",
		["Nightflame"] = "夜焰兽",
		["Obsidian Rex"] = "黑曜暴龙",
		["Oni Tiger"] = "鬼虎",
		["Orangutini Ananassini"] = "菠萝猩猩·阿纳纳西尼",
		["Orca"] = "虎鲸",
		["Parrotfish"] = "鹦嘴鱼",
		["Pegasus"] = "飞马",
		["Penguin"] = "企鹅",
		["Petal Beetle"] = "花瓣甲虫",
		["Phoenix"] = "凤凰",
		["Polar Bear"] = "北极熊",
		["Prism Gecko"] = "棱镜壁虎",
		["Prismare"] = "棱晶魇",
		["Pterodactyl"] = "翼龙",
		["Pure Jellyfish"] = "纯净水母",
		["Raccoon"] = "浣熊",
		["RazorFang"] = "剃刀牙",
		["Red Panda"] = "小熊猫",
		["Redmaw"] = "赤颚",
		["Rhinotaur"] = "犀牛半人马",
		["Royal Skywhale"] = "皇家空鲸",
		["Royal Sphinx"] = "皇家狮身人面兽",
		["Sabertooth Tiger"] = "剑齿虎",
		["Sacred Moth"] = "圣蛾",
		["Salamander"] = "火蜥蜴",
		["Sand Spider"] = "沙蛛",
		["Scorpion"] = "蝎子",
		["Shark"] = "鲨鱼",
		["Skeleton Horse"] = "骷髅马",
		["Snake"] = "蛇",
		["Snowy Owl"] = "雪鸮",
		["Spark Pug"] = "火花巴哥",
		["Spider"] = "蜘蛛",
		["Spideron"] = "蛛龙",
		["Spirit Panda"] = "灵熊猫",
		["Stag"] = "雄鹿",
		["Starry Fox"] = "星光狐",
		["Stormbreaker Rhino"] = "破风犀",
		["Stormclaw Wolf"] = "风爪狼",
		["Swan"] = "天鹅",
		["Swordfish"] = "剑鱼",
		["TRex"] = "霸王龙",
		["Tempest Bull"] = "风暴公牛",
		["The Abominable"] = "雪怪",
		["Thundercoil"] = "雷线圈",
		["Thundercrab"] = "雷蟹",
		["Thunderwool"] = "雷毛兽",
		["Tideler"] = "潮汐兽",
		["Tiger"] = "老虎",
		["Tob Tobi Tob Tob"] = "托布托比托布托布",
		["Toro"] = "公牛",
		["Toucan"] = "巨嘴鸟",
		["Tralaledon"] = "特拉拉顿",
		["Triceratops"] = "三角龙",
		["Trulimero Trulicina"] = "特鲁利梅罗·特鲁利奇纳",
		["Tundra Ox"] = "冻土牛",
		["Turtle"] = "海龟",
		["Unicorn"] = "独角兽",
		["Vexlet"] = "维克斯莱特",
		["Viridian Prowler"] = "翠绿潜行兽",
		["Volt Giraffe"] = "伏特长颈鹿",
		["Walrus"] = "海象",
		["Whale Shark"] = "鲸鲨",
		["Winged Lamb"] = "飞翼羔羊",
		["World Burner"] = "焚世兽",
		["Xenorath"] = "异形拉特",
		["Yeti"] = "雪人",
	}
end

-- 词典复用（带版本号，字典更新时会自动重建）
local Translations
do
	local reused = false
	if getgenv then
		local existing = getgenv().SenaCnTranslations
		if type(existing) == "table" and getgenv().SenaCnDictVersion == DICT_VERSION then
			Translations = existing
			reused = true
		end
	end
	if not reused then
		Translations = buildTranslations()
		if getgenv then
			getgenv().SenaCnTranslations = Translations
			getgenv().SenaCnDictVersion = DICT_VERSION
		end
	end
end

-- ==========================================
-- 文本翻译
-- ==========================================
local function translateText(str)
	if type(str) ~= "string" or str == "" then
		return str
	end

	local direct = Translations[str]
	if direct then
		return direct
	end

	local res = str

	if res:find("Current Speed:", 1, true) then
		res = res:gsub("^Current Speed:%s*", "当前速度：")
	end
	if res:find("Session:", 1, true) then
		res = res:gsub("^Session:%s*(%d+)%s*meteors smashed,%s*(%d+)%s*gems placed", "本次：砸碎陨石 %1，已放置宝石 %2")
	end
	if res:find("Mutated:", 1, true) then
		res = res:gsub("^Mutated:%s*", "已变异：")
	end
	if res:find("Ready to hatch", 1, true) then
		res = res:gsub("Ready to hatch", "可孵化")
	end
	if res:find("No Egg Carried", 1, true) then
		res = res:gsub("No Egg Carried", "未携带蛋")
	end
	if res:find("Idle in Safe Zone", 1, true) then
		res = res:gsub("Idle in Safe Zone", "安全区空闲")
	end
	if res:find("Idle in Field", 1, true) then
		res = res:gsub("Idle in Field", "野外空闲")
	end

	res = res:gsub("Thunderstones", "雷石")
	res = res:gsub("Stormglass", "风暴玻璃")
	res = res:gsub("Void Pearls", "虚空珍珠")
	res = res:gsub("Sparks", "火花")
	res = res:gsub("Relics placed", "已放遗物")
	res = res:gsub("%(Normal%)", "（常规）")
	res = res:gsub("%(Hard%)", "（困难）")

	return Translations[res] or res
end

-- ==========================================
-- 挂载单个实例
-- ==========================================
local function hookInstance(inst, force)
	if not inst then
		return
	end

	local isText = inst:IsA("TextLabel") or inst:IsA("TextButton")
	local isBox = inst:IsA("TextBox")
	if not isText and not isBox then
		return
	end

	if state.hooked[inst] then
		if force then
			if isBox then
				local v = translateText(inst.PlaceholderText)
				if inst.PlaceholderText ~= v then
					inst.PlaceholderText = v
				end
			else
				local v = translateText(inst.Text)
				if inst.Text ~= v then
					inst.Text = v
				end
			end
		end
		return
	end

	state.hooked[inst] = true
	state.hookedCount = state.hookedCount + 1

	if isBox then
		local v = translateText(inst.PlaceholderText)
		if inst.PlaceholderText ~= v then
			inst.PlaceholderText = v
		end
		inst:GetPropertyChangedSignal("PlaceholderText"):Connect(function()
			local nv = translateText(inst.PlaceholderText)
			if inst.PlaceholderText ~= nv then
				inst.PlaceholderText = nv
			end
		end)
	else
		local v = translateText(inst.Text)
		if inst.Text ~= v then
			inst.Text = v
		end
		inst:GetPropertyChangedSignal("Text"):Connect(function()
			local nv = translateText(inst.Text)
			if inst.Text ~= nv then
				inst.Text = nv
			end
		end)
	end
end

-- ==========================================
-- 对整个容器挂载
-- ==========================================
local function applyToContainer(container, force)
	if not container then
		return
	end

	local ok = pcall(function()
		for _, desc in ipairs(container:GetDescendants()) do
			hookInstance(desc, force)
		end
	end)
	if not ok then
		return
	end

	if not state.containers[container] then
		state.containers[container] = true
		pcall(function()
			container.DescendantAdded:Connect(function(inst)
				hookInstance(inst, false)
			end)
		end)
	end
end

-- ==========================================
-- 右上角汉化标识（自愈，换服后重建）
-- ==========================================
local function showTopRightBadge()
	local candidates = {}
	if type(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and typeof(hui) == "Instance" then
			table.insert(candidates, hui)
		end
	end
	local ok2, cg = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok2 and typeof(cg) == "Instance" then
		table.insert(candidates, cg)
	end
	local lp = Players.LocalPlayer
	if lp then
		local pg = lp:FindFirstChildOfClass("PlayerGui")
		if pg then
			table.insert(candidates, pg)
		end
	end

	if #candidates == 0 then
		return
	end

	-- 任一容器已有 badge 即视为存在，避免重复
	for _, c in ipairs(candidates) do
		if c:FindFirstChild("SenaCnBadgeGui") then
			return
		end
	end

	local parent = candidates[1]

	local gui = Instance.new("ScreenGui")
	gui.Name = "SenaCnBadgeGui"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 999999
	gui.Parent = parent

	local frame = Instance.new("Frame")
	frame.Name = "TopRightBadge"
	frame.Size = UDim2.new(0, 176, 0, 28)
	frame.Position = UDim2.new(1, -188, 0, 12)
	frame.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
	frame.BackgroundTransparency = 0.12
	frame.BorderSizePixel = 0
	frame.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 7)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(72, 185, 120)
	stroke.Thickness = 1
	stroke.Parent = frame

	local label = Instance.new("TextLabel")
	label.Name = "Title"
	label.Size = UDim2.new(1, -30, 1, 0)
	label.Position = UDim2.new(0, 8, 0, 0)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(130, 235, 170)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 12
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = "✓ 中文汉化已启用"
	label.Parent = frame

	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseButton"
	closeBtn.Size = UDim2.new(0, 24, 0, 24)
	closeBtn.Position = UDim2.new(1, -26, 0.5, -12)
	closeBtn.BackgroundColor3 = Color3.fromRGB(45, 48, 58)
	closeBtn.BackgroundTransparency = 0.25
	closeBtn.BorderSizePixel = 0
	closeBtn.TextColor3 = Color3.fromRGB(235, 235, 240)
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 13
	closeBtn.Text = "×"
	closeBtn.Parent = frame

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 5)
	btnCorner.Parent = closeBtn

	closeBtn.MouseButton1Click:Connect(function()
		if gui and gui.Parent then
			gui:Destroy()
		end
	end)
end

-- ==========================================
-- 刷新所有容器
-- ==========================================
local function refreshAll(force)
	local before = state.hookedCount or 0
	for _, c in ipairs(getContainerList()) do
		applyToContainer(c, force)
	end
	local after = state.hookedCount or 0
	if DEBUG and after > before then
		print(string.format("[汉化] 新挂载 %d 个文本实例（累计 %d）", after - before, after))
	end
end

-- ==========================================
-- 启动
-- ==========================================
showTopRightBadge()
refreshAll(true)

-- 兜底轮询 + 自愈
task.spawn(function()
	-- 前 10 秒：每 0.5 秒一次（覆盖 SenaHub 建 UI / 换服 UI 重建）
	for _ = 1, 20 do
		task.wait(0.5)
		pcall(refreshAll, false)
		if not next(state.badgeParents) or true then
			pcall(showTopRightBadge)
		end
	end
	-- 之后 3 分钟：每 2 秒一次（覆盖动态创建的子面板）
	for _ = 1, 90 do
		task.wait(2)
		pcall(refreshAll, false)
		pcall(showTopRightBadge)
	end
	if DEBUG then
		print("[汉化] 轮询结束，DescendantAdded 继续监听新实例。")
	end
end)

print(string.format("[汉化标识] SenaHub / Steal An Egg 简体中文汉化包 v%s 已加载。", SCRIPT_VERSION))
return Translations
