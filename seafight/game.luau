local BUF={}
function OUT(...) local a={...} for i,v in a do a[i]=tostring(v) end table.insert(BUF,table.concat(a,"\1")) end
VW,VH=W0,H0 FULL,SAFE,SAFEP=nil,nil,nil
-- 假的 Roblox 環境：不用 Studio 也能把整個流程跑一遍，並把介面清單輸出成圖
local V={} ; V.__index=function(s,k) if k=="Magnitude" then return math.sqrt(s.X^2+s.Y^2+s.Z^2) elseif k=="Unit" then local m=s.Magnitude return V3(s.X/m,s.Y/m,s.Z/m) end return V[k] end
function V3(x,y,z) return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},V) end
V.__add=function(a,b) return V3(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end V.__sub=function(a,b) return V3(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
V.__mul=function(a,b) if type(a)=="number" then a,b=b,a end if type(b)=="number" then return V3(a.X*b,a.Y*b,a.Z*b) end return V3(a.X*b.X,a.Y*b.Y,a.Z*b.Z) end V.__div=function(a,b) return V3(a.X/b,a.Y/b,a.Z/b) end
function V.Cross(a,b) return V3(a.Y*b.Z-a.Z*b.Y,a.Z*b.X-a.X*b.Z,a.X*b.Y-a.Y*b.X) end function V.Dot(a,b) return a.X*b.X+a.Y*b.Y+a.Z*b.Z end function V.Lerp(a,b,k) return a+(b-a)*k end
Vector3={new=V3,zero=V3()} Vector2={new=function(x,y) return V3(x,y,0) end,zero=V3()}
local CM={} CM.__index=CM CM.__mul=function(a,b) return setmetatable({p=a.p+b.p,look=a.look},CM) end
CFrame={new=function(a,y,z) return setmetatable({p=type(a)=="table" and a or V3(a,y,z)},CM) end,Angles=function(x,y,z) assert(x==x and y==y and z==z,"NaN") return setmetatable({p=V3()},CM) end,lookAt=function(a,b) return setmetatable({p=a,look=b},CM) end}
local CC={} CC.__index=CC CC.__eq=function(a,b) return a.R==b.R and a.G==b.G and a.B==b.B end
function CC.ToHex(c) return ("%02x%02x%02x"):format(c.R,c.G,c.B) end function CC.Lerp(a) return a end
local function rgb(r,g,b) return setmetatable({R=math.floor(r+.5),G=math.floor(g+.5),B=math.floor(b+.5)},CC) end
Color3={new=function(r,g,b) return rgb((r or 0)*255,(g or 0)*255,(b or 0)*255) end,fromRGB=rgb,fromHex=function(s) s=s:gsub("#","") return rgb(tonumber(s:sub(1,2),16),tonumber(s:sub(3,4),16),tonumber(s:sub(5,6),16)) end}
local any={new=function(...) return {...} end,fromOffset=function(x,y) assert(x==x and y==y,"NaN") return {x,y} end,fromScale=function(x,y) return {x,y} end}
UDim2,UDim,ColorSequence,NumberSequence,NumberSequenceKeypoint,NumberRange,Region3=any,any,any,any,any,any,any
Content={none={},fromObject=function() return {} end}
Enum=setmetatable({},{__index=function(t,k) local e=setmetatable({},{__index=function(u,n) local v=k.."."..n rawset(u,n,v) return v end}) rawset(t,k,e) return e end})
local realtype=typeof
function typeof(v) if type(v)=="table" and rawget(v,"_i") then return "Instance" end return realtype(v) end
local EV={Activated=1,RenderStepped=1,InputBegan=1,InputEnded=1,InputChanged=1,OnClientEvent=1}
local I={} local M={}
function M.Connect() end function M.Destroy(s) s.Parent=nil s._dead=true end function M.Clone(s) local o=Instance.new(s.ClassName) for k,v in s._p do o[k]=v end return o end
function M.GetPropertyChangedSignal(s,k) return {Connect=function(_,f) if k=="AbsoluteSize" then RESIZE=f end end} end function M.Clear() end function M.Emit() end function M.Play(s) OUT("N",s.SoundId:match("[^/]+$"),s.Volume,s.PlaybackSpeed) end function M.SetMaterialColor() end function M.FillBlock() end
function M.WriteVoxelChannels(s,r,n,d) VOX=(VOX or 0)+1 assert(#d.SolidMaterial==32 and #d.LiquidOccupancy[1]==#d.SolidOccupancy[1]) end
function M.WaitForChild(s,n) return assert(s[n],n) end function M.BulkMoveTo(s,a,b) assert(#a==#b) MOVED=#a end function M.SetCoreGuiEnabled() end function M.SetCore() end
function M.IsStudio() return true end
function M.WorldToViewportPoint(s,p) local c=s.CFrame local f=(c.look-c.p).Unit local r=f:Cross(V3(0,1,0)).Unit local u=r:Cross(f) local d=p-c.p local z=d:Dot(f) local t=math.tan(math.rad(s.FieldOfView/2)) return V3(VW/2+d:Dot(r)/(z*t)*VH/2,VH/2-d:Dot(u)/(z*t)*VH/2,z) end
I.__index=function(s,k) if k=="AbsoluteSize" then return s._p.Name=="Ref" and FULL or SAFE elseif k=="AbsolutePosition" then return s._p.Name=="Ref" and V3() or SAFEP end if M[k] then return M[k] end if EV[k] then s[k]={Connect=function(_,f) HANDLERS[k]=HANDLERS[k] or {} table.insert(HANDLERS[k],f) end} return s._p[k] end return s._p[k] end
I.__newindex=function(s,k,v) if type(v)=="number" then assert(v==v,"NaN "..k) end s._p[k]=v if k=="CFrame" then s._p.Position=v.p end if k=="Parent" and v and s._p.Name then v._p[s._p.Name]=s end if k=="Name" and s._p.Parent then s._p.Parent._p[v]=s end end
HANDLERS={}
Instance={new=function(c) return setmetatable({_i=1,_p={ClassName=c,Name=c}},I) end}
local svc={}
game={GetService=function(_,n) if not svc[n] then svc[n]=Instance.new(n) end return svc[n] end}
workspace=game:GetService("Workspace") workspace.Terrain=Instance.new("Terrain") workspace.CurrentCamera=Instance.new("Camera") rawset(workspace.CurrentCamera,"ViewportSize",setmetatable({},{__index=function(_,k) return if k=="X" then VW else VH end}))
game:GetService("GuiService").TopbarInset={Min=V3(60,0)} rawset(game:GetService("GuiService"),"GetGuiInset",function() return V3(0,0),V3(0,0) end)
local lp=Instance.new("Player") game:GetService("Players").LocalPlayer=lp local pg=Instance.new("PlayerGui") pg.Name="PlayerGui" pg.Parent=lp
local TS=game:GetService("TextService") rawset(TS,"GetTextSize",function(_,t,s,f,b) local w,l,x=0,1,0 for _,c in utf8.codes(t) do local a=c>255 and s or s*.58 if x+a>b.X then l+=1 x=0 end x+=a w=math.max(w,x) end return V3(w,l*s*1.18) end)
rawset(TS,"GetTextBoundsAsync",function(_,p) local v=TS:GetTextSize(p.Text,p.Size,nil,V3(p.Width,1)) if p.Font[1]=="rbxassetid://12187368093" then return V3(v.X*.7,v.Y) end return v end)
-- JSON（只給測試用）
local function enc(v) local t=type(v) if t=="table" then if #v>0 or next(v)==nil then local o={} for i,x in ipairs(v) do o[i]=enc(x) end return "["..table.concat(o,",").."]" end local o={} for k,x in v do table.insert(o,enc(tostring(k))..":"..enc(x)) end return "{"..table.concat(o,",").."}" elseif t=="string" then return '"'..v:gsub('[%c"\\]',function(c) return ("\\u%04x"):format(c:byte()) end)..'"' end return tostring(v) end
JSON=enc
local function dec(s)
 local i=1 local val
 local function ws() i=s:find("[^ \n\r\t]",i) or #s+1 end
 local ESC={n="\n",t="\t",r="\r",b="\b",f="\f"}
 local function str() local o={} i+=1 while true do local a=s:find('["\\]',i) table.insert(o,s:sub(i,a-1)) if s:sub(a,a)=='"' then i=a+1 return table.concat(o) end local e=s:sub(a+1,a+1) if e=="u" then table.insert(o,utf8.char(tonumber(s:sub(a+2,a+5),16))) i=a+6 else table.insert(o,ESC[e] or e) i=a+2 end end end
 val=function() ws() local c=s:sub(i,i)
  if c=="{" then local o={} i+=1 ws() while s:sub(i,i)~="}" do ws() local k=str() ws() i+=1 o[k]=val() ws() if s:sub(i,i)=="," then i+=1 end ws() end i+=1 return o
  elseif c=="[" then local o,n={},0 i+=1 ws() while s:sub(i,i)~="]" do n+=1 o[n]=val() ws() if s:sub(i,i)=="," then i+=1 end ws() end i+=1 return o
  elseif c=='"' then return str() elseif s:sub(i,i+3)=="true" then i+=4 return true elseif s:sub(i,i+4)=="false" then i+=5 return false elseif s:sub(i,i+3)=="null" then i+=4 return nil end
  local a,b=s:find("^[-+%d.eEinfa]+",i) local v=s:sub(a,b) i=b+1 return tonumber(v) end
 return val() end
local HS=game:GetService("HttpService") rawset(HS,"JSONEncode",function(_,v) return enc(v) end) rawset(HS,"JSONDecode",function(_,s) return dec(s) end)
local ready={} local now=0
task={wait=function(t) coroutine.yield(t or 0) return t or 0 end,spawn=function(f,...) local c=coroutine.create(f) local ok,e=coroutine.resume(c,...) if not ok then error(debug.traceback(c,e)) end if coroutine.status(c)~="dead" then table.insert(ready,c) end end}
function PUMP() local l=ready ready={} for _,c in l do local ok,e=coroutine.resume(c) if not ok then error(debug.traceback(c,e)) end if coroutine.status(c)~="dead" then table.insert(ready,c) end end end
warn=function(...) local o={} for i,v in {...} do o[i]=tostring(v) end OUT("W",table.concat(o," ")) end
MODS={}
MODS.Data=function(script,require)

-- 船和敵人的數值（和單人版共用同一套）
local D = {}
D.SHIPS = {
	boat = { name = "武裝小艇", role = "便宜護航", len = 10, beam = 3.2, high = 3, guns = 2, hp = 170, speed = 12, turn = 0.8, reload = 5, dmg = 20, far = 80, cargo = 5, price = 300 },
	caravel = { name = "卡拉維爾帆船", role = "載貨主力", len = 15, beam = 4.6, high = 4.5, guns = 2, hp = 230, speed = 11, turn = 0.6, reload = 6, dmg = 20, far = 85, cargo = 18, price = 400 },
	sloop = { name = "單桅快船", role = "又快又能打", len = 20, beam = 5.4, high = 5.5, guns = 4, hp = 440, speed = 15, turn = 0.62, reload = 6, dmg = 22, far = 95, cargo = 10, price = 1200 },
	brig = { name = "雙桅橫帆船", role = "火力翻倍", len = 30, beam = 8, high = 8, guns = 8, hp = 800, speed = 14, turn = 0.55, reload = 6.5, dmg = 22, far = 100, cargo = 26, price = 6000, look = "sloop" },
	galleon = { name = "蓋倫帆船", role = "載貨最多", len = 36, beam = 10.5, high = 10, guns = 9, hp = 1100, speed = 11, turn = 0.45, reload = 7, dmg = 22, far = 100, cargo = 60, price = 20000, look = "caravel" },
	frigate = { name = "巡防艦", role = "快速戰艦", len = 44, beam = 11.8, high = 10.5, guns = 15, hp = 1500, speed = 15, turn = 0.5, chase = 3, reload = 7.5, dmg = 22, far = 108, cargo = 38, price = 60000, look = "liner" },
	heavy = { name = "重巡防艦", role = "艦隊主力", len = 50, beam = 13.4, high = 12, guns = 20, hp = 2000, speed = 13.5, turn = 0.45, chase = 4, reload = 8, dmg = 22, far = 112, cargo = 50, price = 180000, look = "liner" },
	liner = { name = "三級戰列艦", role = "海上霸主", len = 56, beam = 15, high = 13, guns = 28, hp = 2600, speed = 12, turn = 0.42, chase = 6, reload = 9, dmg = 22, far = 115, cargo = 70, price = 500000 },
}
D.FOES = {
	boat = { type = "boat", title = "海盜小艇", hp = 150, dmg = 26, guns = 2, far = 46, speed = 11.5, turn = 0.8, reload = 5 },
	flag = { type = "sloop", title = "海盜旗艦", hp = 540, dmg = 25, guns = 5, far = 95, speed = 10, turn = 0.27, reload = 6.5, flag = true },
	p3 = { type = "brig", title = "海盜雙桅船", hp = 800, dmg = 22, guns = 7, far = 95, speed = 12, turn = 0.42, reload = 7, loot = 900 },
	p4 = { type = "frigate", title = "海盜巡防艦", hp = 1400, dmg = 22, guns = 13, far = 102, speed = 12.5, turn = 0.4, reload = 8, loot = 3000 },
	g1 = { type = "boat", title = "商會小艇", hp = 170, dmg = 24, guns = 2, far = 60, speed = 12, turn = 0.8, reload = 5, team = "g", loot = 150 },
	g2 = { type = "sloop", title = "商會快船", hp = 360, dmg = 21, guns = 4, far = 90, speed = 13, turn = 0.5, reload = 6.5, team = "g", loot = 500 },
	g3 = { type = "brig", title = "商會雙桅船", hp = 720, dmg = 21, guns = 7, far = 95, speed = 12, turn = 0.45, reload = 7, team = "g", loot = 1800 },
	g4 = { type = "frigate", title = "商會巡防艦", hp = 1350, dmg = 21, guns = 13, far = 102, speed = 13, turn = 0.42, reload = 8, team = "g", loot = 6000 },
	g5 = { type = "heavy", title = "商會旗艦", hp = 1900, dmg = 21, guns = 18, far = 106, speed = 12, turn = 0.38, reload = 8.5, team = "g", loot = 15000 },
}
D.CREW = { boat = 16, caravel = 26, sloop = 45, brig = 121, galleon = 150, frigate = 284, heavy = 450, liner = 705 }
-- 敵人艦隊：第一艘是旗艦；more 是每多一名玩家增加的船
D.FLEETS = {
	{ name = "海盜偵察隊", foes = { "flag", "boat" }, more = { "flag", "boat" }, gold = 800 },
	{ name = "海盜艦隊", foes = { "p4", "p3", "p3" }, more = { "p4", "p3", "flag" }, gold = 4000 },
	{ name = "海盜主力艦隊", foes = { "k5", "p4", "p4", "p3" }, more = { "p4", "p4", "p3" }, gold = 12000 },
}
D.FOES.k5 = { type = "heavy", title = "海盜重巡防艦", hp = 2300, dmg = 22, guns = 19, far = 106, speed = 12, turn = .38, reload = 8.5 }
D.ORDER = { "boat", "caravel", "sloop", "brig", "galleon", "frigate", "heavy", "liner" }
-- 砲：每格一座，各自裝填、各自算射程、命中和傷害；數字是相對於那艘船原本的倍率
D.GUNS = {
	light = { name = "輕砲", dmg = .58, reload = .6, far = .9, near = .7, acc = 1 },
	std = { name = "標準砲", dmg = 1, reload = 1, far = 1, near = 1, acc = 1 },
	long = { name = "長砲", dmg = 1, reload = 1.25, far = 1.25, near = 1.2, acc = 1.02 },
	short = { name = "短重砲", dmg = 1.6, reload = 1.05, far = .6, near = .6, acc = 1 },
	heavy = { name = "重砲", dmg = 1.5, reload = 1.5, far = 1, near = 1.2, acc = .97 },
}
-- 每種船的砲位（從船頭到船尾），左右舷一樣；最多 8 格
D.KIT = {
	boat = { "light" }, caravel = { "std" }, sloop = { "light", "std" }, galleon = { "std", "std", "std" }, brig = { "light", "std", "std", "short" },
	frigate = { "light", "std", "std", "std", "heavy" }, heavy = { "light", "std", "std", "long", "long", "heavy" }, liner = { "light", "std", "std", "std", "long", "heavy", "heavy", "heavy" },
}

return D

end
MODS.Sea=function(script,require)

-- 組隊海戰的規則（只在伺服器上跑）。單位公尺、秒；前方 = (sin h, cos h)，左舷 = (cos h, -sin h)。
-- 開砲的瞬間就決定傷害（鎖定、扇形射程、船頭船尾重擊），砲彈只是演出。每座砲各自裝填、各自算射程、命中、傷害。
local D = require(script and script.Parent.Data or "./Data")
local SHIPS, FOES = D.SHIPS, D.FOES
local sin, cos, atan2, abs, sqrt, pi, max, min, floor = math.sin, math.cos, math.atan2, math.abs, math.sqrt, math.pi, math.max, math.min, math.floor
local clamp = math.clamp
-- 亂數（同一個種子結果一樣，測試才能重跑）
local function rng(seed)
	local s = seed * 7919 % 2147483647 + 1
	local o = {}
	function o:NextNumber() s = s * 48271 % 2147483647; return s / 2147483647 end
	function o:NextInteger(a, b) return a + floor(self:NextNumber() * (b - a + 1)) end
	return o
end
local function wrap(a) return atan2(sin(a), cos(a)) end
local function hypot(a, b) return sqrt(a * a + b * b) end

local Sea = {}
Sea.__index = Sea
Sea.wrap = wrap

-- 手感都在這張表，調這裡就好。速度、轉彎、裝填、射程、砲彈是看《大航海時代：傳說》的海戰影片量的
local T = {
	speed = 2.1, -- 船速倍率（影片量的是 1.75，使用者試玩後定 1.2 倍）
	gain = .32, -- 加速快慢：越小越笨重
	turn = 1, -- 轉彎倍率（影片裡風向箭頭約 3 秒轉過一格 90 度，每秒約 25–30 度）
	wind = .17, -- 逆風慢幾成，側風是它的四成（影片裡最快：順風 5.0、側風 4.7、逆風 4.2 節）
	slow = .5, -- 一直轉彎時船速會掉幾成；回正後照 gain 慢慢加回來
	swing = 1.05, -- （使用者定 0.7 倍）舵打下去到船真的轉起來的快慢
	arc = .72, -- 側舷扇形的半角（約 41 度）
	peak = .12, -- 傷害最高的方向略偏船頭
	far = 2.34, -- 射程倍率（影片量的是 1.95，約 5 個船身；使用者定 1.2 倍）
	reload = .75, -- 裝填時間倍率（影片裡約 5 秒）
	over = 1.5, more = 1.15, -- 裝滿再等 over 秒，傷害再多 15%
	dmg = .62, foe = .82, hp = 1.3, ball = 220, -- 傷害倍率、敵人再乘多少、耐久倍率、砲彈速度
	near = .75, -- 最小射程＝船長的幾倍。船愈大愈長，進到裡面一顆都打不中
	acc = .97, accFar = .5, -- 每顆砲彈的命中率：貼近時 acc，愈遠愈低，射程邊緣是 acc×accFar，沒中就落水
	rake = .86, stern = 2.2, bow = 1.6, stun = 1.6, -- 重擊角度（餘弦）、船尾倍率、船頭倍率、船頭中彈停住幾秒
	quick = 30, fix = 36, heal = .2, fixT = 6, -- 急裝填、修理的冷卻；修理補幾成、花幾秒
	hook = 9, rest = 10, round = 3, -- 接舷距離、分開後多久能再接、每回合幾秒
	R = 620, leave = 14, -- 戰場半徑；旗艦在外面幾秒算撤退
}
Sea.T = T
local BEAT = { assault = "shoot", shoot = "guard", guard = "assault" } -- 誰剋誰
Sea.BEAT = BEAT
local CMDS = { "assault", "shoot", "guard" }

-- team：{ { slot = 1, bot = false, ships = { "frigate", "sloop" } } … }；foes：FOES 的鍵，第一艘是旗艦
-- 風：a 是風向減船頭方向。分成四格：順風、側風、逆風，和畫面上的箭頭一致
function Sea.quarter(a) a = wrap(a); return if abs(a) <= pi / 4 then 0 elseif abs(a) >= pi * .75 then 2 elseif a > 0 then 1 else -1 end
function Sea.sailing(a) local q = Sea.quarter(a); return if q == 0 then 1 elseif q == 2 then 1 - T.wind else 1 - T.wind * .4 end
-- 整艘船打得最遠、最近的砲是原本射程的幾倍
function Sea.span(type)
	local f, n = 0, 9
	for _, k in D.KIT[type] do f, n = max(f, D.GUNS[k].far), min(n, D.GUNS[k].near) end
	return f, n
end
-- 這一座砲在距離 d 打不打得到
function Sea.reach(s, q, d) return d <= s.far * q.far and d >= s.near * q.near end
-- 玩家端用：第 i 座砲在距離 d 打不打得到（r 是開戰時傳來的資料，射程已經含最遠的砲）
function Sea.can(r, i, d)
	local q, f, n = D.GUNS[D.KIT[r.type][i]], Sea.span(r.type)
	return d <= r.far / f * q.far and d >= r.near / n * q.near
end
-- 火力裝好幾成；給了距離就只算打得到的砲
function Sea.charge(s, d)
	local a, b = 0, 0
	for _, g in s.gun do
		if d and not Sea.reach(s, g.q, d) then continue end
		local p = g.n * g.q.dmg
		b += p
		if g.load >= 1 then a += p end
	end
	return if b > 0 then a / b else 0
end
function Sea.new(team, foes, seed)
	local self = setmetatable({ t = 0, state = "fight", ships = {}, events = {}, hits = {}, melees = {}, slots = {}, flags = {}, rnd = rng(seed or 1) }, Sea)
	self.wind = (self.rnd:NextNumber() * 2 - 1) * pi -- 風往哪個方向吹，一場不變
	local function add(type, q, o)
		local s = {
			id = #self.ships + 1, type = type, len = SHIPS[type].len, beam = SHIPS[type].beam, high = SHIPS[type].high,
			guns = q.guns, hp = q.hp * T.hp, max = q.hp * T.hp, dmg = q.dmg * (if o.side == 2 then T.foe else 1), speed = q.speed * T.speed, turn = q.turn * T.turn, reload = q.reload * T.reload, far = q.far * T.far, near = SHIPS[type].len * T.near,
			crew = D.CREW[type], crewMax = D.CREW[type], v = 0, w = 0, helm = 0, sail = 2, gun = {},
			quick = 0, fix = 0, mend = 0, stun = 0, rest = 4, dead = 0, out = 0, react = 0, auto = true,
		}
		for k, v in o do s[k] = v end
		local kit = D.KIT[type]
		for i, k in kit do s.gun[i] = { k = k, q = D.GUNS[k], n = max(1, floor(s.guns * i / #kit) - floor(s.guns * (i - 1) / #kit)), load = .35, full = 0 } end
		s.fm, s.nm = Sea.span(type)
		s.v = s.speed * .6
		self.ships[s.id] = s
		return s
	end
	local n = #team
	for i, p in team do
		self.slots[p.slot] = { slot = p.slot, bot = p.bot, lost = false }
		self.flags[p.slot] = "focus"
		local x0 = (i - (n + 1) / 2) * 120
		for j, type in p.ships do
			local side = if j == 1 then 0 elseif j == 2 then -1 else 1
			local s = add(type, SHIPS[type], { side = 1, slot = p.slot, lead = j == 1, auto = p.bot or j > 1, x = x0 - side * 38, z = -200 - abs(side) * 30, h = 0 })
			if j == 1 then self.slots[p.slot].ship = s end
		end
	end
	for i, k in foes do
		local q = FOES[k]
		local k2 = if i == 1 then 0 else (if i % 2 == 0 then 1 else -1) * (i // 2)
		add(q.type, q, { side = 2, slot = 0, lead = i == 1, title = q.title, team = q.team or "p", x = k2 * 60, z = 200 + (if i == 1 then 22 else 0), h = pi, board = q.type == "boat" or q.type == "sloop" or i == 1 })
		if i == 1 then self.boss = self.ships[#self.ships] end
	end
	return self
end

local function alive(s) return s.dead == 0 end
local function free(s) return s.dead == 0 and not s.melee end
function Sea:emit(e) table.insert(self.events, e) end

-- 從 s 看 o：哪一舷（0 表示打不到）、距離、離側舷正中間的角度
function Sea.aim(s, o)
	local dx, dz = o.x - s.x, o.z - s.z
	local d, a = hypot(dx, dz), wrap(atan2(dx, dz) - s.h)
	local side = if a > 0 then 1 else 2
	local off = abs(a) - pi / 2
	return if abs(off) <= T.arc and d <= s.far * (s.fm or 1) and d >= s.near * (s.nm or 1) then side else 0, d, off, side
end
-- 砲彈從哪裡打中：stern／bow／nil
function Sea.rake(s, o)
	local d = cos(atan2(o.x - s.x, o.z - s.z) - o.h)
	return if d > T.rake then "stern" elseif d < -T.rake then "bow" else nil
end
function Sea.power(s, d, off)
	local k = 1 -- 距離不影響威力，只影響命中
	k *= 1 - .35 * min(1, abs(off + T.peak) / (T.arc + T.peak)) ^ 2
	k *= 1 - .15 * min(1, abs(s.w) / s.turn)
	return k * clamp(math.ceil(s.crew / s.crewMax * 9.2) / 8, .125, 1) -- 水手每少八分之一，砲就少打一些
end

function Sea.accuracy(s, d, q)
	return T.acc * (if q then q.acc else 1) * (1 - (1 - T.accFar) * clamp(d / (s.far * (if q then q.far else 1)), 0, 1))
end
-- 砲彈從 (x1,z1) 飛到 (x2,z2)，中間第一艘擋住的船；a、b 是開砲的和瞄準的，不算
local function gone(q) return q.dead == true or (q.dead ~= false and q.dead > 0) end
function Sea.block(x1, z1, x2, z2, a, b, ships, size)
	local who, best = nil, 1
	for i, q in ships do
		if q == a or q == b or gone(q) then continue end
		local r = if size then size[i] else q
		local L, B, sn, cs = r.len * .47, r.beam * .55, sin(q.h), cos(q.h)
		local ax, az, dx, dz = x1 - q.x, z1 - q.z, x2 - x1, z2 - z1
		local pu, pv, du, dv = (ax * sn + az * cs) / L, (ax * cs - az * sn) / B, (dx * sn + dz * cs) / L, (dx * cs - dz * sn) / B
		local A, H, C = du * du + dv * dv, pu * du + pv * dv, pu * pu + pv * pv - 1
		local D = H * H - A * C
		if D > 0 and A > 0 then
			local k = (-H - sqrt(D)) / A
			if k >= 0 and k < best then who, best = i, k end
		end
	end
	return who, best
end
-- 船頭、船身、船尾各看一條線，兩條以上被擋就算擋住，傳回擋住的是哪一艘
function Sea.cover(a, b, ships, size)
	local la, lb, n, who = (if size then size[table.find(ships, a)] else a).len * .3, (if size then size[table.find(ships, b)] else b).len * .35, 0, nil
	for u = -1, 1 do
		local i = Sea.block(a.x + sin(a.h) * u * la, a.z + cos(a.h) * u * la, b.x + sin(b.h) * u * lb, b.z + cos(b.h) * u * lb, a, b, ships, size)
		if i then n += 1; who = who or i end
	end
	return if n >= 2 then who else nil
end

-- 找目標：指定的優先，打不到就挑能打的
function Sea:target(s)
	local t = s.pick and self.ships[s.pick]
	if t and free(t) then return t end
	s.pick = nil
	local best, v = nil, nil
	for _, o in self.ships do
		if o.side ~= s.side and free(o) then
			local side, d = Sea.aim(s, o)
			local q = d - (if side > 0 then 60 else 0) - (if o == s.tgt then 15 else 0) + (if side > 0 and Sea.cover(s, o, self.ships) then 60 else 0)
			if not v or q < v then best, v = o, q end
		end
	end
	return best
end

function Sea:fire(s)
	local o = self:target(s)
	if not o or not free(s) then return false end
	local side, d, off = Sea.aim(s, o)
	if side == 0 then return false end
	local rake = Sea.rake(s, o)
	local one = s.dmg * T.dmg * Sea.power(s, d, off) * (.92 + self.rnd:NextNumber() * .16)
	-- 裝好而且打得到的砲一起發射，其他的繼續裝；每顆砲彈各算各的：先看有沒有船擋在中間，再看有沒有打準
	local N, got, shots, us, hit, at, fired = 0, {}, {}, {}, 0, 0, 0
	for _, g in s.gun do N += g.n end
	for _, g in s.gun do
		local from = at
		at += g.n
		if g.load < 1 or not Sea.reach(s, g.q, d) then continue end
		fired += 1
		local acc, pow = Sea.accuracy(s, d, g.q), one * g.q.dmg * (if g.full >= T.over then T.more else 1)
		g.load, g.full = 0, 0
		for j = from + 1, at do
		local u = .5 - (j - .5) / N -- 第一格在船頭
		local i = #shots + 1
		us[i] = floor(u * 100 + .5)
		local x1, z1 = s.x + sin(s.h) * u * .74 * s.len, s.z + cos(s.h) * u * .74 * s.len
		local w = u * (if cos(s.h - o.h) < 0 then -1 else 1) * .9 * o.len
		local b, k = Sea.block(x1, z1, o.x + sin(o.h) * w, o.z + cos(o.h) * w, s, o, self.ships)
		local v = if b then self.ships[b] else o
		if b and (v.side == s.side or v.melee or not Sea.reach(s, g.q, hypot(v.x - s.x, v.z - s.z))) then shots[i] = -b -- 自己人擋住：砲彈白費，不會傷到自己人
		elseif b or self.rnd:NextNumber() < acc then shots[i] = v.id; got[v] = (got[v] or 0) + pow; hit += 1
		else shots[i] = 0 end
		end
	end
	if fired == 0 then return false end
	for v, c in got do
		local r = Sea.rake(s, v)
		table.insert(self.hits, { t = self.t + .1 + hypot(v.x - s.x, v.z - s.z) / T.ball, s = s, o = v, n = max(1, floor(c * (if r then T[r] else 1) + .5)), rake = r })
	end
	self:emit({ k = "fire", s = s.id, o = o.id, side = side, n = #shots, hit = hit, shots = shots, us = us, T = d / T.ball, rake = rake })
	return true
end
function Sea:quick(s)
	if s.quick > 0 or not free(s) then return false end
	for _, g in s.gun do g.load = 1 end
	s.quick = T.quick
	self:emit({ k = "quick", s = s.id })
	return true
end
function Sea:repair(s)
	if s.fix > 0 or not free(s) or s.hp >= s.max then return false end
	s.mend, s.fix = T.fixT, T.fix
	self:emit({ k = "fix", s = s.id })
	return true
end

-- ---------- 接舷 ----------
function Sea.canBoard(s, o)
	if not free(s) or not free(o) or s.rest > 0 or o.rest > 0 then return false end
	local dx, dz = o.x - s.x, o.z - s.z
	local c = abs(cos(s.h - o.h)) -- 兩艘船平行時只算船寬，垂直時算半個船身
	local gap = hypot(dx, dz) - (s.beam + o.beam) * .5 * c - (s.len + o.len) * .25 * (1 - c)
	return gap < T.hook + (s.len + o.len) * .12
end
function Sea:board(s)
	local best, v = nil, nil
	local q = s.pick and self.ships[s.pick]
	for _, o in self.ships do
		if o.side ~= s.side and Sea.canBoard(s, o) then
			local d = hypot(o.x - s.x, o.z - s.z) - (if o == q then 100 else 0)
			if not v or d < v then best, v = o, d end
		end
	end
	if not best then return false end
	local m = { a = s, b = best, t = T.round + 1, n = 0, pick = {}, hint = {}, plan = {} }
	s.melee, best.melee = m, m
	s.pick, best.pick = nil, nil
	table.insert(self.melees, m)
	self:plan(m)
	self:emit({ k = "board", a = s.id, b = best.id, hint = { m.hint[1], m.hint[2] } })
	return true
end
-- 電腦先想好下一招，並讓對手看到一個提示（七成是真的）
function Sea:plan(m)
	m.pick = {}
	for i, s in { m.a, m.b } do
		local o = if i == 1 then m.b else m.a
		local r = self.rnd:NextNumber()
		m.plan[i] = CMDS[self.rnd:NextInteger(1, 3)]
		if s.crew < s.crewMax * .18 and s.crew < o.crew * .5 and r < .5 then m.plan[i] = "leave" end
		local h = if m.plan[i] == "leave" then "guard" else m.plan[i]
		m.hint[i] = if self.rnd:NextNumber() < .7 then h else CMDS[self.rnd:NextInteger(1, 3)]
	end
end
function Sea:order(s, cmd)
	local m = s.melee
	if not m or not (BEAT[cmd] or cmd == "leave") then return false end
	m.pick[s.id] = cmd
	return true
end
function Sea:part(m)
	local a, b = m.a, m.b
	a.melee, b.melee = nil, nil
	a.rest, b.rest = T.rest, T.rest
	table.remove(self.melees, table.find(self.melees, m))
	local d = max(1, hypot(b.x - a.x, b.z - a.z))
	local ux, uz = (b.x - a.x) / d, (b.z - a.z) / d
	for _, q in { { a, -1 }, { b, 1 } } do
		local s = q[1]
		s.push = { ux * q[2] * 9, uz * q[2] * 9, 1.6 }
		for _, g in s.gun do g.load = max(g.load, .5) end
	end
end
function Sea:clash(m)
	m.n += 1; m.t = T.round
	local a, b = m.a, m.b
	local ca = m.pick[a.id] or if a.auto then m.plan[1] else "guard"
	local cb = m.pick[b.id] or if b.auto then m.plan[2] else "guard"
	local function loss(s, o, cs, co) -- s 這回合少幾個人
		local n = (o.crew * .06 + o.crewMax * .012) * (.85 + self.rnd:NextNumber() * .3)
		if cs == "leave" then return if co == "assault" then n * 1.6 else 0 end
		if co == "leave" then return 0 end
		return n * (if BEAT[co] == cs then 1.7 elseif BEAT[cs] == co then .5 elseif cs == "guard" then .6 else 1)
	end
	local la, lb = loss(a, b, ca, cb), loss(b, a, cb, ca)
	la, lb = min(a.crew, floor(la + .5)), min(b.crew, floor(lb + .5))
	a.crew -= la; b.crew -= lb
	self:emit({ k = "clash", a = a.id, b = b.id, ca = ca, cb = cb, la = la, lb = lb })
	if a.crew <= 0 or b.crew <= 0 then
		-- 同時打光時，這回合損失少的贏
		local lose = if a.crew <= 0 and (b.crew > 0 or la > lb) then a else b
		local win = if lose == a then b else a
		self:part(m)
		lose.crew = 0
		win.crew = max(1, win.crew)
		self:down(lose, "taken", win)
	elseif ca == "leave" or cb == "leave" then
		self:part(m)
		self:emit({ k = "part", a = a.id, b = b.id })
	else
		self:plan(m)
		self:emit({ k = "hint", a = a.id, b = b.id, hint = { m.hint[1], m.hint[2] } })
	end
end
function Sea:down(o, how, by)
	if o.dead > 0 then return end
	if o.melee then self:part(o.melee) end
	o.dead, o.how, o.hp = .001, how, if how == "sunk" then 0 else o.hp
	self:emit({ k = how, o = o.id, by = by and by.id })
	if o.lead and o.slot > 0 then self.slots[o.slot].lost = true end
end

-- ---------- 電腦的船 ----------
local function sign(a) return if a >= 0 then 1 else -1 end
function Sea:choose(s)
	local flag = if s.slot > 0 and not s.lead then self.flags[s.slot] else nil
	if flag == "focus" then -- 集火：跟旗艦打同一艘
		local mine = self.slots[s.slot].ship
		if alive(mine) and mine.tgt and free(mine.tgt) then return mine.tgt end
	end
	local best, v = nil, nil
	for _, o in self.ships do
		if o.side == s.side or not free(o) then continue end
		local d = hypot(o.x - s.x, o.z - s.z)
		local q = d
		if flag == "free" then -- 各打各的：自己人已經在打的就盡量不挑
			for _, a in self.ships do if a ~= s and a.slot == s.slot and alive(a) and a.tgt == o then q += 220 end end
		elseif s.slot == 0 then q += if o.lead then 80 else 0 end -- 敵人先打僚艦，旗艦最後
		if o == s.tgt then q -= 25 end
		if not v or q < v then best, v = o, q end
	end
	return best
end
function Sea:think(s, dt)
	local o = self:choose(s)
	s.tgt, s.pick = o, o and o.id
	s.sail = 2
	if not o then s.helm, s.sail = 0, 1; return end
	local d, br = hypot(o.x - s.x, o.z - s.z), atan2(o.x - s.x, o.z - s.z)
	local board = s.board and s.rest <= 0 and o.rest <= 0 and s.crew > o.crew * .8 and s.hp < s.max * .8
	-- 想接舷卻追不上就先放棄，改回開砲，不然會一直繞圈
	s.hunt = if board and not s.giveUp then (s.hunt or 0) + dt else max(0, (s.hunt or 0) - dt * .7)
	if s.hunt > 14 then s.giveUp = true elseif s.hunt <= 0 then s.giveUp = false end
	if s.giveUp then board = false end
	local want
	if board then
		want = br
		if d < 60 then want = o.h + (if cos(s.h - o.h) < 0 then pi else 0) + clamp(wrap(br - o.h - (if cos(s.h - o.h) < 0 then pi else 0)), -.6, .6) end
		if Sea.canBoard(s, o) then s.react += dt; if s.react > 1.2 then s.react = 0; self:board(s); return end end
	else
		s.turnT = (s.turnT or 0) - dt
		local L, Q = wrap(br - pi / 2 - s.h), wrap(br + pi / 2 - s.h) -- 讓敵人落在左舷／右舷
		if s.turnT < 0 then s.way = if abs(L) < abs(Q) then 1 else -1; s.turnT = 7 + self.rnd:NextNumber() * 5 end
		local reach = s.far * min(1, s.fm)
		local k = clamp((d - reach * .6) / 70, -1, 1)
		want = br - s.way * (pi / 2 - k * 1.2)
		-- 一舷裝好了就把那一舷轉過去
		local l = Sea.charge(s, d) >= .6 or Sea.charge(s) >= .6
		local r = l
		if (l or r) and d < reach * .95 then want = s.h + (if l and r then (if abs(L) < abs(Q) then L else Q) elseif l then L else Q) end
		-- 太近打不到，先拉開
		if d < s.near * 1.25 then want = br + pi - s.way * .7 end
		-- 敵人跟玩家同方向繞圈、誰都打不到時，敵人突然反轉舵，讓出開砲的機會
		if s.side == 2 then
			s.idle = if l and r and Sea.aim(s, o) == 0 then (s.idle or 0) + dt else 0
			if s.idle > 9 then s.flip, s.idle = 5, -self.rnd:NextNumber() * 6 end
			s.flip = max(0, (s.flip or 0) - dt)
			if s.flip > 0 then want = s.h - sign(wrap(want - s.h)) * 1.2 end
		end
	end
	local out = hypot(s.x, s.z)
	if out > T.R - 130 then want = atan2(-s.x, -s.z) end
	for _, q in self.ships do
		if q == s or q.dead > 0 or (board and q == o) then continue end
		local e, a, R = hypot(q.x - s.x, q.z - s.z), wrap(atan2(q.x - s.x, q.z - s.z) - s.h), (q.len + s.len) * .45
		if e < R + 14 + s.v and abs(a) < atan2(R, max(e, 1)) + .15 then
			want = s.h - sign(a) * 1.2
			if q.side == s.side and s.id > q.id then s.sail = 1 end
		end
	end
	s.helm = clamp(wrap(want - s.h) * 1.8, -1, 1)
	local side = Sea.aim(s, o)
	local full = side > 0 and Sea.charge(s, d) >= .6 -- 打得到的砲裝好六成就開
	local c = if full then Sea.cover(s, o, self.ships) else nil
	if full and not (c and self.ships[c].side == s.side) then -- 自己人擋在中間就先不開
		s.react += dt
		local wait = if s.side == 2 then 1 else .6
		if s.side == 1 and Sea.rake(s, o) then wait = .25 end
		if s.react > wait then s.react = 0; self:fire(s) end
	elseif not board then s.react = 0 end
	if s.hp < s.max * .5 and s.side == 1 then self:repair(s) end
	if s.lead and s.side == 1 and Sea.charge(s) < .1 and side > 0 then self:quick(s) end
end

function Sea:step(dt)
	self.t += dt
	local ships = self.ships
	for _, s in ships do
		if s.dead > 0 then
			s.dead += dt; s.v *= 1 - dt * .7; s.w *= 1 - dt
		elseif s.melee then
			s.v *= 1 - dt * 2; s.w *= 1 - dt * 3
		else
			if s.auto then self:think(s, dt) else s.tgt = self:target(s) end
			if s.melee then continue end
			local go = if s.stun > 0 then 0 elseif s.sail == 2 then 1 elseif s.sail == 1 then .55 else 0
			local bend = min(1, abs(s.w) / s.turn) -- 轉得多急（0–1）
			go *= (1 - T.slow * bend) * Sea.sailing(self.wind - s.h)
			s.v += (s.speed * go - s.v) * dt * (if s.stun > 0 then 2.4 elseif s.speed * go < s.v then T.gain * (1.3 + bend * 1.9) else T.gain)
			-- 半帆轉得最靈活，全帆略鈍；舵要有水流過才有用，停住就完全轉不動
			local r = s.v / s.speed
			local nimble = if r < .5 then min(2.5 * max(0, r), .25 + 1.5 * r) else 1 - .3 * (r - .5)
			s.w += (s.helm * s.turn * nimble - s.w) * dt * T.swing
			s.h = wrap(s.h + s.w * dt)
			local crew = clamp(.5 + s.crew / s.crewMax * .6, .5, 1)
			for _, g in s.gun do
				if g.load < 1 then g.load = min(1, g.load + dt / (s.reload * g.q.reload) * crew) else g.full += dt end
			end
		end
		if s.mend > 0 and s.dead == 0 then s.mend -= dt; s.hp = min(s.max, s.hp + s.max * T.heal / T.fixT * dt) end
		s.quick = max(0, s.quick - dt); s.fix = max(0, s.fix - dt); s.stun = max(0, s.stun - dt); s.rest = max(0, s.rest - dt)
		s.x += sin(s.h) * s.v * dt; s.z += cos(s.h) * s.v * dt
		if s.push then
			s.x += s.push[1] * dt; s.z += s.push[2] * dt; s.push[3] -= dt
			if s.push[3] < 0 then s.push = nil end
		end
	end
	-- 接舷中的兩艘船慢慢靠攏、轉成平行
	for _, m in table.clone(self.melees) do
		local a, b = m.a, m.b
		local flip = if cos(a.h - b.h) < 0 then pi else 0
		local e = min(1, dt * 1.6)
		local da = wrap(b.h + flip - a.h)
		a.h = wrap(a.h + da * .5 * e); b.h = wrap(b.h - da * .5 * e)
		local q = if (b.x - a.x) * cos(a.h) - (b.z - a.z) * sin(a.h) > 0 then 1 else -1
		local gap = (a.beam + b.beam) * .5 + 1.2
		local mx, mz = (a.x + b.x) / 2, (a.z + b.z) / 2
		local lx, lz = cos(a.h) * q * gap / 2, -sin(a.h) * q * gap / 2
		a.x += (mx - lx - a.x) * e; a.z += (mz - lz - a.z) * e
		b.x += (mx + lx - b.x) * e; b.z += (mz + lz - b.z) * e
		m.t -= dt
		if m.t <= 0 then self:clash(m) end
	end
	-- 船撞船：推開，不扣血
	for i, a in ships do
		for j = i + 1, #ships do
			local b = ships[j]
			if a.dead > 3 or b.dead > 3 or (a.melee and a.melee == b.melee) then continue end
			local dx, dz = b.x - a.x, b.z - a.z
			local d = max(.01, hypot(dx, dz))
			local c = abs(cos(atan2(dx, dz) - a.h)); local c2 = abs(cos(atan2(dx, dz) - b.h))
			local R = a.beam * .5 + (a.len * .46 - a.beam * .5) * c ^ 3 + b.beam * .5 + (b.len * .46 - b.beam * .5) * c2 ^ 3 + 1
			if d < R then
				local ka = if a.melee then 0 elseif b.melee then 1 else b.len / (a.len + b.len)
				local p = (R - d) / d * min(1, dt * 6)
				a.x -= dx * p * ka; a.z -= dz * p * ka; b.x += dx * p * (1 - ka); b.z += dz * p * (1 - ka)
				a.v *= 1 - dt * .8; b.v *= 1 - dt * .8
			end
		end
	end
	-- 砲彈到了才扣血
	for i = #self.hits, 1, -1 do
		local q = self.hits[i]
		if self.t < q.t then continue end
		table.remove(self.hits, i)
		local o = q.o
		if o.dead > 0 then continue end
		o.hp -= q.n
		local men = min(o.crew - 1, floor(q.n / o.max * o.crewMax * (if q.rake == "stern" then .42 else .22) + .5))
		if men > 0 then o.crew -= men else men = 0 end
		if q.rake == "bow" then o.stun = T.stun end
		self:emit({ k = "hit", o = o.id, s = q.s.id, n = q.n, men = men, rake = q.rake })
		if o.hp <= 0 then self:down(o, "sunk", q.s) end
	end
	-- 旗艦開出戰場一陣子就算撤退
	for _, p in self.slots do
		local s = p.ship
		if p.lost or s.dead > 0 then continue end
		if hypot(s.x, s.z) > T.R and not s.melee then
			s.out += dt
			if s.out > T.leave then p.lost, p.fled = true, true; for _, q in ships do if q.slot == p.slot and q.dead == 0 then self:down(q, "left") end end end
		else s.out = 0 end
	end
	for _, s in ships do if not s.lead and s.dead == 0 and not s.melee then local d = hypot(s.x, s.z); if d > T.R + 20 then s.x *= (T.R + 20) / d; s.z *= (T.R + 20) / d end end end
	if self.boss.dead == 0 and hypot(self.boss.x, self.boss.z) > T.R then local d = hypot(self.boss.x, self.boss.z); self.boss.x *= T.R / d; self.boss.z *= T.R / d end
	if self.state == "fight" then
		if self.boss.dead > 0 then
			self.state, self.all = "won", true
			for _, s in ships do if s.side == 2 and s.dead == 0 then self.all = false end end
		else
			local left = false
			for _, p in self.slots do if not p.lost then left = true end end
			if not left then
				self.state, self.fled = "lost", true
				for _, p in self.slots do if not p.fled then self.fled = false end end
			end
		end
		if self.state ~= "fight" then self:emit({ k = "over", state = self.state, all = self.all, fled = self.fled, t = floor(self.t) }) end
	end
end

-- ---------- 傳給玩家的畫面資料（每艘 20 位元組） ----------
local MAX = 32000
function Sea:pack()
	local lead = {}
	for _, s in self.ships do if s.lead and s.slot > 0 then table.insert(lead, s) end end
	local b = buffer.create(7 + #self.ships * 20 + 9 * #lead)
	buffer.writef32(b, 0, self.t)
	buffer.writeu8(b, 4, #self.ships)
	local i8 = function(v) return clamp(floor(v * 127 + .5), -127, 127) end
	for i, s in self.ships do
		local o = 6 + (i - 1) * 20
		buffer.writei16(b, o, clamp(floor(s.x * 40 + .5), -MAX, MAX))
		buffer.writei16(b, o + 2, clamp(floor(s.z * 40 + .5), -MAX, MAX))
		buffer.writei16(b, o + 4, floor(s.h / pi * 32000))
		buffer.writeu8(b, o + 6, clamp(floor(s.v * 5 + .5), 0, 255))
		buffer.writei8(b, o + 7, i8(s.w))
		buffer.writeu16(b, o + 8, max(0, math.ceil(s.hp)))
		buffer.writeu16(b, o + 10, s.crew)
		buffer.writeu8(b, o + 12, floor(Sea.charge(s) * 250))
		buffer.writeu8(b, o + 14, s.tgt and s.tgt.id or 0)
		buffer.writeu8(b, o + 15, math.ceil(s.quick * 5))
		buffer.writeu8(b, o + 16, math.ceil(s.fix * 5))
		buffer.writeu8(b, o + 17, (if s.melee then (if s.melee.a == s then s.melee.b.id else s.melee.a.id) else 0))
		buffer.writeu8(b, o + 18, (if s.dead > 0 then 1 else 0) + (if s.auto then 2 else 0) + (if s.stun > 0 then 4 else 0) + (if s.rest > 0 then 8 else 0) + (if s.mend > 0 then 16 else 0) + s.sail * 32)
		buffer.writeu8(b, o + 19, if s.melee then clamp(floor(s.melee.t * 15), 0, 255) else clamp(floor(s.out * 15), 0, 255))
	end
	-- 旗艦每座砲裝到哪裡（251＝裝好又等了一下，威力多 15%）
	local o = 6 + #self.ships * 20
	buffer.writeu8(b, o, #lead)
	for i, s in lead do
		buffer.writeu8(b, o + 1 + (i - 1) * 9, s.id)
		for j, g in s.gun do buffer.writeu8(b, o + 1 + (i - 1) * 9 + j, floor(g.load * 250) + (if g.full >= T.over then 1 else 0)) end
	end
	return b
end
function Sea.unpack(b)
	local l = {}
	for i = 1, buffer.readu8(b, 4) do
		local o = 6 + (i - 1) * 20
		local f = buffer.readu8(b, o + 18)
		l[i] = {
			x = buffer.readi16(b, o) / 40, z = buffer.readi16(b, o + 2) / 40, h = buffer.readi16(b, o + 4) / 32000 * pi, v = buffer.readu8(b, o + 6) / 5, w = buffer.readi8(b, o + 7) / 127,
			hp = buffer.readu16(b, o + 8), crew = buffer.readu16(b, o + 10), charge = buffer.readu8(b, o + 12) / 250, tgt = buffer.readu8(b, o + 14), quick = buffer.readu8(b, o + 15) / 5, fix = buffer.readu8(b, o + 16) / 5,
			melee = buffer.readu8(b, o + 17), dead = f % 2 == 1, auto = f // 2 % 2 == 1, stun = f // 4 % 2 == 1, rest = f // 8 % 2 == 1, mend = f // 16 % 2 == 1, sail = f // 32, left = buffer.readu8(b, o + 19) / 15,
		}
	end
	local o = 6 + #l * 20
	for i = 1, buffer.readu8(b, o) do
		local q, g = o + 1 + (i - 1) * 9, {}
		for j = 1, 8 do g[j] = buffer.readu8(b, q + j) / 250 end -- 大於 1＝威力多 15%
		l[buffer.readu8(b, q)].gun = g
	end
	return buffer.readf32(b, 0), l
end
-- 開戰時傳一次：每艘船不會變的資料
function Sea:roster()
	local l = {}
	for i, s in self.ships do
		l[i] = { id = s.id, type = s.type, side = s.side, slot = s.slot, lead = s.lead, title = s.title, team = s.team, len = s.len, beam = s.beam, high = s.high, guns = s.guns, max = s.max, crewMax = s.crewMax, far = s.far * s.fm, near = s.near * s.nm, turn = s.turn, speed = s.speed, wind = self.wind }
	end
	return l
end

return Sea

end
MODS.AssetIndex=function(script,require)
-- 自動產生（pack.py）：圖集位置、網格與貼圖在資料裡的位置
return {
	rect = { ["b-target"] = { 3, 0, 0, 756, 210 }, ["b-lead"] = { 3, 0, 212, 594, 180 }, ["b-fire0"] = { 3, 0, 396, 432, 432 }, ["b-fire1"] = { 3, 436, 396, 432, 432 }, ["b-fire2"] = { 4, 0, 0, 432, 432 }, ["b-mate"] = { 3, 0, 832, 594, 156 }, ["b-wheel"] = { 4, 0, 436, 360, 360 }, ["b-radar"] = { 3, 760, 0, 240, 240 }, ["b-btn0"] = { 4, 436, 0, 240, 240 }, ["b-btn1"] = { 4, 436, 244, 240, 240 }, ["b-btn2"] = { 4, 364, 488, 240, 240 }, ["b-g1"] = { 3, 596, 244, 276, 144 }, ["b-flag0"] = { 3, 596, 832, 270, 132 }, ["b-flag1"] = { 4, 680, 0, 270, 132 }, ["b-gt"] = { 4, 680, 136, 276, 108 }, ["b-gb"] = { 4, 680, 248, 276, 99 }, ["b-dist"] = { 4, 0, 800, 216, 150 }, ["b-gm"] = { 4, 680, 352, 276, 63 }, ["b-hub0"] = { 4, 220, 800, 180, 180 }, ["b-hub1"] = { 4, 404, 732, 180, 180 }, ["b-arl0"] = { 4, 608, 488, 180, 180 }, ["b-arl1"] = { 4, 608, 672, 180, 180 }, ["b-arr0"] = { 4, 792, 420, 180, 180 }, ["b-arr1"] = { 4, 792, 604, 180, 180 }, ["b-lock"] = { 4, 792, 788, 180, 180 }, ["b-sel1"] = { 4, 0, 952, 204, 63 }, ["b-sel2"] = { 4, 404, 916, 204, 63 }, ["b-mini"] = { 3, 0, 992, 168, 30 }, ["k-fix"] = { 3, 876, 244, 96, 96 }, ["k-quick"] = { 3, 876, 344, 96, 90 }, ["k-sw0"] = { 3, 872, 436, 81, 81 }, ["k-auto0"] = { 3, 872, 520, 81, 81 }, ["k-sw1"] = { 3, 872, 604, 81, 81 }, ["k-sw2"] = { 3, 872, 688, 81, 81 }, ["k-auto2"] = { 3, 872, 772, 81, 81 }, ["b-wind"] = { 3, 868, 856, 72, 84 }, ["g-std"] = { 3, 596, 968, 90, 45 }, ["g-light"] = { 3, 688, 968, 90, 45 }, ["g-heavy"] = { 3, 780, 968, 90, 45 }, ["g-long"] = { 3, 872, 944, 90, 45 }, ["g-short"] = { 4, 680, 420, 90, 45 }, ["b-dot"] = { 3, 976, 244, 39, 45 }, ["i-anchor"] = { 2, 620, 580, 96, 96 }, ["i-cannon"] = { 2, 390, 560, 220, 220 }, ["a-boat"] = { 1, 2, 2, 200, 160 }, ["a-caravel"] = { 1, 206, 2, 200, 160 }, ["a-sloop"] = { 1, 410, 2, 200, 160 }, ["a-brig"] = { 1, 614, 2, 200, 160 }, ["a-galleon"] = { 1, 818, 2, 200, 160 }, ["a-frigate"] = { 1, 2, 166, 200, 160 }, ["a-heavy"] = { 1, 206, 166, 200, 160 }, ["a-liner"] = { 1, 410, 166, 200, 160 }, ["a-p-boat"] = { 1, 614, 166, 200, 160 }, ["a-p-sloop"] = { 1, 818, 166, 200, 160 }, ["a-g-boat"] = { 1, 2, 330, 200, 160 }, ["a-g-sloop"] = { 1, 206, 330, 200, 160 }, ["a-g-brig"] = { 1, 410, 330, 200, 160 }, ["a-g-frigate"] = { 1, 614, 330, 200, 160 }, ["a-g-heavy"] = { 1, 818, 330, 200, 160 }, ["a-p-brig"] = { 1, 2, 494, 200, 160 }, ["a-p-frigate"] = { 1, 206, 494, 200, 160 }, ["a-p-galleon"] = { 1, 410, 494, 200, 160 }, ["a-p-heavy"] = { 1, 614, 494, 200, 160 }, ["a-food"] = { 1, 2, 658, 124, 124 }, ["a-wood"] = { 1, 130, 658, 124, 124 }, ["a-wine"] = { 1, 258, 658, 124, 124 }, ["a-spice"] = { 1, 386, 658, 124, 124 }, ["a-salt"] = { 1, 514, 658, 124, 124 }, ["a-oil"] = { 1, 642, 658, 124, 124 }, ["a-wool"] = { 1, 770, 658, 124, 124 }, ["a-cloth"] = { 1, 898, 658, 124, 124 }, ["a-coral"] = { 1, 2, 786, 124, 124 }, ["a-glass"] = { 1, 130, 786, 124, 124 }, ["a-silk"] = { 1, 258, 786, 124, 124 }, ["a-carpet"] = { 1, 386, 786, 124, 124 }, ["a-sugar"] = { 1, 514, 786, 124, 124 }, ["a-fish"] = { 1, 642, 786, 124, 124 }, ["f-milo"] = { 2, 2, 2, 252, 252 }, ["f-martha"] = { 2, 258, 2, 252, 252 }, ["f-owen"] = { 2, 514, 2, 252, 252 }, ["f-rocco"] = { 2, 770, 2, 252, 252 }, ["s-milo"] = { 2, 2, 258, 380, 508 }, ["f-boss"] = { 2, 388, 258, 252, 252 }, ["i-coin"] = { 2, 2, 772, 64, 64 }, ["i-gun"] = { 2, 70, 772, 64, 64 }, ["i-box"] = { 2, 138, 772, 64, 64 }, ["i-fast"] = { 2, 206, 772, 64, 64 }, ["i-skull"] = { 2, 274, 772, 64, 64 }, ["i-clock"] = { 2, 342, 772, 64, 64 }, ["i-shield"] = { 2, 410, 772, 64, 64 }, ["i-stern"] = { 2, 478, 772, 64, 64 }, ["i-far"] = { 2, 546, 772, 64, 64 }, ["i-scale"] = { 2, 614, 772, 64, 64 }, ["i-yard"] = { 2, 682, 772, 64, 64 }, ["i-team"] = { 2, 750, 772, 64, 64 }, ["i-adm"] = { 2, 818, 772, 64, 64 }, ["i-star"] = { 2, 886, 772, 64, 64 }, ["i-r"] = { 2, 954, 772, 64, 64 }, ["i-l"] = { 2, 2, 840, 64, 64 }, ["i-snd"] = { 2, 70, 840, 64, 64 }, ["i-mut"] = { 2, 138, 840, 64, 64 }, ["i-sw"] = { 2, 206, 840, 64, 64 }, ["i-inn"] = { 2, 274, 840, 64, 64 }, ["i-dock"] = { 2, 342, 840, 64, 64 }, ["i-pal"] = { 2, 410, 840, 64, 64 }, ["i-mkt"] = { 2, 478, 840, 64, 64 }, ["i-gov"] = { 2, 546, 840, 64, 64 }, ["i-crown"] = { 2, 2, 908, 120, 78 }, ["i-wheel"] = { 2, 650, 260, 220, 220 }, ["i-sail0"] = { 2, 650, 490, 88, 70 }, ["i-sail1"] = { 2, 750, 490, 88, 70 }, ["i-sail2"] = { 2, 850, 490, 88, 70 } },
	mesh = { ["boat_bulwark"] = 0, ["boat_deck"] = 8720, ["boat_paint"] = 9416, ["boat_hull"] = 65492, ["boat_flag"] = 70804, ["boat_sails"] = 80052, ["boat_spars"] = 102316, ["boat_woodparts"] = 106672, ["boat_l_bulwark"] = 157916, ["boat_l_deck"] = 166636, ["boat_l_paint"] = 167332, ["boat_l_hull"] = 193952, ["boat_l_flag"] = 199264, ["boat_l_canvas"] = 208512, ["boat_l_spars"] = 213664, ["boat_l_woodparts"] = 218020, ["caravel_bulwark"] = 256520, ["caravel_deck"] = 268072, ["caravel_paint"] = 269432, ["caravel_hull"] = 366216, ["caravel_flag"] = 378728, ["caravel_sails"] = 387976, ["caravel_spars"] = 408440, ["caravel_woodparts"] = 416832, ["caravel_l_bulwark"] = 537892, ["caravel_l_deck"] = 549444, ["caravel_l_paint"] = 550804, ["caravel_l_hull"] = 592136, ["caravel_l_flag"] = 604648, ["caravel_l_canvas"] = 613896, ["caravel_l_spars"] = 619124, ["caravel_l_woodparts"] = 627516, ["sloop_bulwark"] = 689928, ["sloop_deck"] = 701608, ["sloop_paint1"] = 702968, ["sloop_paint2"] = 1312080, ["sloop_hull"] = 1570584, ["sloop_flag"] = 1586992, ["sloop_sails"] = 1596240, ["sloop_spars"] = 1730976, ["sloop_woodparts"] = 1750448, ["sloop_l_bulwark"] = 2418544, ["sloop_l_deck"] = 2430224, ["sloop_l_paint"] = 2431584, ["sloop_l_hull"] = 2639100, ["sloop_l_flag"] = 2655508, ["sloop_l_canvas"] = 2664756, ["sloop_l_spars"] = 2697884, ["sloop_l_woodparts"] = 2717356, ["brig_bulwark"] = 2986328, ["brig_deck"] = 3004584, ["brig_paint"] = 3005280, ["brig_hull"] = 3362496, ["brig_flag"] = 3379736, ["brig_sails"] = 3393592, ["brig_spars"] = 3500304, ["brig_woodparts"] = 3525368, ["brig_l_bulwark"] = 3784384, ["brig_l_deck"] = 3802640, ["brig_l_paint"] = 3803336, ["brig_l_hull"] = 3910640, ["brig_l_flag"] = 3927880, ["brig_l_canvas"] = 3941736, ["brig_l_spars"] = 3967692, ["brig_l_woodparts"] = 3992756, ["galleon_bulwark"] = 4081132, ["galleon_deck"] = 4094332, ["galleon_paint"] = 4098348, ["galleon_hull"] = 4527324, ["galleon_flag"] = 4552728, ["galleon_sails"] = 4571192, ["galleon_spars"] = 4637120, ["galleon_woodparts"] = 4660808, ["galleon_l_bulwark"] = 4994416, ["galleon_l_deck"] = 5007616, ["galleon_l_paint"] = 5011632, ["galleon_l_hull"] = 5123748, ["galleon_l_flag"] = 5149152, ["galleon_l_canvas"] = 5167616, ["galleon_l_spars"] = 5183272, ["galleon_l_woodparts"] = 5206960, ["frigate_bulwark"] = 5333112, ["frigate_deck"] = 5347640, ["frigate_paint"] = 5349664, ["frigate_hull"] = 5819876, ["frigate_flag"] = 5849044, ["frigate_sails"] = 5867508, ["frigate_spars"] = 5996172, ["frigate_woodparts"] = 6031208, ["frigate_l_bulwark"] = 6351448, ["frigate_l_deck"] = 6365976, ["frigate_l_paint"] = 6368000, ["frigate_l_hull"] = 6513892, ["frigate_l_flag"] = 6543060, ["frigate_l_canvas"] = 6561524, ["frigate_l_spars"] = 6592792, ["frigate_l_woodparts"] = 6627828, ["heavy_bulwark"] = 6719556, ["heavy_deck"] = 6741252, ["heavy_paint"] = 6743276, ["heavy_hull"] = 7325324, ["heavy_flag"] = 7360892, ["heavy_sails"] = 7379356, ["heavy_spars"] = 7508020, ["heavy_woodparts"] = 7544928, ["heavy_l_bulwark"] = 7943448, ["heavy_l_deck"] = 7965144, ["heavy_l_paint"] = 7967168, ["heavy_l_hull"] = 8127256, ["heavy_l_flag"] = 8162824, ["heavy_l_canvas"] = 8181288, ["heavy_l_spars"] = 8212240, ["heavy_l_woodparts"] = 8249148, ["liner_bulwark"] = 8340832, ["liner_deck"] = 8365536, ["liner_paint"] = 8368224, ["liner_hull"] = 9098516, ["liner_flag"] = 9142548, ["liner_sails"] = 9161012, ["liner_spars"] = 9295516, ["liner_woodparts"] = 9333360, ["liner_l_bulwark"] = 9864692, ["liner_l_deck"] = 9889396, ["liner_l_paint"] = 9892084, ["liner_l_hull"] = 10069780, ["liner_l_flag"] = 10113812, ["liner_l_canvas"] = 10132276, ["liner_l_spars"] = 10163256, ["liner_l_woodparts"] = 10201100, ["land0"] = 10312216, ["land1"] = 10316596, ["land2"] = 10328964, ["land3"] = 10458620, ["land4"] = 10531352, ["land5"] = 10535144, ["land6"] = 10586608, ["land7"] = 10620252, ["land8"] = 10683928, ["land9"] = 10687772, ["land10"] = 10715164, ["land11"] = 10823060, ["land12"] = 10947072, ["land13"] = 10965144, ["land14"] = 10999416, ["land15"] = 11101172, ["land16"] = 11196488, ["land17"] = 11302828, ["land18"] = 11369604, ["land19"] = 11374452, ["land20"] = 11433616, ["land21"] = 11521252, ["land22"] = 11577080, ["land23"] = 11619180, ["land24"] = 11690484, ["land25"] = 11737408, ["land26"] = 11738068, ["land27"] = 11767552, ["land28"] = 11819636, ["land29"] = 11870192, ["land30"] = 11917084, ["land31"] = 11957424, ["town_a"] = 11987620, ["town_b"] = 11988796, ["town_c"] = 11989972, ["town_d"] = 11991372, ["town_e"] = 11992720, ["town_f"] = 11998272, ["tree0"] = 12004184, ["tree1"] = 12010376, ["tree2"] = 12016568, ["tree3"] = 12022760, ["tree4"] = 12023352, ["tree5"] = 12027432 },
	tex = { ["canvas"] = { 0, 128 }, ["flag"] = { 65536, 16 }, ["flag_p"] = { 66560, 16 }, ["flag_g"] = { 67584, 16 }, ["canvas_p"] = { 68608, 128 }, ["canvas_g"] = { 134144, 128 }, ["boat_hull"] = { 199680, 512 }, ["boat_hull_p"] = { 1248256, 512 }, ["boat_deck"] = { 2296832, 512 }, ["boat_woodparts"] = { 3345408, 512 }, ["boat_sails"] = { 4393984, 256 }, ["boat_sails_p"] = { 4656128, 256 }, ["boat_sails_g"] = { 4918272, 256 }, ["boat_spars"] = { 5180416, 256 }, ["boat_bulwark"] = { 5442560, 256 }, ["boat_bulwark_p"] = { 5704704, 256 }, ["caravel_hull"] = { 5966848, 512 }, ["caravel_deck"] = { 7015424, 512 }, ["caravel_woodparts"] = { 8064000, 512 }, ["caravel_sails"] = { 9112576, 256 }, ["caravel_spars"] = { 9374720, 256 }, ["caravel_bulwark"] = { 9636864, 256 }, ["sloop_hull"] = { 9899008, 1024 }, ["sloop_hull_p"] = { 14093312, 512 }, ["sloop_deck"] = { 15141888, 512 }, ["sloop_woodparts"] = { 16190464, 512 }, ["sloop_sails"] = { 17239040, 512 }, ["sloop_sails_p"] = { 18287616, 256 }, ["sloop_sails_g"] = { 18549760, 256 }, ["sloop_spars"] = { 18811904, 256 }, ["sloop_bulwark"] = { 19074048, 256 }, ["sloop_bulwark_p"] = { 19336192, 256 }, ["brig_hull"] = { 19598336, 1024 }, ["brig_hull_p"] = { 23792640, 512 }, ["brig_deck"] = { 24841216, 512 }, ["brig_woodparts"] = { 25889792, 512 }, ["brig_sails"] = { 26938368, 512 }, ["brig_sails_p"] = { 27986944, 256 }, ["brig_sails_g"] = { 28249088, 256 }, ["brig_spars"] = { 28511232, 256 }, ["brig_bulwark"] = { 28773376, 256 }, ["brig_bulwark_p"] = { 29035520, 256 }, ["galleon_hull"] = { 29297664, 1024 }, ["galleon_deck"] = { 33491968, 512 }, ["galleon_woodparts"] = { 34540544, 512 }, ["galleon_sails"] = { 35589120, 512 }, ["galleon_spars"] = { 36637696, 256 }, ["galleon_bulwark"] = { 36899840, 256 }, ["frigate_hull"] = { 37161984, 1024 }, ["frigate_hull_p"] = { 41356288, 512 }, ["frigate_deck"] = { 42404864, 512 }, ["frigate_woodparts"] = { 43453440, 512 }, ["frigate_sails"] = { 44502016, 512 }, ["frigate_sails_p"] = { 45550592, 256 }, ["frigate_sails_g"] = { 45812736, 256 }, ["frigate_spars"] = { 46074880, 256 }, ["frigate_bulwark"] = { 46337024, 256 }, ["frigate_bulwark_p"] = { 46599168, 256 }, ["heavy_hull"] = { 46861312, 1024 }, ["heavy_deck"] = { 51055616, 512 }, ["heavy_woodparts"] = { 52104192, 512 }, ["heavy_sails"] = { 53152768, 512 }, ["heavy_sails_g"] = { 54201344, 256 }, ["heavy_spars"] = { 54463488, 256 }, ["heavy_bulwark"] = { 54725632, 256 }, ["liner_hull"] = { 54987776, 1024 }, ["liner_deck"] = { 59182080, 512 }, ["liner_woodparts"] = { 60230656, 512 }, ["liner_sails"] = { 61279232, 512 }, ["liner_spars"] = { 62327808, 256 }, ["liner_bulwark"] = { 62589952, 256 }, ["town"] = { 62852096, 256 } },
	fx = { ["cloud1"] = { 0, 256, 256 }, ["cloud2"] = { 262144, 256, 256 }, ["cloud3"] = { 524288, 256, 256 }, ["wave"] = { 786432, 512, 512 }, ["foam"] = { 1835008, 512, 512 } },
	looks = { ["boat"] = { "bulwark", "deck", "paint", "hull", "flag", "sails", "spars", "woodparts" }, ["boat_l"] = { "bulwark", "deck", "paint", "hull", "flag", "canvas", "spars", "woodparts" }, ["caravel"] = { "bulwark", "deck", "paint", "hull", "flag", "sails", "spars", "woodparts" }, ["caravel_l"] = { "bulwark", "deck", "paint", "hull", "flag", "canvas", "spars", "woodparts" }, ["sloop"] = { "bulwark", "deck", "paint1", "paint2", "hull", "flag", "sails", "spars", "woodparts" }, ["sloop_l"] = { "bulwark", "deck", "paint", "hull", "flag", "canvas", "spars", "woodparts" }, ["brig"] = { "bulwark", "deck", "paint", "hull", "flag", "sails", "spars", "woodparts" }, ["brig_l"] = { "bulwark", "deck", "paint", "hull", "flag", "canvas", "spars", "woodparts" }, ["galleon"] = { "bulwark", "deck", "paint", "hull", "flag", "sails", "spars", "woodparts" }, ["galleon_l"] = { "bulwark", "deck", "paint", "hull", "flag", "canvas", "spars", "woodparts" }, ["frigate"] = { "bulwark", "deck", "paint", "hull", "flag", "sails", "spars", "woodparts" }, ["frigate_l"] = { "bulwark", "deck", "paint", "hull", "flag", "canvas", "spars", "woodparts" }, ["heavy"] = { "bulwark", "deck", "paint", "hull", "flag", "sails", "spars", "woodparts" }, ["heavy_l"] = { "bulwark", "deck", "paint", "hull", "flag", "canvas", "spars", "woodparts" }, ["liner"] = { "bulwark", "deck", "paint", "hull", "flag", "sails", "spars", "woodparts" }, ["liner_l"] = { "bulwark", "deck", "paint", "hull", "flag", "canvas", "spars", "woodparts" } },
	parts = { ["ui1"] = 3, ["ui3"] = 5, ["ui4"] = 5, ["ui2"] = 8, ["sea"] = 3, ["ground1"] = 10, ["ground2"] = 11, ["ground3"] = 9, ["fx"] = 4, ["mesh"] = 36, ["tex"] = 24, ["town"] = 14, ["skin"] = 2 },
	skin = { ["wood"] = { 0, 360, 180, 3, 16, 16, 16, 16 }, ["woodhot"] = { 259200, 360, 180, 3, 16, 16, 16, 16 }, ["tag"] = { 518400, 270, 90, 3, 10, 10, 10, 10 }, ["taghot"] = { 615600, 270, 90, 3, 10, 10, 10, 10 }, ["round"] = { 712800, 126, 126, 3, 20.5, 20.5, 20.5, 20.5 }, ["pillw"] = { 776304, 320, 92, 2, 23, 23, 23, 23 }, ["bar"] = { 894064, 480, 92, 2, 4, 6, 8, 6 }, ["foot"] = { 1070704, 480, 124, 2, 8, 6, 4, 6 }, ["card"] = { 1308784, 300, 180, 3, 12, 12, 12, 12 }, ["on"] = { 1524784, 300, 180, 3, 16, 16, 16, 16 }, ["hot"] = { 1740784, 300, 180, 3, 16, 16, 16, 16 }, ["go"] = { 1956784, 360, 138, 3, 14, 14, 14, 14 }, ["gohot"] = { 2155504, 360, 138, 3, 14, 14, 14, 14 }, ["alt"] = { 2354224, 360, 138, 3, 14, 14, 14, 14 }, ["off"] = { 2552944, 360, 138, 3, 14, 14, 14, 14 }, ["red"] = { 2751664, 360, 96, 3, 8, 16, 8, 16 }, ["redtag"] = { 2889904, 180, 78, 3, 8, 8, 8, 8 }, ["green"] = { 2946064, 180, 78, 3, 8, 8, 8, 8 }, ["pill"] = { 3002224, 120, 30, 3, 4.5, 4.5, 4.5, 4.5 }, ["fill"] = { 3016624, 120, 24, 3, 3.5, 3.5, 3.5, 3.5 }, ["bub"] = { 3028144, 400, 220, 2, 18, 18, 18, 18 }, ["frame"] = { 3380144, 300, 300, 2.5, 24, 24, 24, 24 }, ["sea"] = { 3740144, 948, 768, 2, 0, 0, 0, 0 } },
	town = { ["street"] = { 0, 1360, 1020, 0.00000, 0.00000, 1.00000, 1.00000 }, ["DI"] = { 1387968, 577, 564, 0.00000, 0.44706, 0.42426, 1.00000 }, ["D"] = { 1714164, 577, 564, 0.00000, 0.44706, 0.42426, 1.00000 }, ["I"] = { 2040360, 577, 564, 0.00000, 0.44706, 0.42426, 1.00000 }, ["P"] = { 2366556, 544, 781, 0.60000, 0.23431, 1.00000, 1.00000 }, ["inn"] = { 2792188, 780, 800, 0.00000, 0.00000, 0.57353, 0.78431 }, ["pal"] = { 3416956, 780, 800, 0.00000, 0.00000, 0.57353, 0.78431 } },
}

end
MODS.Paint=function(script,require)

-- 介面畫筆：每次把整個畫面列成一張清單，和上次比較，只更新有變的地方。
-- 座標是「點」，外層用 UIScale 放大到各種螢幕。
local TextService = game:GetService("TextService")
local Assets = require(script.Parent.Assets)

local Paint = {}
Paint.__index = Paint
Paint.act = nil -- function(名稱, 資料)

local FONT = Enum.Font.GothamBold
-- 14 點以上用襯線字（Noto Serif TC）；載入不了就全部維持原本的字
local SERIF, SANS = nil, Font.fromEnum(FONT)
local serif = { on = false, k = 1, line = 1, wide = 1 }
Paint.serif = serif
function Paint.loadFont() do return end
	local ok, err = pcall(function()
		local f = Font.new("rbxassetid://12187368093", Enum.FontWeight.Heavy)
		local function size(font, text)
			local p = Instance.new("GetTextBoundsParams")
			p.Font, p.Text, p.Size, p.Width = font, text, 50, 4000
			return TextService:GetTextBoundsAsync(p)
		end
		-- 不同字型同一個字級會差很多，量過再換算成一樣大
		local a, b, c, d = size(SANS, "船隊貿易"), size(f, "船隊貿易"), size(SANS, "0123456789"), size(f, "0123456789")
		if b.X < 10 or a.X < 10 then error("量不到字寬") end
		local k = math.clamp(a.X / b.X, .7, 1.6)
		SERIF, serif.k, serif.line, serif.wide = f, k, math.max(1, b.Y * k / a.Y), math.max(1, d.X * k / c.X)
		serif.on = true
	end)
	if not ok then warn("襯線字載入失敗，改用原本的字", err) end
end
local function hex(s) return Color3.fromHex(s) end
local C = {
	ink = hex("#fff3d6"), dim = hex("#b9d3d6"), gold = hex("#ffd566"), up = hex("#7be39a"), dn = hex("#ff9c82"), brass = hex("#e2ab48"), sea = hex("#123642"),
	card1 = hex("#1f505e"), card2 = hex("#174250"), wood1 = hex("#6b4124"), wood2 = hex("#3a2010"), dark = hex("#0c2a34"), go1 = hex("#ffd566"), go2 = hex("#f0a02a"), brown = hex("#43240c"), title = hex("#ffe2a0"), black = Color3.new(0, 0, 0), white = Color3.new(1, 1, 1),
}
Paint.C = C
-- 樣式：上色 1、下色 2、框線、框線粗細、圓角
local STYLE = {
	card = { C.card1, C.card2, hex("#0d2c36"), 1.5, 8 },
	on = { hex("#2c7486"), hex("#1f5a6a"), C.brass, 2.5, 8 },
	hot = { hex("#2c7486"), hex("#1f5a6a"), hex("#ffe98a"), 4, 8 },
	wood = { C.wood1, C.wood2, C.brass, 2, 10 },
	woodhot = { hex("#8a5630"), hex("#4a2a15"), hex("#ffe98a"), 4, 10 },
	bar = { C.wood1, C.wood2, nil, 0, 0 },
	foot = { C.wood1, C.wood2, nil, 0, 0 },
	ribbon = { hex("#e2572f"), hex("#c23a1c"), nil, 0, 4 },
	sea = { C.sea, C.sea, nil, 0, 0 },
	panel = { C.sea, C.sea, C.brass, 3, 12 },
	go = { C.go1, C.go2, hex("#7a4a10"), 2, 9 },
	gohot = { hex("#ffe58e"), hex("#ffb53d"), C.white, 4, 9 },
	alt = { hex("#2d6a7a"), hex("#1d4a58"), hex("#0d2c36"), 2, 9 },
	off = { hex("#4c5f64"), hex("#3e5055"), hex("#24363b"), 2, 9 },
	red = { hex("#e2572f"), hex("#c23a1c"), nil, 0, 4 },
	green = { hex("#3f9a56"), hex("#2d7a42"), hex("#1c4d2a"), 2, 8 },
	pill = { hex("#0c2a34"), hex("#0c2a34"), nil, 0, 20 },
	line = { C.brass, C.brass, nil, 0, 0 },
	bub = { hex("#fff6df"), hex("#f3e2ba"), C.brass, 3, 12 },
	none = { C.white, C.white, nil, 0, 0, 1 },
	dim = { C.black, C.black, nil, 0, 0, .45 },
}
Paint.STYLE = STYLE

local made=0
Paint.all={}
function Paint.new(parent) made+=1 local o=Paint.make(parent) o.id=made o.last={} Paint.all[made]=o return o end
function Paint.make(parent) return setmetatable({ parent = parent, cmds = {}, prev = {}, inst = {}, n = 0 }, Paint) end
function Paint:begin() self.n = 0; self.cmds = {} end
local function add(self, c) self.n += 1; self.cmds[self.n] = c; return c end

-- 樣式對應到哪一種材質
local SKIN = { card = "card", on = "on", hot = "hot", wood = "wood", woodhot = "woodhot", bar = "bar", foot = "foot", panel = "card", go = "go", gohot = "gohot", alt = "alt", off = "off", red = "redtag", ribbon = "red", green = "green", pill = "pill", line = "fill", bub = "bub" }
local function skinOf(style, r)
	if style == "wood" or style == "woodhot" then
		if r == 6 then return if style == "wood" then "tag" else "taghot" end
		if r == 21 then return "round" end
		if r and r >= 17 then return "pillw" end
	end
	return SKIN[style]
end

-- 方塊；opt：act、d（按下時送出的資料）、c1/c2（顏色）、r（圓角）、stroke、a（透明度）、off（不能按）
function Paint:box(x, y, w, h, style, opt)
	opt = opt or {}
	local s = STYLE[style]
	local n = if opt.c1 then nil else skinOf(style, opt.r)
	if n == "pill" and h < 10 then x, y, w, h = x - 1, y - 1.5, w + 2, h + 3 end
	return add(self, { n = n, k = if opt.act and not opt.off then "btn" else "box", x = x, y = y, w = w, h = h, c1 = opt.c1 or s[1], c2 = opt.c2 or opt.c1 or s[2], sc = opt.stroke or not n and s[3] or false, sw = if opt.stroke then opt.sw or 2 elseif s[3] then s[4] else 0, r = opt.r or s[5], a = opt.a or s[6] or 0, act = opt.act, d = opt.d })
end
-- 文字；opt：c 顏色、al（l/c/r）、va（t/c/b）、wrap、out（描邊顏色）
function Paint:text(x, y, w, h, text, size, opt)
	opt = opt or {}
	return add(self, { k = "text", f = size >= 14 or opt.serif or false, x = x, y = y, w = w, h = h, text = text, s = size, c = opt.c or C.ink, al = opt.al or "l", va = opt.va or "c", wrap = opt.wrap or false, out = opt.out or false, a = opt.a or 0 })
end
function Paint:pic(x, y, w, h, key, opt)
	return add(self, { k = "pic", x = x, y = y, w = w, h = h, key = key, c = opt and opt.c or C.white, a = opt and opt.a or 0, rot = opt and opt.rot or 0 })
end

local cache = {}
local function plain(t) return (t:gsub("<.->", "")) end
function Paint.width(text, size)
	local key = size .. text
	local v = cache[key]
	if not v then v = TextService:GetTextSize(plain(text), size, FONT, Vector2.new(4000, 200)).X; cache[key] = v end
	return if size >= 14 then v * serif.wide else v
end
function Paint.height(text, size, w) return TextService:GetTextSize(plain(text), size, FONT, Vector2.new(if size >= 14 then w / serif.wide else w, 4000)).Y * 1.04 * (if size >= 14 then serif.line else 1) end


local function hx(c) return if c then c:ToHex() else "" end
local r1=function(v) return math.floor(v*10+.5)/10 end
function Paint:commit()
	for i=1,self.n do
		local c=self.cmds[i]
		local s
		local at=c.k.."\1"..r1(c.x).."\1"..r1(c.y).."\1"..r1(c.w).."\1"..r1(c.h).."\1"..c.a.."\1"
		if c.k=="text" then s=at..c.text.."\1"..c.s.."\1"..hx(c.c).."\1"..c.al.."\1"..c.va.."\1"..(if c.wrap then 1 else 0).."\1"..(if c.f then 1 else 0)
		elseif c.k=="pic" then s=at..c.key.."\1"..hx(c.c).."\1"..c.rot
		else s=at..hx(c.c1).."\1"..hx(c.c2).."\1"..hx(c.sc or nil).."\1"..c.sw.."\1"..c.r.."\1"..(c.n or "") end
		if self.last[i]~=s then self.last[i]=s OUT("C",self.id,i,s) end
	end
	if self.sent~=self.n then self.sent=self.n OUT("L",self.id,self.n) for i=#self.last,self.n+1,-1 do self.last[i]=nil end end
end
return Paint

end
MODS.Scene=function(script,require)

-- 海戰的 3D 畫面：海、船、扇形射程、砲火、鏡頭。只負責畫，勝負由伺服器決定。
local Lighting = game:GetService("Lighting")
local Assets = require(script.Parent.Assets)
local Sea = require(script.Parent.Sea)
local sin, cos, max, min, pi, atan2 = math.sin, math.cos, math.max, math.min, math.pi, math.atan2
local clamp, V3, wrap = math.clamp, Vector3.new, Sea.wrap
local Scene = { T = 0, w = 860, h = 400, look = 0, tip = 0, fine = true }
local folder, cam
local function rn(v) return (math.random() - .5) * 2 * v end

-- ---------- 海 ----------
local waves = {}
local function flat(x, y, z, w, d, parent)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material, p.Size, p.CFrame = Enum.Material.SmoothPlastic, V3(w, .2, d), CFrame.new(x, y - .1, z)
	p.Parent = parent
	return p
end
-- 會流動的波光和浪花：蓋在海面上的透明薄片
local function ripple(x, z, w, d, parent)
	local p = flat(x, .3, z, w, d, parent)
	p.Transparency = 1
	for i, q in { { "wave", 150, 2.2, 1.3 }, { "foam", 230, 3.4, .9 } } do
		local t = Assets.film("Texture", q[1])
		t.StudsPerTileU, t.StudsPerTileV, t.ZIndex = q[2], q[2], i
		t.Parent = p
		table.insert(waves, { t = t, n = q[2], u = q[3], v = q[4] })
	end
end
function Scene.sea(dt)
	for _, w in waves do
		w.t.OffsetStudsU = (w.t.OffsetStudsU + dt * w.u) % w.n
		w.t.OffsetStudsV = (w.t.OffsetStudsV + dt * w.v) % w.n
	end
end

-- ---------- 船 ----------
local units, moveP, moveC = {}, {}, {}
local fire, smokeAt, splash, spark
local function unit(key, type, team)
	local o = units[key]
	local fine = Scene.fine and Assets.fine[type] or false
	if o and o.type == type and o.fine == fine then return o end
	if o then for _, p in o.parts do p:Destroy() end end
	o = Assets.ship(type, if team == "n" then nil else team, fine)
	o.team = team -- n 是路過的船，和自己的船用同一套帆
	o.fine = fine
	o.type, o.roll, o.sm, o.k = type, 0, 0, 0
	local hull = o.parts[o.hull]
	-- 尾浪：中間一道亮的，外面一道寬而淡的
	o.a, o.b, o.c, o.d = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Attachment")
	for _, a in { o.a, o.b, o.c, o.d } do a.Parent = hull end
	local function wake(a, b, life, grow, alpha)
		local t = Instance.new("Trail")
		t.Attachment0, t.Attachment1, t.Lifetime, t.MinLength, t.LightInfluence = a, b, life, .4, 1
		t.Color, t.Transparency = ColorSequence.new(Color3.fromRGB(240, 252, 254)), NumberSequence.new(alpha, 1)
		t.WidthScale = NumberSequence.new(1, grow)
		t.Parent = hull
		return t
	end
	o.trail, o.trail2 = wake(o.a, o.b, 1.7, 1.5, .2), wake(o.c, o.d, 3.2, 3.2, .62)
	for _, p in o.parts do p.CastShadow = true; p.Parent = folder end
	units[key] = o
	return o
end
local function drop(key) local o = units[key]; if o then for _, p in o.parts do p:Destroy() end; units[key] = nil end end
function Scene.clearUnits() for k in units do drop(k) end end
function Scene.kick(key, v) local o = units[key]; if o then o.roll += v end end

-- s：x,z（stud）、h 船頭方向、v 速度、w 轉向、len、beam、id、hp、max、dead；k 放大倍率
local function pose(o, s, k, dt)
	do OUT("S", o.type, o.team or "", math.round(s.x*20)/20, math.round(s.z*20)/20, math.round(s.h*1000)/1000, s.len, s.beam, math.round(s.hp/s.max*100)/100, math.round(s.dead*100)/100, math.round(s.v*10)/10, math.round((s.w or 0)*100)/100, s.id) return end
	k = math.round(k * 25) / 25
	local z = o.base * k
	if o.k ~= k then
		o.k = k
		for i, p in o.parts do p.Size = o.size[i] * z end
		local h = o.off[o.hull] * z
		o.a.Position, o.b.Position = V3(s.beam * .22, .5, -s.len * .36) - h, V3(-s.beam * .22, .5, -s.len * .36) - h
		o.c.Position, o.d.Position = V3(s.beam * .44, .42, -s.len * .1) - h, V3(-s.beam * .44, .42, -s.len * .1) - h
	end
	local T, big = Scene.T, min(1, 16 / s.len)
	o.roll += ((s.w or 0) * .2 * min(1, s.v / 5) - o.roll) * min(1, dt * 3)
	local y = sin(T * 1.3 + s.x * .05 + s.id) * .28 * big
	local px, rz = sin(T * 1.05 + s.id * 1.7) * .03 * big, o.roll * big + sin(T * 1.1 + s.id) * .03 * big
	if s.dead > 0 then
		y -= s.dead * s.dead * .16 * (s.len / 10 + .4)
		px -= s.dead * .075
		rz += s.dead * .09 * (if s.id % 2 == 1 then 1 else -1)
	end
	o.trail.Enabled = s.v > 1 and s.dead == 0
	o.trail2.Enabled = o.trail.Enabled
	local cf = CFrame.new(s.x, y, s.z) * CFrame.Angles(0, s.h, 0) * CFrame.Angles(px, 0, rz)
	for i, p in o.parts do table.insert(moveP, p); table.insert(moveC, cf * CFrame.new(o.off[i] * z)) end
	local r = s.hp / s.max
	if r < .5 and s.dead < 5 then
		o.sm -= dt
		if o.sm < 0 then
			o.sm = if r < .25 then .12 else .25
			local at = V3(s.x + rn(s.len * .2), 3, s.z + rn(s.len * .2))
			smokeAt(at, 1)
			if r < .25 then fire(at, 1) end
		end
	end
end
local function flush()
	if #moveP > 0 then workspace:BulkMoveTo(moveP, moveC, Enum.BulkMoveMode.FireCFrameChanged) end
	table.clear(moveP); table.clear(moveC)
end


-- ---------- 砲火 ----------
local balls, puffs, pi0 = {}, {}, 0
function Scene.fxInit()
	local host = Instance.new("Part")
	host.Name, host.Anchored, host.Transparency, host.CanCollide, host.CanQuery, host.Size = "Fx", true, 1, false, false, V3(1, 1, 1)
	host.Parent = folder
	local function em(at, name, tex, c, size, life, speed, acc, light, a)
		local e = Instance.new("ParticleEmitter")
		e.Name, e.Enabled, e.Texture, e.Color = name, false, tex, ColorSequence.new(c)
		e.Size, e.Lifetime, e.Speed = size, life, speed
		e.SpreadAngle, e.Acceleration, e.LightEmission, e.LightInfluence = Vector2.new(50, 50), acc, light, 1 - light
		e.Rotation, e.Transparency, e.Drag = NumberRange.new(0, 360), NumberSequence.new(a, 1), 1.2
		e.Parent = at
	end
	local smoke = "rbxasset://textures/particles/smoke_main.dds"
	for i = 1, 40 do
		local a = Instance.new("Attachment")
		em(a, "smoke", smoke, Color3.fromRGB(232, 228, 220), NumberSequence.new(5, 15), NumberRange.new(1, 2.2), NumberRange.new(2, 7), V3(0, 2, 0), 0, .35)
		em(a, "dark", smoke, Color3.fromRGB(58, 54, 52), NumberSequence.new(3, 8), NumberRange.new(1.4, 2.4), NumberRange.new(2, 5), V3(0, 3, 0), 0, .4)
		em(a, "splash", smoke, Color3.fromRGB(240, 252, 255), NumberSequence.new(3, 8), NumberRange.new(.6, 1.1), NumberRange.new(9, 17), V3(0, -26, 0), .1, .2)
		em(a, "wood", "rbxasset://textures/particles/sparkles_main.dds", Color3.fromRGB(255, 178, 84), NumberSequence.new(3, .6), NumberRange.new(.4, .9), NumberRange.new(8, 18), V3(0, -20, 0), .7, 0)
		em(a, "fire", "rbxasset://textures/particles/fire_main.dds", Color3.fromRGB(255, 150, 60), NumberSequence.new(7, 2), NumberRange.new(.4, .8), NumberRange.new(2, 6), V3(0, 5, 0), .9, .1)
		a.Parent = host
		puffs[i] = a
	end
	for i = 1, 90 do
		local p = Instance.new("Part")
		p.Shape, p.Size, p.Color, p.Material = Enum.PartType.Ball, V3(2.6, 2.6, 2.6), Color3.fromRGB(28, 28, 30), Enum.Material.SmoothPlastic
		p.Anchored, p.CanCollide, p.CanQuery, p.CastShadow, p.Transparency = true, false, false, false, 1
		p.Parent = folder
		balls[i] = p
	end
end
local function emit(pos, list)
	for k, n in list do OUT("F", k, n, math.round(pos.X*10)/10, math.round(pos.Y*10)/10, math.round(pos.Z*10)/10) end
	do return end
	pi0 = pi0 % #puffs + 1
	local a = puffs[pi0]
	a.WorldPosition = pos
	for k, n in list do a[k]:Emit(n) end
end
smokeAt = function(p, n) emit(p, { dark = n }) end
fire = function(p, n) emit(p, { fire = n * 2 }) end
splash = function(p, n) emit(p, { splash = n }) end
spark = function(p) emit(p, { wood = 10, dark = 3, fire = 3 }) end



-- ---------- 扇形射程 ----------
-- 射程只畫細白線：左右舷各一個扇形，打得到目標的那一邊變金色
local SEG, lines, A = 12, {}, Sea.T
local function line(w, c, a)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material, p.Color, p.Transparency, p.Size = Enum.Material.Neon, c, a, V3(w, .1, 1)
	p.Parent = folder
	return p
end
local function place(p, w, x1, z1, x2, z2, y)
	local dx, dz = x2 - x1, z2 - z1
	local d = math.sqrt(dx * dx + dz * dz)
	if math.abs(p.Size.Z - d) > .05 then p.Size = V3(w, .1, d) end
	return CFrame.new((x1 + x2) / 2, y, (z1 + z2) / 2) * CFrame.Angles(0, atan2(dx, dz), 0)
end
function Scene.init()
	folder = Instance.new("Folder"); folder.Name = "World"; folder.Parent = workspace
	cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	pcall(function() workspace.Terrain:Clear() end)
	flat(0, 0, 0, 2040, 2040, folder).Color = Color3.fromRGB(20, 92, 132)
	for i = -1, 1, 2 do for j = -1, 1, 2 do flat(i * 2040, 0, 0, 2040, 2040, folder).Color = Color3.fromRGB(20, 92, 132); flat(j * 1020 + i * 1020, 0, j * 2040, 2040, 2040, folder).Color = Color3.fromRGB(20, 92, 132) end end
	ripple(0, 0, 2040, 2040, folder)
	Scene.fxInit()
	for side = 1, 2 do lines[side] = {}; for i = 1, SEG * 2 + 2 do lines[side][i] = line(.8, Color3.new(1, 1, 1), .5) end end
	-- 戰場的邊界：一圈虛線
	for i = 1, 72 do
		local a, b = i / 72 * 2 * pi, (i + .6) / 72 * 2 * pi
		local p = line(2, Color3.new(1, 1, 1), .45)
		p.CFrame = place(p, 2, sin(a) * A.R, cos(a) * A.R, sin(b) * A.R, cos(b) * A.R, .5)
	end
	Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = Color3.fromRGB(190, 216, 226), 650, 1900
end
local GOLD, WHITE, RED = Color3.fromRGB(255, 206, 92), Color3.fromRGB(232, 246, 250), Color3.fromRGB(255, 96, 62)
local function sectors(s, r, side, rake)
	local off = s.melee > 0 or s.dead
	do if not off then OUT("A", s.x, s.z, s.h, r.near, r.far, A.arc, side, if rake then 1 else 0) end return end
	for k = 1, 2 do
		local on = side == k
		local c, a = if on then (if rake then RED else GOLD) else WHITE, if off then 1 elseif on then .1 else .55
		local h = s.h + (if k == 1 then pi / 2 else -pi / 2)
		local function at(u, d) return s.x + sin(h + u) * d, s.z + cos(h + u) * d end
		for i, p in lines[k] do
			if p.Color ~= c then p.Color = c end
			if p.Transparency ~= a then p.Transparency = a end
			if off then continue end
			local x1, z1, x2, z2
			if i > SEG + 2 then -- 內圈：最小射程
				local j = i - SEG - 2; x1, z1 = at(((j - 1) / SEG * 2 - 1) * A.arc, r.near); x2, z2 = at((j / SEG * 2 - 1) * A.arc, r.near)
			elseif i <= SEG then x1, z1 = at(((i - 1) / SEG * 2 - 1) * A.arc, r.far); x2, z2 = at((i / SEG * 2 - 1) * A.arc, r.far)
			else local u = if i == SEG + 1 then A.arc else -A.arc; x1, z1 = at(u, r.near); x2, z2 = at(u, r.far) end
			table.insert(moveP, p); table.insert(moveC, place(p, .8, x1, z1, x2, z2, .5))
		end
	end
end

-- ---------- 一場海戰 ----------
local roster, state, flying = {}, {}, {}
function Scene.start(l)
	Scene.clearUnits()
	roster, state, flying = l, {}, {}
	Scene.fine = true
	for _, b in balls do b.Transparency = 1 end
end
-- l：這一刻每艘船的位置（已經補間）；me：自己的旗艦編號
function Scene.draw(l, me, dt)
	Scene.sea(dt)
	local s0 = l[me]
	for i, s in l do
		local r = roster[i]
		local q = state[i] or { dead = 0 }
		state[i] = q
		if s.dead and q.how ~= "taken" then q.dead += dt end
		if q.dead > 9 or q.how == "left" then drop(i); continue end
		-- 離得遠的船用簡化船模，船多時手機才不會卡
		if s0 then
			local d = math.sqrt((s.x - s0.x) ^ 2 + (s.z - s0.z) ^ 2)
			q.near = d < (if q.near then 150 else 115) -- 進出距離不同，才不會在邊界一直換船模
		end
		Scene.fine = #l <= 6 or i == me or q.near == true
		pose(unit(i, r.type, if r.side == 2 then r.team else nil), { x = s.x, z = s.z, h = s.h, v = s.v, w = s.w * 2, len = r.len, beam = r.beam, id = i, hp = s.hp, max = r.max, dead = q.dead }, 1, dt)
	end
	if s0 then
		local t = l[s0.tgt]
		local side = if t and not t.dead then Sea.aim({ x = s0.x, z = s0.z, h = s0.h, far = roster[me].far, near = roster[me].near }, t) else 0
		if side > 0 and Sea.cover(s0, t, l, roster) then side = 0 end -- 被擋住就不亮金線
		sectors(s0, roster[me], side, side > 0 and Sea.rake(s0, t))
	end
	-- 砲彈：開砲後飛到對方身上
	local n = 0
	for i = #flying, 1, -1 do
		local b = flying[i]
		b.t += dt
		local k = b.t / b.T
		if k >= 1 then
			table.remove(flying, i)
			if b.miss then splash(b.b, 4) end
		elseif k > 0 and n < #balls then
			n += 1
			local p = b.a:Lerp(b.b, k) + V3(0, sin(k * pi) * b.up, 0)
			OUT("B", math.round(p.X*10)/10, math.round(p.Y*10)/10, math.round(p.Z*10)/10)
			if balls[n].Transparency ~= 0 then balls[n].Transparency = 0 end
			table.insert(moveP, balls[n]); table.insert(moveC, CFrame.new(p))
		end
	end
	for j = n + 1, #balls do if balls[j].Transparency ~= 1 then balls[j].Transparency = 1 end end
	flush()
end
local function at(s, r, side, u, y) -- 船身上的一點：u 前後（-.5–.5）、side 哪一舷
	local q = if side == 1 then 1 elseif side == 2 then -1 else 0
	return V3(s.x + sin(s.h) * u * r.len + cos(s.h) * q * r.beam * .52, y, s.z + cos(s.h) * u * r.len - sin(s.h) * q * r.beam * .52)
end
function Scene.event(e, l, me)
	if e.k == "fire" then
		local s, o, r, t = l[e.s], l[e.o], roster[e.s], roster[e.o]
		if not s or not o then return end
		local n = min(14, e.n)
		for i = 1, n do
			local j = math.floor((i - .5) / n * e.n) + 1
			local u, hit = e.us[j] / 100 * .74, e.shots[j]
			local o, t = if hit == 0 then o else l[math.abs(hit)], if hit == 0 then t else roster[math.abs(hit)]
			do -- 整排同時發射
				local p = at(s, r, e.side, u, r.high * .42)
				emit(p, { smoke = 3, fire = 1 })
				local miss = hit <= 0
				local q = V3(o.x + sin(o.h) * u * t.len * .9 + rn(2), if miss then 0 else t.high * (.3 + math.random() * .4), o.z + cos(o.h) * u * t.len * .9 + rn(2))
				local far = (V3(o.x, 0, o.z) - V3(p.X, 0, p.Z))
				if hit == 0 then -- 落水：有的太近、有的飛過頭
					q += far.Unit * (if math.random() < .5 then -1 else 1) * (t.beam * .5 + 6 + math.random() * 14) + V3(rn(6), 0, rn(6))
				elseif hit < 0 then q -= far.Unit * (t.beam * .5 + 2) end
				table.insert(flying, { a = p, b = q, t = 0, T = .1 + far.Magnitude / Sea.T.ball, up = 2 + e.T * 4, miss = miss })
			end
		end
		Scene.kick(e.s, (if e.side == 1 then -1 else 1) * .05)
		if e.s == me then Scene.shake(.5 + n * .03) end
	elseif e.k == "hit" then
		local o, r = l[e.o], roster[e.o]
		if not o then return end
		local u = if e.rake == "stern" then -.45 elseif e.rake == "bow" then .45 else nil
		for _ = 1, if e.rake then 7 else 4 do spark(at(o, r, 0, u or rn(.35), r.high * (.25 + math.random() * .5))) end
		if e.o == me then Scene.shake(if e.rake then 1.6 else .8) end
	elseif e.k == "sunk" or e.k == "taken" or e.k == "left" then
		state[e.o] = state[e.o] or { dead = 0 }
		state[e.o].how = e.k
		local o, r = l[e.o], roster[e.o]
		if o and e.k == "sunk" then for _ = 1, 8 do emit(at(o, r, 0, rn(.4), 2 + rn(1)), { fire = 8, dark = 6, wood = 8 }) end end
	elseif e.k == "clash" then
		local a, b = l[e.a], l[e.b]
		if a and b then for _ = 1, 4 do emit(V3((a.x + b.x) / 2 + rn(8), 5 + rn(2), (a.z + b.z) / 2 + rn(8)), { wood = 5, smoke = 1 }) end end
	end
end

-- ---------- 鏡頭：從高處斜斜往下看，船轉彎時鏡頭不跟著轉，手指滑動才轉 ----------
-- 鏡頭手感：dist 遠近、pitch 俯角（弧度）、follow 船轉彎時鏡頭跟著轉多少（0 不跟、1 完全跟）、drag 滑動靈敏度
local V = { dist = 1, pitch = .93, follow = 0, drag = 1 }
Scene.V = V
local FOV, shake = 52, 0
function Scene.shake(v) shake = max(shake, v) end
function Scene.drag(dx, dy) Scene.yaw, Scene.want = wrap((Scene.yaw or 0) - dx * .006 * V.drag), nil; Scene.tip = clamp(Scene.tip + dy * .004 * V.drag, -.5, .35) end
-- 把鏡頭轉到目標在畫面上方
function Scene.focus(s, t) Scene.want = atan2(t.x - s.x, t.z - s.z) end
function Scene.camera(s, r, dt)
	local e = 1 - math.exp(-dt * 4)
	Scene.yaw = Scene.yaw or s.h -- 開場時敵人在船頭前方
	if V.follow > 0 and Scene.h0 then Scene.yaw = wrap(Scene.yaw + wrap(s.h - Scene.h0) * V.follow) end
	Scene.h0 = s.h
	if Scene.want then
		local d = wrap(Scene.want - Scene.yaw)
		Scene.yaw = wrap(Scene.yaw + d * e)
		if math.abs(d) < .02 then Scene.want = nil end
	end
	local R = (r.len * 4.5 + 210) * V.dist * (if s.melee > 0 then .5 else 1)
	Scene.R = if Scene.R then Scene.R + (R - Scene.R) * e else R
	local yaw, el = Scene.yaw, clamp(V.pitch + Scene.tip, .2, 1.45)
	local f = V3(sin(yaw), 0, cos(yaw))
	local P = V3(s.x, r.high * .7, s.z) - f * (Scene.R * cos(el)) + V3(0, Scene.R * sin(el), 0)
	local low = el - .14 -- 自己的船放在畫面中間偏下，前方多看一點
	local j = V3()
	if shake > 0 then j = V3(rn(shake), rn(shake), rn(shake)); shake = max(0, shake - dt * 3) end
	do local l = P + f * (100 * cos(low)) - V3(0, 100 * sin(low), 0) + j * .6 local q = P + j OUT("K", q.X, q.Y, q.Z, l.X, l.Y, l.Z) end
	cam.FieldOfView = FOV
	cam.CFrame = CFrame.lookAt(P + j, P + f * (100 * cos(low)) - V3(0, 100 * sin(low), 0) + j * .6)
end
-- 大廳：慢慢繞著自己的旗艦
function Scene.lobby(type, dt, D)
	Scene.sea(dt)
	local q = D.SHIPS[type]
	for k in units do if k ~= "show" then drop(k) end end
	for k = 1, 2 do for _, p in lines[k] do p.Transparency = 1 end end
	Scene.fine = true
	pose(unit("show", type, nil), { x = 0, z = 0, h = 0, v = 0, w = 0, len = q.len, beam = q.beam, id = 1, hp = 1, max = 1, dead = 0 }, 1, dt)
	flush()
	local a, R = .9 + Scene.T * .05, q.len * 1.5 + 8
	OUT("K", sin(a) * R, q.len * .42 + 2, cos(a) * R, 0, q.len * .12, 0)
	cam.FieldOfView = FOV
	cam.CFrame = CFrame.lookAt(V3(sin(a) * R, q.len * .42 + 2, cos(a) * R), V3(0, q.len * .12, 0))
end
function Scene.toView(x, y, z) return cam:WorldToViewportPoint(V3(x, y, z)) end
Scene.snap = function() Scene.yaw, Scene.want, Scene.R, Scene.h0, Scene.tip = nil, nil, nil, nil, 0 end
return Scene

end
MODS.Hud=function(script,require)

-- 海戰和大廳的介面。按鈕位置都列在 H.hits，手指碰到就立刻反應（不等放開）。
local Paint, D, Sea = require(script.Parent.Paint), require(script.Parent.Data), require(script.Parent.Sea)
local RECT = require(script.Parent.AssetIndex).rect
local C, SHIPS, T = Paint.C, D.SHIPS, Sea.T
local floor, max, min, sin, cos, pi = math.floor, math.max, math.min, math.sin, math.cos, math.pi
local hex = Color3.fromHex
local RED, HP, CREW = hex("#ff5b3a"), hex("#7fdc96"), hex("#7cc4f0")
local NAMES = { [2] = "瑪莎", [3] = "老歐文" }
local ICON = { p = { boat = "a-p-boat", sloop = "a-p-sloop", brig = "a-p-brig", galleon = "a-p-galleon", frigate = "a-p-frigate", heavy = "a-p-heavy" } }
local CMD = { { "assault", "突擊", "剋 射擊", "i-sw" }, { "shoot", "射擊", "剋 防禦", "i-gun" }, { "guard", "防禦", "剋 突擊", "i-shield" }, { "leave", "撤退", "拉開距離", "i-stern" } }
local CNAME = { assault = "突擊", shoot = "射擊", guard = "防禦", leave = "撤退" }
local FLAG = { { "focus", "集火" }, { "free", "各打各的" } }

return function(G, ringParent)
	local H = { hits = {} }
	local p
	-- ---------- 圓鈕外圈的進度：一圈小格子 ----------
	local rings = {}
	local function ring(key, cx, cy, r, v, c)
		do OUT("O", key, math.round(cx*10)/10, math.round(cy*10)/10, r, math.round(v*100)/100, c:ToHex()) return end
		local o = rings[key]
		local N = if r > 40 then 44 else 30
		if not o then
			o = { l = {} }
			for i = 1, N do
				local f = Instance.new("Frame")
				f.BorderSizePixel, f.AnchorPoint = 0, Vector2.new(.5, .5)
				f.Parent = ringParent
				o.l[i] = f
			end
			rings[key] = o
		end
		o.live = true
		if o.cx ~= cx or o.cy ~= cy or o.r ~= r then
			o.cx, o.cy, o.r = cx, cy, r
			for i, f in o.l do
				local a = (i - .5) / N * 2 * pi
				f.Position, f.Size, f.Rotation = UDim2.fromOffset(cx + sin(a) * r, cy - cos(a) * r), UDim2.fromOffset(2 * pi * r / N + 1.2, if r > 40 then 5 else 4), math.deg(a)
			end
		end
		local n = floor(v * N + .5)
		if o.n ~= n or o.c ~= c then
			o.n, o.c = n, c
			for i, f in o.l do f.BackgroundColor3, f.BackgroundTransparency = c, if i <= n then 0 else 1 end
		end
	end
	local function ringsBegin() for _, o in rings do o.live = false end end
	local function ringsEnd() for _, o in rings do if o.on ~= o.live then o.on = o.live; for _, f in o.l do f.Visible = o.live end end end end

	local function hit(name, x, y, w, h, d) table.insert(H.hits, { name = name, x = x, y = y, w = w, h = h, d = d }) end
	local function circle(name, cx, cy, r) table.insert(H.hits, { name = name, cx = cx, cy = cy, r = r }) end
	function H.at(x, y)
		for i = #H.hits, 1, -1 do
			local q = H.hits[i]
			if q.r then if (x - q.cx) ^ 2 + (y - q.cy) ^ 2 <= (q.r + 6) ^ 2 then return q end
			elseif x >= q.x - 3 and x <= q.x + q.w + 3 and y >= q.y - 3 and y <= q.y + q.h + 3 then return q end
		end
		return nil
	end
	-- 零件圖（圖集 3、4）：x, y 是零件本體的左上角，pad 是圖四周留給陰影和光暈的邊；k 是縮放
	local function spr(key, x, y, pad, opt, k)
		local q, z = RECT[key], if key == "b-wheel" or key == "b-radar" then 2 else 3
		k = k or 1
		p:pic(x - pad * k, y - pad * k, q[4] / z * k, q[5] / z * k, key, opt)
	end
	local HI = C.white
	local GRAD = { hp = { hex("#8fe6a0"), hex("#237a43") }, low = { hex("#ff8d6c"), hex("#a31f10") }, foe = { hex("#f0745a"), hex("#8c1b10") }, crew = { hex("#a9dffb"), hex("#276695") }, iv = { hex("#f6ead0"), hex("#a08b62") }, gold = { hex("#ffe596"), hex("#d98a20") } }
	-- 血條的內容：凹槽已經畫在木牌上，這裡只填顏色和一條反光
	local function bar(x, y, w, h, v, g)
		v = math.clamp(v, 0, 1)
		if v <= 0 then return end
		local c, n = GRAD[g], max(h * .6, w * v)
		p:box(x, y, n, h, "pill", { c1 = c[1], c2 = c[2], r = h / 2 })
		if h > 4 and n > h then p:box(x + h * .3, y + h * .16, n - h * .6, h * .24, "pill", { c1 = HI, r = h * .12, a = .6 }) end
	end
	local function shape(v) return if v < .3 then "low" else "hp" end
	-- 圓鈕：木頭或黃銅底，icon 是函式，自己畫在上半部；off 是現在不能按
	local BROWN, PALE, FADE = hex("#3a1c06"), hex("#f9e6b8"), hex("#a8977a")
	local function round(name, cx, cy, k, icon, text, v, c, hot, off)
		spr(if hot then "b-btn2" elseif off then "b-btn1" else "b-btn0", cx - 28 * k, cy - 28 * k, 12, nil, k)
		icon(cx, cy, k, hot, off)
		p:text(cx - 28 * k, cy + 5 * k, 56 * k, 15 * k, text, 12, { al = "c", serif = true, c = if hot then BROWN elseif off then FADE else PALE })
		ring(name, cx, cy, 27.5 * k, v, c)
		circle(name, cx, cy, 27 * k)
	end
	local function emblem(key) return function(cx, cy, k, hot, off) spr(key .. (if hot then 2 elseif off then 1 else 0), cx - 11.5 * k, cy - 18 * k, 2, nil, k) end end
	local function tool(key, dx, dy) return function(cx, cy, k, _, off) spr(key, cx - dx * k, cy - dy * k, 2, { a = if off then .45 else 0 }, k) end end
	local SWORD, WHEEL, HAMMER, POWDER = emblem("k-sw"), emblem("k-auto"), tool("k-fix", 13, 20), tool("k-quick", 14, 20)
	local function face(r) return if r.side == 2 then ICON.p[r.type] or "a-" .. r.type else "a-" .. r.type end
	local function title(r)
		if r.side == 2 then return (r.title or SHIPS[r.type].name) .. (if r.lead and not (r.title or ""):find("旗艦") then "（旗艦）" else "") end
		if r.slot == G.slot then return if r.lead then "我的旗艦" else NAMES[G.order[r.id] or 2] or "僚艦" end
		return (G.names[r.slot] or "隊友") .. (if r.lead then "" else " 的僚艦")
	end
	H.title = title

	-- ---------- 戰鬥 ----------
	local function radar(W, l, me)
		local cx, cy, R, k = W - 64, 62, 46, 46 / 230
		spr("b-radar", cx - 52, cy - 52, 8)
		local s0, yaw = l[me], G.yaw
		for i, s in l do
			if s.dead then continue end
			local r = G.list[i]
			local dx, dz = (s.x - s0.x) * k, (s.z - s0.z) * k
			-- 上面是鏡頭的前方；畫面右邊是 -X（面向 +Z 時）
			local u, v = -(dx * cos(yaw) - dz * sin(yaw)), dx * sin(yaw) + dz * cos(yaw)
			local d = math.sqrt(u * u + v * v)
			if d > R - 8 then u *= (R - 8) / d; v *= (R - 8) / d end
			local c = if i == me then hex("#ffd75e") elseif r.side == 1 then hex("#8cf0a4") else hex("#ff6b4f")
			local z = if i == me then 1.15 elseif r.lead then 1 else .85
			spr("b-dot", cx + u - 6.5 * z, cy - v - 7.5 * z, 0, { rot = -math.deg(s.h - yaw), c = c }, z)
		end
	end
	local function fleet(l)
		local n, y = 0, 10
		for _, id in G.mine do
			local r, s = G.list[id], l[id]
			local lead = r.lead
			local h = if lead then 44 else 36
			spr(if lead then "b-lead" else "b-mate", 14, y, 8)
			p:pic(17, y + (if lead then 3 else 2), 56, h - 5, face(r), { a = if s.dead then .65 else 0 })
			p:text(80, y + (if lead then 4 else 3), 110, if lead then 17 else 14, title(r), if lead then 14 else 12, { serif = true, c = if s.dead then FADE elseif lead then hex("#ffdf8c") else hex("#f3e6c8") })
			if s.dead then p:text(80, y + (if lead then 4 else 3), 106, if lead then 17 else 14, G.fate[id] or "沉沒", 12, { al = "r", serif = true, c = C.dn })
			elseif lead then bar(80, y + 24, 106, 6.5, s.hp / r.max, shape(s.hp / r.max)); bar(80, y + 34, 106, 3.6, s.crew / r.crewMax, "crew")
			else bar(80, y + 18.5, 106, 5.5, s.hp / r.max, shape(s.hp / r.max)); bar(80, y + 27.2, 106, 3.2, s.crew / r.crewMax, "crew") end
			y += h + 4
			n += 1
		end
		if n > 1 then
			y += 2
			for i, q in FLAG do
				local x, on = 14 + (i - 1) * 82, G.flag == q[1]
				spr(if on then "b-flag1" else "b-flag0", x, y, 8)
				p:text(x, y, 74, 28, q[2], 14, { al = "c", c = if on then BROWN else hex("#e9dcc0") })
				hit("flag", x, y, 74, 28, q[1])
			end
		end
		return n
	end
	function H.wheel(W, Hh) return 130, Hh - 62, 74 end
	local function float(W) -- 傷害數字
		for _, q in G.floats do
			local k = q.t / q.life
			local x, y = q.x, q.y - k * 34
			p:text(x - 130, y - 20, 260, 40, q.text, q.size, { al = "c", c = q.c, out = q.out or C.black, a = max(0, k * 3 - 2) })
		end
	end
	local function tags(W, Hh, l, me, tgt)
		for i, s in l do
			if i == me or i == tgt or s.dead then continue end
			local q = G.at[i]
			if not q then continue end
			if q.Y > Hh - 205 and (q.X > W - 375 or q.X < 250) or q.X < 250 and q.Y < 200 then continue end -- 不和兩邊的木牌、按鈕疊在一起
			local r = G.list[i]
			local u = G.at[tgt]
			if u and math.abs(u.X - q.X) < 120 and math.abs(u.Y - q.Y) < 24 then continue end -- 目標的名牌優先
			if not r.lead and (s.x - l[me].x) ^ 2 + (s.z - l[me].z) ^ 2 > 320 ^ 2 then continue end -- 遠處只標旗艦，名字才不會疊在一起
			p:text(q.X - 70, q.Y - 19, 140, 15, title(r), 12, { al = "c", serif = true, c = if r.side == 2 then hex("#ffc3b2") else hex("#d3f5d6") })
			spr("b-mini", q.X - 25, q.Y - 2, 3)
			bar(q.X - 25, q.Y - 2, 50, 4, s.hp / r.max, if r.side == 2 then "foe" else "hp")
		end
	end
	local function boarding(W, Hh, l, me, s)
		local o = l[s.melee]
		local a, b = G.list[me], G.list[s.melee]
		local x = W / 2 - 218 -- 不蓋到左邊的船隊和右邊的雷達
		p:box(x, 10, 436, 82, "wood")
		p:pic(x + 10, 24, 62, 52, face(a)); p:pic(x + 364, 24, 62, 52, face(b))
		p:text(x + 76, 17, 120, 18, title(a), 14, { c = hex("#d3f5d6") })
		p:text(x + 240, 17, 120, 18, title(b), 14, { al = "r", c = hex("#ffc3b2") })
		for i, q in { { x + 76, s.crew / a.crewMax, "crew" }, { x + 240, o.crew / b.crewMax, "foe" } } do
			p:box(q[1] - 2, 39, 124, 14, "pill", { c1 = hex("#0b0705"), r = 7, stroke = C.brass, sw = 1.5 })
			bar(q[1], 41, 120, 10, q[2], q[3])
		end
		p:text(x + 76, 58, 124, 18, ("水手 %d / %d"):format(s.crew, a.crewMax), 14)
		p:text(x + 236, 58, 124, 18, ("水手 %d / %d"):format(o.crew, b.crewMax), 14, { al = "r" })
		spr("k-sw0", W / 2 - 15, 27, 2, nil, 30 / 23)
		p:text(W / 2 - 24, 60, 48, 16, ("%.0f 秒"):format(math.ceil(s.left)), 14, { al = "c", c = C.gold })
		p:box(W / 2 - 190, Hh - 114, 380, 28, "pill")
		p:text(W / 2 - 240, Hh - 108, 480, 18, if G.last then G.last else "敵人可能會：" .. (CNAME[G.hint or ""] or "？"), 14, { al = "c", c = if G.last then C.gold else C.ink, out = C.black })
		local y, w = Hh - 80, 116
		local x0 = W / 2 - (w * 4 + 24) / 2
		for i, q in CMD do
			local cx, on = x0 + (i - 1) * (w + 8), G.cmd == q[1]
			p:box(cx, y, w, 64, if on then "gohot" else "wood")
			p:pic(cx + 12, y + 17, 30, 30, q[4], { c = if on then C.brown else C.ink })
			p:text(cx + 48, y + 11, 64, 22, q[2], 17, { c = if on then C.brown else C.title })
			p:text(cx + 48, y + 35, 64, 16, q[3], 11, { c = if on then C.brown else C.dim })
			hit("order", cx, y, w, 64, q[1])
		end
	end
	-- 左下：船舵，左右箭頭轉彎，中間的錨是停船／開船
	local function helm(W, Hh, s, auto)
		local cx, cy = H.wheel(W, Hh)
		local v, on = G.turn / 80, math.abs(G.turn) > 20
		spr("b-wheel", cx - 90, cy - 90, 0, { rot = G.turn, a = if auto then .5 else 0 })
		for i = -1, 1, 2 do
			local hot = on and v * i > 0
			spr((if i < 0 then "b-arl" else "b-arr") .. (if hot then 1 else 0), cx + i * 64 - 20, cy - 20, 10, { a = if auto then .4 else 0 })
		end
		spr(if s.sail == 0 then "b-hub1" else "b-hub0", cx - 22, cy - 22, 8)
		circle("anchor", cx, cy, 20)
	end
	-- 右下：船速、風向和砲位。每格一座砲，左邊是砲的種類，右邊是這座砲自己的裝填
	local function gauge(W, Hh, s, d)
		local r = G.list[G.me]
		local kit = D.KIT[r.type]
		local n = #kit
		local x, h = W - 276, n * 21 + 11
		local y = Hh - 14 - h
		local vy = max(y + 4, Hh - 96)
		vy = min(vy, Hh - 74)
		local q = Sea.quarter(G.list[1].wind - s.h)
		-- 箭頭是風相對船頭往哪吹，朝上就是順風
		spr("b-wind", x - 36, vy - 14, 0, { rot = -q * 90, c = if q == 0 then hex("#9df5b0") elseif q == 2 then hex("#ff9a86") else hex("#f4f0e2") })
		p:text(x - 72, vy + 15, 62, 28, ("%.1f"):format(s.v / 5), 24, { al = "r", c = hex("#fff3d4"), out = C.black })
		p:text(x - 72, vy + 42, 62, 16, "節", 12, { al = "r", serif = true, c = hex("#e2cda0"), out = C.black })
		if n == 1 then spr("b-g1", x, y, 8)
		else
			spr("b-gt", x, y, 8)
			for i = 2, n - 1 do p:pic(x - 8, y + 7 + (i - 1) * 21, 92, 21, "b-gm") end
			p:pic(x - 8, y + 7 + (n - 1) * 21, 92, 33, "b-gb")
		end
		for i, k in kit do
			local v, Y = s.gun[i], y + 7 + (i - 1) * 21
			local can = not d or Sea.can(r, i, d) -- 打不到目標的砲暗下來
			if v >= 1 and can then spr(if v > 1 then "b-sel2" else "b-sel1", x + 5.5, Y - 1, 1) end
			p:pic(x + 7, Y + 1, 30, 15, "g-" .. k, { a = if not can then .55 elseif v >= 1 then 0 else .25 })
			bar(x + 41, Y + 5, 28, 7, v, if v > 1 then "gold" elseif v >= 1 then "crew" else "iv")
		end
	end
	function H.battle(P, W, Hh, l, me)
		p = P
		H.hits = {}
		ringsBegin()
		p:begin()
		local s = l[me]
		radar(W, l, me)
		if s.melee > 0 and not s.dead then
			if s.auto then fleet(l) end
			boarding(W, Hh, l, me, s)
			if s.auto then round("auto", W - 36, Hh - 164, .84, WHEEL, "手動", 1, C.gold, true) end
			float(W); p:commit(); ringsEnd()
			return
		end
		tags(W, Hh, l, me, s.tgt)
		fleet(l)
		local t, tr = l[s.tgt], G.list[s.tgt]
		local side, d, ready, rake, wall = 0, 0, false, nil, nil
		if t and not t.dead and not s.dead then
			side, d = Sea.aim({ x = s.x, z = s.z, h = s.h, far = G.list[me].far, near = G.list[me].near }, t)
			rake = side > 0 and Sea.rake(s, t)
			wall = side > 0 and Sea.cover(s, t, l, G.list)
			if wall then rake = nil end
			if side > 0 then for i, v in s.gun do if v >= 1 and Sea.can(G.list[me], i, d) then ready = true end end end
			local x = W / 2 - 122
			spr("b-target", x, 6, 8)
			hit("focus", x, 6, 236, 54)
			p:pic(x + 3, 17, 38, 38, if tr.lead then "f-rocco" else face(tr))
			p:text(x + 46, 6, 144, 22, title(tr), 14, { al = "c", c = hex("#ffeeda") })
			bar(x + 52, 34, 172, 8, t.hp / tr.max, "foe"); bar(x + 52, 47, 172, 4, t.crew / tr.crewMax, "crew")
			spr("b-dist", x + 242, 15, 8)
			p:text(x + 242, 15, 56, 34, tostring(floor(d + .5)), 16, { al = "c", c = hex("#ffe7b0") })
			local q = G.at[s.tgt]
			if q then
				local c = if rake and ready then hex("#ff6a45") elseif ready then hex("#ffd35c") elseif side > 0 then C.ink else hex("#a9c0c4")
				local k = if ready then .92 else 1.15
				spr("b-lock", q.X2 - 30 * k, q.Y2 - 30 * k, 0, { c = c }, k)
			end
		end
		if not s.dead then
			helm(W, Hh, s, s.auto)
			gauge(W, Hh, s, if t and not t.dead then d else nil)
			-- 開砲鈕：都在裝填＝暗；有幾座裝好＝藍，可以開；全部裝好又等滿＝金，威力最大。外圈是火力裝好幾成
			local cx, cy = W - 80, Hh - 76
			local top, all = 0, true
			for i = 1, #D.KIT[G.list[me].type] do local v = s.gun[i]; top = max(top, v); if v <= 1 then all = false end end
			local st = if all then 2 elseif top >= 1 then 1 else 0
			spr("b-fire" .. st, cx - 56, cy - 56, 16, { a = if s.auto then .35 else 0 })
			ring("fire", cx, cy, 49.6, if st == 0 then top else s.charge, if ready and rake then RED elseif ready then hex("#fff1b0") elseif st == 2 then hex("#ffd14f") elseif st == 1 then hex("#8fd8ff") else hex("#cdb98c"))
			circle("fire", cx, cy, 52)
			local can = G.canBoard
			round("board", W - 168, Hh - 46, 1, SWORD, "接舷", if can then 1 else 0, hex("#ffe98a"), can, not can)
			round("fix", W - 158, Hh - 112, 1, HAMMER, if s.fix > 0 then ("%d 秒"):format(math.ceil(s.fix)) else "修理", 1 - s.fix / T.fix, HP, false, s.fix > 0)
			round("quick", W - 104, Hh - 162, 1, POWDER, if s.quick > 0 then ("%d 秒"):format(math.ceil(s.quick)) else "急裝填", 1 - s.quick / T.quick, CREW, false, s.quick > 0)
			round("auto", W - 36, Hh - 164, .84, WHEEL, if s.auto then "手動" else "自動", if s.auto then 1 else 0, C.gold, s.auto)
			local far = math.sqrt(s.x * s.x + s.z * s.z)
			if s.left > 0 and s.melee == 0 then p:text(0, Hh * .3, W, 40, "離開戰場，" .. math.ceil(T.leave - s.left) .. " 秒後撤退", 22, { al = "c", c = C.dn, out = C.black })
			elseif far > T.R - 130 and sin(s.h) * s.x + cos(s.h) * s.z > 0 then p:text(0, Hh * .3, W, 40, "快離開戰場了，掉頭回去", 20, { al = "c", c = C.gold, out = C.black }) end
		else p:text(0, Hh - 60, W, 24, "旗艦沉了，等隊友打完", 16, { al = "c", out = C.black }) end
		float(W)
		p:commit(); ringsEnd()
	end

	-- ---------- 結果 ----------
	function H.result(P, W, Hh)
		p = P; H.hits = {}; ringsBegin(); p:begin()
		local o = G.over
		p:box(-200, -200, W + 400, Hh + 400, "dim")
		local x, y = W / 2 - 200, Hh / 2 - 130
		p:box(x, y, 400, 260, "panel")
		p:box(x + 60, y - 14, 280, 46, "ribbon")
		p:text(x + 60, y - 14, 280, 46, if o.state == "won" then (if o.all then "全滅敵艦" else "擊倒敵方旗艦") elseif o.fled then "撤退" else "戰敗", 24, { al = "c" })
		local F, q = D.FLEETS[G.level], G.stat
		local rows = { { "時間", ("%d 分 %02d 秒"):format(o.t // 60, o.t % 60) }, { "我的旗艦造成的傷害", tostring(q.dmg) }, { "船尾、船頭重擊", q.stern .. " 次、" .. q.bow .. " 次" }, { "接舷搶下的船", q.taken .. " 艘" }, { "賞金", if o.state == "won" then tostring(F.gold * (if o.all then 2 else 1)) .. (if o.all then "（全滅加倍）" else "") else "沒有" } }
		for i, r in rows do
			p:text(x + 30, y + 42 + (i - 1) * 28, 200, 24, r[1], 14, { c = C.dim }); p:text(x + 170, y + 42 + (i - 1) * 28, 200, 24, r[2], 15, { al = "r", c = C.gold })
		end
		p:box(x + 110, y + 196, 180, 48, "go", { act = "home" }); p:text(x + 110, y + 196, 180, 48, "回大廳", 18, { al = "c", c = C.brown })
		p:commit(); ringsEnd()
	end

	-- ---------- 大廳 ----------
	local function arrows(x, y, w, n, text, icon)
		p:box(x, y, 34, 40, "alt", { act = "ship", d = { n = n, by = -1 } }); p:pic(x + 7, y + 10, 20, 20, "i-l")
		p:box(x + w - 34, y, 34, 40, "alt", { act = "ship", d = { n = n, by = 1 } }); p:pic(x + w - 27, y + 10, 20, 20, "i-r")
		if icon then p:pic(x + 38, y + 2, 46, 36, icon) end
		p:text(x + (if icon then 86 else 36), y, w - (if icon then 122 else 72), 40, text, 14, { al = if icon then "l" else "c" })
	end
	function H.lobby(P, W, Hh)
		p = P; H.hits = {}; ringsBegin(); p:begin()
		local L = G.lobby
		local me = G.slot and L and L.slots[G.slot]
		if not me then p:text(0, Hh / 2 - 20, W, 40, if L and L.war then "隊友還在戰鬥，打完就能加入" else "等待加入隊伍", 20, { al = "c", out = C.black }); p:commit(); ringsEnd(); return end
		local boss = L.host == G.slot
		-- 左邊：我的船隊
		p:box(12, 12, 236, Hh - 24, "panel")
		p:text(28, 20, 200, 26, "我的船隊", 18, { c = C.title })
		for i = 1, 3 do
			local y, t = 52 + (i - 1) * 74, me.ships[i]
			p:text(28, y, 200, 16, if i == 1 then "旗艦（自己開）" else "僚艦　" .. NAMES[i], 12, { c = C.dim })
			arrows(24, y + 18, 212, i, if t then SHIPS[t].name else "不帶", t and "a-" .. t)
		end
		local q = SHIPS[me.ships[1]]
		for i, v in { { "砲位", #D.KIT[me.ships[1]] .. " 格" }, { "耐久", q.hp * T.hp // 1 }, { "水手", D.CREW[me.ships[1]] .. " 人" }, { "裝填", ("%.0f 秒"):format(q.reload * T.reload) } } do
			local x, y = 28 + (i - 1) % 2 * 106, 282 + (i - 1) // 2 * 26
			p:text(x, y, 40, 20, v[1], 12, { c = C.dim }); p:text(x + 36, y, 64, 20, tostring(v[2]), 14)
		end
		-- 右邊：隊伍和敵人
		local x = W - 288
		p:box(x, 12, 276, Hh - 24, "panel")
		p:text(x + 16, 20, 244, 26, "隊伍", 18, { c = C.title })
		for i = 1, 3 do
			local s, y = L.slots[i], 50 + (i - 1) * 46
			p:box(x + 12, y, 252, 42, if i == G.slot then "on" else "card")
			if s then
				p:text(x + 24, y + 3, 150, 20, s.name .. (if i == L.host then "（隊長）" else ""), 13)
				p:text(x + 24, y + 21, 150, 16, SHIPS[s.ships[1]].name, 11, { c = C.dim })
				if s.bot then if boss then p:box(x + 190, y + 5, 66, 32, "alt", { act = "bot", d = i }); p:text(x + 190, y + 5, 66, 32, "移除", 13, { al = "c" }) end
				else p:text(x + 170, y, 86, 42, if i == L.host then "" elseif s.ready then "準備好了" else "準備中", 12, { al = "r", c = if s.ready then C.up else C.dim }) end
			else
				p:text(x + 24, y, 120, 42, "空位", 13, { c = C.dim })
				if boss then p:box(x + 156, y + 5, 100, 32, "alt", { act = "bot", d = i }); p:text(x + 156, y + 5, 100, 32, "加電腦隊友", 13, { al = "c" }) end
			end
		end
		p:text(x + 16, 192, 244, 22, "敵人", 16, { c = C.title })
		for i, f in D.FLEETS do
			local y, on = 216 + (i - 1) * 34, L.level == i
			p:box(x + 12, y, 252, 31, if on then "gohot" else "alt", if boss then { act = "level", d = i } else nil)
			p:text(x + 24, y, 150, 31, f.name, 14, { c = if on then C.brown else C.ink }); p:text(x + 150, y, 102, 31, #f.foes .. " 艘起", 12, { al = "r", c = if on then C.brown else C.dim })
		end
		local y = Hh - 72
		local wait = false
		for i = 1, 3 do local s = L.slots[i]; if s and not s.bot and i ~= L.host and not s.ready then wait = true end end
		local text = if boss then (if wait then "等隊友準備" else "出擊") elseif me.ready then "取消準備" else "準備好了"
		p:box(x + 12, y, 252, 50, if boss and wait then "off" else "go", if boss and wait then nil else { act = if boss then "go" else "ready" })
		p:text(x + 12, y, 252, 50, text, 20, { al = "c", c = if boss and wait then C.dim else C.brown })
		if G.help then
			local hx, hw = 258, W - 288 - 268
			if hw > 180 then
				p:box(hx, Hh - 128, hw, 116, "bub")
				p:text(hx + 14, Hh - 122, hw - 28, 104, "擊沉敵方旗艦就贏，全滅賞金加倍。\n側舷對準再開砲，打船尾最痛。\n靠近可以接舷，水手打光就搶下船。", 13, { c = C.brown, wrap = true, va = "c" })
			end
		end
		p:commit(); ringsEnd()
	end
	return H
end

end
CLIENT=function(script,require)

-- 玩家端：載入、輸入、補間、把伺服器傳來的事畫出來。
local Players, RS, Run, UIS, Gui = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("UserInputService"), game:GetService("GuiService")
local StarterGui, SoundService = game:GetService("StarterGui"), game:GetService("SoundService")
local M = RS:WaitForChild("Game")
local D, Sea = require(M:WaitForChild("Data")), require(M:WaitForChild("Sea"))
local Assets, Paint, Scene = require(M:WaitForChild("Assets")), require(M:WaitForChild("Paint")), require(M:WaitForChild("Scene"))
local C, clamp, min, max, wrap = Paint.C, math.clamp, math.min, math.max, Sea.wrap
local R = RS:WaitForChild("Remotes")
local Act, Lobby, Start, Ev, Snap = R:WaitForChild("Act"), R:WaitForChild("Lobby"), R:WaitForChild("Start"), R:WaitForChild("Ev"), R:WaitForChild("Snap")

pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
pcall(function() Gui.TouchControlsEnabled = false end)
task.spawn(function() for _ = 1, 20 do if pcall(function() StarterGui:SetCore("ResetButtonCallback", false) end) then break end; task.wait(.5) end end)

-- ---------- 畫面 ----------
local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
local function screen(name, insets, order)
	local s = Instance.new("ScreenGui")
	s.Name, s.ScreenInsets, s.ResetOnSpawn, s.DisplayOrder, s.ZIndexBehavior = name, insets, false, order, Enum.ZIndexBehavior.Sibling
	s.Parent = pg
	return s
end
local function frame(parent, name)
	local f = Instance.new("Frame")
	f.Name, f.BackgroundTransparency, f.BorderSizePixel, f.Size = name, 1, 0, UDim2.fromScale(1, 1)
	f.Parent = parent
	return f
end
local full = frame(screen("Full", Enum.ScreenInsets.None, 0), "Ref")
local ui = screen("UI", Enum.ScreenInsets.DeviceSafeInsets, 1)
local safe, root = frame(ui, "Safe"), frame(ui, "Root")
local scaler = Instance.new("UIScale")
scaler.Parent = root
local ringF = frame(root, "Rings")
ringF.ZIndex = 1000
local G = { mode = "load", list = {}, mine = {}, order = {}, names = {}, fate = {}, at = {}, floats = {}, flag = "focus", turn = 0, yaw = 0, scale = 1, ox = 0, oy = 0, help = true, stat = {} }
local W, Hh = 860, 400
local function resize()
	local s = safe.AbsoluteSize
	if s.X < 10 then return end
	local k = clamp(min(s.X / 860, s.Y / 400), .5, 1.7)
	G.scale, scaler.Scale = k, k
	W, Hh = s.X / k, s.Y / k
	root.Size = UDim2.fromOffset(W, Hh)
	local d = safe.AbsolutePosition - full.AbsolutePosition
	G.ox, G.oy = d.X, d.Y
end
local cover = frame(screen("Cover", Enum.ScreenInsets.None, 9), "Cover")
cover.BackgroundTransparency, cover.BackgroundColor3 = 0, C.sea
local tip = Instance.new("TextLabel")
tip.BackgroundTransparency, tip.Font, tip.TextColor3, tip.TextSize, tip.Size, tip.Position = 1, Enum.Font.GothamBold, C.ink, 22, UDim2.new(1, 0, 0, 40), UDim2.new(0, 0, .5, -50)
tip.Text = "正在準備船"
tip.Parent = cover
local track = Instance.new("Frame")
track.Size, track.Position, track.BackgroundColor3, track.BorderSizePixel = UDim2.fromOffset(320, 12), UDim2.new(.5, -160, .5, 4), C.dark, 0
track.Parent = cover
local fill = Instance.new("Frame")
fill.BackgroundColor3, fill.BorderSizePixel, fill.Size = C.gold, 0, UDim2.fromScale(0, 1)
fill.Parent = track

-- ---------- 聲音（內建音效） ----------
local SND = { click = { "clickfast.wav", .35, 1 }, ready = { "electronicpingshort.wav", .3, 1.2 }, win = { "victory.wav", .5, 1 }, warn = { "bass.wav", .6, .8 }, sink = { "impact_water.mp3", .7, .6 }, horn = { "bass.wav", .5, .55 }, gun = { "collide.wav", .6, .5 }, hit = { "collide.wav", .45, .9 }, sword = { "swordslash.wav", .4, .9 } }
local pool = {}
local function sfx(k, vol)
	local q = SND[k]
	local l = pool[k] or { i = 0 }
	pool[k] = l
	l.i = l.i % 4 + 1
	local s = l[l.i]
	if not s then s = Instance.new("Sound"); s.SoundId, s.Parent = "rbxasset://sounds/" .. q[1], SoundService; l[l.i] = s end
	s.Volume, s.PlaybackSpeed = q[2] * (vol or 1), q[3] * (.95 + math.random() * .1)
	s:Play()
end

local H = require(M:WaitForChild("Hud"))(G, ringF)
local paint = Paint.new(frame(root, "Hud"))

-- ---------- 伺服器來的資料 ----------
local snaps, clock = {}, nil -- 最近幾份位置；clock：畫面播到哪一刻
Lobby.OnClientEvent:Connect(function(l)
	G.lobby, G.slot = l, nil
	for i = 1, 3 do
		local s = l.slots[i]
		if s then G.names[i] = s.name; if s.user == Players.LocalPlayer.UserId then G.slot = i end end
	end
end)
Start.OnClientEvent:Connect(function(q)
	G.list, G.level, G.mine, G.order, G.fate, G.floats, G.at = q.list, q.level, {}, {}, {}, {}, {}
	G.over, G.overT, G.cmd, G.hint, G.last, G.flag, G.me, G.side = nil, nil, nil, nil, nil, "focus", nil, q.slot
	G.stat = { dmg = 0, stern = 0, bow = 0, taken = 0 }
	for _, r in q.list do if r.slot == q.slot then table.insert(G.mine, r.id); G.order[r.id] = #G.mine; if r.lead then G.me = r.id end end end
	snaps, clock = {}, nil
	Scene.start(q.list); Scene.snap()
	G.mode, G.fought = "fight", (G.fought or 0) + 1
	G.began = Scene.T
	sfx("horn")
end)
Snap.OnClientEvent:Connect(function(b)
	local t, l = Sea.unpack(b)
	local last = snaps[#snaps]
	if last and t <= last.t then return end -- 比較舊的封包晚到就丟掉
	table.insert(snaps, { t = t, l = l })
	if #snaps > 12 then table.remove(snaps, 1) end
end)
local now -- 這一格畫面的船
WEB = { G = G, Paint = Paint, Scene = Scene, Sea = Sea }
local function pop(id, text, c, size, life, up)
	local r, s = G.list[id], now and now[id]
	if not s then return end
	local v = Scene.toView(s.x, r.high * (up or 1.6), s.z)
	if v.Z < 0 then return end
	table.insert(G.floats, { x = (v.X - G.ox) / G.scale, y = (v.Y - G.oy) / G.scale, text = text, c = c, size = size, t = 0, life = life or 1.6 })
end
local RED, GOLD = Color3.fromRGB(255, 138, 112), Color3.fromRGB(255, 223, 106)
local NAME = { assault = "突擊", shoot = "射擊", guard = "防禦", leave = "撤退" }
local function near(id) -- 離自己越遠，聲音越小
	local a, b = now and now[G.me], now and now[id]
	return if a and b then clamp(1.15 - math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2) / 260, .1, 1) else .4
end
local function event(e)
	if now then Scene.event(e, now, G.me) end
	if e.k == "fire" then
		sfx("gun", near(e.s))
	elseif e.k == "hit" then
		sfx("hit", near(e.o))
		local mine = e.s == G.me
		if mine then G.stat.dmg += e.n; if e.rake then G.stat[e.rake] += 1 end end
		if e.rake then pop(e.o, (if e.rake == "stern" then "船尾重擊 −" else "船頭重擊 −") .. e.n, if mine then GOLD else RED, if mine then 28 else 17)
		elseif mine or e.o == G.me then pop(e.o, "−" .. e.n, if mine then Color3.new(1, 1, 1) else RED, if mine then 22 else 18) end
	elseif e.k == "sunk" or e.k == "taken" or e.k == "left" then
		G.fate[e.o] = if e.k == "sunk" then "沉沒" elseif e.k == "taken" then "被搶下" else "撤退"
		sfx(if e.k == "sunk" then "sink" else "sword")
		pop(e.o, if e.k == "sunk" then "擊沉！" elseif e.k == "taken" then "搶下！" else "撤退", if G.list[e.o].side == 2 then GOLD else RED, 26, 2.4, 2.2)
		if e.k == "taken" and e.by == G.me then G.stat.taken += 1 end
	elseif e.k == "board" or e.k == "hint" then
		if e.a == G.me or e.b == G.me then
			G.hint, G.cmd = e.hint[if e.a == G.me then 2 else 1], nil
			if e.k == "board" then G.last = nil; sfx("sword") end
			G.hintT = Scene.T
		end
	elseif e.k == "clash" then
		if e.a == G.me or e.b == G.me then
			sfx("sword")
			local a = e.a == G.me
			local mine, his = if a then e.ca else e.cb, if a then e.cb else e.ca
			local lm, lh = if a then e.la else e.lb, if a then e.lb else e.la
			G.last = ("你%s，敵人%s：我方 −%d，敵方 −%d"):format(NAME[mine], NAME[his], lm, lh)
			G.lastT = Scene.T
			if lm > 0 then pop(G.me, "−" .. lm, RED, 22) end
			if lh > 0 then pop(if a then e.b else e.a, "−" .. lh, GOLD, 22) end
		end
	elseif e.k == "part" then if e.a == G.me or e.b == G.me then pop(G.me, "分開了", C.ink, 20) end
	elseif e.k == "over" then G.over, G.overT = e, 2.2; sfx(if e.state == "won" then "win" else "warn") end
end
Ev.OnClientEvent:Connect(function(l) if G.mode ~= "fight" then return end; for _, e in l do event(e) end end)

-- ---------- 操作 ----------
local helm, sent, sentT, held = 0, 0, 0, nil
local keys = {}
local function send(k, a, b) Act:FireServer(k, a, b) end
local function me() return now and G.me and now[G.me] end
local function press(k, d)
	local s = me()
	if not s or s.dead then return end
	if k == "fire" then
		if s.auto then return end
		-- 平常不顯示提示；按了卻開不了砲，才在船邊短短說一下原因
		local t = now[s.tgt]
		local side, d, any, can = 0, 0, false, false
		local r = G.list[G.me]
		if t and not t.dead then side, d = Sea.aim({ x = s.x, z = s.z, h = s.h, far = r.far, near = r.near }, t) end
		for i, v in s.gun do if v >= 1 then any = true; if Sea.can(r, i, d) then can = true end end end
		local why = if not any then "裝填中" elseif not t then nil elseif side > 0 then (if can then nil else "裝填中") elseif d > r.far then "太遠" elseif d < r.near then "太近" else "側舷沒對準"
		if why and Scene.T - (G.whyT or -9) > 1 then G.whyT = Scene.T; pop(G.me, why, C.ink, 15, 1, -1) end
		send("fire")
	elseif k == "anchor" then send("sail", if s.sail == 0 then 2 else 0); sfx("click")
	elseif k == "focus" then local t = now[s.tgt]; if t then Scene.focus(s, t); sfx("click") end
	elseif k == "board" then if G.canBoard then send("board") end
	elseif k == "order" then G.cmd = d; send("order", d); sfx("click")
	elseif k == "flag" then G.flag = d; send("flag", d); sfx("click")
	elseif k == "sail" then send("sail", d); sfx("click")
	elseif k == "auto" then send("auto", not s.auto); sfx("click")
	else send(k); sfx("click") end
end
local function ptOf(io) return (io.Position.X - G.ox + Gui:GetGuiInset().X) / G.scale, (io.Position.Y - G.oy + Gui:GetGuiInset().Y) / G.scale end
local function push(io) local cx = H.wheel(W, Hh); local x = ptOf(io); helm = if x > cx + 12 then 1 elseif x < cx - 12 then -1 else 0 end
local function isTap(io) return io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 end
local look = nil
UIS.InputBegan:Connect(function(io, busy)
	if G.mode ~= "fight" or G.over and G.overT <= 0 then return end
	if io.UserInputType == Enum.UserInputType.Keyboard then
		if busy then return end
		local k = io.KeyCode
		keys[k] = true
		local s = me()
		if not s then return end
		if s.melee > 0 then local c = ({ [Enum.KeyCode.One] = "assault", [Enum.KeyCode.Two] = "shoot", [Enum.KeyCode.Three] = "guard", [Enum.KeyCode.Four] = "leave" })[k]; if c then press("order", c) end; return end
		if k == Enum.KeyCode.Space then press("fire") elseif k == Enum.KeyCode.Q then press("board") elseif k == Enum.KeyCode.E then press("fix") elseif k == Enum.KeyCode.R then press("quick") elseif k == Enum.KeyCode.F then press("auto")
		elseif k == Enum.KeyCode.W or k == Enum.KeyCode.Up then press("sail", min(2, s.sail + 1)) elseif k == Enum.KeyCode.S or k == Enum.KeyCode.Down then press("sail", max(0, s.sail - 1))
		elseif k == Enum.KeyCode.One then press("flag", "focus") elseif k == Enum.KeyCode.Two then press("flag", "free") end
		return
	end
	if not isTap(io) then return end
	local x, y = ptOf(io)
	local q = H.at(x, y)
	if q then press(q.name, q.d); return end
	local s = me()
	local cx, cy, r = H.wheel(W, Hh)
	if s and s.melee == 0 and (x - cx) ^ 2 + (y - cy) ^ 2 < (r + 16) ^ 2 then
		if s.auto then press("auto") end
		held = io; push(io)
		return
	end
	if not look then look = { io = io, x = x, y = y, moved = 0 } end
end)
UIS.InputChanged:Connect(function(io)
	local move = io.UserInputType == Enum.UserInputType.MouseMovement
	if held and (io == held or move and held.UserInputType == Enum.UserInputType.MouseButton1) then push(io); return end
	if look and (io == look.io or move and look.io.UserInputType == Enum.UserInputType.MouseButton1) then
		local x, y = ptOf(io)
		look.moved += math.abs(x - look.x) + math.abs(y - look.y)
		if look.moved > 8 then Scene.drag(x - look.x, y - look.y) end
		look.x, look.y = x, y
	end
end)
UIS.InputEnded:Connect(function(io)
	if io.UserInputType == Enum.UserInputType.Keyboard then keys[io.KeyCode] = nil; return end
	if held == io then held = nil; helm = 0
	elseif look and look.io == io then
		if look.moved < 10 then -- 點船就鎖定那艘
			local best, v = nil, 60
			for i, q in G.at do local r, s = G.list[i], now and now[i]; if r.side == 2 and s and not s.dead then local d = math.sqrt((q.X - look.x) ^ 2 + (q.Y2 - look.y) ^ 2); if d < v then best, v = i, d end end end
			if best then send("pick", best); sfx("click") end
		end
		look = nil
	end
end)
local function steer(dt)
	local l, r = keys[Enum.KeyCode.A] or keys[Enum.KeyCode.Left], keys[Enum.KeyCode.D] or keys[Enum.KeyCode.Right]
	if not held then helm = (if r then 1 else 0) - (if l then 1 else 0) end
	sentT -= dt
	-- 畫面的右邊是 h 變小的方向，所以送出去要反過來
	if math.abs(helm - sent) > .04 and sentT <= 0 or helm == 0 and sent ~= 0 then
		local s = me()
		if s and s.auto and helm ~= 0 then send("auto", false) end
		sent, sentT = helm, .06
		send("helm", -helm)
	end
	G.turn += (helm * 80 - G.turn) * (1 - math.exp(-dt * 9))
end

local acts = {}
function acts.ship(d)
	local s = G.lobby.slots[G.slot]
	local l = table.clone(D.ORDER)
	if d.n > 1 then table.insert(l, 1, false) end
	local i = table.find(l, s.ships[d.n] or false) or 1
	send("ship", d.n, l[(i - 1 + d.by) % #l + 1])
end
function acts.bot(d) send("bot", d) end
function acts.level(d) send("level", d) end
function acts.go() send("go") end
function acts.ready() send("ready") end
function acts.home() G.mode, G.over, now = "lobby", nil, nil; Scene.clearUnits() end
Paint.act = function(k, d) sfx("click"); if acts[k] then acts[k](d) end end

-- ---------- 每一格 ----------
-- 位置在兩份資料之間補間，慢 0.12 秒播放，網路抖動時才不會一頓一頓
local function view(dt)
	local n = #snaps
	if n == 0 then return now end
	local goal = snaps[n].t - .12
	clock = if clock then clock + dt + (goal - clock) * min(1, dt * 4) else goal
	if math.abs(goal - clock) > .6 then clock = goal end
	local a, b = snaps[1], snaps[n]
	for i = 1, n - 1 do if snaps[i].t <= clock and snaps[i + 1].t >= clock then a, b = snaps[i], snaps[i + 1]; break end end
	if clock > snaps[n].t then a = b end
	local k = if b.t > a.t then clamp((clock - a.t) / (b.t - a.t), 0, 1) else 1
	local over = if clock > b.t then min(.2, clock - b.t) else 0
	local out = {}
	for i, q in b.l do
		local p = a.l[i] or q
		local s = table.clone(q)
		s.x, s.z, s.h = p.x + (q.x - p.x) * k, p.z + (q.z - p.z) * k, wrap(p.h + wrap(q.h - p.h) * k)
		s.x += math.sin(s.h) * s.v * over; s.z += math.cos(s.h) * s.v * over
		out[i] = s
	end
	return out
end
local was = 1
local function frameStep(dt)
	dt = min(dt, .1)
	Scene.T += dt
	resize()
	if G.mode == "lobby" then
		local s = G.lobby and G.slot and G.lobby.slots[G.slot]
		Scene.lobby(if s then s.ships[1] else "frigate", dt, D)
		H.lobby(paint, W, Hh)
	elseif G.mode == "fight" then
		now = view(dt)
		if not now then return end
		local s, r = now[G.me], G.list[G.me]
		steer(dt)
		Scene.camera(s, r, dt)
		Scene.draw(now, G.me, dt)
		G.yaw = Scene.yaw
		G.canBoard = false
		for i, q in now do
			local o = G.list[i]
			local v = Scene.toView(q.x, o.high * 2.4 + 3, q.z)
			local u = Scene.toView(q.x, o.high * .8, q.z)
			local x, y = (v.X - G.ox) / G.scale, (v.Y - G.oy) / G.scale
			G.at[i] = if v.Z > 0 and not q.dead then { X = x, Y = clamp(y, 100, Hh), X2 = (u.X - G.ox) / G.scale, Y2 = (u.Y - G.oy) / G.scale } else nil
			if o.side == 2 and not q.dead and q.melee == 0 and not q.rest and not s.rest and s.melee == 0 then
				if Sea.canBoard({ x = s.x, z = s.z, h = s.h, len = r.len, beam = r.beam, dead = 0, rest = 0 }, { x = q.x, z = q.z, h = q.h, len = o.len, beam = o.beam, dead = 0, rest = 0 }) then G.canBoard = true end
			end
		end
		for i = #G.floats, 1, -1 do local q = G.floats[i]; q.t += dt; if q.t > q.life then table.remove(G.floats, i) end end
		if G.last and Scene.T - G.lastT > 1.5 then G.last = nil end
		if s.charge >= 1 and was < 1 and not s.auto then sfx("ready") end; was = s.charge -- 全部裝好響一聲
		if G.over then G.overT -= dt end
		if G.over and G.overT <= 0 then held, look, keys = nil, nil, {}; H.result(paint, W, Hh) else H.battle(paint, W, Hh, now, G.me) end
	end
end

task.spawn(function()
	resize()
	Paint.loadFont()
	Assets.loadUI()
	Assets.load(function(v) fill.Size = UDim2.fromScale(v, 1) end)
	Scene.init()
	if G.mode == "load" then G.mode = "lobby" end
	send("hello")
	cover.Parent:Destroy()
	Run.RenderStepped:Connect(frameStep)
	Assets.loadFine()
end)

end
SERVER=function(script,require)

-- 伺服器：大廳、組隊、跑海戰、把畫面資料傳給玩家。命中和傷害都在這裡算，玩家的裝置改不了。
local Players, RS, Run = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService")
local M = RS:WaitForChild("Game")
local D, Sea = require(M:WaitForChild("Data")), require(M:WaitForChild("Sea"))
local folder = Instance.new("Folder")
folder.Name = "Remotes"
local function remote(class, name) local r = Instance.new(class); r.Name = name; r.Parent = folder; return r end
local Act, Lobby, Start, Ev = remote("RemoteEvent", "Act"), remote("RemoteEvent", "Lobby"), remote("RemoteEvent", "Start"), remote("RemoteEvent", "Ev")
local Snap = remote("UnreliableRemoteEvent", "Snap")
folder.Parent = RS

local SLOTS, STEP, SEND = 3, 1 / 30, 1 / 20
local slots = {} -- slots[i] = { p = 玩家, bot = bool, ships = { 旗艦, 僚艦, 僚艦 }, ready = bool }
local level, war, over = 1, nil, 0
local acc, send = 0, 0

local function slotOf(p) for i = 1, SLOTS do if slots[i] and slots[i].p == p then return i end end return nil end
local function host() for i = 1, SLOTS do if slots[i] and slots[i].p then return i end end return nil end
local function tell()
	local l = {}
	for i = 1, SLOTS do
		local s = slots[i]
		l[i] = if s then { name = if s.p then s.p.DisplayName else "電腦隊友", user = if s.p then s.p.UserId else 0, bot = s.bot, ships = s.ships, ready = s.ready } else false
	end
	Lobby:FireAllClients({ slots = l, level = level, host = host(), war = war ~= nil })
end
local function join(p)
	if slotOf(p) then return end
	for pass = 1, 2 do -- 先找空位，沒有就請電腦讓位
		for i = 1, SLOTS do
			if not slots[i] or pass == 2 and slots[i].bot then
				slots[i] = { p = p, ships = { "frigate", "sloop", "brig" }, ready = false }
				return
			end
		end
	end
end
local function begin()
	local team, foes = {}, table.clone(D.FLEETS[level].foes)
	for i = 1, SLOTS do
		local s = slots[i]
		if s then
			local l = {}
			for _, t in s.ships do if t then table.insert(l, t) end end
			table.insert(team, { slot = i, bot = s.bot == true, ships = l })
			if #team > 1 then for _, k in D.FLEETS[level].more do table.insert(foes, k) end end
		end
	end
	war, over, acc, send = Sea.new(team, foes, math.random(1, 1e6)), 0, 0, 0
	local l = war:roster()
	for i = 1, SLOTS do if slots[i] and slots[i].p then Start:FireClient(slots[i].p, { list = l, slot = i, level = level }) end end
	tell()
end

-- 玩家能做的事。每一項都先檢查內容，再交給規則
local lobby, fight = {}, {}
function lobby.ship(s, i, n, t)
	if n ~= 1 and n ~= 2 and n ~= 3 then return end
	if t == false and n > 1 or type(t) == "string" and D.SHIPS[t] then s.ships[n] = t; s.ready = false end
end
function lobby.ready(s) s.ready = not s.ready end
function lobby.bot(s, i, n)
	if i ~= host() or n ~= 1 and n ~= 2 and n ~= 3 then return end
	if not slots[n] then slots[n] = { bot = true, ships = { "frigate", false, false }, ready = true } elseif slots[n].bot then slots[n] = nil end
end
function lobby.level(s, i, n) if i == host() and type(n) == "number" and D.FLEETS[n] then level = n end end
function lobby.go(s, i)
	if i ~= host() then return end
	for k = 1, SLOTS do local q = slots[k]; if q and q.p and k ~= i and not q.ready then return end end
	begin()
end
function fight.helm(s, v) if type(v) == "number" and v == v then s.helm = math.clamp(v, -1, 1); if v ~= 0 and s.sail == 0 then s.sail = 2 end end end -- 停船時一轉舵就自動開帆
function fight.sail(s, v) if v == 0 or v == 1 or v == 2 then s.sail = v end end
function fight.fire(s) war:fire(s) end
function fight.quick(s) war:quick(s) end
function fight.fix(s) war:repair(s) end
function fight.board(s) war:board(s) end
function fight.order(s, c) if type(c) == "string" then war:order(s, c) end end
function fight.auto(s, v) s.auto = v == true; s.helm = 0 end
function fight.pick(s, n) local o = type(n) == "number" and war.ships[n]; if o and o.side ~= s.side and o.dead == 0 then s.pick = n end end
function fight.flag(s, k) if k == "focus" or k == "free" then war.flags[s.slot] = k end end
function fight.leave(s) if s.dead == 0 then s.out = 99; s.x, s.z = Sea.T.R + 5, 0 end end

Act.OnServerEvent:Connect(function(p, k, a, b)
	local i = slotOf(p)
	if not i then return end
	if k == "hello" then return tell() end
	if war then
		local q = war.slots[i]
		if q and fight[k] and war.state == "fight" and q.ship.dead == 0 then fight[k](q.ship, a) end
	elseif lobby[k] then lobby[k](slots[i], i, a, b); tell() end
end)
Players.PlayerAdded:Connect(function(p) join(p); tell() end)
for _, p in Players:GetPlayers() do join(p) end
Players.PlayerRemoving:Connect(function(p)
	local i = slotOf(p)
	if not i then return end
	if war and war.slots[i] then war.slots[i].ship.auto = true end -- 中途離開：船交給電腦打完
	slots[i] = nil
	tell()
end)

WARF = function() return war end
Run.Heartbeat:Connect(function(dt)
	if not war then return end
	acc = math.min(acc + dt, .25)
	while acc >= STEP do acc -= STEP; war:step(STEP) end
	if #war.events > 0 then Ev:FireAllClients(war.events); war.events = {} end
	send += dt
	if send >= SEND then send %= SEND; Snap:FireAllClients(war:pack()) end
	if war.state ~= "fight" then
		over += dt
		if over > 5 then
			war = nil
			for i = 1, SLOTS do if slots[i] and slots[i].p then slots[i].ready = false end end
			tell()
		end
	end
end)

end
return function(w,h,sx,sy,sw,sh)
local function size(w,h,sx,sy,sw,sh) VW,VH=w,h FULL,SAFE,SAFEP=V3(w,h),V3(sw,sh),V3(sx,sy) end
size(w,h,sx,sy,sw,sh)
local RSV=game:GetService("ReplicatedStorage") local g=Instance.new("Folder") g.Name="Game" g.Parent=RSV
local PL=game:GetService("Players") local lp=PL.LocalPlayer lp.UserId=11 lp.DisplayName="我"
local beat={}
rawset(PL,"PlayerAdded",{Connect=function() end}) rawset(PL,"PlayerRemoving",{Connect=function() end}) rawset(PL,"GetPlayers",function() return {lp} end)
rawset(game:GetService("RunService"),"Heartbeat",{Connect=function(_,f) table.insert(beat,f) end})
-- 伺服器和玩家在同一個瀏覽器裡，訊息直接送到
local mk=Instance.new
Instance.new=function(c) local o=mk(c)
 if c=="RemoteEvent" or c=="UnreliableRemoteEvent" then local cl,sv={},{} rawset(o,"OnClientEvent",{Connect=function(_,f) table.insert(cl,f) end}) rawset(o,"OnServerEvent",{Connect=function(_,f) table.insert(sv,f) end})
  rawset(o,"FireServer",function(_,...) for _,f in sv do f(lp,...) end end)
  rawset(o,"FireAllClients",function(_,x) for _,f in cl do f(x) end end) rawset(o,"FireClient",function(_,p,x) for _,f in cl do f(x) end end) end
 return o end
Rect={new=function(...) return {...} end} Font={new=function(i) return {i} end,fromEnum=function(i) return {i} end}
local loaded={} for n in MODS do local m=mk("ModuleScript") m.Name=n m.Parent=g end
local am=mk("ModuleScript") am.Name="Assets" am.Parent=g
function REQ(m) local n=m.Name if not loaded[n] then loaded[n]={MODS[n]({Parent=g},REQ)} end return loaded[n][1] end
local Index=REQ(g.AssetIndex) local SK={} for n,q in Index.skin do SK[n]={img={},px=q[4],t=q[5],r=q[6],b=q[7],l=q[8],rect={}} end
local A={skin=SK,rect=Index.rect,image={{},{},{},{}},tex={},mesh={},fine=setmetatable({},{__index=function() return true end})} loaded.Assets={A}
function A.loadUI() end function A.load(p) p(1) end function A.loadFine() end function A.film(c) local d=mk(c) d.OffsetStudsU=0 d.OffsetStudsV=0 return d end
function A.ship(t,team) return {team=team,parts={mk("MeshPart")},off={V3()},size={V3(1,1,1)},base=1,hull=1} end
local Sea=REQ(g.Sea) local T=Sea.T
-- 手感調整：都是相對目前預設值的倍率；dmg、speed 這類開戰時就乘進船裡的，戰鬥中改也馬上生效
local BASE=table.clone(T)
local LIVE={speed="speed",turn="turn",far="far",reload="reload",dmg="dmg",near="near"}
local safe=false
local function tune(k,v)
 if k=="safe" then safe=v>0 return end
 if k=="dist" or k=="follow" or k=="drag" then REQ(g.Scene).V[k]=v return end
 if k=="slow" or k=="wind" or k=="acc" then REQ(g.Sea).T[k]=v return end
 if k=="pitch" then REQ(g.Scene).V.pitch=math.rad(v) return end
 local old=T[k] T[k]=BASE[k]*v
 local f,w=LIVE[k],WARF and WARF() if not f or not w then return end
 local q=T[k]/old for _,s in w.ships do s[f]*=q end
 for _,r in (WEB and WEB.G.list or {}) do if r[f] then r[f]*=q end end
end
SERVER({Parent=g},REQ)
task.spawn(function() CLIENT({Parent=g},REQ) end)
local fg={}
local function flush() local s=table.concat(BUF,"\2") BUF={} return s end
local ev=function(k,io) for _,f in HANDLERS[k] or {} do f(io,false) end end
return function(cmd,a,b,c,d,e,f)
	if cmd=="step" then
		PUMP()
		for _,f in beat do f(a) end
		local w=WARF() if w and safe and w.slots[1] then local s=w.slots[1].ship if s.dead==0 then s.hp=s.max s.crew=s.crewMax end end
		if HANDLERS.RenderStepped then for _,f in HANDLERS.RenderStepped do f(a) end end
		local G=WEB and WEB.G
		if G then local l=w and w.ships[1] and G.me and w.ships[G.me]
			OUT("G",G.mode,G.scale,G.ox,G.oy,VW/G.scale,VH/G.scale,if G.over and G.overT<=0 then 1 else 0,T.R,if l then l.v else 0,if l then l.w else 0) end
	elseif cmd=="size" then size(a,b,c,d,e,f)
	elseif cmd=="act" then local p=WEB.Paint.all[a] local q=p and p.cmds[b] if q and q.act then WEB.Paint.act(q.act,q.d) end
	elseif cmd=="down" then fg[a]={UserInputType="UserInputType.Touch",Position=V3(b,c)} ev("InputBegan",fg[a])
	elseif cmd=="move" then if fg[a] then fg[a].Position=V3(b,c) ev("InputChanged",fg[a]) end
	elseif cmd=="up" then if fg[a] then ev("InputEnded",fg[a]) fg[a]=nil end
	elseif cmd=="key" then ev(if b then "InputBegan" else "InputEnded",{UserInputType="UserInputType.Keyboard",KeyCode="KeyCode."..a})
	elseif cmd=="tune" then tune(a,b)
	elseif cmd=="beside" then local w=WARF() local m=w.ships[WEB.G.me] for _,q in w.ships do if q.side==2 and q.dead==0 then q.x,q.z,q.h=m.x+math.cos(m.h)*(m.beam+q.beam)*.7,m.z-math.sin(m.h)*(m.beam+q.beam)*.7,m.h break end end -- 測試接舷畫面用
	elseif cmd=="peek" then local w=WARF() local l=w and w.ships[WEB.G.me] OUT("Q",if l then table.concat({l.x,l.z,l.h,l.v,l.w,l.speed,l.turn,l.far,l.reload,l.hp,Sea.charge(l),l.sail,if l.auto then 1 else 0,WEB.Scene.yaw or 0,w.t},",") else "") end
	return flush()
end
end
