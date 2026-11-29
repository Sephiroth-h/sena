-- ==========================================
-- 右上角固定汉化标识（支持手动关闭 + 防重复加载）
-- ==========================================
local LOAD_TAG = "SenaHub_ZH_CN_Loaded_v1"
if getgenv and getgenv()[LOAD_TAG] then
	warn("[汉化标识] 简体中文汉化包已处于加载状态。")
	return Translations
end
if getgenv then
	getgenv()[LOAD_TAG] = true
end

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local function getTargetParent()
	local ok, res = pcall(function()
		return CoreGui
	end)
	if ok and res then
		return res
	end
	local lp = Players.LocalPlayer
	return lp and (lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 5))
end

local function showTopRightBadge()
	local parent = getTargetParent()
	if not parent then return end

	local old = parent:FindFirstChild("SenaCnBadgeGui")
	if old then
		old:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "SenaCnBadgeGui"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 999999
	gui.Parent = parent

	-- 右上角固定容器（避开右侧功能图标区，如需下移可调 Y 偏移）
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

print("[汉化标识] SenaHub / Steal An Egg 简体中文汉化包已加载（右上角可手动关闭）。")
showTopRightBadge()

-- SenaHub / Steal An Egg 完整简体中文汉化脚本

local Translations = {
	-- ==========================================
	-- 1. 侧边栏与通用基础词条
	-- ==========================================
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

	-- ==========================================
	-- 2. Steal（偷蛋抢夺）
	-- ==========================================
	["Select Area"] = "选择区域",
	["Titan Temple"] = "泰坦神庙",
	["Filter By Rarity"] = "按稀有度筛选",
	["Only steal these rarities. Leave empty for any rarity."] = "仅偷取这些稀有度。留空则不限。",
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

	["Area & Value"] = "区域与价值",
	["Steal By Value"] = "按价值偷取",
	["Minimum money per second. Supports k, m and b."] = "最低每秒收益。支持 k、m、b 单位。",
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

	-- 透视设置（ESP）
	["Egg ESP"] = "蛋透视",
	["Draws a label over every egg on the field so you can read it from across the map."] = "在场上每个蛋上方绘制标签，方便跨地图查看。",
	["ESP Details"] = "透视显示详情",
	["What each label shows. Placed Eggs also labels the eggs on your plot, Icon adds the animal picture to those labels."] = "控制每个标签显示的内容；“已放置蛋”也会标记基地上的蛋，“图标”会在标签中加入动物图片。",
	["Name"] = "名称",
	["Value"] = "价值",
	["Weight"] = "重量",
	["Mutation"] = "变异",
	["Placed Eggs"] = "已放置蛋",
	["Icon"] = "图标",
	["Name +4"] = "名称 + 额外4项",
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

	-- 自动偷蛋 & 任务排序
	["Auto Steal"] = "自动偷蛋",
	["Auto Steal (Normal)"] = "自动偷蛋（常规）",
	["Steals normal-world eggs that match your filters and brings them home."] = "偷取符合过滤条件的常规世界蛋并将其带回基地。",
	["Open Hop UI"] = "打开跳服界面",
	["Opens the Rare Egg Hop panel. Pick Divine, Eternal or Secret, and it hops to fresh servers until one is still in the field."] = "打开稀有蛋跳服面板。选择神圣、永恒或秘密，它会不断跳服直到场上有该蛋。",
	["Help Friend"] = "帮助好友",
	["Instead of banking a stolen egg, drops it just before the safe zone line so a friend can pick it up."] = "不将偷到的蛋存入基地，而是丢在安全区边缘让好友捡取。",
	["Aura Bat"] = "光环球棒",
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

	-- ==========================================
	-- 3. Eggs & Plot（蛋与地块）
	-- ==========================================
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

	-- ==========================================
	-- 4. Pets（宠物管理）
	-- ==========================================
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
	
	["Pet Fusion"] = "宠物融合",
	["Auto Fuse"] = "自动融合",
	["Feeds three matching pets into the Fusion machine over and over. Favorited and equipped pets are never used."] = "反复将三只相匹配的宠物放入融合机。已收藏和装备的宠物绝不会被使用。",
	["Fusion Rule"] = "融合规则",
	["Fuse anything that passes the rarity filter, or only the species you pick below."] = "融合任何通过稀有度过滤的宠物，或仅融合你在下方选择的物种。",
	["Any Species"] = "任何物种",
	["Rarities to Fuse"] = "融合稀有度",
	["Only fuse pets of these rarities. Leave empty for any rarity."] = "仅融合这些稀有度的宠物。留空则不限。",
	["Only when Rule = Selected Species"] = "仅当规则 = 选定的物种时",
	["Species to Fuse"] = "融合物种",
	["Only these species go into the machine."] = "只有这些物种会被放入融合机。",

	["Pet Favorite"] = "宠物收藏",
	["Auto Favorite"] = "自动收藏",
	["Marks every pet that matches the rule below as a favorite, so Auto Sell and Auto Fuse leave it alone."] = "将符合下方规则的宠物自动标记为收藏，避免被自动卖宠和自动融合处理。",
	["Favorite Rule"] = "收藏匹配规则",
	["Match pets by rarity or by species."] = "按稀有度或物种匹配宠物。",
	["Species"] = "物种",

	-- ==========================================
	-- 5. Events（活动玩法）
	-- ==========================================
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
	["Fishing Area"] = "钓鱼区域",
	["Normal fishes at your normal spot. Lagoon rides the boat to the Alien Lagoon and fishes there. Lagoon During Eclipse fishes normally
	
