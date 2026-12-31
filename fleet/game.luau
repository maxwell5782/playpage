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
-- 自動產生：gendata.js，來源是網頁版的規則。要調數值可以直接改這裡。
local D = {}
-- 船：len/beam/high 公尺、guns 每側砲數、far 射程、cargo 載貨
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
D.ORDER = { "boat", "caravel", "sloop", "brig", "galleon", "frigate", "heavy", "liner" }
-- 敵船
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
D.RIVAL = {
	name = "綠鷹商會",
	start = { W = 15, O = 20, B = 25, A = 20, G = 35, T = 30, N = 35, V = 45, H = 30, I = 40, X = 40, M = 20, D = 45, L = 55, K = 55, J = 40 },
	grab = 2,
	beat = 15,
	back = 20,
	rest = 70,
	stay = 150,
	tax = 500,
}
D.RAIDS = { { "g1", "g1", "g1" }, { "g2", "g1", "g1" }, { "g2", "g2", "g1" }, { "g3", "g2", "g2" }, { "g3", "g3", "g2" }, { "g4", "g3", "g3" }, { "g4", "g4", "g3" }, { "g5", "g4", "g3" }, { "g5", "g4", "g4" } }
D.DUELS = { { "g3", "g2", "g2" }, { "g3", "g3", "g2" }, { "g4", "g3", "g3" }, { "g4", "g4", "g3" }, { "g5", "g4", "g4" }, { "g5", "g5", "g4" }, { "g5", "g5", "g5" }, { "g5", "g5", "g5", "g4" }, { "g5", "g5", "g5", "g5" } }
D.RUSH = {
	k = 3,
	time = 150,
	gap = 75,
}
D.GOODS = {
	salt = { name = "海鹽" },
	oil = { name = "橄欖油" },
	wine = { name = "葡萄乾" },
	food = { name = "糧食" },
	wool = { name = "羊毛" },
	cloth = { name = "呢絨" },
	coral = { name = "珊瑚" },
	glass = { name = "玻璃" },
	silk = { name = "絲綢" },
	carpet = { name = "地毯" },
	spice = { name = "香料" },
	sugar = { name = "砂糖" },
	fish = { name = "鱈魚乾" },
	wood = { name = "木材" },
}
D.GOOD_ORDER = { "salt", "oil", "wine", "food", "wool", "cloth", "coral", "glass", "silk", "carpet", "spice", "sugar", "fish", "wood" }
-- 港口：x,z 城鎮；sx,sz 停船海面；price 各貨行情
D.PORTS = {
	W = { name = "里斯本", a = 270, made = { "salt", "wine" }, price = { salt = 10, oil = 26, wine = 22, food = 47, wool = 39, cloth = 98, coral = 147, glass = 202, silk = 243, carpet = 338, spice = 356, sugar = 80, fish = 207, wood = 201 }, x = -378.4, z = 123.7254, sx = -396, sz = 136.3799 },
	O = { name = "塞維亞", a = 250, made = { "oil", "wool" }, price = { salt = 21, oil = 10, wine = 38, food = 35, wool = 20, cloth = 88, coral = 134, glass = 217, silk = 196, carpet = 279, spice = 290, sugar = 83, fish = 206, wood = 170 }, x = -312.4, z = 172.5038, sx = -330, sz = 183.4938 },
	B = { name = "巴塞隆納", a = 130, made = { "cloth", "wine" }, price = { salt = 34, oil = 38, wine = 22, food = 26, wool = 42, cloth = 38, coral = 116, glass = 218, silk = 139, carpet = 260, spice = 268, sugar = 118, fish = 220, wood = 194 }, x = -132, z = 44.5848, sx = -116.6, sz = 62.1285 },
	A = { name = "阿爾及爾", a = 180, made = { "food", "wool" }, price = { salt = 32, oil = 31, wine = 37, food = 12, wool = 20, cloth = 73, coral = 98, glass = 203, silk = 153, carpet = 243, spice = 248, sugar = 112, fish = 183, wood = 190 }, x = -110, z = 183.4938, sx = -110, sz = 161.4558 },
	G = { name = "熱那亞", a = 200, made = { "silk", "cloth" }, price = { salt = 39, oil = 34, wine = 41, food = 35, wool = 64, cloth = 38, coral = 116, glass = 206, silk = 70, carpet = 247, spice = 252, sugar = 154, fish = 200, wood = 207 }, x = 19.8, z = -48.7742, sx = 17.6, sz = -27.2745 },
	T = { name = "突尼斯", a = 60, made = { "coral", "oil" }, price = { salt = 38, oil = 10, wine = 36, food = 26, wool = 45, cloth = 79, coral = 45, glass = 176, silk = 150, carpet = 212, spice = 212, sugar = 130, fish = 197, wood = 204 }, x = 44, z = 183.4938, sx = 66, sz = 158.6846 },
	N = { name = "拿坡里", a = 250, made = { "food", "wine" }, price = { salt = 41, oil = 24, wine = 22, food = 12, wool = 52, cloth = 71, coral = 81, glass = 189, silk = 134, carpet = 227, spice = 230, sugar = 137, fish = 203, wood = 211 }, x = 143, z = 59.2157, sx = 123.2, sz = 79.5138 },
	V = { name = "威尼斯", a = 130, made = { "glass", "silk" }, price = { salt = 59, oil = 45, wine = 57, food = 62, wool = 96, cloth = 120, coral = 138, glass = 60, silk = 70, carpet = 259, spice = 289, sugar = 168, fish = 229, wood = 238 }, x = 92.4, z = -79.9425, sx = 110, sz = -58.0675 },
	H = { name = "雅典", a = 60, made = { "oil", "wine" }, price = { salt = 48, oil = 10, wine = 22, food = 34, wool = 67, cloth = 109, coral = 120, glass = 169, silk = 133, carpet = 142, spice = 155, sugar = 157, fish = 220, wood = 228 }, x = 345.4, z = 139.1813, sx = 349.8, sz = 164.2233 },
	I = { name = "伊斯坦堡", a = 270, made = { "carpet", "silk" }, price = { salt = 52, oil = 29, wine = 41, food = 40, wool = 75, cloth = 146, coral = 140, glass = 218, silk = 70, carpet = 75, spice = 182, sugar = 169, fish = 229, wood = 239 }, x = 453.2, z = 50.4506, sx = 444.4, sz = 66.4895 },
	X = { name = "亞歷山卓", a = 180, made = { "spice", "food" }, price = { salt = 51, oil = 33, wine = 45, food = 12, wool = 74, cloth = 152, coral = 174, glass = 193, silk = 170, carpet = 183, spice = 60, sugar = 168, fish = 228, wood = 323 }, x = 484, z = 331.8637, sx = 479.6, sz = 308.6537 },
	M = { name = "馬德拉", a = 90, made = { "sugar", "wine" }, price = { salt = 26, oil = 35, wine = 22, food = 48, wool = 50, cloth = 110, coral = 162, glass = 231, silk = 234, carpet = 312, spice = 327, sugar = 30, fish = 174, wood = 180 }, x = -550, z = 286.0007, sx = -536.8, sz = 300.8669 },
	D = { name = "波爾多", a = 270, made = { "wine", "salt" }, north = 1, price = { salt = 10, oil = 48, wine = 22, food = 57, wool = 60, cloth = 96, coral = 185, glass = 175, silk = 303, carpet = 340, spice = 359, sugar = 122, fish = 139, wood = 143 }, x = -191.4, z = -58.0675, sx = -220, sz = -67.4095 },
	L = { name = "倫敦", a = 60, made = { "wool", "cloth" }, north = 1, price = { salt = 33, oil = 81, wine = 79, food = 65, wool = 20, cloth = 38, coral = 204, glass = 105, silk = 356, carpet = 450, spice = 517, sugar = 196, fish = 98, wood = 115 }, x = -171.6, z = -279.8726, sx = -134.2, sz = -279.8726 },
	K = { name = "阿姆斯特丹", a = 310, made = { "cloth", "glass" }, north = 1, price = { salt = 45, oil = 80, wine = 77, food = 68, wool = 33, cloth = 38, coral = 210, glass = 60, silk = 298, carpet = 371, spice = 528, sugar = 204, fish = 92, wood = 107 }, x = -66, z = -308.4608, sx = -90.2, sz = -326.5924 },
	J = { name = "卑爾根", a = 270, made = { "fish", "wood" }, north = 1, price = { salt = 65, oil = 72, wine = 97, food = 77, wool = 58, cloth = 89, coral = 235, glass = 151, silk = 330, carpet = 403, spice = 431, sugar = 169, fish = 26, wood = 24 }, x = -44, z = -627.9407, sx = -83.6, sz = -623.4935 },
}
D.PORT_ORDER = { "W", "O", "B", "A", "G", "T", "N", "V", "H", "I", "X", "M", "D", "L", "K", "J" }
-- 海上的轉折點
D.NODES = {
	lis = { -418, 119.4895 },
	vic = { -393.8, 186.2323 },
	gib = { -314.6, 202.5902 },
	gi2 = { -277.2, 199.8725 },
	gat = { -206.8, 188.9674 },
	ibz = { -162.8, 105.305 },
	chl = { -133.1, 105.305 },
	mal = { -101.2, 127.9524 },
	sar = { -8.8, 139.1813 },
	lig = { -8.8, 23.9104 },
	tyr = { 83.6, 53.3768 },
	sic = { 79.2, 136.3799 },
	pan = { 92.4, 183.4938 },
	cor = { 22, 29.8405 },
	mes = { 140.8, 119.4895 },
	sis = { 176, 183.4938 },
	ion = { 239.8, 144.7726 },
	otr = { 237.6, 82.3963 },
	adr = { 173.8, 3.0057 },
	mat = { 308, 202.5902 },
	cyt = { 341, 188.9674 },
	aeg = { 376.2, 127.9524 },
	dar = { 387.2, 91.0183 },
	mar = { 422.4, 72.2889 },
	crw = { 330, 229.5805 },
	cre = { 413.6, 234.9388 },
	lib = { 286, 258.8932 },
	fin = { -400.4, -15.1023 },
	gas = { -277.2, -67.4095 },
	bre = { -305.8, -176.9353 },
	chn = { -220, -224.1718 },
	dov = { -143, -260.5093 },
	nor = { -110, -386.0597 },
	nsa = { -105.6, -504.1597 },
	elb = { 38.5, -6.0261 },
	tus = { 57.2, 29.8405 },
	rho = { 418, 202.5902 },
	ika = { 387.2, 166.9871 },
	W = { -396, 136.3799 },
	O = { -330, 183.4938 },
	B = { -116.6, 62.1285 },
	A = { -110, 161.4558 },
	G = { 17.6, -27.2745 },
	T = { 66, 158.6846 },
	N = { 123.2, 79.5138 },
	V = { 110, -58.0675 },
	H = { 349.8, 164.2233 },
	I = { 444.4, 66.4895 },
	X = { 479.6, 308.6537 },
	M = { -536.8, 300.8669 },
	D = { -220, -67.4095 },
	L = { -134.2, -279.8726 },
	K = { -90.2, -326.5924 },
	J = { -83.6, -623.4935 },
}
-- 航線：bands 是海盜，一級比一級強
D.ROUTES = { { a = "W", b = "O", bands = {  }, path = { "W", "vic", "O" }, len = 113.7597, dist = 153 }, { a = "O", b = "B", bands = { { "boat" }, { "boat", "boat" } }, path = { "O", "gib", "gi2", "gat", "ibz", "B" }, len = 291.0326, dist = 242 }, { a = "O", b = "A", bands = { { "boat" }, { "boat", "boat" } }, path = { "O", "gib", "gi2", "gat", "A" }, len = 233.9041, dist = 213 }, { a = "B", b = "A", bands = {  }, path = { "B", "chl", "A" }, len = 106.9386, dist = 149 }, { a = "W", b = "M", bands = { { "boat", "boat" }, { "flag", "boat" } }, path = { "W", "M" }, len = 216.5193, dist = 204 }, { a = "O", b = "M", bands = { { "boat" }, { "boat", "boat" } }, path = { "O", "M" }, len = 237.7871, dist = 215 }, { a = "B", b = "G", bands = { { "boat", "boat" }, { "flag", "boat" } }, path = { "B", "lig", "G" }, len = 171.9663, dist = 182 }, { a = "A", b = "T", bands = {  }, path = { "A", "sar", "T" }, len = 180.9232, dist = 186 }, { a = "G", b = "N", bands = {  }, path = { "G", "elb", "tus", "N" }, len = 152.8573, dist = 172 }, { a = "T", b = "N", bands = { { "boat", "boat" }, { "flag", "boat" } }, path = { "T", "sic", "N" }, len = 97.8189, dist = 145 }, { a = "G", b = "T", bands = { { "boat", "boat" }, { "flag", "boat" } }, path = { "G", "elb", "tus", "tyr", "sic", "T" }, len = 214.6591, dist = 203 }, { a = "W", b = "G", bands = { { "flag", "boat" }, { "flag", "flag" } }, path = { "W", "vic", "gib", "gi2", "gat", "mal", "lig", "G" }, len = 558.2119, dist = 375 }, { a = "N", b = "V", bands = { { "flag", "boat" }, { "flag", "flag" } }, path = { "N", "sic", "pan", "sis", "ion", "otr", "adr", "V" }, len = 531.6442, dist = 362 }, { a = "N", b = "H", bands = { { "flag", "boat" }, { "flag", "flag" } }, path = { "N", "sic", "pan", "sis", "mat", "cyt", "H" }, len = 399.7668, dist = 296 }, { a = "V", b = "H", bands = { { "flag", "boat" }, { "flag", "flag" } }, path = { "V", "adr", "otr", "ion", "mat", "cyt", "H" }, len = 403.9577, dist = 298 }, { a = "H", b = "I", bands = {  }, path = { "H", "aeg", "dar", "mar", "I" }, len = 146.0229, dist = 169 }, { a = "H", b = "X", bands = { { "flag", "boat" }, { "flag", "flag" } }, path = { "H", "ika", "rho", "X" }, len = 207.2328, dist = 200 }, { a = "I", b = "X", bands = { { "flag", "boat" }, { "flag", "flag" } }, path = { "I", "mar", "dar", "aeg", "ika", "rho", "X" }, len = 311.4474, dist = 252 }, { a = "V", b = "X", bands = { { "flag", "flag" }, { "p3", "flag" } }, path = { "V", "adr", "otr", "ion", "mat", "crw", "cre", "X" }, len = 559.5301, dist = 376 }, { a = "G", b = "X", bands = { { "flag", "flag" }, { "p3", "flag" } }, path = { "G", "elb", "tus", "tyr", "sic", "pan", "lib", "X" }, len = 645.3262, dist = 419 }, { a = "W", b = "X", bands = { { "p3", "flag" }, { "p3", "p3", "flag" } }, path = { "W", "vic", "gib", "gi2", "gat", "mal", "sar", "sic", "pan", "lib", "X" }, len = 999.1801, dist = 596 }, { a = "W", b = "D", bands = { { "flag", "flag" }, { "p3", "flag" } }, path = { "W", "lis", "fin", "gas", "D" }, len = 354.5179, dist = 273 }, { a = "D", b = "L", bands = {  }, path = { "D", "gas", "bre", "chn", "dov", "L" }, len = 374.7545, dist = 283 }, { a = "L", b = "K", bands = {  }, path = { "L", "K" }, len = 64.1774, dist = 128 }, { a = "K", b = "J", bands = { { "p3", "flag" }, { "p3", "p3", "flag" } }, path = { "K", "nor", "nsa", "J" }, len = 302.2036, dist = 247 }, { a = "L", b = "J", bands = { { "p3", "flag" }, { "p3", "p3", "flag" } }, path = { "L", "nor", "nsa", "J" }, len = 348.4365, dist = 270 }, { a = "W", b = "L", bands = { { "p3", "flag" }, { "p3", "p3", "flag" } }, path = { "W", "lis", "fin", "bre", "chn", "dov", "L" }, len = 555.284, dist = 374 }, { a = "V", b = "I", bands = { { "flag", "flag" }, { "p3", "flag" } }, path = { "V", "adr", "otr", "ion", "mat", "cyt", "aeg", "dar", "mar", "I" }, len = 549.2974, dist = 371 }, { a = "O", b = "K", bands = { { "p3", "p3" }, { "p4", "p3", "p3" } }, path = { "O", "vic", "lis", "fin", "bre", "chn", "dov", "K" }, len = 725.7185, dist = 459 } }
-- 迷霧
D.FOGS = {
	w = { name = "地中海", time = 26, cost = 100, foes = { "boat" }, ports = { "B", "A" }, from = "O", rumor = "穿過直布羅陀，裡面是一整片內海，港口多得數不完。", r = 2, x = -202.4, z = 155.9097 },
	i = { name = "義大利", time = 30, cost = 300, foes = { "boat", "boat" }, ports = { "G", "T", "N" }, from = "B", need = "w", rumor = "熱那亞的商人穿絲綢，連水手的手帕都是。", r = 7, x = 57.2, z = 59.2157 },
	m = { name = "西南的海", time = 30, cost = 500, foes = { "boat", "boat", "boat" }, ports = { "M" }, from = "W", need = "w", rumor = "有座島上長滿甘蔗，糖在那裡便宜得像沙子。", r = 5, x = -506, z = 248.2784 },
	v = { name = "亞得里亞海", time = 32, cost = 1200, foes = { "flag", "boat" }, ports = { "V" }, from = "N", need = "i", rumor = "水上的城市威尼斯，玻璃做得比冰還透明。", r = 13, x = 167.2, z = -6.0261 },
	e = { name = "愛琴海", time = 34, cost = 2500, foes = { "flag", "flag" }, ports = { "H", "I" }, from = "N", need = "i", rumor = "穿過一千座小島，就是蘇丹的城市。", r = 14, x = 365.2, z = 127.9524 },
	x = { name = "埃及", time = 34, cost = 5000, foes = { "p3", "flag" }, ports = { "X" }, from = "H", need = "e", rumor = "全世界的香料，都要先經過亞歷山卓。", r = 17, x = 453.2, z = 274.7228 },
	d = { name = "比斯開灣", time = 34, cost = 20000, foes = { "p3", "p3" }, ports = { "D" }, from = "W", need = "north", rumor = "往北走，浪會變大，城裡的人卻更有錢。", r = 22, x = -297, z = -79.9425 },
	n = { name = "北海", time = 36, cost = 40000, foes = { "p4", "p3" }, ports = { "L", "K" }, from = "D", need = "d", rumor = "倫敦和阿姆斯特丹，什麼都肯買，價錢也肯出。", r = 23, x = -154, z = -315.6886 },
	j = { name = "挪威海", time = 36, cost = 60000, foes = { "p4", "p4" }, ports = { "J" }, from = "K", need = "n", rumor = "再往北，太陽不下山，木材和魚乾堆得像山。", r = 25, x = -118.8, z = -549.8953 },
}
D.FOG_ORDER = { "w", "i", "m", "v", "e", "x", "d", "n", "j" }
D.ADMS = {
	martha = { name = "瑪莎", job = "殺價高手", perk = "買貨便宜 10%", price = 300, buy = 0.9 },
	owen = { name = "老歐文", job = "老水手", perk = "航速快 15%", price = 900, speed = 1.15 },
	rocco = { name = "黑鬍羅可", job = "砲術長", perk = "大砲傷害多 20%", price = 1500, dmg = 1.2 },
}
D.ADM_ORDER = { "martha", "owen", "rocco" }
D.INVEST = { 600, 1200, 2400, 4500, 8000, 12000 }
D.MAXF = 6
-- ---------- 港口設施：交易所和總督府每個港都有；大港都有造船廠 ----------
D.FAC = {
	W = { inn = true, dock = true, pal = true }, O = { dock = true }, B = { dock = true }, G = { dock = true }, V = { inn = true, dock = true }, N = { inn = true, dock = true },
	I = { inn = true, dock = true, pal = true }, X = { inn = true, dock = true }, L = { inn = true, dock = true, pal = true }, K = { dock = true },
}
-- ---------- 港口發展度（0–100）：決定一趟能買幾箱、物價、船廠能造多大的船 ----------
D.DEV = { W = 40, O = 35, B = 35, A = 25, G = 45, T = 20, N = 35, V = 50, H = 25, I = 50, X = 45, M = 15, D = 30, L = 55, K = 50, J = 20 }
D.DOCKDEV = { boat = 0, caravel = 0, sloop = 0, brig = 30, galleon = 45, frigate = 60, heavy = 75, liner = 90 }
D.GROW = 4 -- 有資金時每分鐘長幾點
D.DEVCOST = { 40, 11 } -- 發展度 30 時每點 40 金幣，每高 11 點貴 e 倍
D.DEVBUY, D.DEVSELL = 0.15, 0.2 -- 發展度 100 時：特產便宜 15%、別的貨收購價高 20%
D.TICK = 60 -- 物價幾秒變一次
D.CALM = 0.35 -- 每次變價時，買賣造成的漲跌剩下幾成
D.WAVE = 0.06 -- 每次變價的隨機起伏
D.FACNAME = { mkt = "交易所", gov = "總督府", inn = "旅店", dock = "造船廠", pal = "王宮" }
D.HOME = { martha = "W", owen = "V", rocco = "I" } -- 提督在哪個港的旅店等人雇
-- 爵位：累積功績升級，每支船隊能帶的船變多
D.RANKS = { { name = "平民", need = 0, ships = 3 }, { name = "騎士", need = 2, ships = 4 }, { name = "男爵", need = 5, ships = 5 }, { name = "伯爵", need = 9, ships = 6 } }
D.MERIT = { boss = 2, own = 1 }
D.TIP = { cost = 500, gap = 150 } -- 在旅店花錢打聽急單
D.RUSHBY = 0.35 -- 空船趕路的時間倍率（照航線跑）
D.SAIL = .65 -- 自己開船：每開 1 單位要幾秒 ÷ 航速，愈小愈快
D.LIGHT = .55 -- 自己開船：空船的時間倍率
D.PORTR = 17 -- 離港口多近可以進港
-- 水糧：滿的時候能開多遠；整隊看最小的那艘。離已知港口 REFILL 以內自動補滿
D.RANGE = { boat = 150, caravel = 260, sloop = 340, brig = 480, galleon = 540, frigate = 600, heavy = 660, liner = 720 }
D.REFILL = 45
D.TOW = { .05, 20, 3000 } -- 拖船費：金幣的幾成、最少、最多
D.SIGHT = 62 -- 船看得到多遠：霧散開、發現港口
-- 海盜：看到貨值錢（≥ 自己船價的 GREED，至少 250）才會追；SEE 以內開始追，CATCH 以內追到，拉開 LOSE 或追 TIRE 秒就放棄
D.PIRATE = { greed = .05, least = 250, see = 72, catch = 9, lose = 105, tire = 14, rest = 30, full = 75, speed = 1.7, share = .3, most = 3 }
D.NORTH = 5
D.PIECES = 9
D.TREASURE = 10000
D.SHOT = 62
D.GRAV = 14
D.ARC = 0.7
D.RAKE = 0.72
D.LIMIT = 75
D.DOCK = 2.5
D.UP = 0.006
D.DOWN = 0.008
D.HEAL = 50
D.REGROW = 80
D.RESELL = 0.7
D.LOSS = 0.8
D.CREDIT = 250
-- 海盜頭目：待在航線 r 的中間。打贏拿到 plan 的設計圖和懸賞金，safe 這些航線從此沒有海盜
local function big(k, base, ty, title, hp, guns)
	local q = table.clone(D.FOES[base])
	q.type, q.title, q.hp, q.guns, q.loot, q.team = ty, title, hp, guns, 0, nil
	D.FOES[k] = q
end
big("b1", "p3", "brig", "獨眼鯊", 1300, 9)
big("b2", "p4", "galleon", "黑帆夫人", 2300, 14)
big("b3", "p4", "frigate", "鐵錨老大", 3000, 19)
big("b4", "g5", "heavy", "黑潮船長", 4200, 26)
D.BOSSES = {
	{ name = "獨眼鯊", sea = "西地中海", r = 3, foes = { "b1", "flag", "boat", "boat" }, plan = "galleon", gold = 5000, safe = { 2, 3, 7, 12 }, say = "「這片海收過路費。貨留下，船也留下。」" },
	{ name = "黑帆夫人", sea = "西西里海峽", r = 10, at = .36, foes = { "b2", "p3", "flag" }, plan = "frigate", gold = 20000, safe = { 10, 11, 13, 14, 20 }, say = "「看到黑色的帆，就把貨準備好。」" },
	{ name = "鐵錨老大", sea = "克里特海", r = 17, foes = { "b3", "p4", "p4", "p3" }, plan = "heavy", gold = 60000, safe = { 15, 17, 18, 19, 21, 28 }, say = "「你的船很漂亮，沉下去也會很漂亮。」" },
	{ name = "黑潮船長", sea = "北大西洋", r = 22, foes = { "b4", "p4", "p4", "p4" }, plan = "liner", gold = 150000, safe = { 22, 25, 26, 27, 29 }, say = "「北邊的浪，只聽我的。」" },
}
-- 海上來往的別人的船：每段（週期）換一批貨；types 是船，n 是每條航線幾組，slow 是走完一趟的秒數倍率
D.NPC = {
	trade = { name = "商船隊", types = { "caravel", "caravel", "sloop" }, slow = 1.5 },
	cargo = { name = "貨船", types = { "galleon" }, slow = 2.1 },
	fish = { name = "漁船", types = { "boat" } },
}
return D

end
MODS.Fight=function(script,require)

-- 自動海戰。同一個 seed 一定得到同樣結果，所以可以先算好勝負再重播。
-- 前方 = (sin h, cos h)，左舷 = (cos h, -sin h)；單位公尺、秒。
local D = require(script and script.Parent.Data or "./Data")
local SHIPS, FOES = D.SHIPS, D.FOES
local sin, cos, atan2, abs, sqrt, pi, max, min = math.sin, math.cos, math.atan2, math.abs, math.sqrt, math.pi, math.max, math.min

local function wrap(a) return atan2(sin(a), cos(a)) end
local function clamp(v, a, b) return max(a, min(b, v)) end
local function hypot(a, b) return sqrt(a * a + b * b) end

local function imul(a, b) -- 32 位元整數乘法
	local ah, al = bit32.rshift(a, 16), bit32.band(a, 0xffff)
	local bh, bl = bit32.rshift(b, 16), bit32.band(b, 0xffff)
	return bit32.band(al * bl + bit32.lshift(bit32.band(ah * bl + al * bh, 0xffff), 16), 0xffffffff)
end
local function rng(seed)
	local s = seed % 4294967296
	return function()
		s = bit32.band(s + 0x6D2B79F5, 0xffffffff)
		local t = imul(bit32.bxor(s, bit32.rshift(s, 15)), bit32.bor(1, s))
		t = bit32.bxor(bit32.band(t + imul(bit32.bxor(t, bit32.rshift(t, 7)), bit32.bor(61, t)), 0xffffffff), t)
		return bit32.bxor(t, bit32.rshift(t, 14)) / 4294967296
	end
end

local Fight = {}
Fight.__index = Fight
Fight.wrap, Fight.clamp = wrap, clamp

-- mine：{ "sloop", { type = "brig", dmg = 26 } … }；foes：FOES 的鍵
function Fight.new(mine, foes, seed)
	local self = setmetatable({}, Fight)
	self.rnd = rng(seed)
	self.t, self.shotT = 0, 0
	self.events, self.ships, self.balls = {}, {}, {}
	self.state = "fight"
	self.wind = self.rnd() * 6.28
	self.stat = { shots = 0, hits = 0, rakes = 0, got = 0 }
	local function place(list, z, h, my)
		for i, o in list do
			local key = type(o) == "table" and o.type or o
			local s = table.clone(SHIPS[key])
			if type(o) == "table" then for k, v in o do s[k] = v end end
			local gap = 20 + s.len * .5
			s.type = key
			s.x = (i - 1 - (#list - 1) / 2) * gap + (self.rnd() - .5) * 8
			s.z = z + (self.rnd() - .5) * 10
			s.h, s.v, s.w, s.max = h, s.speed * .6, 0, s.hp
			s.load = { self.rnd() * 2, self.rnd() * 2 }
			s.tail, s.mine, s.dead, s.id = 2, my, 0, #self.ships + 1
			table.insert(self.ships, s)
		end
	end
	place(mine, -62, 0, true)
	local l = {}
	for i, k in foes do l[i] = FOES[k] end
	place(l, 62, pi, false)
	return self
end

function Fight:side(s, x, z)
	local a = wrap(atan2(x - s.x, z - s.z) - s.h)
	return if abs(abs(a) - pi / 2) > D.ARC then 0 elseif a > 0 then 1 else 2
end

local function sign(a) return if a > 0 then 1 elseif a < 0 then -1 else 1 end

function Fight:think(s, dt)
	local T, best = nil, nil
	for _, o in self.ships do
		if o.mine ~= s.mine and o.dead == 0 then
			local v = hypot(o.x - s.x, o.z - s.z) + (if o == s.tgt then -12 else 0)
			if not T or v < best then T, best = o, v end
		end
	end
	if not T then s.steer = 0; s.go = .6; return end
	s.tgt = T
	local d, br = hypot(T.x - s.x, T.z - s.z), atan2(T.x - s.x, T.z - s.z)
	local want
	s.go = 1
	local L, Q = wrap(br + pi / 2 - s.h), wrap(br - pi / 2 - s.h)
	if self.t - self.shotT > 7 then want = br -- 太久沒人開砲就直接靠過去
	else
		local near = if s.mine then (if s.chase then 48 else s.far * .8) elseif s.flag then 55 else 24
		local k = clamp((d - near) / 30, -1, 1)
		local again = not s.pick
		if not again then s.pickT -= dt; again = s.pickT < 0 end
		if again then s.pick = if abs(L) < abs(Q) then 1 else -1; s.pickT = 6 + self.rnd() * 4 end
		want = br + s.pick * (pi / 2 - k * 1.25)
	end
	-- 裝好砲而且打得到，就轉側舷開砲；打完才繼續搶位
	local lim = .5 / s.turn
	if min(s.load[1], s.load[2]) < lim and d < s.far * .92 then
		local e, l = s.load[1] < lim, s.load[2] < lim
		want = s.h + (if e and l then (if abs(L) < abs(Q) then L else Q) elseif e then Q else L)
	end
	for _, o in self.ships do
		if o == s or o.dead > 0 then continue end
		local od, a, R = hypot(o.x - s.x, o.z - s.z), wrap(atan2(o.x - s.x, o.z - s.z) - s.h), (o.len + s.len) * .42
		if o.mine == s.mine and od < R + 6 then
			if s.id > o.id then s.go = min(s.go, .35) end
			continue
		end
		if od < 12 + s.v + R and abs(a) < atan2(R + 3, max(od, 1)) then want = s.h - sign(a) * 1.3 end
	end
	s.steer = clamp(wrap(want - s.h) * 2, -1, 1)
	for _, o in self.ships do
		if o.mine == s.mine or o.dead > 0 then continue end
		local od = hypot(o.x - s.x, o.z - s.z)
		if od > s.far then continue end
		local t = od / D.SHOT
		local x, z = o.x + sin(o.h) * o.v * t, o.z + cos(o.h) * o.v * t
		local sd = self:side(s, x, z)
		if sd > 0 and s.load[sd] <= 0 then self:fire(s, sd, x, z); break end
		if sd == 0 and s.chase and s.tail <= 0 then self:chaser(s, x, z); break end
	end
end

local function ball(s, px, py, pz, tx, tz, wait)
	local T = max(.3, hypot(tx - px, tz - pz) / D.SHOT)
	return { x = px, y = py, z = pz, vx = (tx - px) / T, vz = (tz - pz) / T, vy = (.5 * D.GRAV * T * T - py) / T, s = s, wait = wait }
end

-- 船首、船尾追擊砲：大船被咬住船尾時也打得到
function Fight:chaser(s, x, z)
	self.shotT = self.t
	s.tail = s.reload * .6
	local R = 2 + hypot(x - s.x, z - s.z) * .1
	local q = if cos(atan2(x - s.x, z - s.z) - s.h) > 0 then 1 else -1
	local fx, fz = sin(s.h), cos(s.h)
	for i = 0, s.chase - 1 do
		local u = (i % 3 - 1) * s.beam * .22
		local px, pz = s.x + fx * q * s.len * .48 + fz * u, s.z + fz * q * s.len * .48 - fx * u
		local a = self.rnd() * 6.283
		local r = sqrt(self.rnd()) * R
		table.insert(self.balls, ball(s, px, s.high * (if i > 2 then .6 else .42), pz, x + sin(a) * r, z + cos(a) * r, i * .07))
	end
	if s.mine then self.stat.shots += s.chase end
	table.insert(self.events, { k = "fire", s = s })
end

function Fight:fire(s, sd, x, z)
	self.shotT = self.t
	s.load[sd] = s.reload * (.9 + self.rnd() * .25)
	local R = 2 + hypot(x - s.x, z - s.z) * .1
	local fx, fz, q, n = sin(s.h), cos(s.h), if sd == 2 then -1 else 1, s.guns
	for i = 0, n - 1 do
		local N = if n > 12 then n / 2 else n
		local row = if n > 12 then i % N else i
		local u = (row - (N - 1) / 2) * s.len * (if N > 6 then .052 else .15)
		local px, pz = s.x + fx * u + fz * q * s.beam * .55, s.z + fz * u - fx * q * s.beam * .55
		local a = self.rnd() * 6.283
		local r = sqrt(self.rnd()) * R
		table.insert(self.balls, ball(s, px, s.high * (if n > 12 and i >= N then .55 else .4), pz, x + sin(a) * r + fx * u * .4, z + cos(a) * r + fz * u * .4, i * .07))
	end
	if s.mine then self.stat.shots += n end
	table.insert(self.events, { k = "fire", s = s, side = sd })
end

local function inside(o, x, z)
	local dx, dz = x - o.x, z - o.z
	local u = (dx * sin(o.h) + dz * cos(o.h)) / (o.len / 2)
	if abs(u) >= 1 then return false end
	return abs(dx * cos(o.h) - dz * sin(o.h)) < o.beam / 2 * (if u > .4 then 1.35 - u * .85 else 1)
end

function Fight:step(dt)
	self.t += dt
	local ships = self.ships
	for _, s in ships do
		if s.dead > 0 then s.dead += dt; s.v *= 1 - dt * .8
		else
			self:think(s, dt)
			s.v += (s.speed * s.go - s.v) * dt * .6
			s.w += (s.steer * s.turn - s.w) * dt * 2.6
			s.h = wrap(s.h + s.w * dt)
			s.load[1] -= dt; s.load[2] -= dt; s.tail -= dt
		end
		s.x += sin(s.h) * s.v * dt
		s.z += cos(s.h) * s.v * dt
	end
	for i, a in ships do
		for j = i + 1, #ships do
			local b = ships[j]
			if a.dead == 0 and b.dead == 0 then
				local dx, dz = b.x - a.x, b.z - a.z
				local d, R = hypot(dx, dz), (a.len + b.len) * .3
				if d == 0 then d = 1 end
				if d < R then
					local p = (R - d) / 2 / d
					a.x -= dx * p; a.z -= dz * p; b.x += dx * p; b.z += dz * p
				end
			end
		end
	end
	local left = {}
	for _, b in self.balls do
		b.wait -= dt
		if b.wait > 0 then table.insert(left, b); continue end
		if not b.big then b.big = true; table.insert(self.events, { k = "shot", b = b }) end
		local h = dt / 3
		for _ = 1, 3 do
			b.x += b.vx * h; b.z += b.vz * h
			b.vy -= D.GRAV * h; b.y += b.vy * h
			for _, o in ships do
				if o.mine ~= b.s.mine and o.dead == 0 and b.y < o.high and inside(o, b.x, b.z) then
					local sp = hypot(b.vx, b.vz)
					local dot = (b.vx * sin(o.h) + b.vz * cos(o.h)) / sp
					local rake = abs(dot) > D.RAKE -- 打中船頭或船尾，傷害加倍
					local n = b.s.dmg * (if rake then 2 else 1)
					o.hp -= n
					b.gone = true
					if b.s.mine then self.stat.hits += 1; if rake then self.stat.rakes += 1 end else self.stat.got += n end
					table.insert(self.events, { k = "hit", o = o, n = n, rake = rake, x = b.x, y = max(1, b.y), z = b.z })
					if o.hp <= 0 then o.hp = 0; o.dead = .001; table.insert(self.events, { k = "sink", o = o }) end
					break
				end
			end
			if b.gone then break end
			if b.y < 0 then b.gone = true; table.insert(self.events, { k = "splash", x = b.x, z = b.z }); break end
		end
		if not b.gone then table.insert(left, b) end
	end
	self.balls = left
	if self.state == "fight" then
		local my, fo, mh, mm, fh, fm = 0, 0, 0, 0, 0, 0
		for _, s in ships do
			if s.mine then mh += s.hp; mm += s.max; if s.dead == 0 then my += 1 end
			else fh += s.hp; fm += s.max; if s.dead == 0 then fo += 1 end end
		end
		if fo == 0 then self.state = "won" elseif my == 0 then self.state = "lost"
		elseif self.t > D.LIMIT then self.state = if mh / mm >= fh / fm then "won" else "lost" end
	end
end

function Fight:run()
	while self.state == "fight" do self:step(1 / 30); table.clear(self.events) end
	return self
end

function Fight.odds(ships, foes, n)
	n = n or 16
	local w = 0
	for i = 0, n - 1 do
		if Fight.new(ships, foes, 1000 + i * 77):run().state == "won" then w += 1 end
	end
	return w / n
end

return Fight

end
MODS.NavData=function(script,require)
-- 自動產生（navgrid.py）：海面格子，每個 16 進位字代表 4 格，1 是海
return { x0 = -670, z0 = -690, c = 5, w = 258, h = 218, rows = {
"ffffffffffffffffffffffffffffff00000000000000ffff80000000000000000",
"fffffffffffffffff7ffffffffffff80000000000001ffff80000000000000000",
"fffffffffffffffff3ffffffffffff80000000000001ffff80000000000000000",
"ffffffffffffffffffffffffffffff80000000000001ffff80000000000000000",
"ffffffffffffffffffffffffffffff80000000000001ffff80000000000000000",
"ffffffffffffffffffffffffffffff00000000000001ffff80000000000000000",
"ffffffffffffffffffffffffffffff00000000000001ffff80000000000000000",
"ffffffffffffffffffffffffffffff80000000000001ffff00000000000000000",
"ffffffffffffffffffffffffffffff80000000000001ffff80000000000000000",
"fffffffffffffffffffffffdffffff80000000000001ffff80000000000000000",
"fffffffffffffffffffffff9ffffff80000000000000ffff00000000000000000",
"fffffffffffffffffffffff7ffffff800000000000003fff60000027000000000",
"fffffffffffffffffffffff3ffffff000000000000001fdfe00001ff800000000",
"ffffffffffffffffffffffe3ffffff000000000000000f8ff4000fffc00000000",
"fffffffffffffffffffffff3ffffffc0000000000000079fd8007fffe00000000",
"fffffffffffffffffffffffbffffff8000000000000003fff901fffffc0000000",
"fffffffffffffffffffffffbffffff8000000000000003ffff3fffffc20000000",
"ffffffffffffffffffffffffffffff9000000000000001ffff7fffff000000000",
"ffffffffffffffffffffffffffffff8000000000000003fffffffffc000000000",
"ffffffffffffffffffffffffffffffc000000000000007ffffffe1fc000000000",
"ffffffffffffffffffffffffffffff800000000000000ffffffc001c000000000",
"ffffffffffffffffffffffffffffff8000004000000007fffff80000000000000",
"fffffffffffffffffffffcffffffff980000400000000fffffe00000000000000",
"fffffffffffffffffffff7fffffffff80000e00000000fffffc00000000000000",
"fffffffffffffffffffff3ffffffffe80000f00000003ffffdc00000000000000",
"fffffffffffffffffffff5ffffffffe00007f00000007ffff0c00000000000000",
"fffffffffffffffffffff7ffffffffe0000ff0000001fffff8c00000000000000",
"fffffffffffffffffffff7ffffffffe0001ff0000003ffffff400000000000000",
"fffffffffffffffffff003fffffffff0003ff0000007fffff0000000000000000",
"fffffffffffffffffcf007fffffffff8007ff0000007ffffe0600000000000000",
"fffffffffffffffff8f007fffffffffc007ff8000007ffffe0f00000000000000",
"ffffffffffffffffe1e00fffffffffff01fff8000007fffff7fc0000000000000",
"ffffffffffffffffe1e01fffffffffff83fff8000007fffff7fc0000000000000",
"fffffffffffffffff3e03ffffffffffffffffc00000ffcffeffc0000000000000",
"fffffffffffffffff7c03ffffffffffffffffc00000ff1fffffc0000000000000",
"ffffffffffffffffff80603ffffffffffffffc00000fe3fffbfc0000000000000",
"ffffffffffffffffccc0001ffffffffffffc7e00000fe3ffc1fc0000000000000",
"fffffffffffffffff880001ffffffffffffc7e00000fc3ffc0fc0000000000000",
"ffffffffffffffffdcc0001ffffffffffff86f00000fc3ff807c0000000000000",
"ffffffffffffffffde00003ffffffffffff07f00000bc7ff807c0000000000000",
"ffffffffffffffffff40003fffffffffff007f00000befff80380000000000000",
"ffffffffffffffffff80007fffffffffff20ff800007efff00000000000000000",
"ffffffffffffffffff80007ffffffffffe20ffc00007fffe00000000000000000",
"ffffffffffffffffff0000fffffffffffe00ffc00007fffe00000000000000000",
"fffffffffffffffffe0000fffffffffffe807fe0002ffffe00000000000000000",
"fffffffffffffffffe2001fffffffffffc001fe0002ffffe00000000000000000",
"fffffffffffffffffe4001fffffffffffc001fe0002ffffe00000000000000000",
"ffffffffffffffffffc001fffffffffffc003fc0007ffffe00000000000000000",
"ffffffffffffffffff8007fffffffffffc00ff000ffffffe00000000000000000",
"ffffffffffffffffff44007ffffffffffe00ba203ffffffe00000000000000000",
"fffffffffffffffffc58003ffffffffffe01b8203ffffffe00000000000000000",
"fffffffffffffffffec8001ffffffffffc01e0303ffffffe00000000000000000",
"ffffffffffffffffffc4000ffffffffffe0220703fffffff00000000000000000",
"ffffffffffffffffff8c000fffffffffff0430603ffffffe00000000000000000",
"ffffffffffffffffcff8000fffffffffff80103bffffffff00000000000000000",
"fffffffffffffffe00f80007ffffffffff84107fe7fffffd00000000000000000",
"fffffffffffffffc00700007ffffffffff871cfff3fffffb00000000000000000",
"fffffffffffffffc00700007fffffffffe81c43fffffffe000000000000000000",
"fffffffffffffff800302007ffffffffff83a0ffffff0fc000000000000000000",
"fffffffffffffff0003fe003ffffffffff81f1fbfffc07c000000000000000000",
"fffffffffffffffc001fe000ffffffffffc1eff9ffe0078000000000000000000",
"fffffffffffffff8003fe0007fffffffff806f81ffc0030000000000000000000",
"fffffffffffffe00003cf0007fffffffff800f83ff00000000000000000000000",
"fffffffffffffe00007df0003fffffffffc01c00fc00000000000000000000000",
"fffffffffffffc0000fffc003fffffffffc008006000000000000000000000000",
"fffffffffffffe0001fff8001fffffffff8000000000000000000000000000000",
"fffffffffffffe0000fff8001fffffffff0000002000000000000000000000000",
"fffffffffffffe0000fff8001fffffffc10000000000000000000000000000000",
"fffffffffffffc0000fff8000fffffff400000000000000000000000000000000",
"fffffffffffffe0000fc40000ffffff0000000000000000000000000000000000",
"ffffffffffffffe000fe000007ffffc0000000000000000000000000000000000",
"ffffffffffffff80007e00000ffffec0000000000000000000000000000000000",
"ffffffffffffff8000fc0000087fff00000000000000000000000000000000000",
"ffffffffffffff8000ff8000003ffe00000000000000000000000000000000000",
"ffffffffffffff0000ff8000001ffe00000000000000000000000000000000000",
"ffffffffffffff0000ff8000001ffe00000000000000000000000000000000000",
"fffffffffffffe0001ff0000001ffc00000000000000000000000000000000000",
"fffffffffffff80001fe0000003ffc00000000000000000000000000000000000",
"fffffffffffff8003ffc0000003ff800000000000000000000000000000000000",
"fffffffffffff8007ff00000007ff000000000000000000000000000000000000",
"fffffffffffff800fff0000000fff000000000000000000000000000000000000",
"fffffffffffffc03fff3000001ffe000000000000000000000000000000000000",
"ffffffffffffff0fffffc00001ffc000000000000000000000000000000000000",
"ffffffffffffffffffffe400007f8000000000000000000000000000000000000",
"ffffffffffffffffffff9800007e0000000000000000000000000000000000000",
"ffffffffffffffffffff000000780000000000000000000000000000000000000",
"fffffffffffffffffffe000001e00000000000000000000000000000000000000",
"fffffffffffffffffffc000007c00000000000000000000000000000000000000",
"fffffffffffffffffffc0033ff800000000000000000000000000000000000000",
"fffffffffffffffffff80fffff800000000000000000000000000000000000000",
"fffffffffffffffffff01fffff800000000000000000000000000000000000000",
"ffffffffffffffffffe3dfffff800000000000000000000000000000000000000",
"ffffffffffffffffffc7ffffff800000000000000000000000000000000000000",
"fffffffffffffffffffffffffe000000000000000000000000000000000000000",
"fffffffffffffffffffffffff8000000000000000000000000000000000000000",
"ffffffffffffffffffffffc7e0000000000000000000000000000000000000000",
"ffffffffffffffffffffffe3e0000000000000000000000000000000000000000",
"ffffffffffffffffffffffe060000000000000000000000000000000000000000",
"ffffffffffffffffffffffa000000000000000000000000000000000000000000",
"fffffffffffffffffffffff000000000000000000000000000000000000000000",
"fffffffffffffffffffffff000000000000000000000000000000000000000000",
"ffffffffffffffffffffe3f000000000000000000000000000000000000000000",
"fffffffffffffffffffc000000000000000000000000000000000000000000000",
"fffffffffffffffffffc000000000000000000000000000000000000000000000",
"fffffffffffffffffffc000000000000000000000000000000000000000000000",
"fffffffffffffffffffe000000000000000000000000000000000000000000000",
"fffffffffffffffffffc000000000000000000000000000000000000000000000",
"fffffffffffffffffffe000000000000000000000000000000000000000000000",
"ffffffffffffffffffffe00000000000000000000000000000000000000000000",
"fffffffffffffffffffffc0000000000000000000000000000000000000000000",
"ffffffffffffffffffffff0000000000000000000000000000000000000000000",
"ffffffffffffffffffffff0000000000000000000000000000000000000000000",
"ffffffffffffffffffffff8000000000000000000000000000000000000000000",
"ffffffffffffffffffffff8000000000000000000000000000000000000000000",
"ffffffffffffffffffffffc000000000000000000000000000000000000000000",
"ffffffffffffffffffffffc000000000000000000000000000000000000100000",
"ffffffffffffffffffffffe000000000000000000000000000000000003c0000c",
"fffffffffffffffffffffff800000000000000000000000000000000003e0001c",
"fffffffffffffffffffffffc00000000000000000000000000000000003f0003c",
"fffffffffffffffffffffff800000000000000000000000000000000007ffe0fc",
"fffffffffffffffffffffff80000000000000000000000000000000000fffc07c",
"fffffffffffffffffffffff80000000000000006000000000000000007fff007c",
"fffffffffffffffffffffffc000000000000001c000000000000000003ffc003c",
"fffffffffffffffffffffffc000000000000007c000000000000000003ffc0000",
"fffffffffffffffffffffff8000000000000007c200000000000000003fff0000",
"fffffffffffffffffffffff8000000000000003e000000000000000007fffc010",
"fffffffffffffffffffffff8000000000000003e500000000000000007fffc03c",
"fffffffffffffffffffffff8000000000000007fd0000000000000003ffffc1fc",
"fffffffffffffffffffffff8000000000000007ff0000000000000003ffffc3fc",
"fffffffffffffffffffffff8000000000000007ff8000000000000007ffffe7fc",
"fffffffffffffffffffffff80000000000f0003ff8000000000000007fffffffc",
"fffffffffffffffffffffff80000000001fc003ffc000000000000007fffffffc",
"fffffffffffffffffffffff00000000001fe000ffe000000000000007fffffffc",
"ffffffffffffffff3ffffff0000000000fff0007ff000000000000007fffffffc",
"fffffffffffffffc000ffff0000000003fff0001ff800000000000007fffffffc",
"fffffffffffffffc000000c000001c007fff0001ffe0000000000000ffffffffc",
"ffffffffffffffe00000000000003fc0ffff8000ffe4000000000003ffffffffc",
"ffffffffffffffc00000000000007ff3ffff8000fff6000000000003ffffffffc",
"ffffffffffffffc00000000000007ffffff78000fff2000000000003ffffffffc",
"ffffffffffffffe00000000000007fffffe760007fff800000000003ffffffffc",
"ffffffffffffffe00000000000007fffff87e0007fffe00000000007ffffffffc",
"fffffffffffffff00000000000007fffff07f0003ffff00000000007ffffffffc",
"fffffffffffffff00000000000007fffff07fc001ffffc0000000007ffffffffc",
"fffffffffffffff00000000000007fffff87fe000ffffe0000000003ffffffffc",
"fffffffffffffff00000000000007fffff8fff00003ffe0000000003ffffe003c",
"fffffffffffffff0000000000000ffffff8fff80003fff8000000001ffff8001c",
"fffffffffffffff0000000000003ffffff8fffc0007fff0000000001fffe00000",
"fffffffffffffff0000000000007ffffffefffe0003fff00000000007ffc00000",
"fffffffffffffff000000000000fffffffeffff4000fff0000000000077800000",
"fffffffffffffff00000000000ffffffffc7ffff0001ff0000000000000000000",
"fffffffffffffff00000000001fffffffe07ffff0000ff000000400fe00000000",
"fffffffffffffff00000000001fffffffe03ffffc0003f000006f81fe00000000",
"fffffffffffffff00000000003fffffffe03fffff0001f00000fff7bc00000000",
"fffffffffffffff00000000007ffffffff03fffff0060f000107ffc8000000000",
"fffffffffffffff0000000000fffffffff03fffff8078f0003abfe00000000000",
"ffffffffffffffe0000000001ffff3ffff03fffffc0fcfc00187bc00000000000",
"ffffffffffffffe0000000001ffe7bffff03ffffff0fefc001ffbc00000000000",
"ffffffffffffffe0000000003ff83fffff03ffffff0fff8000fffc00000000000",
"ffffffffffffffc0000000003ff83fffff03ffffff83ffc0007ffc80000000000",
"ffffffffffffff80000000003ffe7fffff07ffffff83fff0007ff900000000000",
"ffffffffffffff80000000003fffffffff17ffffff83fff8007ff880000000000",
"ffffffffffffff80000000001f3fffffff1fffffffc3fffc003ffc80000000000",
"ffffffffffffff80000000001fffffffffffffffffcffff8009fff80000000000",
"ffffffffffffffc0000000003fffffffffffffffff0ffffa0007fe00000000000",
"ffffffffffffffd0000000003fffffffffffffffff0ffffe0003fa80000000000",
"fffffffffffffff0000000007ffffffffffffffffc1ffff3ce03f800000000000",
"fffffffffffffff000000000ffffffffffffffc1c03ffffb0101ff80000000000",
"fffffffffffffff000000000ffffffffffffff80017fffff00677fc0000000000",
"fffffffffffffff000000000ffffffffffffffc003fffffd00777f00000000000",
"fffffffffffffff000000001ffffffffffffffe003ffffff803fbbc0000000000",
"fffffffffffffff00000000ffffffffffffbfff803ffffffc13fffe0000000000",
"ffffffffffffffe00000001fffffffffffe0fffe03ffffffc0ffffe0000000000",
"fffffffffffffffe7c00001ffffffffc4780cfffc3ffffffc0ff9fe0000000000",
"fffffffffffffffffc00003fffff007000000fffc3ffffffc87fffd0000000004",
"fffffffffffffffffe01fffffff8000000001ffffffffffffa7ffffdc03c0038c",
"fffffffffffffffffe03fffffe00000000003fffffffffffff7fffffe07f007f8",
"ffffffffffffffffff0ffffff800000000007ffffffffffffefffff9e07f80ff0",
"ffffffffffffffffff9fffffe000000000007ffffffffffffffffff9ffffc7ff8",
"ffffffffffffffffffffffffe000000000003fffdfffffffffffffffffffffff0",
"ffffffffffffffffff0ffffe0000000000001fffffffffffffffffffffffffff0",
"ffffffffffffffffff0ffff80000000000000fffffffffffffe7ffffffffffbf0",
"ffffffffffffffffff07fbf00000000000000fffffffffffffc00ffffffff07f8",
"fffffffffffffffffe0000e00000000000000ffffffffffffff801ffffffc0ff8",
"fffffffffffffffffe0000000000000000001ffffffffffffffe03ffffff807f0",
"fffffffffffffffffe0000000000000000001fffffffffffffffffffffff83ff8",
"fffffffffffffffffc0000000000000000003fffffffffffffffffffffffefff8",
"fffffffffffffffffc0000000000000000007fffffffffffffffffffffffffff0",
"fffffffffffffffff8000000000000000001fffffffffffffffffffffffffffe0",
"fffffffffffffffff0000000000000000001fffffffffffffffffffffffffffe0",
"ffffffffffffffffe0000000000000000000dffffffffffffffffffffffffffe0",
"ffffffffffffffff800000000000000000001ffffffffffffffffffffffffffc0",
"fffffffffffffffe000000000000000000000ffffffffffffffffffffffffffc0",
"fffffffffffffff80000000000000000000007fffffffffffffffffffffffff80",
"fffffffffffffff00000000000000000000001fffffffffffffffffffffffff80",
"fffffffffffffff0000000000000000000000073ffffffff87fffffffffffff80",
"fffffe7fffffffe00000000000000000000000003ffffffc00fffffffffffff00",
"ffffffffffffffc00000000000000000000000000ffffff8007ffffffffffff00",
"ffffffffffffffc000000000000000000000000003fffff0007ffffffffffff00",
"ffffffffffffff8000000000000000000000000001ffffe0000ffffffffffff00",
"ffffffffffffff8000000000000000000000000001ffffc000007fffffffffe00",
"ffffffffffffff0000000000000000000000000001ffffc000003fffffffffe00",
"ffffffffffffff0000000000000000000000000000ffffc0000001ffffe7ffc00",
"fffffffffffffe00000000000000000000000000007fffe00000001fff01ff800",
"fffffffffffffe000000000000000000000000000003ffe000000003fc0034000",
"fffffffffffffe0000000000000000000000000000007fe000000000300000000",
"fffffffffffffe0000000000000000000000000000001fe000000000000000000",
"ffffffffffffff0000000000000000000000000000000fc000000000000000000",
"ffffffffffffff000000000000000000000000000000030000000000000000000",
"ffffffffffffff000000000000000000000000000000000000000000000000000",
"ffffffffffffff000000000000000000000000000000000000000000000000000",
"fffffffffffffe000000000000000000000000000000000000000000000000000",
"fffffffffffffc000000000000000000000000000000000000000000000000000",
"fffffffffffffc000000000000000000000000000000000000000000000020000",
"fffffffffefff8000000000000000000000000000000000000000000000010000",
"fffffffffcfff0000000000000000000000000000000000000000000000010000",
"fffff7ffffffc0000000000000000000000000000000000000000000000018100",
"fffff7effbff80000000000000000000000000000000000000000000000008100",
"ffffff9ff3ff00000000000000000000000000000000000000000000000008000",
} }

end
MODS.Nav=function(script,require)

-- 海上找路：主力船隊可以開到海面任何地方，自動繞開陸地和還沒找到的海域
local Map = require(script and script.Parent.MapData or "./MapData")
local G = require(script and script.Parent.NavData or "./NavData")
local PORTS = require(script and script.Parent.Data or "./Data").PORTS
local max, min, floor, abs, sqrt = math.max, math.min, math.floor, math.abs, math.sqrt
local C, W, H = G.c, G.w, G.h
local Nav = {}
local sea = table.create(W * H, false) -- 是不是海
for j, r in G.rows do
	for i = 0, W - 1 do
		local v = tonumber(r:sub(i // 4 + 1, i // 4 + 1), 16)
		sea[(j - 1) * W + i + 1] = v // 2 ^ (3 - i % 4) % 2 == 1
	end
end
-- 航線上的點：u 是 0–1
function Nav.at(r, u)
	local c, v = Map.curves[r], math.clamp(u, 0, 1) * 48
	local i = min(47, floor(v))
	local f, o = v - i, 2 + i * 2
	return c[o] + (c[o + 2] - c[o]) * f, c[o + 1] + (c[o + 3] - c[o + 1]) * f
end
function Nav.lane(r, back) local l = {}; for i = 0, 48 do local x, z = Nav.at(r, (if back then 48 - i else i) / 48); table.insert(l, x); table.insert(l, z) end; return l end
local function cell(x, z) return math.clamp(floor((x - G.x0) / C), 0, W - 1), math.clamp(floor((z - G.z0) / C), 0, H - 1) end
local function mid(k) local i, j = (k - 1) % W, (k - 1) // W; return G.x0 + (i + .5) * C, G.z0 + (j + .5) * C end
local function key(x, z) local i, j = cell(x, z); return j * W + i + 1 end

function Nav.wet(x, z) return sea[key(x, z)] end
-- 這個點原本在哪一片霧裡；"none" 是地圖外面
function Nav.fog(known, x, z)
	local m = nil
	for _, c in Map.clouds do
		if known[c[1]] then continue end
		local r = c[4] * .42
		if (c[2] - x) ^ 2 + (c[3] - z) ^ 2 < r * r then if c[1] ~= "none" then return c[1] end; m = "none" end
	end
	return m
end
-- 開得過去的格子：整張海圖的海
local open = table.clone(sea)
for r in Map.curves do for i = 0, 240 do open[key(Nav.at(r, i / 240))] = true end end -- 航線一定通
local function grid() return open end
function Nav.free(x, z) return x > G.x0 and z > G.z0 and x < G.x0 + W * C and z < G.z0 + H * C and open[key(x, z)] end
-- 海圖的迷霧分成一格一格，記哪些格子去過
local FC, FW, FH = 15, 86, 73
Nav.FC, Nav.FW, Nav.FH, Nav.X0, Nav.Z0 = FC, FW, FH, G.x0, G.z0
function Nav.fcell(x, z) local i, j = floor((x - G.x0) / FC), floor((z - G.z0) / FC); return if i < 0 or j < 0 or i >= FW or j >= FH then nil else j * FW + i + 1 end
function Nav.clearFog(m, x, z, R) -- 把 (x,z) 周圍 R 以內的霧散開；有變化才回傳 true
	local new = false
	for j = max(0, floor((z - R - G.z0) / FC)), min(FH - 1, floor((z + R - G.z0) / FC)) do for i = max(0, floor((x - R - G.x0) / FC)), min(FW - 1, floor((x + R - G.x0) / FC)) do
		local k = j * FW + i + 1
		if not m[k] and (G.x0 + (i + .5) * FC - x) ^ 2 + (G.z0 + (j + .5) * FC - z) ^ 2 < R * R then m[k] = true; new = true end
	end end
	return new
end
function Nav.newFog(known)
	local m = table.create(FW * FH, false)
	for k = 1, FW * FH do
		local i, j = (k - 1) % FW, (k - 1) // FW
		local x, z, by = G.x0 + (i + .5) * FC, G.z0 + (j + .5) * FC, false
		for p in known do local q = PORTS[p]; if q and (q.sx - x) ^ 2 + (q.sz - z) ^ 2 < 180 ^ 2 then by = true end end
		m[k] = by and Nav.fog(known, x, z) == nil
	end
	return m
end
local HEX = "0123456789abcdef"
function Nav.packFog(m)
	local o = {}
	for k = 1, FW * FH, 4 do local v = 0; for b = 0, 3 do v = v * 2 + (if m[k + b] then 1 else 0) end; table.insert(o, HEX:sub(v + 1, v + 1)) end
	return table.concat(o)
end
function Nav.unpackFog(s)
	local m = table.create(FW * FH, false)
	for n = 1, #s do local v = tonumber(s:sub(n, n), 16) or 0; for b = 0, 3 do local k = (n - 1) * 4 + b + 1; if k <= FW * FH then m[k] = v // 2 ^ (3 - b) % 2 == 1 end end end
	return m
end
local function near(g, x, z, R) -- 最近的可走格子
	local i, j = cell(x, z)
	local k0 = j * W + i + 1
	if g[k0] then return k0, true end
	local m, v = nil, math.huge
	for b = max(0, j - R), min(H - 1, j + R) do for a = max(0, i - R), min(W - 1, i + R) do
		local k = b * W + a + 1
		if g[k] then local d = (a - i) ^ 2 + (b - j) ^ 2; if d < v then m, v = k, d end end
	end end
	return m, false
end
local function clear(g, ax, az, bx, bz)
	local n = math.ceil(sqrt((bx - ax) ^ 2 + (bz - az) ^ 2) / (C * .3))
	for i = 0, n do local t = if n == 0 then 0 else i / n; if not g[key(ax + (bx - ax) * t, az + (bz - az) * t)] then return false end end
	return true
end
-- 從 (ax,az) 到 (bx,bz) 的路：{ x, z, x, z … }；去不了是 nil
function Nav.path(w, ax, az, bx, bz, snap)
	local g = grid(w)
	local s = near(g, ax, az, 12)
	local t, on = near(g, bx, bz, snap or 3)
	if not s or not t then return nil end
	if not on then bx, bz = mid(t) end
	if clear(g, ax, az, bx, bz) then return { ax, az, bx, bz } end
	-- A*
	local ti, tj = (t - 1) % W, (t - 1) // W
	local cost, from, done, heap, val = { [s] = 0 }, {}, {}, { s }, { 0 }
	local n = 1
	local function push(k, v)
		n += 1
		local i = n
		while i > 1 do local p = i // 2; if val[p] <= v then break end; heap[i], val[i] = heap[p], val[p]; i = p end
		heap[i], val[i] = k, v
	end
	local function pop()
		local top, k, v = heap[1], heap[n], val[n]
		n -= 1
		local i = 1
		while true do
			local c = i * 2
			if c > n then break end
			if c < n and val[c + 1] < val[c] then c += 1 end
			if val[c] >= v then break end
			heap[i], val[i] = heap[c], val[c]
			i = c
		end
		heap[i], val[i] = k, v
		return top
	end
	while n > 0 do
		local k = pop()
		if k == t then break end
		if done[k] then continue end
		done[k] = true
		local i, j = (k - 1) % W, (k - 1) // W
		for b = -1, 1 do for a = -1, 1 do
			local x, y = i + a, j + b
			if (a == 0 and b == 0) or x < 0 or y < 0 or x >= W or y >= H then continue end
			local q = y * W + x + 1
			if not g[q] or done[q] then continue end
			local c = cost[k] + (if a ~= 0 and b ~= 0 then 1.414 else 1)
			if not cost[q] or c < cost[q] - 1e-6 then
				cost[q], from[q] = c, k
				local dx, dy = abs(x - ti), abs(y - tj)
				push(q, c + max(dx, dy) + .414 * min(dx, dy))
			end
		end end
	end
	if not from[t] then return nil end
	local l, k = { t }, t
	while k ~= s do k = from[k]; table.insert(l, 1, k) end
	-- 拉直：看得到的最遠點就直接開過去
	local out, x, z, i = { ax, az }, ax, az, 1
	while true do
		if clear(g, x, z, bx, bz) then break end
		local m = i + 1
		if m > #l then break end
		for q = m + 1, #l do local a, b = mid(l[q]); if clear(g, x, z, a, b) then m = q elseif q > m + 6 then break end end
		x, z = mid(l[m]); i = m
		table.insert(out, x); table.insert(out, z)
	end
	table.insert(out, bx); table.insert(out, bz)
	return out
end
function Nav.len(p) local d = 0; for i = 3, #p - 1, 2 do d += sqrt((p[i] - p[i - 2]) ^ 2 + (p[i + 1] - p[i - 1]) ^ 2) end; return d end
-- 沿路走 s 之後在哪裡、朝哪邊
function Nav.along(p, s)
	for i = 3, #p - 1, 2 do
		local dx, dz = p[i] - p[i - 2], p[i + 1] - p[i - 1]
		local d = sqrt(dx * dx + dz * dz)
		if d > 0 and (s <= d or i >= #p - 1) then local t = math.clamp(s / d, 0, 1); return p[i - 2] + dx * t, p[i - 1] + dz * t, math.atan2(dx, dz) end
		s -= d
	end
	return p[#p - 1], p[#p], 0
end
-- 從走了 s 的地方，沿原路退回走了 to 的地方
function Nav.back(p, s, to)
	local x, z = Nav.along(p, s)
	local out, d = { x, z }, Nav.len(p)
	for i = #p - 1, 3, -2 do
		if d < s and d > to then table.insert(out, p[i]); table.insert(out, p[i + 1]) end
		d -= sqrt((p[i] - p[i - 2]) ^ 2 + (p[i + 1] - p[i - 1]) ^ 2)
	end
	x, z = Nav.along(p, to)
	table.insert(out, x); table.insert(out, z)
	return out
end
function Nav.join(a, b) local l = table.clone(a); for i = 1, #b do table.insert(l, b[i]) end; return l end
return Nav

end
MODS.Npc=function(script,require)

-- 海上來往的別人的船隊：位置只由時間算出來，不用存檔，也不影響規則。
local D = require(script and script.Parent.Data or "./Data")
local Nav = require(script and script.Parent.Nav or "./Nav")
local PORTS, ROUTES, GOODS = D.PORTS, D.ROUTES, D.GOODS
local sin, cos, floor = math.sin, math.cos, math.floor
local Npc = {}
local REST = .06 -- 每趟有多少時間停在港裡（看不到）
local function hash(a, b, c) local v = sin(a * 127.1 + b * 311.7 + (c or 0) * 74.7) * 43758.5453; return v - floor(v) end

-- 走航線 r 的第 n 支船隊；停在港裡時是 nil
function Npc.one(w, r, n)
	local R = ROUTES[r]
	local kind = if n == 1 then "trade" else "cargo"
	local time = R.dist / 11 * D.NPC[kind].slow + 14
	local t = w.t / time + hash(r, n)
	local cyc = floor(t)
	local u = (t - cyc - REST) / (1 - REST * 2)
	if u <= 0 or u >= 1 then return nil end
	local back = (cyc + n) % 2 == 0
	local v = if back then 1 - u else u
	local x, z = Nav.at(r, v)
	local a, b = Nav.at(r, v + (if back then -.012 else .012))
	local h = math.atan2(a - x, b - z)
	local side = 5 + n * 2 -- 靠右走，來回的船不會撞在一起
	local sx, sz = x - cos(h) * side, z + sin(h) * side
	if Nav.wet(sx, sz) then x, z = sx, sz end
	local from, to = if back then R.b else R.a, if back then R.a else R.b
	local made = PORTS[from].made
	local g, box = made[floor(hash(r, n, cyc) * #made) + 1], 0
	for _, k in D.NPC[kind].types do box += D.SHIPS[k].cargo end
	local id = r * 10 + n
	return { id = id, r = r, kind = kind, name = PORTS[from].name .. D.NPC[kind].name, types = D.NPC[kind].types, x = x, z = z, h = h, from = from, to = to, g = g, cyc = cyc, value = floor(box * PORTS[to].price[g]), robbed = w.robbed[id] == cyc, seed = r * 31 + n * 7 + cyc }
end
-- 現在在海上的船隊：{ id, kind, name, types, x, z, h, from, to, g }
function Npc.list(w)
	local out = {}
	for r, R in ROUTES do
		for n = 1, 2 do
			local q = Npc.one(w, r, n)
			if q then table.insert(out, q) end
		end
	end
	for i, p in D.PORT_ORDER do -- 港外的漁船，繞著小圈撒網
		local P = PORTS[p]
		for n = 1, 2 do
			local a = math.rad(P.a) + (if n == 1 then .75 else -.8)
			local d = 24 + n * 7
			local c = w.t * .16 * (if n == 1 then 1 else -1) + hash(i, n) * 6.28
			local x, z = P.sx + sin(a) * d + sin(c) * 6, P.sz + cos(a) * d + cos(c) * 6
			if Nav.wet(x, z) then table.insert(out, { id = 1000 + i * 10 + n, kind = "fish", name = PORTS[p].name .. "漁船", types = D.NPC.fish.types, x = x, z = z, h = c + (if n == 1 then 1.57 else -1.57), from = p, to = p, g = "fish", seed = i * 13 + n + floor(w.t / 60) }) end
		end
	end
	return out
end

-- 打招呼聽到的消息：現在哪裡的什麼貨特別貴、特別便宜，或哪條航線有海盜
function Npc.tip(w, q)
	local l = {}
	for _, g in w:goods() do
		for _, p in D.PORT_ORDER do
			if not w.known[p] then continue end
			local k = w.push[p][g] + w.wave[p][g]
			local v = floor(w:price(p, g) + .5)
			if w:made(p, g) then if k < -.04 then table.insert(l, { -k, ("%s的%s正便宜，一箱才 %d。"):format(PORTS[p].name, GOODS[g].name, v) }) end
			elseif k > .04 then table.insert(l, { k + .02, ("%s最近很缺%s，一箱賣到 %d！"):format(PORTS[p].name, GOODS[g].name, v) }) end
		end
	end
	table.sort(l, function(a, b) return a[1] > b[1] end)
	local bad = {}
	for r in ROUTES do if w:open(r) and #w:foes(r) > 0 then table.insert(bad, r) end end
	if #bad > 0 and hash(q.seed, 3) < .3 then
		local R = ROUTES[bad[floor(hash(q.seed, 4) * #bad) + 1]]
		return ("%s和%s中間有海盜，載著貨要繞開。"):format(PORTS[R.a].name, PORTS[R.b].name)
	end
	if #l == 0 then return "今天風平浪靜，是個航海的好日子。" end
	return l[floor(hash(q.seed, 5) * math.min(8, #l)) + 1][2]
end
return Npc

end
MODS.World=function(script,require)

-- 船隊經營的規則（不含畫面）。船隊 1 是玩家親自帶的主力；2、3 要有提督，會自己來回買賣。
local D = require(script and script.Parent.Data or "./Data")
local Fight = require(script and script.Parent.Fight or "./Fight")
local Nav = require(script and script.Parent.Nav or "./Nav")
local Npc = require(script and script.Parent.Npc or "./Npc")
local SHIPS, FOES, GOODS, PORTS, ROUTES, FOGS, ADMS = D.SHIPS, D.FOES, D.GOODS, D.PORTS, D.ROUTES, D.FOGS, D.ADMS
local max, min, floor = math.max, math.min, math.floor
local function round(v) return floor(v + .5) end
local function count(t) local n = 0; for _ in t do n += 1 end; return n end

local World = {}
World.__index = World
World.random = math.random -- 測試時可以換掉

function World.new()
	local w = setmetatable({}, World)
	w.t, w.gold, w.nid, w.earned, w.nextRush, w.wins, w.trips = 0, 60, 1, 0, 0, 0, 0
	w.ships, w.events, w.own, w.hired, w.pieces, w.share, w.level, w.push, w.pir, w.fleets = {}, {}, {}, {}, {}, {}, {}, {}, {}, {}
	w.known = { W = true, O = true }
	w.fog, w.fogN = Nav.newFog(w.known), 1 -- 去過的海面；fogN 每次變化加一
	w.robbed, w.pack = {}, {} -- 被搶的商船、海盜船隊現在的位置（不存檔）
	w.beat, w.task, w.paid = {}, {}, {}
	w.dev, w.fund, w.pend, w.wave, w.tick = {}, {}, {}, {}, D.TICK
	w.merit, w.rank, w.ownPaid, w.tipT = 0, 1, 0, 0
	for i in D.BOSSES do w.beat[i], w.task[i], w.paid[i] = false, false, false end
	w.seed = floor(World.random() * 1e9)
	w.rich = false
	for _, p in D.PORT_ORDER do
		w.share[p] = if p == "W" or p == "O" then 20 else 0
		w.level[p] = 0
		w.dev[p], w.fund[p] = D.DEV[p], 0
		w.push[p], w.pend[p], w.wave[p] = {}, {}, {}
		for _, g in D.GOOD_ORDER do w.push[p][g], w.pend[p][g], w.wave[p][g] = 0, 0, 0 end
	end
	for r, R in ROUTES do w.pir[r] = { lv = if #R.bands > 0 then 1 else 0, t = 0 } end
	for i = 1, 3 do w.fleets[i] = { i = i, port = "W", st = "idle", p = 0, t = 0, gain = 0, hist = {} } end
	local s = w:addShip("boat")
	s.old, s.f = true, 1
	return w
end

-- ---------- 存檔：只存資料，讀回來時補上新版本多出來的欄位 ----------
local KEEP = { "t", "gold", "nid", "earned", "nextRush", "wins", "trips", "ships", "own", "hired", "pieces", "share", "level", "dev", "fund", "pend", "wave", "tick", "push", "pir", "fleets", "known", "seed", "rich", "rush", "rival", "beatFlag", "beat", "task", "paid", "merit", "rank", "ownPaid", "tipT", "mark" }
function World:save()
	local o = {}
	for _, k in KEEP do o[k] = self[k] end
	o.fog = Nav.packFog(self.fog)
	return o
end
function World.load(o)
	local w = World.new()
	for _, k in KEEP do
		local v = o[k]
		if v == nil then continue end
		if k == "share" or k == "level" or k == "dev" or k == "fund" or k == "pend" or k == "wave" or k == "push" or k == "pir" then for a, b in v do w[k][a] = b end
		else w[k] = v end
	end
	-- 舊存檔沒有發展度：投資過幾次就補幾次
	if o.dev == nil then for p, n in w.level do w.dev[p] = min(100, w.dev[p] + n * 5) end end
	-- 舊存檔沒有頭目：已經有大船的人，當作打贏過前面的頭目
	if o.beat == nil then
		for _, s in w.ships do for i, b in D.BOSSES do if SHIPS[s.type].price >= SHIPS[b.plan].price then w.beat[i] = true end end end
	end
	for i, b in D.BOSSES do if w.beat[i] then w:calm(b) end end
	-- 舊存檔沒有逐格的霧：找到過的海域整片打開
	if o.fog then w.fog = Nav.unpackFog(o.fog) else w.fog = Nav.newFog(w.known); for p in w.known do if PORTS[p] then Nav.clearFog(w.fog, PORTS[p].sx, PORTS[p].sz, 90) end end end
	local q = w.fleets[1]
	if q.quest then -- 舊存檔正在探索：直接算找到，錢退回
		local k = q.quest
		q.quest, q.foes, q.meet, q.legs, w.gold = nil, nil, nil, nil, w.gold + FOGS[k].cost
		for _, p in FOGS[k].ports do w:discover(p) end
		table.clear(w.events)
	end
	-- 舊存檔的主力一趟只載一種貨
	local h = w.fleets[1].hold
	if h and h.g then w.fleets[1].hold = { l = { { g = h.g, n = h.n, cost = h.cost } }, debt = h.debt or 0 } end
	-- 舊存檔沒有爵位：照打贏的頭目和獨佔的港口補功績，船隊原本多大就保留多大
	if o.rank == nil then
		for i in D.BOSSES do if w.beat[i] then w.task[i], w.paid[i] = true, true; w.merit += D.MERIT.boss end end
		w.ownPaid = count(w.own)
		w.merit += w.ownPaid * D.MERIT.own
		w:promote()
		for i = 1, 3 do while w.rank < #D.RANKS and #w:crew(i) > w:maxf() do w.rank += 1 end end
		w.merit = max(w.merit, D.RANKS[w.rank].need)
	end
	return w
end

-- ---------- 海盜頭目 ----------
function World:calm(b) for _, r in b.safe do self.pir[r].lv = 0; self.pir[r].t = 0 end end
function World:safe(r) for i, b in D.BOSSES do if self.beat[i] and table.find(b.safe, r) then return true end end; return #ROUTES[r].bands == 0 end
-- 還沒拿到設計圖的船：回傳要打第幾個頭目
function World:locked(t) for i, b in D.BOSSES do if b.plan == t and not self.beat[i] then return i end end; return nil end
function World:bossUp(i) return not self.beat[i] and self:open(D.BOSSES[i].r) end
function World:bossAt(i) return Nav.at(D.BOSSES[i].r, D.BOSSES[i].at or .68) end
function World:hunt(i) -- 開到頭目那裡，到了就開打；打完停在原地
	local f, b = self.fleets[1], D.BOSSES[i]
	if not self:able() or f.hold or not self:bossUp(i) or not self.task[i] then return false end
	local p = self:pathTo(self:bossAt(i))
	if not p then return false end
	self:cruise(p, { r = b.r, foes = b.foes, meet = Nav.len(p) })
	f.hunt = i
	return true
end

-- ---------- 主力自由航行 ----------
-- 主力現在在哪裡：x、z、船頭方向
function World:where()
	local f = self.fleets[1]
	if f.pts then return Nav.along(f.pts, f.p * f.len) end
	if f.st == "sea" or f.st == "wreck" or f.st == "fight" and f.was == "sea" then return f.x, f.z, f.h end
	if f.st == "idle" or not f.r then return PORTS[f.port].sx, PORTS[f.port].sz, 0 end
	return Nav.at(f.r, if f.from == ROUTES[f.r].a then f.p else 1 - f.p)
end
-- 現在能不能下令開船：停港、在海上、或正在開（迎戰商會途中不能改）
function World:able()
	local f = self.fleets[1]
	return #self:of(1) > 0 and (f.st == "idle" or f.st == "sea" or f.st == "sail" and f.pts ~= nil and not f.duty)
end
-- 開到 (x,z) 的路；水糧不夠一次開到，就先繞到已知的港口補給
function World:pathTo(x, z, snap)
	local a, b = self:where()
	local p = Nav.path(self, a, b, x, z, snap)
	if not p or self:lasts(p) then return p end
	return self:hops(a, b, x, z, snap) or p
end

-- 主力在海上開 len 遠要幾秒：整趟一樣快，空船快一些
function World:seaTime(len, full) return len * D.SAIL * self:time1() * (if full then 1 else D.LIGHT) end
function World:time1() local f, v = self.fleets[1], math.huge; for _, t in self:types(f) do v = min(v, SHIPS[t].speed) end; return 1 / v / self:perk(f, "speed") end
function World:cruise(p, o)
	local f = self.fleets[1]
	for i, v in p do p[i] = round(v * 10) / 10 end
	local len = max(.1, Nav.len(p))
	local dur = max(.5, o.dur or self:seaTime(len, f.hold ~= nil))
	if f.st == "idle" and f.hold then self.trips += 1 end
	f.pts, f.len, f.p, f.st = p, max(.1, Nav.len(p)), 0, "sail"
	f.from, f.to, f.r, f.foes, f.legs, f.loop = f.port, o.to, o.r, o.foes, nil, false
	f.met, f.meet = false, if o.meet then min(.999, o.meet / f.len) else nil
	f.hunt, f.prey, f.sail = nil, nil, 1
	f.dur = dur
	self:emit("depart", { f = f })
end
function World:sail(x, z) -- 開到海面上的一點，停在那裡
	if not self:able() then return false end
	local p = self:pathTo(x, z)
	if not p then return false end
	self:cruise(p, {})
	return true
end
function World:halt() -- 停在現在的位置
	local f = self.fleets[1]
	if f.st ~= "sail" or not f.pts or not self:able() then return false end
	local x, z, h = self:where()
	f.pts, f.meet, f.prey, f.hunt, f.to = nil, nil, nil, nil, nil
	f.st, f.x, f.z, f.h, f.sail, f.rud = "sea", x, z, h, 0, 0
	self:emit("anchor", { f = f })
	return true
end
function World:free1() local f = self.fleets[1]; return f.pts ~= nil or f.st == "sea" or f.st == "wreck" or f.st == "fight" and f.was == "sea" end -- 主力在自由航行
function World:bounds() -- 去過的範圍
	if self.boxN ~= self.fogN then
		local a, b, c, d = 1e9, -1e9, 1e9, -1e9
		for k, v in self.fog do if v then local i, j = (k - 1) % Nav.FW, (k - 1) // Nav.FW; a, b, c, d = min(a, i), max(b, i + 1), min(c, j), max(d, j + 1) end end
		self.boxN, self.box = self.fogN, { Nav.X0 + a * Nav.FC, Nav.X0 + b * Nav.FC, Nav.Z0 + c * Nav.FC, Nav.Z0 + d * Nav.FC }
	end
	return table.unpack(self.box)
end
function World:seen(x, z) local k = Nav.fcell(x, z); return k ~= nil and self.fog[k] end
function World:ends() local f = self.fleets[1]; if f.pts then return f.pts[#f.pts - 1], f.pts[#f.pts] end; return nil end
-- 海盜船隊：在航線附近遊蕩；也可以自己開過去打
function World:pirateAt(r) local q = self.pack[r]; if q then return q.x, q.z end; return Nav.at(r, .5) end
function World:attack(r)
	local l = self:foes(r)
	if not self:able() or #l == 0 then return false end
	local p = self:pathTo(self:pirateAt(r))
	if not p then return false end
	self:cruise(p, { r = r, foes = l, meet = Nav.len(p) })
	self.fleets[1].prey = r
	return true
end
function World:sailing(f, dt)
	local d = dt / f.dur * (f.sail or 1)
	f.p += d
	self:moved(f, d * f.len)
	if f.st ~= "sail" then return end
	if f.meet and not f.met and f.p >= f.meet then f.met = true; if f.prey then self:tire(f.prey) end; self:meet(f, f.foes); return end
	if f.p < 1 then return end
	local x, z, h = self:where()
	f.pts, f.meet, f.prey = nil, nil, nil
	if f.to then self:arrive(f); return end
	f.st, f.x, f.z, f.h, f.sail, f.rud = "sea", x, z, h, 0, 0
	self:emit("anchor", { f = f })
end

-- ---------- 自己掌舵 ----------
-- 舵：-1 往左、1 往右、0 直走。照路線開的時候碰舵，就換成自己開
function World:steer(v)
	local f = self.fleets[1]
	if f.st == "sail" and v ~= 0 then local s = f.sail; if self:halt() then f.sail = s end end
	if f.st ~= "sea" then return false end
	f.rud = math.clamp(v, -1, 1)
	return true
end
-- 帆：1 全帆、.5 半帆、0 收帆（停船）
function World:setSail(v)
	local f = self.fleets[1]
	if f.st == "sail" and self:able() then if v == 0 then return self:halt() end; f.sail = v; return true end
	if f.st ~= "sea" then return false end
	f.sail = v
	return true
end
-- 全帆時每秒開多遠：整趟一樣快，空船快一些；只有靠近港口會放慢，才停得下來
function World:speed()
	local _, d = self:haven()
	return min(1 / self:seaTime(1, self.fleets[1].hold ~= nil), 9 + d * .45)
end
function World:manual(f, dt)
	local s = f.sail or 0
	if f.rud and f.rud ~= 0 then f.h = (f.h - f.rud * dt * (if s > 0 then 1.05 else .6) + math.pi) % (math.pi * 2) - math.pi end
	if s == 0 then return end
	local d = self:speed() * s * dt
	for _, a in { 0, .35, -.35, .8, -.8 } do -- 擦到岸會順著岸邊滑過去
		local x, z = f.x + math.sin(f.h + a) * d, f.z + math.cos(f.h + a) * d
		if Nav.free(x, z) and Nav.free(x + math.sin(f.h + a) * 2.5, z + math.cos(f.h + a) * 2.5) then
			f.x, f.z = x, z
			if a ~= 0 then f.h += a * min(1, dt * 3) end
			self:moved(f, d)
			return
		end
	end
	f.sail = 0
	self:emit("aground", { edge = Nav.wet(f.x + math.sin(f.h) * 8, f.z + math.cos(f.h) * 8) })
end

-- ---------- 看見、水糧 ----------
-- 最近的已知港口和直線距離
function World:haven()
	local x, z = self:where()
	local m, v = nil, math.huge
	for _, p in D.PORT_ORDER do if self.known[p] then local d = (PORTS[p].sx - x) ^ 2 + (PORTS[p].sz - z) ^ 2; if d < v then m, v = p, d end end end
	return m, math.sqrt(v)
end
function World:lit(x, z) for p in self.known do local q = PORTS[p]; if q and (q.sx - x) ^ 2 + (q.sz - z) ^ 2 < D.REFILL ^ 2 then return true end end; return false end -- 這裡補得到水糧
function World:range() local v = math.huge; for _, t in self:types(self.fleets[1]) do v = min(v, D.RANGE[t]) end; return if v == math.huge then D.RANGE.boat else v end
function World:left1() return max(0, self:range() - (self.fleets[1].used or 0)) end -- 水糧還能開多遠
function World:moved(f, d)
	f.used, f.gone = (f.used or 0) + d, (f.gone or 0) + d
	local x, z = self:where()
	if f.vx and (f.vx - x) ^ 2 + (f.vz - z) ^ 2 < 36 then return end
	f.vx, f.vz = x, z
	if Nav.clearFog(self.fog, x, z, D.SIGHT) then self.fogN += 1 end
	for _, p in D.PORT_ORDER do if not self.known[p] and (PORTS[p].sx - x) ^ 2 + (PORTS[p].sz - z) ^ 2 < D.SIGHT ^ 2 then self:discover(p) end end
end
-- 照這條路開，水糧夠不夠（路上經過已知的港口會補滿）
function World:lasts(p)
	local len, R, u = Nav.len(p), self:range(), self.fleets[1].used or 0
	if u + len <= R then return true end
	for s = 0, len, 12 do
		local x, z = Nav.along(p, s)
		for _, q in D.PORT_ORDER do if self.known[q] and (PORTS[q].sx - x) ^ 2 + (PORTS[q].sz - z) ^ 2 < (D.REFILL - 6) ^ 2 then u = -s; break end end
		if u + s > R then return false end
	end
	return u + len <= R
end
local lane = {}
local function between(w, a, b) -- 兩座港口之間的路，只算一次
	local k = if a < b then a .. b else b .. a
	if lane[k] == nil then lane[k] = Nav.path(w, PORTS[a].sx, PORTS[a].sz, PORTS[b].sx, PORTS[b].sz, 6) or false end
	return lane[k]
end
function World:hops(ax, az, bx, bz, snap)
	local R = self:range() * .97
	local cost, from, done, first = {}, {}, {}, {}
	for _, p in D.PORT_ORDER do
		if not self.known[p] or (PORTS[p].sx - ax) ^ 2 + (PORTS[p].sz - az) ^ 2 > R * R then continue end
		local l = Nav.path(self, ax, az, PORTS[p].sx, PORTS[p].sz, 6)
		if l and self:lasts(l) then cost[p], first[p] = Nav.len(l), l end
	end
	local best, tail, bv = nil, nil, math.huge
	while true do
		local p, v = nil, math.huge
		for q, c in cost do if not done[q] and c < v then p, v = q, c end end
		if not p or v >= bv then break end
		done[p] = true
		if (PORTS[p].sx - bx) ^ 2 + (PORTS[p].sz - bz) ^ 2 < R * R then
			local l = Nav.path(self, PORTS[p].sx, PORTS[p].sz, bx, bz, snap)
			local d = if l then Nav.len(l) else math.huge
			if d <= R and v + d < bv then best, tail, bv = p, l, v + d end
		end
		for _, q in D.PORT_ORDER do
			if not self.known[q] or done[q] or (PORTS[p].sx - PORTS[q].sx) ^ 2 + (PORTS[p].sz - PORTS[q].sz) ^ 2 > R * R then continue end
			local l = between(self, p, q)
			local d = if l then Nav.len(l) else math.huge
			if d <= R and v + d < (cost[q] or math.huge) then cost[q], from[q] = v + d, p end
		end
	end
	if not best then return nil end
	local out, p = tail, best
	while from[p] do
		local l = table.clone(between(self, from[p], p))
		if (l[1] - PORTS[p].sx) ^ 2 + (l[2] - PORTS[p].sz) ^ 2 < 1 then l = Nav.back(l, Nav.len(l), 0) end
		out = Nav.join(l, out); p = from[p]
	end
	return Nav.join(first[p], out)
end
-- 補給、提醒、用完就沉在海上，等玩家求救
function World:supply()
	local f = self.fleets[1]
	if f.st == "idle" or f.st == "wreck" or f.st == "fight" or f.st == "sail" and not f.pts then return end
	local p, d = self:haven()
	if d < D.REFILL then f.used, f.warn = 0, nil; return end
	local left = self:left1()
	if left <= 0 then
		local x, z, h = self:where()
		f.pts, f.meet, f.prey, f.hunt, f.duty, f.warn, f.to = nil, nil, nil, nil, nil, nil, nil
		f.st, f.x, f.z, f.h, f.sail, f.rud, f.t = "wreck", x, z, h, 0, 0, 0
		self:emit("wreck", { f = f })
	elseif not f.warn and left < d * 1.15 + 10 and not (f.pts and left >= f.len * (1 - f.p) and self:lit(f.pts[#f.pts - 1], f.pts[#f.pts])) then
		f.warn = true
		self:emit("low", { p = p })
	end
end

-- 請附近的船救助：付拖船費，回到最近的已知港口
function World:towFee() return min(floor(self.gold), math.clamp(round(self.gold * D.TOW[1]), D.TOW[2], D.TOW[3])) end
function World:rescue()
	local f = self.fleets[1]
	if f.st ~= "wreck" then return false end
	local p, fee = self:haven(), self:towFee()
	self.gold -= fee
	f.used, f.to = 0, p
	self:arrive(f)
	self:emit("tow", { p = p, fee = fee })
	return true
end

-- ---------- 海盜：看到值錢的貨才搶 ----------
function World:cargo(f) -- 船上的貨值多少
	local h, v = f.hold, 0
	if not h then return 0 end
	for _, q in h.l or { h } do v += q.n * PORTS.W.price[q.g] end
	return v
end
function World:greed(r) -- 這隊海盜看得上多值錢的貨
	local v = 0
	for _, k in self:foes(r) do v += SHIPS[FOES[k].type].price end
	return max(D.PIRATE.least, v * D.PIRATE.greed)
end
function World:tempts(r, v) return v >= self:greed(r) end
function World:tire(r) local q = self.pack[r]; if q then q.rest, q.t, q.on = D.PIRATE.rest, 0, false end end
function World:pirates(dt)
	local f, P = self.fleets[1], D.PIRATE
	local out = f.st == "sea" or f.st == "sail" and f.pts and not f.duty and not f.hunt
	local x, z = self:where()
	local v = self:cargo(f)
	local safe = not out or v == 0 or select(2, self:haven()) < D.REFILL * .8
	for r in ROUTES do
		if self.pir[r].lv == 0 then self.pack[r] = nil; continue end
		local q = self.pack[r]
		if not q then local a, b = Nav.at(r, .5); q = { x = a, z = b, h = 0, rest = 0, t = 0, busy = 0, on = false }; self.pack[r] = q end
		q.rest = max(0, q.rest - dt)
		if f.st == "fight" and f.r == r then continue end
		if q.busy > 0 then q.busy -= dt; continue end
		local d = math.sqrt((q.x - x) ^ 2 + (q.z - z) ^ 2)
		local top = math.huge
		for _, k in self:foes(r) do top = min(top, FOES[k].speed) end
		local gx, gz, sp = nil, nil, 5
		if q.on then
			q.t += dt
			if safe or d > P.lose or q.t > P.tire then self:tire(r); self:emit("escape", { r = r }) -- 甩掉了
			elseif d < P.catch then self:tire(r); f.r = r; self:meet(f, self:foes(r)); return
			else gx, gz, sp = x, z, top * P.speed end
		elseif not safe and q.rest <= 0 and d < P.see and self:tempts(r, v) then
			q.on, q.t = true, 0
			self:emit("chase", { r = r })
			continue
		end
		if f.prey == r then continue end -- 主力正開過來打：留在原地應戰
		if not gx then
			gx, gz = Nav.at(r, .5 + .2 * math.sin(self.t * .025 + r * 1.7))
			for n = 1, 2 do -- 路過的商船夠值錢就搶
				local s = if self.pir[r].lv > 0 and q.rest <= 0 then Npc.one(self, r, n) else nil
				if s and not s.robbed and (s.x - q.x) ^ 2 + (s.z - q.z) ^ 2 < 18 ^ 2 and self:tempts(r, s.value) then
					self.robbed[s.id] = s.cyc
					local base = 0
					for _, k in self:foes(r) do base += FOES[k].loot or (if k == "flag" then 450 else 90) end
					self.pir[r].loot = min(base * P.most, (self.pir[r].loot or 0) + round(s.value * P.share))
					q.busy, q.rest = 7, P.full
					self:emit("rob", { r = r, s = s, x = s.x, z = s.z })
					break
				end
			end
		end
		local a, b = gx - q.x, gz - q.z
		local l = math.sqrt(a * a + b * b)
		if l < .5 then continue end
		local m = min(l, sp * dt)
		local nx, nz = q.x + a / l * m, q.z + b / l * m
		if not Nav.wet(nx, nz) and q.on then self:tire(r); continue end
		q.x, q.z, q.h = nx, nz, math.atan2(a, b)
	end
end

-- 出航：離開碼頭，停在港外，接下來由玩家自己開
function World:leave()
	local f = self.fleets[1]
	if not self:ready() then return false end
	local P = PORTS[f.port]
	f.st, f.x, f.z, f.h, f.sail, f.rud = "sea", P.sx, P.sz, math.rad(P.a), 0, 0
	f.gone = 0 -- 出航後開了多遠
	if f.hold then self.trips += 1 end
	self:emit("leave", { f = f })
	return true
end
-- 主力旁邊有沒有港口可以進
function World:near()
	local f = self.fleets[1]
	if f.st ~= "sea" and not (f.st == "sail" and f.pts and not f.duty) then return nil end
	local x, z = self:where()
	local m, v = nil, D.PORTR ^ 2
	for _, p in D.PORT_ORDER do if self.known[p] then local d = (PORTS[p].sx - x) ^ 2 + (PORTS[p].sz - z) ^ 2; if d < v then m, v = p, d end end end
	return m
end
function World:dock(p)
	local f = self.fleets[1]
	if self:near() ~= p then return false end
	f.pts, f.meet, f.prey, f.hunt = nil, nil, nil, nil
	f.to = p
	if self.mark == p then self.mark = nil end
	self:arrive(f)
	return true
end
-- 記號到主力的方向和距離；記號也可以是還沒找到的海域
function World:bearing(p)
	if not PORTS[p] then p = FOGS[p].ports[1] end
	local x, z = self:where()
	local a, b = PORTS[p].sx - x, PORTS[p].sz - z
	return math.atan2(a, b), math.sqrt(a * a + b * b)
end

-- ---------- 港口設施：主力停在那裡才能用 ----------
function World:here() local f = self.fleets[1]; return if f.st == "idle" then f.port else nil end
function World.has(p, k) return k == "mkt" or k == "gov" or D.FAC[p] ~= nil and D.FAC[p][k] ~= nil end
function World:at(k) local p = self:here(); return p ~= nil and World.has(p, k) end
-- 這座船廠造得出這種船嗎
function World:builds(p, t) return World.has(p, "dock") and self.dev[p] >= D.DOCKDEV[t] end
function World:biggest(p) local m = nil; for _, t in D.ORDER do if self:builds(p, t) then m = t end end; return m end
-- 還沒有船廠造得出 t 時，該發展哪個港：有船廠、已找到、發展度最高的
function World:grow() local m = nil; for _, p in D.PORT_ORDER do if self.known[p] and World.has(p, "dock") and (not m or self:goal(p) > self:goal(m)) then m = p end end; return m end
local farMemo = {}
-- 開去某個港要幾秒；去不了是 nil
function World:far(p)
	local f = self.fleets[1]
	if #self:of(1) == 0 or not self.known[p] then return nil end
	if self:here() == p then return 0 end
	local x, z = self:where()
	local k = ("%s %d %d %d %d"):format(p, x // 5, z // 5, self:range() - (f.used or 0) // 20 * 20, count(self.known))
	local d = farMemo[k]
	if d == nil then
		local l = self:pathTo(PORTS[p].sx, PORTS[p].sz, 6)
		d = if l then Nav.len(l) else false
		if count(farMemo) > 60 then table.clear(farMemo) end
		farMemo[k] = d
	end
	return if d then self:seaTime(d, f.hold ~= nil) else nil
end
-- 主力附近的港口：停在哪裡、正要去哪裡，或離得最近的
function World:base()
	local f = self.fleets[1]
	if f.st == "idle" then return f.port elseif f.st ~= "sea" and f.to then return f.to end
	local x, z = self:where()
	local m, v = f.port, math.huge
	for _, p in D.PORT_ORDER do if self.known[p] then local d = (PORTS[p].sx - x) ^ 2 + (PORTS[p].sz - z) ^ 2; if d < v then m, v = p, d end end end
	return m
end
-- 最近的、符合條件的港口
function World:nearest(ok)
	local from, m, v = self:base(), nil, math.huge
	for _, p in D.PORT_ORDER do
		if not self.known[p] or not ok(p) then continue end
		local d = if p == from then 0 else 1e9
		if p ~= from then local l = self:legs(from, p); if l then d = 0; for _, q in l do d += ROUTES[q.r].dist end end end
		if d < v then m, v = p, d end
	end
	return if v < 1e9 then m else nil
end
-- 自動開到港口裡；畫面上沒有這個指令，給模擬和測試用
function World:goto(p) -- 開到某個港；空船很快，也不會被海盜攔
	if not self:able() or self:here() == p or not self.known[p] then return false end
	local l = self:pathTo(PORTS[p].sx, PORTS[p].sz, 6)
	if not l then return false end
	self:cruise(l, { to = p })
	return true
end

-- ---------- 王宮：委託、賞金、爵位 ----------
function World:maxf() return D.RANKS[self.rank].ships end
function World:promote() local a = self.rank; while D.RANKS[self.rank + 1] and self.merit >= D.RANKS[self.rank + 1].need do self.rank += 1 end; return self.rank > a end
function World:canTask(i) return not self.task[i] and not self.beat[i] and self:open(D.BOSSES[i].r) and (i == 1 or self.beat[i - 1]) end
function World:accept(i) if not self:at("pal") or not self:canTask(i) then return false end; self.task[i] = true; return true end
function World:claims() local n = max(0, count(self.own) - self.ownPaid); for i in D.BOSSES do if self.beat[i] and not self.paid[i] then n += 1 end end; return n end
function World:claim(i) -- i 是第幾個頭目；0 是獨佔港口的功績
	if not self:at("pal") then return false end
	if i == 0 then
		local n = count(self.own) - self.ownPaid
		if n <= 0 then return false end
		self.ownPaid += n; self.merit += n * D.MERIT.own
	else
		if not self.beat[i] or self.paid[i] then return false end
		self.paid[i] = true; self.gold += D.BOSSES[i].gold; self.merit += D.MERIT.boss
	end
	self:emit("claim", { i = i, up = self:promote() })
	return true
end
-- ---------- 旅店：花錢打聽哪裡急著要貨 ----------
function World:canTip() return self:at("inn") and self.known.w and not self.rush and self.t >= self.tipT and self.gold >= D.TIP.cost end
function World:tip()
	if not self:canTip() then return false end
	self:newRush()
	if not self.rush then return false end
	self.gold -= D.TIP.cost; self.tipT = self.t + D.TIP.gap
	return true
end

function World:emit(k, e) e = e or {}; e.k = k; table.insert(self.events, e) end
function World:addShip(t) local s = { id = self.nid, type = t, f = 0 }; self.nid += 1; table.insert(self.ships, s); return s end
function World:ship(id) for _, s in self.ships do if s.id == id then return s end end; return nil end
function World:of(i) local l = {}; for _, s in self.ships do if s.f == i then table.insert(l, s) end end; return l end
function World:types(f) local l = {}; for _, s in self.ships do if s.f == f.i then table.insert(l, s.type) end end; return l end
function World:typesOf(ids) local l = {}; for _, id in ids do local s = self:ship(id); if s then table.insert(l, s.type) end end; return l end
function World:perk(f, k) local a = f and f.adm and ADMS[f.adm]; return a and a[k] or 1 end
function World:made(p, g) return table.find(PORTS[p].made, g) ~= nil end
function World:goods()
	local l = {}
	for _, g in D.GOOD_ORDER do
		for _, p in D.PORT_ORDER do if self.known[p] and self:made(p, g) then table.insert(l, g); break end end
	end
	return l
end
function World:open(r) return (self.known[ROUTES[r].a] and self.known[ROUTES[r].b]) and true or false end
function World:routes() local l = {}; for r in ROUTES do if self:open(r) then table.insert(l, r) end end; return l end
function World:link(a, b)
	for r, R in ROUTES do if R.a == a and R.b == b or R.a == b and R.b == a then return r end end
	return nil
end

-- 從 a 開到 b 要接哪幾段航線（只走已開放的）：{ {r=, to=} … }
function World:legs(a, b)
	local dist, prev, done, open = { [a] = 0 }, {}, {}, self:routes()
	while true do
		local m = nil
		for _, k in D.PORT_ORDER do if dist[k] and not done[k] and (not m or dist[k] < dist[m]) then m = k end end
		if not m or m == b then break end
		done[m] = true
		for _, r in open do
			local R = ROUTES[r]
			local o = if R.a == m then R.b elseif R.b == m then R.a else nil
			if o and (not dist[o] or dist[m] + R.dist < dist[o]) then dist[o] = dist[m] + R.dist; prev[o] = { r = r, from = m } end
		end
	end
	local out, k = {}, b
	while k ~= a do
		if not prev[k] then return nil end
		table.insert(out, 1, { r = prev[k].r, to = k })
		k = prev[k].from
	end
	return out
end
function World:dests(p) local l = {}; for _, q in D.PORT_ORDER do if self.known[q] and q ~= p and self:link(p, q) then table.insert(l, q) end end; return l end
-- 發展度對物價的影響：特產變便宜，別的貨收購價變高
function World:rich1(p, g, dev) local k = ((dev or self.dev[p]) - 30) / 70; return 1 + (if self:made(p, g) then -D.DEVBUY else D.DEVSELL) * k end
function World:price(p, g) return PORTS[p].price[g] * self:rich1(p, g) * (1 + self.push[p][g] + self.wave[p][g]) end
-- 一趟能買幾箱＝發展度；獨佔的港口加倍，價格也動得慢
function World:lim(p) return floor(self.dev[p]) * (if self.own[p] then 2 else 1) end
function World:deep(p) return if self.own[p] then .5 else 1 end
function World:foes(r) local q = self.pir[r]; return if q.lv > 0 then ROUTES[r].bands[q.lv] else {} end
function World:cap(types) local a = 0; for _, t in types do a += SHIPS[t].cargo end; return a end

-- n 箱的總價：愈買愈貴、愈賣愈便宜。佔有率 50% 進貨便宜 5%，75% 賣貨多 5%；k 是提督殺價
function World:buyCost(p, g, n, k) return round(self:price(p, g) * n * (1 + D.UP * self:deep(p) * n / 2) * (k or 1) * (if self.share[p] >= 50 then .95 else 1)) end
function World:sellFor(p, g, n) return round(self:price(p, g) * n * max(.3, 1 - D.DOWN * self:deep(p) * n / 2) * (if self.share[p] >= 75 then 1.05 else 1) * (if self.own[p] then 1.1 else 1)) end
-- 主力船隊送急單：急單要的箱數算三倍價，多的照行情
function World:sellMain(p, g, n)
	local q = self.rush
	local m = if q and q.p == p and q.g == g then min(n, q.n) else 0
	return round(m * PORTS[p].price[g] * D.RUSH.k) + (if n > m then self:sellFor(p, g, n - m) else 0)
end
-- 每趟最多買「發展度」那麼多箱；金幣不夠時可以先賒 CREDIT
function World:afford(p, g, cap, gold, k)
	if not self:made(p, g) then return 0 end
	local n = floor(min(cap, self:lim(p)))
	gold = max(gold or self.gold, D.CREDIT)
	while n > 0 and self:buyCost(p, g, n, k) > gold do n -= 1 end
	return n
end
function World:leg(a, b, g, cap, gold, k)
	if not g then return 0 end
	local n = self:afford(a, g, cap, gold, k)
	return self:sellFor(b, g, n) - self:buyCost(a, g, n, k)
end
function World:time(r, types, k)
	local v = math.huge
	for _, t in types do v = min(v, SHIPS[t].speed) end
	return ROUTES[r].dist / v / (k or 1)
end
function World:bestGood(a, b, cap, gold, k)
	local m, v = nil, 0
	for _, g in PORTS[a].made do
		local x = self:leg(a, b, g, cap, gold, k)
		if x > v then v, m = x, g end
	end
	return m
end
-- 一趟來回的估計；out／back 是貨名、"auto" 或 nil
function World:guess(r, types, out, back, gold, f)
	gold = gold or self.gold
	local R, c, k = ROUTES[r], self:cap(types), self:perk(f, "buy")
	local g1 = if out == "auto" then self:bestGood(R.a, R.b, c, gold, k) else out
	local o = self:leg(R.a, R.b, g1, c, gold, k)
	local m = gold + max(0, o)
	local g2 = if back == "auto" then self:bestGood(R.b, R.a, c, m, k) else back
	return { g1 = g1, g2 = g2, out = o, back = self:leg(R.b, R.a, g2, c, m, k), time = (self:time(r, types, self:perk(f, "speed")) + D.DOCK) * 2 }
end

-- ---------- 編隊與命令：船在海上時，到下一個港口才生效 ----------
function World:crew(i)
	local f = self.fleets[i]
	if f.next then return f.next.ids end
	local l = {}
	for _, s in self:of(i) do table.insert(l, s.id) end
	return l
end
function World:plan(i) local f = self.fleets[i]; if f.next then return f.next.order end; return f.order end
function World:spare()
	local l = {}
	for _, s in self.ships do
		if s.f > 0 then continue end
		local used = false
		for _, f in self.fleets do if f.next and table.find(f.next.ids, s.id) then used = true end end
		if not used then table.insert(l, s) end
	end
	return l
end
function World:send(i, ids, order)
	local f = self.fleets[i]
	f.next = { ids = ids, order = order }
	if f.st == "idle" or f.st == "dock" then self:apply(f) end
end
function World:setShips(i, ids)
	local l = {}
	for k, id in ids do if k <= self:maxf() then l[k] = id end end
	self:send(i, l, self:plan(i))
end
function World:setOrder(i, order) self.fleets[i].prev = order; self:send(i, self:crew(i), order) end
function World:recall(i) local f = self.fleets[i]; if f.st ~= "idle" then f.next = { ids = self:crew(i) } end end
function World:apply(f)
	local n = f.next
	f.next = nil
	if n then
		for _, s in self.ships do if s.f == f.i then s.f = 0 end end
		for _, id in n.ids do local s = self:ship(id); if s and s.f == 0 then s.f = f.i end end
		if n.order ~= f.order then f.order = n.order; f.gain = 0 end
	end
	if f.i == 1 or not f.order or not f.adm or #self:of(f.i) == 0 then f.st = "idle"; f.order = nil; return end
	local R = ROUTES[f.order.r]
	if f.port ~= R.a and f.port ~= R.b then f.port = R.a end -- 從別的港口換航線：直接在起點集合
	if f.st ~= "dock" then f.st = "dock"; f.t = D.DOCK end
end
function World:loadUp(f, g)
	local k = self:perk(f, "buy")
	local n = if g then self:afford(f.port, g, self:cap(self:types(f)), self.gold, k) else 0
	f.hold = nil
	if n > 0 then
		local c = self:buyCost(f.port, g, n, k)
		local pay = min(c, max(0, self.gold))
		self.gold -= pay
		self.pend[f.port][g] += D.UP * self:deep(f.port) * n
		f.hold = { g = g, n = n, cost = c, debt = c - pay }
	end
end
-- 主力買貨：可以混裝。lot 是 { 貨 = 箱數 }
function World:held(g) local h, n = self.fleets[1].hold, 0; if h then for _, q in h.l do if not g or q.g == g then n += q.n end end end; return n end
function World:purse() local h = self.fleets[1].hold; return max(self.gold, D.CREDIT - (h and h.debt or 0)) end
function World:lotCost(lot)
	local f, c = self.fleets[1], 0
	for g, n in lot do if n > 0 then c += self:buyCost(f.port, g, n, self:perk(f, "buy")) end end
	return c
end
-- 其他貨都照 lot 買的時候，g 最多還能買幾箱
function World:room(lot, g)
	local f = self.fleets[1]
	local cap, spend = self:cap(self:types(f)) - self:held(), self:purse()
	for k, n in lot do if k ~= g and n > 0 then cap -= n; spend -= self:buyCost(f.port, k, n, self:perk(f, "buy")) end end
	if not self:made(f.port, g) or spend <= 0 then return 0 end
	local n = max(0, floor(min(cap, self:lim(f.port) - self:held(g))))
	while n > 0 and self:buyCost(f.port, g, n, self:perk(f, "buy")) > spend do n -= 1 end
	return n
end
function World:buyLot(lot)
	local f = self.fleets[1]
	if not self:ready() then return 0 end
	local got = 0
	for _, g in D.GOOD_ORDER do
		local n = min(lot[g] or 0, self:room({}, g))
		if n <= 0 then continue end
		local c = self:buyCost(f.port, g, n, self:perk(f, "buy"))
		local pay = min(c, max(0, self.gold))
		self.gold -= pay
		self.pend[f.port][g] += D.UP * self:deep(f.port) * n
		local h = f.hold or { l = {}, debt = 0 }
		f.hold = h
		h.debt += c - pay
		local q = nil
		for _, k in h.l do if k.g == g then q = k end end
		if q then q.n += n; q.cost += c else table.insert(h.l, { g = g, n = n, cost = c }) end
		got += n
	end
	return got
end
-- 船上的貨在 p 賣 n 箱值多少；產地只肯照原價收回
function World:worthOf(p, q, n)
	local v = self:sellMain(p, q.g, n)
	return if self:made(p, q.g) then min(v, round(q.cost * n / q.n)) else v
end
function World:sellLot(lot) -- lot 是 nil 就全部賣掉
	local f = self.fleets[1]
	local h = f.hold
	if f.st ~= "idle" or not h then return 0 end
	local sum = 0
	for i = #h.l, 1, -1 do
		local q, r = h.l[i], self.rush
		local n = min(q.n, if lot then lot[q.g] or 0 else q.n)
		if n <= 0 then continue end
		local m = if r and r.p == f.port and r.g == q.g then min(n, r.n) else 0
		local v, c = self:worthOf(f.port, q, n), round(q.cost * n / q.n)
		self.gold += v
		self.pend[f.port][q.g] -= D.DOWN * self:deep(f.port) * (n - m)
		self.earned += v - c
		f.gain += v - c
		q.n -= n; q.cost -= c
		if q.n <= 0 then table.remove(h.l, i) end
		sum += v
		self:emit("sold", { f = f, inc = v - c, v = v, g = q.g, n = n, p = f.port, rush = m })
		if m > 0 then r.n -= m; if r.n <= 0 then self:endRush(true) end end
	end
	local pay = min(h.debt, max(0, self.gold))
	self.gold -= pay; h.debt -= pay
	if #h.l == 0 then f.hold = nil end
	return sum
end
function World:go(f, r, to, foes, dur)
	f.st, f.p, f.loop, f.r, f.from, f.to, f.met, f.foes = "sail", 0, false, r, f.port, to, false, foes
	f.dur = if dur and dur > 0 then dur else self:time(r, self:types(f), self:perk(f, "speed"))
	self:emit("depart", { f = f })
end
function World:depart(f)
	local R = ROUTES[f.order.r]
	local a = f.port == R.a
	local to, g = if a then R.b else R.a, if a then f.order.out else f.order.back
	if g == "auto" then g = self:bestGood(f.port, to, self:cap(self:types(f)), self.gold, self:perk(f, "buy")) end
	self:loadUp(f, g)
	self:go(f, f.order.r, to)
end

-- ---------- 主力船隊：每一趟都由玩家下令 ----------
function World:ready() return self.fleets[1].st == "idle" and #self:of(1) > 0 end
-- 買好貨、照航線開到鄰港；和 goto 一樣給模擬和測試用
function World:voyage(to, lot)
	local f = self.fleets[1]
	local r = self:link(f.port, to)
	if not self:ready() or f.hold or not r or not self:open(r) then return false end
	if type(lot) == "string" then lot = { [lot] = self:room({}, lot) } end
	if lot then self:buyLot(lot) end
	self:cruise(Nav.lane(r, ROUTES[r].a ~= f.port), { to = to, dur = self:time(r, self:types(f), self:perk(f, "speed")) * (if f.hold then 1 else D.RUSHBY) })
	return true
end
function World:unload() return self:sellLot(nil) end
function World:north() local n = 0; for p in self.own do if not PORTS[p].north then n += 1 end end; return n >= D.NORTH end
-- 發現港口：開到附近就找到，馬上能進港做生意
function World:discover(p)
	if self.known[p] then return end
	self.known[p] = true
	self.share[p] = max(self.share[p], 10)
	if self.rival then self.rival.share[p] = min(self.rival.share[p], 100 - self.share[p]) end
	Nav.clearFog(self.fog, PORTS[p].sx, PORTS[p].sz, 90)
	self.fogN += 1
	local new = nil
	for k, q in FOGS do if table.find(q.ports, p) and not self.known[k] then self.known[k] = true; self.pieces[k] = true; new = k end end
	if self.mark and (self.mark == new or self.mark == p) then self.mark = nil end
	self:emit("found", { p = p, area = new })
	self:chest()
end
-- 舊存檔裡還在接駁途中的船用
function World:nextLeg(f)
	local l = table.remove(f.legs, 1)
	if #f.legs > 0 then
		self:go(f, l.r, l.to, {}, self:time(l.r, self:types(f), self:perk(f, "speed")) * .35)
		f.met = true
	else
		f.legs = nil
		self:go(f, l.r, l.to, l.foes, l.dur)
		f.loop = l.loop and true or false
	end
end
function World:chest()
	if not self.rich and count(self.pieces) >= D.PIECES then self.rich = true; self.gold += D.TREASURE; self:emit("chest") end
end
function World:cash(f) -- 自動船隊到港賣貨
	local h = f.hold
	local v = self:sellFor(f.port, h.g, h.n)
	local inc = v - h.cost
	self.gold = max(0, self.gold + v - (h.debt or 0))
	self.pend[f.port][h.g] -= D.DOWN * self:deep(f.port) * h.n
	self.earned += inc
	f.gain += inc
	table.insert(f.hist, { self.t, inc })
	if #f.hist > 30 then table.remove(f.hist, 1) end
	f.hold = nil
	self:emit("sold", { f = f, inc = inc, v = v, g = h.g, n = h.n, p = f.port, rush = 0 })
	return v
end
function World:endRush(ok) self.rush = nil; self.nextRush = self.t + D.RUSH.gap; self:emit("rushEnd", { ok = ok }) end
function World:newRush() -- 挑一種從相鄰港口買得到、載過去本來就會賺的貨
	local l, cap = {}, self:cap(self:types(self.fleets[1]))
	for _, p in D.PORT_ORDER do
		if not self.known[p] then continue end
		for _, g in self:goods() do
			if self:made(p, g) then continue end
			for _, q in self:dests(p) do
				if self:made(q, g) and PORTS[q].price[g] < PORTS[p].price[g] * .75 then table.insert(l, { p, g }); break end
			end
		end
	end
	if #l == 0 or cap == 0 then return end
	local c = l[floor(World.random() * #l) + 1]
	self.rush = { p = c[1], g = c[2], n = max(10, min(60, round(cap * .5 / 5) * 5)), t1 = self.t + D.RUSH.time }
	self:emit("rush", { p = c[1], g = c[2], n = self.rush.n })
end
function World:arrive(f)
	f.port = f.to
	if f.legs then self:nextLeg(f); return end
	if f.i > 1 and f.hold then self:cash(f) end
	if f.i == 1 then f.st, f.used, f.sail = "idle", 0, 0; if f.next then self:apply(f) end; self:emit("port", { f = f }); return end
	if f.lostStop then
		f.lostStop = false
		f.next = f.next or { ids = self:crew(f.i) }
		f.stopped = true
	end
	f.st = "port"
	if f.next then self:apply(f) else f.st = "dock"; f.t = D.DOCK end
end

-- ---------- 提督 ----------
function World:hire(a)
	local c = ADMS[a].price
	if self.hired[a] or self.gold < c or self:here() ~= D.HOME[a] then return false end
	self.gold -= c
	self.hired[a] = true
	local f = if not self.fleets[2].adm then self.fleets[2] elseif not self.fleets[3].adm then self.fleets[3] elseif not self.fleets[1].adm then self.fleets[1] else nil -- 自動船隊都有人帶，就來當主力的副官
	if f then self:lead(a, f.i) end
	self:emit("hire", { a = a, i = f and f.i or 0 })
	return true
end
function World:lead(a, i)
	local old, f = nil, self.fleets[i]
	for _, q in self.fleets do if q.adm == a then old = q end end
	if old == f then return end
	if old then old.adm = f.adm end
	f.adm = a
	if old and not old.adm and old.st ~= "idle" then self:recall(old.i) end
end
-- 給提督一條預設航線：安全的航線裡最賺的
function World:auto(i)
	local f, types = self.fleets[i], self:typesOf(self:crew(i))
	if #types == 0 or not f.adm then return false end
	local m, v = nil, 0
	for _, r in self:routes() do
		if not self:safe(r) then continue end
		local e = self:guess(r, types, "auto", "auto", max(self.gold, 200), f)
		local x = (e.out + e.back) / e.time
		if x > v then v, m = x, r end
	end
	if not m then return false end
	self:setOrder(i, { r = m, out = "auto", back = "auto" })
	return true
end

-- ---------- 投資：馬上拿到佔有率；錢進港口資金，慢慢變成發展度 ----------
function World.devCost(d) return D.DEVCOST[1] * math.exp((d - 30) / D.DEVCOST[2]) end
-- 資金全部花完後的發展度（再加 more 金幣）
function World:goal(p, more)
	local a, b = D.DEVCOST[1], D.DEVCOST[2]
	return min(100, 30 + b * math.log(math.exp((self.dev[p] - 30) / b) + (self.fund[p] + (more or 0)) / (a * b)))
end
-- 從現在的資金再投多少，發展度才會到 d
function World:toDev(p, d) local a, b = D.DEVCOST[1], D.DEVCOST[2]; return max(0, a * b * (math.exp((d - 30) / b) - math.exp((self.dev[p] - 30) / b)) - self.fund[p]) end
function World:investCost(p)
	if self.share[p] >= 100 then return math.ceil(max(600, self:toDev(p, min(100, self:goal(p) + 10))) / 100) * 100 end -- 佔有率滿了：一次投 10 點發展度
	local l, n = self.level[p], #D.INVEST
	return if l < n then D.INVEST[l + 1] else round(D.INVEST[n] * 1.3 ^ min(8, l - n + 1) / 500) * 500
end
function World:nextShare(p) return min(100, self.share[p] + 15) end
-- 佔有率：先佔還沒人要的，不夠再從綠鷹手上搶
function World:gain(p, n)
	local v, b = self.rival, min(100, self.share[p] + n)
	self.share[p] = b
	if v and v.share[p] > 100 - b then v.share[p] = 100 - b end
end
function World:canInvest(p) return self.share[p] < 100 or self:goal(p) < 99.5 end
function World:invest(p)
	if self:here() ~= p or not self:canInvest(p) then return false end
	local c, full = self:investCost(p), self.share[p] >= 100
	if self.gold < c then return false end
	self.gold -= c
	self.fund[p] += c
	if full then self:emit("invest", { p = p, got = 0 }); return true end
	local a, b = self.share[p], self:nextShare(p)
	self:gain(p, b - a)
	self.level[p] += 1
	self:checkDuel(p)
	local got = 0
	for _, m in { 75, 50, 25 } do if a < m and b >= m then got = m end end
	if b >= 50 and not self.pieces.invest then self.pieces.invest = true end
	self:emit("invest", { p = p, got = got })
	self:chest()
	return true
end
function World:budget(f)
	local h = f.hold
	if not h then return self.gold end
	local p = f.st == "sail" and f.to or f.port
	return self.gold + self:sellFor(p, h.g, h.n) - (h.debt or 0)
end
function World:rate(f)
	local s, first = 0, nil
	for _, h in f.hist do if h[1] > self.t - 90 then s += h[2]; first = first or h[1] end end
	if not first then return 0 end
	f.t0 = f.t0 or first - 20
	return s / min(90, max(30, self.t - f.t0)) * 60
end
function World:income() local a = self:tax(); for i = 2, 3 do local f = self.fleets[i]; if f.order then a += self:rate(f) end end; return a end
function World:arm(types, f)
	local d = self:perk(f, "dmg")
	if d == 1 then return types end
	local l = {}
	for i, t in types do l[i] = { type = t, dmg = SHIPS[t].dmg * d } end
	return l
end

-- ---------- 綠鷹商會 ----------
function World:owned() return count(self.own) end
function World:raid() return D.RAIDS[min(#D.RAIDS, floor(self.rival.beaten / 3) + self:owned() + 1)] end
function World:duel() return D.DUELS[min(#D.DUELS, self:owned() + 1)] end
function World:left() local l = {}; for _, p in D.PORT_ORDER do if self.known[p] and not self.own[p] then table.insert(l, p) end end; return l end
function World:wake() -- 找到亞得里亞海或愛琴海之後登場
	local v = { share = {}, t = 20, beaten = 0, acc = 0 }
	self.rival = v
	for _, p in D.PORT_ORDER do v.share[p] = D.RIVAL.start[p]; self.share[p] = min(self.share[p], 100 - v.share[p]) end
	self:pickRaid()
	self:emit("rival")
end
function World:pickRaid()
	local v, l, o = self.rival, {}, {}
	for _, p in self:left() do
		if v.share[p] > 0 then table.insert(l, p); if p ~= v.last then table.insert(o, p) end end
	end
	if #o == 0 then o = l end
	local r = World.random()
	v.at = o[floor(r * #o) + 1]
	v.last, v.t, v.acc = v.at, D.RIVAL.stay, 0
	if v.at then self:emit("raid", { p = v.at }) end
end
function World:canDuel(p) return self.rival ~= nil and not self.own[p] and self.rival.share[p] <= 0 end
function World:checkDuel(p)
	if not self:canDuel(p) then return end
	if self.rival.at == p then self.rival.at = nil; self.rival.t = D.RIVAL.rest end
	self:emit("duel", { p = p })
end
-- 綠鷹的船隊停在港外哪裡
function World:raidAt(p)
	for r, R in ROUTES do
		if not self:open(r) or R.a ~= p and R.b ~= p then continue end
		local u = math.clamp(70 / R.len, .12, .45)
		local x, z = Nav.at(r, if R.a == p then u else 1 - u)
		return x, z, r
	end
	return nil
end
-- 主力出港迎戰：開到綠鷹那裡交戰，打完進港
function World:strike(p)
	local f, duel = self.fleets[1], self:canDuel(p)
	if f.hold or not self.rival or not duel and self.rival.at ~= p then return false end
	if not self:able() then return false end
	local x, z, r = self:raidAt(p)
	local a = self:pathTo(x, z)
	local b = a and Nav.path(self, x, z, PORTS[p].sx, PORTS[p].sz, 6)
	if not b then return false end
	self:cruise(Nav.join(a, b), { r = r, to = p, foes = if duel then self:duel() else self:raid(), meet = Nav.len(a) })
	f.duty = { p = p, duel = duel }
	return true
end
function World:duty(f, won)
	local p, duel, v = f.duty.p, f.duty.duel, self.rival
	if won then
		if duel then
			self.own[p] = true; self.share[p] = 100; v.share[p] = 0
			self:emit("own", { p = p, n = self:owned() })
		else
			v.beaten += 1
			v.share[p] = max(0, v.share[p] - D.RIVAL.beat)
			v.at = nil; v.t = D.RIVAL.rest
			self:checkDuel(p)
		end
	elseif duel then v.share[p] = D.RIVAL.back; self.share[p] = min(self.share[p], 100 - D.RIVAL.back) end
	f.duty = nil
end
function World:tax() return self:owned() * D.RIVAL.tax end

-- ---------- 海戰 ----------
function World:meet(f, foes)
	local types = self:types(f)
	self.seed = (self.seed * 16807 + 11) % 2147483647
	local mine = self:arm(types, f)
	local r = Fight.new(mine, foes, self.seed):run()
	local hurt = {}
	for _, s in r.ships do if s.mine then table.insert(hurt, 1 - s.hp / s.max) end end
	f.was = f.st
	if f.i == 1 and not f.pts then f.sail, f.rud = 0, 0 end
	f.st, f.t = "fight", 9
	f.fight = { types = types, mine = mine, foes = table.clone(foes), seed = self.seed, won = r.state == "won", stat = r.stat, hurt = hurt, time = r.t }
	self:emit("meet", { f = f })
end
function World:settle(f)
	local q = f.fight
	if not q then return end
	local r, fix = f.r, 0
	for i, t in q.types do fix += min(9000, SHIPS[t].price) * q.hurt[i] * .05 end
	q.fix = min(round(fix), self.gold)
	q.loot, q.lost = 0, 0
	if q.won then
		for _, k in q.foes do q.loot += FOES[k].loot or (if k == "flag" then 450 else 90) end
		if not f.duty then q.stolen = self.pir[r].loot or 0; q.loot += q.stolen; self.pir[r].lv, self.pir[r].t, self.pir[r].loot = 0, 0, 0 end
		if f.hunt then
			local b = D.BOSSES[f.hunt]
			self.beat[f.hunt] = true
			self:calm(b)
			self:emit("boss", { i = f.hunt })
		end
		self.wins += 1
		if table.find(q.foes, "flag") and not self.pieces.flag then self.beatFlag = true; self.pieces.flag = true; q.piece = true end
	elseif f.hold and f.i == 1 then
		local h, keep = f.hold, 1 - D.LOSS
		for i = #h.l, 1, -1 do
			local g = h.l[i]
			local n, c = round(g.n * keep), round(g.cost * (1 - keep))
			q.lost += c
			if n > 0 then g.n, g.cost = n, g.cost - c else table.remove(h.l, i) end
		end
		if #h.l == 0 then self.gold = max(0, self.gold - h.debt); f.hold = nil end
	elseif f.hold then
		local h, keep = f.hold, 1 - D.LOSS
		q.lost = round(h.cost * (1 - keep))
		local n = round(h.n * keep)
		if n > 0 then f.hold = { g = h.g, n = n, cost = h.cost - q.lost, debt = h.debt }
		else self.gold = max(0, self.gold - (h.debt or 0)); f.hold = nil; table.insert(f.hist, { self.t, -q.lost }) end
	end
	q.duty, q.hunt, f.hunt, q.free = f.duty, f.hunt, nil, f.i == 1
	if f.duty then self:duty(f, q.won) end
	self.gold += q.loot - q.fix
	f.fight, f.st, f.met, q.r = nil, if f.i == 1 and not f.pts and f.was == "sea" then "sea" else "sail", true, r
	if not q.won and f.i > 1 then f.lostStop = true end
	self:emit("result", { f = f, q = q })
	self:chest()
end

-- 物價一分鐘變一次：這一分鐘內的買賣，到下一次變價才反映
function World:market(dt)
	self.tick -= dt
	if self.tick > 0 then return end
	self.tick += D.TICK
	for p, t in self.push do
		for g, v in t do
			t[g] = math.clamp(v * D.CALM + self.pend[p][g], -.6, .6)
			self.pend[p][g] = 0
			self.wave[p][g] = (World.random() * 2 - 1) * D.WAVE
		end
	end
	self:emit("tick")
end
-- 港口資金慢慢花掉，變成發展度
function World:build(dt)
	for p, v in self.fund do
		if v <= 0 then continue end
		local c = World.devCost(self.dev[p])
		local n = min(D.GROW * dt / 60, v / c, 100 - self.dev[p])
		local a = self.dev[p]
		self.dev[p] = min(100, a + n)
		self.fund[p] = if self.dev[p] >= 100 then 0 else max(0, v - n * c)
		if self.fund[p] < .5 then self.fund[p] = 0 end
		if World.has(p, "dock") then for t, k in D.DOCKDEV do if a < k and self.dev[p] >= k then self:emit("dock", { p = p, t = t }) end end end
	end
end

function World:step(dt)
	self.t += dt
	self:market(dt)
	self:build(dt)
	self.gold += self:tax() * dt / 60
	-- 急單：找到地中海之後才會出現
	if self.rush and self.t > self.rush.t1 then self:endRush(false) end
	if not self.rush and self.known.w and self.trips > 5 and self.t > self.nextRush then self:newRush() end
	local v = self.rival
	if not v then if self.known.v or self.known.e then self:wake() end
	elseif v.at then
		v.acc += D.RIVAL.grab * dt / 60
		if v.acc >= 1 then
			v.acc -= 1
			local p = v.at
			if self.share[p] + v.share[p] >= 100 then if self.share[p] > 10 then self.share[p] -= 1; v.share[p] += 1 end
			else v.share[p] += 1; if self.share[p] > 10 then self.share[p] -= 1 end end
		end
		v.t -= dt
		if v.t <= 0 and not self.fleets[1].duty then self:pickRaid() end
	else
		v.t -= dt
		if v.t <= 0 then self:pickRaid() end
	end
	for r, R in ROUTES do
		local q = self.pir[r]
		if q.lv < #R.bands and self:open(r) and not self:safe(r) then
			q.t += dt
			if q.t > D.REGROW then q.t = 0; q.lv += 1; self:emit("pirates", { r = r }) end
		end
	end
	self:pirates(dt)
	self:supply()
	for _, f in self.fleets do
		if f.st == "sea" then self:manual(f, dt); continue end
		if f.st == "wreck" then f.t += dt; continue end
		if f.st == "dock" then f.t -= dt; if f.t <= 0 then self:depart(f) end
		elseif f.st == "fight" then f.t -= dt; if f.t <= 0 then self:settle(f) end
		elseif f.st == "sail" and f.pts then self:sailing(f, dt)
		elseif f.st == "sail" then
			f.p += dt / f.dur
			if not f.met and f.p >= .5 then
				f.met = true
				local l = f.foes or self:foes(f.r)
				if #l > 0 and (f.foes or self:tempts(f.r, self:cargo(f))) then self:meet(f, l); continue end
			end
			if f.p >= 1 then self:arrive(f) end
		end
	end
end

function World:buy(t)
	local c = SHIPS[t].price
	local p = self:here()
	if self.gold < c or self:locked(t) or not p or not self:builds(p, t) then return nil end
	self.gold -= c
	local s = self:addShip(t)
	self:emit("ship", { s = s })
	return s
end
-- 賣船：拿回七成造價。編在船隊裡（或已下令要編入）的船、最後一艘船不能賣
function World:worth(s) return round(SHIPS[s.type].price * D.RESELL) end
function World:canSell(s) return #self.ships > 1 and table.find(self:spare(), s) ~= nil end
function World:sell(id)
	local s = self:ship(id)
	if not s or not self:canSell(s) then return 0 end
	table.remove(self.ships, table.find(self.ships, s))
	local v = self:worth(s)
	self.gold += v
	return v
end

return World

end
MODS.AssetIndex=function(script,require)
-- 自動產生（pack.py）：圖集位置、網格與貼圖在資料裡的位置
return {
	rect = { ["a-boat"] = { 1, 2, 2, 200, 160 }, ["a-caravel"] = { 1, 206, 2, 200, 160 }, ["a-sloop"] = { 1, 410, 2, 200, 160 }, ["a-brig"] = { 1, 614, 2, 200, 160 }, ["a-galleon"] = { 1, 818, 2, 200, 160 }, ["a-frigate"] = { 1, 2, 166, 200, 160 }, ["a-heavy"] = { 1, 206, 166, 200, 160 }, ["a-liner"] = { 1, 410, 166, 200, 160 }, ["a-p-boat"] = { 1, 614, 166, 200, 160 }, ["a-p-sloop"] = { 1, 818, 166, 200, 160 }, ["a-g-boat"] = { 1, 2, 330, 200, 160 }, ["a-g-sloop"] = { 1, 206, 330, 200, 160 }, ["a-g-brig"] = { 1, 410, 330, 200, 160 }, ["a-g-frigate"] = { 1, 614, 330, 200, 160 }, ["a-g-heavy"] = { 1, 818, 330, 200, 160 }, ["a-p-brig"] = { 1, 2, 494, 200, 160 }, ["a-p-frigate"] = { 1, 206, 494, 200, 160 }, ["a-p-galleon"] = { 1, 410, 494, 200, 160 }, ["a-p-heavy"] = { 1, 614, 494, 200, 160 }, ["a-food"] = { 1, 2, 658, 124, 124 }, ["a-wood"] = { 1, 130, 658, 124, 124 }, ["a-wine"] = { 1, 258, 658, 124, 124 }, ["a-spice"] = { 1, 386, 658, 124, 124 }, ["a-salt"] = { 1, 514, 658, 124, 124 }, ["a-oil"] = { 1, 642, 658, 124, 124 }, ["a-wool"] = { 1, 770, 658, 124, 124 }, ["a-cloth"] = { 1, 898, 658, 124, 124 }, ["a-coral"] = { 1, 2, 786, 124, 124 }, ["a-glass"] = { 1, 130, 786, 124, 124 }, ["a-silk"] = { 1, 258, 786, 124, 124 }, ["a-carpet"] = { 1, 386, 786, 124, 124 }, ["a-sugar"] = { 1, 514, 786, 124, 124 }, ["a-fish"] = { 1, 642, 786, 124, 124 }, ["f-milo"] = { 2, 2, 2, 252, 252 }, ["f-martha"] = { 2, 258, 2, 252, 252 }, ["f-owen"] = { 2, 514, 2, 252, 252 }, ["f-rocco"] = { 2, 770, 2, 252, 252 }, ["s-milo"] = { 2, 2, 258, 380, 508 }, ["f-boss"] = { 2, 388, 258, 252, 252 }, ["i-coin"] = { 2, 2, 772, 64, 64 }, ["i-gun"] = { 2, 70, 772, 64, 64 }, ["i-box"] = { 2, 138, 772, 64, 64 }, ["i-fast"] = { 2, 206, 772, 64, 64 }, ["i-skull"] = { 2, 274, 772, 64, 64 }, ["i-clock"] = { 2, 342, 772, 64, 64 }, ["i-shield"] = { 2, 410, 772, 64, 64 }, ["i-stern"] = { 2, 478, 772, 64, 64 }, ["i-far"] = { 2, 546, 772, 64, 64 }, ["i-scale"] = { 2, 614, 772, 64, 64 }, ["i-yard"] = { 2, 682, 772, 64, 64 }, ["i-team"] = { 2, 750, 772, 64, 64 }, ["i-adm"] = { 2, 818, 772, 64, 64 }, ["i-star"] = { 2, 886, 772, 64, 64 }, ["i-r"] = { 2, 954, 772, 64, 64 }, ["i-l"] = { 2, 2, 840, 64, 64 }, ["i-snd"] = { 2, 70, 840, 64, 64 }, ["i-mut"] = { 2, 138, 840, 64, 64 }, ["i-sw"] = { 2, 206, 840, 64, 64 }, ["i-inn"] = { 2, 274, 840, 64, 64 }, ["i-dock"] = { 2, 342, 840, 64, 64 }, ["i-pal"] = { 2, 410, 840, 64, 64 }, ["i-mkt"] = { 2, 478, 840, 64, 64 }, ["i-gov"] = { 2, 546, 840, 64, 64 }, ["i-crown"] = { 2, 2, 908, 120, 78 }, ["i-wheel"] = { 2, 650, 260, 220, 220 }, ["i-sail0"] = { 2, 650, 490, 88, 70 }, ["i-sail1"] = { 2, 750, 490, 88, 70 }, ["i-sail2"] = { 2, 850, 490, 88, 70 } },
	mesh = { ["boat_bulwark"] = 0, ["boat_deck"] = 8720, ["boat_paint"] = 9416, ["boat_hull"] = 65492, ["boat_flag"] = 70804, ["boat_sails"] = 80052, ["boat_spars"] = 102316, ["boat_woodparts"] = 106672, ["boat_l_bulwark"] = 157916, ["boat_l_deck"] = 166636, ["boat_l_paint"] = 167332, ["boat_l_hull"] = 193952, ["boat_l_flag"] = 199264, ["boat_l_canvas"] = 208512, ["boat_l_spars"] = 213664, ["boat_l_woodparts"] = 218020, ["caravel_bulwark"] = 256520, ["caravel_deck"] = 268072, ["caravel_paint"] = 269432, ["caravel_hull"] = 366216, ["caravel_flag"] = 378728, ["caravel_sails"] = 387976, ["caravel_spars"] = 408440, ["caravel_woodparts"] = 416832, ["caravel_l_bulwark"] = 537892, ["caravel_l_deck"] = 549444, ["caravel_l_paint"] = 550804, ["caravel_l_hull"] = 592136, ["caravel_l_flag"] = 604648, ["caravel_l_canvas"] = 613896, ["caravel_l_spars"] = 619124, ["caravel_l_woodparts"] = 627516, ["sloop_bulwark"] = 689928, ["sloop_deck"] = 701608, ["sloop_paint1"] = 702968, ["sloop_paint2"] = 1312080, ["sloop_hull"] = 1570584, ["sloop_flag"] = 1586992, ["sloop_sails"] = 1596240, ["sloop_spars"] = 1730976, ["sloop_woodparts"] = 1750448, ["sloop_l_bulwark"] = 2418544, ["sloop_l_deck"] = 2430224, ["sloop_l_paint"] = 2431584, ["sloop_l_hull"] = 2639100, ["sloop_l_flag"] = 2655508, ["sloop_l_canvas"] = 2664756, ["sloop_l_spars"] = 2697884, ["sloop_l_woodparts"] = 2717356, ["brig_bulwark"] = 2986328, ["brig_deck"] = 3004584, ["brig_paint"] = 3005280, ["brig_hull"] = 3362496, ["brig_flag"] = 3379736, ["brig_sails"] = 3393592, ["brig_spars"] = 3500304, ["brig_woodparts"] = 3525368, ["brig_l_bulwark"] = 3784384, ["brig_l_deck"] = 3802640, ["brig_l_paint"] = 3803336, ["brig_l_hull"] = 3910640, ["brig_l_flag"] = 3927880, ["brig_l_canvas"] = 3941736, ["brig_l_spars"] = 3967692, ["brig_l_woodparts"] = 3992756, ["galleon_bulwark"] = 4081132, ["galleon_deck"] = 4094332, ["galleon_paint"] = 4098348, ["galleon_hull"] = 4527324, ["galleon_flag"] = 4552728, ["galleon_sails"] = 4571192, ["galleon_spars"] = 4637120, ["galleon_woodparts"] = 4660808, ["galleon_l_bulwark"] = 4994416, ["galleon_l_deck"] = 5007616, ["galleon_l_paint"] = 5011632, ["galleon_l_hull"] = 5123748, ["galleon_l_flag"] = 5149152, ["galleon_l_canvas"] = 5167616, ["galleon_l_spars"] = 5183272, ["galleon_l_woodparts"] = 5206960, ["frigate_bulwark"] = 5333112, ["frigate_deck"] = 5347640, ["frigate_paint"] = 5349664, ["frigate_hull"] = 5819876, ["frigate_flag"] = 5849044, ["frigate_sails"] = 5867508, ["frigate_spars"] = 5996172, ["frigate_woodparts"] = 6031208, ["frigate_l_bulwark"] = 6351448, ["frigate_l_deck"] = 6365976, ["frigate_l_paint"] = 6368000, ["frigate_l_hull"] = 6513892, ["frigate_l_flag"] = 6543060, ["frigate_l_canvas"] = 6561524, ["frigate_l_spars"] = 6592792, ["frigate_l_woodparts"] = 6627828, ["heavy_bulwark"] = 6719556, ["heavy_deck"] = 6741252, ["heavy_paint"] = 6743276, ["heavy_hull"] = 7325324, ["heavy_flag"] = 7360892, ["heavy_sails"] = 7379356, ["heavy_spars"] = 7508020, ["heavy_woodparts"] = 7544928, ["heavy_l_bulwark"] = 7943448, ["heavy_l_deck"] = 7965144, ["heavy_l_paint"] = 7967168, ["heavy_l_hull"] = 8127256, ["heavy_l_flag"] = 8162824, ["heavy_l_canvas"] = 8181288, ["heavy_l_spars"] = 8212240, ["heavy_l_woodparts"] = 8249148, ["liner_bulwark"] = 8340832, ["liner_deck"] = 8365536, ["liner_paint"] = 8368224, ["liner_hull"] = 9098516, ["liner_flag"] = 9142548, ["liner_sails"] = 9161012, ["liner_spars"] = 9295516, ["liner_woodparts"] = 9333360, ["liner_l_bulwark"] = 9864692, ["liner_l_deck"] = 9889396, ["liner_l_paint"] = 9892084, ["liner_l_hull"] = 10069780, ["liner_l_flag"] = 10113812, ["liner_l_canvas"] = 10132276, ["liner_l_spars"] = 10163256, ["liner_l_woodparts"] = 10201100, ["land0"] = 10312216, ["land1"] = 10316596, ["land2"] = 10328964, ["land3"] = 10458620, ["land4"] = 10531352, ["land5"] = 10535144, ["land6"] = 10586608, ["land7"] = 10620252, ["land8"] = 10683928, ["land9"] = 10687772, ["land10"] = 10715164, ["land11"] = 10823060, ["land12"] = 10947072, ["land13"] = 10965144, ["land14"] = 10999416, ["land15"] = 11101172, ["land16"] = 11196488, ["land17"] = 11302828, ["land18"] = 11369604, ["land19"] = 11374452, ["land20"] = 11433616, ["land21"] = 11521252, ["land22"] = 11577080, ["land23"] = 11619180, ["land24"] = 11690484, ["land25"] = 11737408, ["land26"] = 11738068, ["land27"] = 11767552, ["land28"] = 11819636, ["land29"] = 11870192, ["land30"] = 11917084, ["land31"] = 11957424, ["town_a"] = 11987620, ["town_b"] = 11988796, ["town_c"] = 11989972, ["town_d"] = 11991372, ["town_e"] = 11992720, ["town_f"] = 11998272, ["tree0"] = 12004184, ["tree1"] = 12010376, ["tree2"] = 12016568, ["tree3"] = 12022760, ["tree4"] = 12023352, ["tree5"] = 12027432 },
	tex = { ["canvas"] = { 0, 128 }, ["flag"] = { 65536, 16 }, ["flag_p"] = { 66560, 16 }, ["flag_g"] = { 67584, 16 }, ["canvas_p"] = { 68608, 128 }, ["canvas_g"] = { 134144, 128 }, ["boat_hull"] = { 199680, 512 }, ["boat_hull_p"] = { 1248256, 512 }, ["boat_deck"] = { 2296832, 512 }, ["boat_woodparts"] = { 3345408, 512 }, ["boat_sails"] = { 4393984, 256 }, ["boat_sails_p"] = { 4656128, 256 }, ["boat_sails_g"] = { 4918272, 256 }, ["boat_spars"] = { 5180416, 256 }, ["boat_bulwark"] = { 5442560, 256 }, ["boat_bulwark_p"] = { 5704704, 256 }, ["caravel_hull"] = { 5966848, 512 }, ["caravel_deck"] = { 7015424, 512 }, ["caravel_woodparts"] = { 8064000, 512 }, ["caravel_sails"] = { 9112576, 256 }, ["caravel_spars"] = { 9374720, 256 }, ["caravel_bulwark"] = { 9636864, 256 }, ["sloop_hull"] = { 9899008, 1024 }, ["sloop_hull_p"] = { 14093312, 512 }, ["sloop_deck"] = { 15141888, 512 }, ["sloop_woodparts"] = { 16190464, 512 }, ["sloop_sails"] = { 17239040, 512 }, ["sloop_sails_p"] = { 18287616, 256 }, ["sloop_sails_g"] = { 18549760, 256 }, ["sloop_spars"] = { 18811904, 256 }, ["sloop_bulwark"] = { 19074048, 256 }, ["sloop_bulwark_p"] = { 19336192, 256 }, ["brig_hull"] = { 19598336, 1024 }, ["brig_hull_p"] = { 23792640, 512 }, ["brig_deck"] = { 24841216, 512 }, ["brig_woodparts"] = { 25889792, 512 }, ["brig_sails"] = { 26938368, 512 }, ["brig_sails_p"] = { 27986944, 256 }, ["brig_sails_g"] = { 28249088, 256 }, ["brig_spars"] = { 28511232, 256 }, ["brig_bulwark"] = { 28773376, 256 }, ["brig_bulwark_p"] = { 29035520, 256 }, ["galleon_hull"] = { 29297664, 1024 }, ["galleon_deck"] = { 33491968, 512 }, ["galleon_woodparts"] = { 34540544, 512 }, ["galleon_sails"] = { 35589120, 512 }, ["galleon_spars"] = { 36637696, 256 }, ["galleon_bulwark"] = { 36899840, 256 }, ["frigate_hull"] = { 37161984, 1024 }, ["frigate_hull_p"] = { 41356288, 512 }, ["frigate_deck"] = { 42404864, 512 }, ["frigate_woodparts"] = { 43453440, 512 }, ["frigate_sails"] = { 44502016, 512 }, ["frigate_sails_p"] = { 45550592, 256 }, ["frigate_sails_g"] = { 45812736, 256 }, ["frigate_spars"] = { 46074880, 256 }, ["frigate_bulwark"] = { 46337024, 256 }, ["frigate_bulwark_p"] = { 46599168, 256 }, ["heavy_hull"] = { 46861312, 1024 }, ["heavy_deck"] = { 51055616, 512 }, ["heavy_woodparts"] = { 52104192, 512 }, ["heavy_sails"] = { 53152768, 512 }, ["heavy_sails_g"] = { 54201344, 256 }, ["heavy_spars"] = { 54463488, 256 }, ["heavy_bulwark"] = { 54725632, 256 }, ["liner_hull"] = { 54987776, 1024 }, ["liner_deck"] = { 59182080, 512 }, ["liner_woodparts"] = { 60230656, 512 }, ["liner_sails"] = { 61279232, 512 }, ["liner_spars"] = { 62327808, 256 }, ["liner_bulwark"] = { 62589952, 256 }, ["town"] = { 62852096, 256 } },
	fx = { ["cloud1"] = { 0, 256, 256 }, ["cloud2"] = { 262144, 256, 256 }, ["cloud3"] = { 524288, 256, 256 }, ["wave"] = { 786432, 512, 512 }, ["foam"] = { 1835008, 512, 512 } },
	looks = { ["boat"] = { "bulwark", "deck", "paint", "hull", "flag", "sails", "spars", "woodparts" }, ["boat_l"] = { "bulwark", "deck", "paint", "hull", "flag", "canvas", "spars", "woodparts" }, ["caravel"] = { "bulwark", "deck", "paint", "hull", "flag", "sails", "spars", "woodparts" }, ["caravel_l"] = { "bulwark", "deck", "paint", "hull", "flag", "canvas", "spars", "woodparts" }, ["sloop"] = { "bulwark", "deck", "paint1", "paint2", "hull", "flag", "sails", "spars", "woodparts" }, ["sloop_l"] = { "bulwark", "deck", "paint", "hull", "flag", "canvas", "spars", "woodparts" }, ["brig"] = { "bulwark", "deck", "paint", "hull", "flag", "sails", "spars", "woodparts" }, ["brig_l"] = { "bulwark", "deck", "paint", "hull", "flag", "canvas", "spars", "woodparts" }, ["galleon"] = { "bulwark", "deck", "paint", "hull", "flag", "sails", "spars", "woodparts" }, ["galleon_l"] = { "bulwark", "deck", "paint", "hull", "flag", "canvas", "spars", "woodparts" }, ["frigate"] = { "bulwark", "deck", "paint", "hull", "flag", "sails", "spars", "woodparts" }, ["frigate_l"] = { "bulwark", "deck", "paint", "hull", "flag", "canvas", "spars", "woodparts" }, ["heavy"] = { "bulwark", "deck", "paint", "hull", "flag", "sails", "spars", "woodparts" }, ["heavy_l"] = { "bulwark", "deck", "paint", "hull", "flag", "canvas", "spars", "woodparts" }, ["liner"] = { "bulwark", "deck", "paint", "hull", "flag", "sails", "spars", "woodparts" }, ["liner_l"] = { "bulwark", "deck", "paint", "hull", "flag", "canvas", "spars", "woodparts" } },
	parts = { ["ui1"] = 3, ["ui2"] = 8, ["sea"] = 3, ["ground1"] = 10, ["ground2"] = 11, ["ground3"] = 9, ["fx"] = 4, ["mesh"] = 36, ["tex"] = 24, ["town"] = 14, ["skin"] = 2 },
	skin = { ["wood"] = { 0, 360, 180, 3, 16, 16, 16, 16 }, ["woodhot"] = { 259200, 360, 180, 3, 16, 16, 16, 16 }, ["tag"] = { 518400, 270, 90, 3, 10, 10, 10, 10 }, ["taghot"] = { 615600, 270, 90, 3, 10, 10, 10, 10 }, ["round"] = { 712800, 126, 126, 3, 20.5, 20.5, 20.5, 20.5 }, ["pillw"] = { 776304, 320, 92, 2, 23, 23, 23, 23 }, ["bar"] = { 894064, 480, 92, 2, 4, 6, 8, 6 }, ["foot"] = { 1070704, 480, 124, 2, 8, 6, 4, 6 }, ["card"] = { 1308784, 300, 180, 3, 12, 12, 12, 12 }, ["on"] = { 1524784, 300, 180, 3, 16, 16, 16, 16 }, ["hot"] = { 1740784, 300, 180, 3, 16, 16, 16, 16 }, ["go"] = { 1956784, 360, 138, 3, 14, 14, 14, 14 }, ["gohot"] = { 2155504, 360, 138, 3, 14, 14, 14, 14 }, ["alt"] = { 2354224, 360, 138, 3, 14, 14, 14, 14 }, ["off"] = { 2552944, 360, 138, 3, 14, 14, 14, 14 }, ["red"] = { 2751664, 360, 96, 3, 8, 16, 8, 16 }, ["redtag"] = { 2889904, 180, 78, 3, 8, 8, 8, 8 }, ["green"] = { 2946064, 180, 78, 3, 8, 8, 8, 8 }, ["pill"] = { 3002224, 120, 30, 3, 4.5, 4.5, 4.5, 4.5 }, ["fill"] = { 3016624, 120, 24, 3, 3.5, 3.5, 3.5, 3.5 }, ["bub"] = { 3028144, 400, 220, 2, 18, 18, 18, 18 }, ["frame"] = { 3380144, 300, 300, 2.5, 24, 24, 24, 24 }, ["sea"] = { 3740144, 948, 768, 2, 0, 0, 0, 0 } },
	town = { ["street"] = { 0, 1360, 1020, 0.00000, 0.00000, 1.00000, 1.00000 }, ["DI"] = { 1387968, 577, 564, 0.00000, 0.44706, 0.42426, 1.00000 }, ["D"] = { 1714164, 577, 564, 0.00000, 0.44706, 0.42426, 1.00000 }, ["I"] = { 2040360, 577, 564, 0.00000, 0.44706, 0.42426, 1.00000 }, ["P"] = { 2366556, 544, 781, 0.60000, 0.23431, 1.00000, 1.00000 }, ["inn"] = { 2792188, 780, 800, 0.00000, 0.00000, 0.57353, 0.78431 }, ["pal"] = { 3416956, 780, 800, 0.00000, 0.00000, 0.57353, 0.78431 } },
}

end
MODS.MapData=function(script,require)
-- 自動產生（pack.py）：真實海岸線、城鎮、樹、迷霧的雲、航線的彎曲
return {
	S = 2.5, x0 = -671.0, z0 = -748.6751756462903, W = 832, H = 704,
	chunks = {},
	props = {

},
	trees = {

},
	clouds = {
{"none",-730.02,-810.09,50.28,12},
{"none",-695.87,-814.55,51.17,12},
{"none",-660.92,-802.86,55.8,12},
{"none",-634.07,-809.52,62.26,12},
{"none",-598.45,-812.62,50.67,12},
{"none",-567.62,-807.85,64.14,12},
{"none",-524,-810.71,49.85,12},
{"none",-498.79,-812.88,58.62,12},
{"none",-462.94,-807.37,55.2,12},
{"none",-427.05,-807.91,54.36,12},
{"j",-397.77,-814.15,53.63,12},
{"j",-360.4,-806.91,54.89,12},
{"j",-328.18,-808.79,64.12,12},
{"j",-295.7,-807.8,58.82,12},
{"j",-258.89,-808.8,51.32,12},
{"j",-218.45,-808.41,50.49,12},
{"j",-183.1,-807.89,61.1,12},
{"j",-152.75,-806.1,60.85,12},
{"j",-121.36,-812.04,51.72,12},
{"j",-88.87,-805.42,57.61,12},
{"j",-56.21,-809.22,56.4,12},
{"j",-11.48,-806.27,55.75,45.39},
{"j",13.21,-805.61,62.18,50.06},
{"j",54.4,-806.89,62.39,50.06},
{"j",79.41,-808.84,61.74,50.06},
{"j",121.07,-810.74,61.88,14.65},
{"j",158.65,-803.83,62.75,15.84},
{"j",185.88,-807.78,49.33,15.84},
{"j",219.16,-803.12,65.21,15.84},
{"j",255.03,-805.52,61.28,12},
{"j",293.13,-814.48,49.93,12.01},
{"j",328.82,-809.91,55.31,12.01},
{"j",352.05,-808.62,65.37,13.73},
{"none",397.53,-806.02,56.36,16.82},
{"none",429.72,-814.64,55.65,16.82},
{"none",457.36,-814.43,57.62,16.73},
{"none",499.97,-813.49,53.76,15.35},
{"none",531.91,-810.58,49.95,14.97},
{"none",556.89,-807.14,64.92,12.33},
{"none",598.41,-806.22,62.42,12.73},
{"none",634.57,-810.85,55.7,13.04},
{"none",668.15,-809.38,51.3,13.04},
{"none",703.51,-813.51,54.47,13.04},
{"none",-709.93,-777.64,65.35,12},
{"none",-677.38,-780.24,60.05,12},
{"none",-650.98,-777.07,61.24,12},
{"none",-612.34,-786.79,55,12},
{"none",-576.89,-780.13,50.67,12},
{"none",-542.56,-776.32,58.01,12},
{"none",-512.64,-778.87,64.3,12},
{"none",-472.55,-787.38,51.16,12},
{"none",-435.05,-779.08,56.34,12},
{"j",-408.29,-783.41,65.7,12},
{"j",-367.68,-776.63,62.69,12},
{"j",-345.28,-786.18,54.72,12},
{"j",-309.45,-778.51,59.05,12},
{"j",-267.37,-777.18,54.07,12},
{"j",-242.87,-783.69,54.43,12},
{"j",-198.43,-782.74,64.42,12},
{"j",-169.16,-775.73,59.76,12},
{"j",-135.85,-781,65.71,12},
{"j",-107.12,-780.04,61.96,12},
{"j",-65.8,-783.99,56.51,12},
{"j",-27.11,-776.41,53.5,22.44},
{"j",-2.27,-782.67,58.05,45.39},
{"j",28.07,-776.77,49.42,50.06},
{"j",61.78,-784.54,55.14,50.06},
{"j",100.25,-784,53.85,18.96},
{"j",133.46,-780.16,54.11,15.72},
{"j",167.71,-778.5,56.27,15.84},
{"j",205.31,-779.11,58.88,15.84},
{"j",237.74,-777.77,60.52,15.43},
{"j",272.19,-778.63,52.18,12},
{"j",302.58,-784.17,51.29,12.01},
{"j",343.92,-777.19,55.45,12.48},
{"j",374.96,-784.1,61.26,16.34},
{"none",411.3,-782.46,50.1,16.82},
{"none",442.33,-784.64,58.27,16.82},
{"none",472.56,-783.61,57.46,15.35},
{"none",512.77,-779.9,55.02,15.35},
{"none",546.78,-783.08,50.3,13.35},
{"none",584.7,-781.38,54.99,12},
{"none",610.01,-787.46,54.16,12.97},
{"none",647.02,-780.24,63.26,13.04},
{"none",675.95,-783.04,54.95,13.04},
{"none",716.96,-779.93,55.49,13.04},
{"none",-734.86,-760.27,63.6,12},
{"none",-703.91,-748.36,59.06,12},
{"none",-658.27,-756.94,64.52,12},
{"none",-630.91,-755.39,55.59,12},
{"none",-598.69,-751.98,61.28,12},
{"none",-558.3,-754.43,51.06,12},
{"none",-533.53,-758.17,63.14,12},
{"none",-489.58,-758.65,64.75,12},
{"none",-458.25,-755.4,53.37,12},
{"none",-428.27,-753.14,54.01,12},
{"none",-396.24,-751.78,52.05,12},
{"j",-359.15,-756.93,62.61,12},
{"j",-327.11,-757.16,58.75,12},
{"j",-291.65,-752.72,53.01,12},
{"j",-256.76,-750.3,63.56,12},
{"j",-214.07,-749.37,65.68,12},
{"j",-185.93,-748.37,52.28,12},
{"j",-150.79,-759.37,60.97,12},
{"j",-124.67,-758.89,56.84,12},
{"j",-91.89,-755.3,53.49,12},
{"j",-44.71,-750.61,59.67,12},
{"j",-13.86,-754.69,53.59,45.39},
{"j",12.26,-759.52,55.88,50.06},
{"j",44.34,-749.13,64.62,50.06},
{"j",82.57,-749.08,50.99,49.82},
{"j",116.19,-752.09,56.6,13.83},
{"j",157.87,-751.4,51.48,15.84},
{"j",184.73,-757.16,54.36,15.84},
{"j",227.61,-750.65,65.64,15.84},
{"j",252.78,-752.43,52.64,12},
{"j",283.38,-753.72,52.25,12.01},
{"j",317.47,-750.61,55.69,12.01},
{"none",363.43,-758.99,50.58,15.61},
{"none",396.05,-753.8,57.4,16.82},
{"none",418.62,-749.52,54.41,16.82},
{"none",464.85,-755.58,56.84,16},
{"none",492.43,-755.94,59.32,15.35},
{"none",528.42,-752.61,56.49,15.33},
{"none",558.89,-752.76,61.75,12},
{"none",596.9,-750.15,51.6,12.73},
{"none",629.71,-755.45,56.1,13.04},
{"none",661.29,-753.36,62.42,13.04},
{"none",700.44,-758.64,62.65,13.04},
{"none",-716.82,-729.47,66.25,12},
{"none",-673.33,-730.51,54.69,12},
{"none",-648.28,-724.93,64.49,12},
{"none",-616.32,-732.88,50,12},
{"none",-580.2,-728.58,51.35,12},
{"none",-545.27,-722.43,65.35,12},
{"none",-512.7,-726.73,52.36,12},
{"none",-480.02,-732.87,62.75,12},
{"none",-438.89,-721.16,50.43,12},
{"none",-407.77,-725.04,53.96,12},
{"j",-373.58,-725.72,54.91,12},
{"j",-345.04,-723.34,55.13,12},
{"j",-302.13,-723.16,49.82,12},
{"j",-271.85,-723.49,56.06,12},
{"j",-244.57,-722.24,61.76,12},
{"j",-197.77,-725.59,62.95,12},
{"j",-167.76,-730.3,50.29,12},
{"j",-137.6,-722.73,58.96,12},
{"j",-106,-721.97,65.85,12},
{"j",-64.05,-721.69,61.13,12},
{"j",-35.95,-729.01,59.84,16.88},
{"j",2.35,-731.15,61.72,50.06},
{"j",37.03,-723.85,63.49,50.06},
{"j",73.72,-728.43,64.56,50.06},
{"j",103.41,-724.86,59.25,14.47},
{"j",139.57,-728.38,61.62,16.85},
{"j",166.89,-724.15,56.7,16.85},
{"j",200.73,-730.59,58.54,16.85},
{"j",232.89,-723.98,50.07,15.84},
{"j",267.61,-722.94,58.85,12},
{"j",301.87,-727.18,61.9,12.23},
{"none",345.42,-728.88,54.52,12.48},
{"none",380.53,-722.24,66.24,16.82},
{"none",411.76,-731.35,56.55,16.82},
{"none",441.64,-722.25,56.54,16.82},
{"none",473.84,-723.99,55.7,16.53},
{"none",503.06,-724.75,53.91,16.53},
{"none",545.55,-725.33,57.15,14.15},
{"none",577.26,-723.52,52.5,12.85},
{"none",609.27,-722.71,58.5,14.58},
{"none",645.01,-729.39,65.26,15.54},
{"none",674.39,-732.37,50.2,15.54},
{"none",710.17,-721.94,60.85,15.54},
{"none",-737.59,-705.75,49.71,12},
{"none",-695.04,-703.08,55.1,12},
{"none",-658.47,-700.28,65.01,12},
{"none",-631.88,-702.3,50.19,12},
{"none",-596.89,-704.17,65.14,12},
{"none",-567.07,-695.59,63.08,12},
{"none",-524.99,-704.06,59.32,12},
{"none",-497.58,-705.27,59.45,12},
{"none",-459.13,-697.07,61.48,12},
{"none",-425.37,-694.32,65.46,12},
{"none",-390.66,-704.8,56.04,12},
{"j",-357.9,-700.57,64.16,12},
{"j",-325.89,-698.97,60.18,12},
{"j",-291.78,-694.23,54.66,12},
{"j",-249.47,-697.47,60.29,12},
{"j",-225.96,-704.66,65.07,12},
{"j",-180.14,-703.44,50.85,12},
{"j",-157.57,-704.38,63,12},
{"j",-117.25,-699.67,55.34,12},
{"j",-83.85,-705.63,63.03,12},
{"j",-57.52,-701.54,56.49,12},
{"j",-12.54,-704.86,63.63,45.39},
{"j",18.98,-702.94,60.46,50.06},
{"j",44.56,-699.48,66.21,50.06},
{"j",87.31,-696.91,64.25,45.17},
{"j",116.26,-702.46,54.17,14.91},
{"j",156.33,-694.46,64.35,18.52},
{"j",188.48,-703.74,57.64,18.52},
{"j",221.7,-694.02,60.41,18.52},
{"j",248.37,-696.8,60.19,12.19},
{"j",292.01,-698.89,64.96,12.23},
{"none",318.61,-695.8,55.94,12.23},
{"none",359,-697.99,49.37,14.14},
{"none",389.71,-695.55,52.81,15.18},
{"none",419.2,-704.47,63.56,16.63},
{"none",456.78,-701.7,63.13,17.1},
{"none",495.8,-697.96,52.12,17.1},
{"none",529.95,-700.21,64.73,17.1},
{"none",560.27,-699.91,54.39,13.94},
{"none",600.28,-698.29,63.01,14.49},
{"none",626.72,-696.35,61.06,16.88},
{"none",664.78,-702.48,60.63,16.88},
{"none",701.21,-697.73,55.99,16.88},
{"none",-711.36,-670.13,49.83,12},
{"none",-678.44,-670.99,60.54,12},
{"none",-651.44,-677.72,65.02,12},
{"none",-607.97,-674.34,55.24,12},
{"none",-574.86,-677.26,59.55,12},
{"none",-545.07,-674.66,58.74,12},
{"none",-506.44,-673.75,65.57,12},
{"none",-479.43,-670.19,64.09,12},
{"none",-435.36,-674.36,50.64,12},
{"none",-410.57,-678.17,59.99,12},
{"none",-371.01,-674.38,51.37,12},
{"j",-345.79,-675.11,58.65,12},
{"j",-310.98,-676.7,56.22,12},
{"j",-269.92,-667.86,66.19,12},
{"j",-233.59,-667.11,57.34,12},
{"j",-206.11,-673.25,63.43,12},
{"j",-173.53,-674.03,61.15,12},
{"j",-131.39,-670.14,61.39,12},
{"j",-103.47,-678.27,52.64,12},
{"j",-61.95,-667.73,62.79,12.79},
{"j",-39.61,-666.87,57.52,43.5},
{"j",6.15,-671.32,63.98,43.5},
{"j",31.54,-676.41,65.78,45.39},
{"j",68.5,-673.93,60.96,40.82},
{"j",108.93,-672.8,51.64,14.28},
{"j",136.85,-677.12,56.93,17.57},
{"j",173.97,-676.89,63.51,18.52},
{"j",200.62,-673.66,65.08,18.52},
{"j",231.89,-675.7,61.78,14.04},
{"j",275.89,-668.7,64.98,12},
{"none",310.58,-667.49,65.44,12.23},
{"none",334.89,-667.68,63.18,12.23},
{"none",367.03,-670.05,62.69,12.93},
{"none",402.76,-667.51,57.92,13.82},
{"none",437.54,-678.46,62.44,15.3},
{"none",479.93,-669.47,55.37,17.1},
{"none",509.56,-675.12,61.68,17.1},
{"none",545.52,-669.41,54.34,15.17},
{"none",578.69,-667.23,64.08,14.97},
{"none",613.48,-667.74,56.46,17.32},
{"none",644.84,-673.76,62.07,17.32},
{"none",686.42,-673.89,57.67,17.32},
{"none",716.56,-676.38,58.41,17.12},
{"none",-725.21,-643.76,59.26,12},
{"none",-702.5,-649.45,62.02,12},
{"none",-659.03,-650.81,53.84,12},
{"none",-624.23,-643.93,60.87,12},
{"none",-594.97,-645.45,65.02,12},
{"none",-566.22,-650.99,60.79,12},
{"none",-529.66,-639.62,53.18,12},
{"none",-495.75,-650.46,63.54,12},
{"none",-458.89,-644.66,53.35,12},
{"none",-423.62,-649.89,65.05,12},
{"none",-395.82,-646.4,57.83,12},
{"j",-350.12,-649.71,62.95,12},
{"j",-323.43,-640.32,50.44,12},
{"j",-287.2,-645.86,60,12},
{"j",-256.66,-644.54,55.53,12},
{"j",-222.7,-646.03,54.17,12},
{"j",-185.62,-640.5,59,12},
{"j",-146.31,-640.63,54.9,12},
{"j",-115.64,-650.82,51.08,12},
{"j",-80.78,-646,61.89,12},
{"j",-49.11,-647.77,60.2,50.42},
{"j",-13.47,-642.48,65.13,51.49},
{"j",15.8,-650.02,58.73,50.42},
{"j",54.49,-640.89,54.28,20.71},
{"j",88.72,-649.77,62.95,12.93},
{"j",116.93,-645.33,65.77,14.69},
{"j",157.96,-644.4,66.11,18.52},
{"j",186.52,-650.76,57.23,18.52},
{"j",221.46,-650.44,58.9,18.52},
{"j",260.71,-650.28,57.54,12},
{"none",283.48,-647.99,66.22,12},
{"none",322.29,-640.62,65.3,12},
{"none",355.7,-648.38,57.25,12.69},
{"none",385.73,-648.95,49.47,12.93},
{"none",426.45,-645.34,57.5,15.09},
{"none",459.85,-641.23,61.03,17.1},
{"none",491.41,-646.96,50.44,17.1},
{"none",532.85,-644.5,55.14,17.1},
{"none",561.63,-644.23,55.63,14.97},
{"none",598.86,-648.67,49.5,16.59},
{"none",634.59,-645.45,56.64,17.32},
{"none",659.7,-641.28,65.18,17.32},
{"none",698.67,-640.42,50.5,17.32},
{"none",-716.27,-618.94,62.31,12},
{"none",-681.71,-619.79,65.72,12},
{"none",-641.23,-615.67,66.19,12},
{"none",-616.12,-620.12,53.73,12},
{"none",-571.17,-618.62,58.87,12},
{"none",-537.24,-618.23,53.38,12},
{"none",-504.13,-614.68,52.13,12},
{"none",-477.01,-618.99,51.79,12},
{"none",-448.54,-622.17,59.25,12},
{"none",-410.24,-620.57,57.88,12},
{"none",-380.34,-622.76,64.01,12},
{"j",-340.51,-622.65,62.87,12},
{"j",-306.94,-621.99,53.84,12},
{"j",-265.41,-618.61,57.77,12},
{"j",-239.54,-621.35,59.11,12},
{"j",-210.99,-620.67,52.38,12},
{"j",-168.71,-614.17,57.41,12},
{"j",-130.58,-623.75,53.73,12},
{"j",-103.71,-615.66,66.05,12},
{"j",-67.85,-619.85,57.64,18.89},
{"j",-27.62,-619.31,50.68,51.49},
{"j",-3.03,-612.38,62.93,51.49},
{"j",36.3,-615.41,53.35,39.04},
{"j",62.57,-622.7,64.21,15.19},
{"j",104.58,-620.06,57.59,15.19},
{"j",143,-619.69,63.72,16.81},
{"j",163.29,-614.58,61.97,16.19},
{"j",208.3,-624.17,57.62,17.66},
{"none",232.66,-614.84,64.36,12.58},
{"none",272.39,-615.41,64.38,12},
{"none",312,-622.72,61.13,12},
{"none",340.47,-623.46,51.64,12},
{"none",372.58,-615.76,65.49,12.93},
{"none",413.79,-614.31,50.22,13.4},
{"none",435.7,-618.87,57.53,14.39},
{"none",480.81,-621.47,62.81,15.22},
{"none",504.78,-619.43,54.7,14.97},
{"none",539.72,-619.45,57.73,14.97},
{"none",577.99,-623.21,60.09,16.04},
{"none",618.92,-622.28,63.09,17.32},
{"none",647.02,-619.94,63.57,17.32},
{"none",680.93,-614.81,60.28,17.32},
{"none",715.39,-613.08,53.71,17.32},
{"none",-729.3,-593.14,59.22,12},
{"none",-697.79,-590.41,56.04,12},
{"none",-669.74,-588.76,62.83,12},
{"none",-625.26,-592.12,64.81,12},
{"none",-600.33,-585.95,62.6,12},
{"none",-557.96,-593.24,61.88,12},
{"none",-533.24,-586.37,59.27,12},
{"none",-488.59,-590.29,66.11,12},
{"none",-455.4,-596.34,49.41,12},
{"none",-430.32,-591.5,58.23,12},
{"none",-384.67,-593.75,56.94,12},
{"j",-352.72,-592.06,58.94,12},
{"j",-325.9,-586.41,57.1,12},
{"j",-291.34,-586.72,53.72,12},
{"j",-261.12,-594.16,63.3,12},
{"j",-218.57,-586.37,61.25,12},
{"j",-181.17,-591.92,63.52,12},
{"j",-156.13,-595.41,54.12,12},
{"j",-125.06,-596.48,49.97,12},
{"j",-87.55,-585.38,57.53,12},
{"j",-54.32,-593.83,52.14,49.86},
{"j",-16.89,-590.11,49.6,51.49},
{"j",23.37,-588.22,63.37,51.49},
{"j",53.01,-590.71,60.27,15.19},
{"j",90.37,-595.49,53.32,15.19},
{"j",125.03,-589.05,54.16,15.19},
{"j",158.22,-588.93,64.36,14.29},
{"j",185.01,-591.95,59.31,14.32},
{"none",225.39,-595.29,55.27,12.82},
{"none",253.49,-591.12,54.02,12.17},
{"none",283.95,-589.97,52.21,12},
{"none",317.28,-589.7,55.79,12},
{"none",362.46,-587.79,51.04,15.27},
{"none",384.32,-589.66,52.64,15.24},
{"none",427.82,-592.06,56.11,15.29},
{"none",458.52,-589.43,50.32,15.29},
{"none",490.84,-585.52,55.64,15.29},
{"none",524.76,-593.94,62.71,14.18},
{"none",557.43,-587.19,60.8,15.65},
{"none",596.42,-585.21,55.84,17.29},
{"none",628.72,-593.71,64.14,17.29},
{"none",668.93,-586.34,52.01,17.29},
{"none",699.66,-588.41,55.37,17.29},
{"none",-716.88,-560.82,64.02,12},
{"none",-684.45,-562.81,52.55,12},
{"none",-647.97,-568.3,60.37,12},
{"none",-606.06,-566.41,61.13,12},
{"none",-582.65,-561.56,53.83,12},
{"none",-549.53,-557.94,52.79,12},
{"none",-510.35,-558.44,57.15,12},
{"none",-477.42,-559.69,57.56,12},
{"none",-437.79,-566.48,57.48,12},
{"none",-408.02,-566,56.49,12},
{"none",-375.36,-559,55.69,12},
{"j",-341.71,-562.13,55.11,12},
{"j",-305.88,-561.21,62.84,12},
{"j",-278.91,-561.48,51.85,12},
{"j",-243.7,-558.86,49.57,12},
{"j",-208.73,-568.66,53.54,12},
{"j",-176.57,-565.95,54.64,12},
{"j",-137.43,-560.2,56.16,12},
{"j",-104.86,-558.57,62.58,12},
{"j",-65.87,-561.28,53.67,20.28},
{"j",-27.12,-561.51,62.56,39.57},
{"j",-0.88,-569.82,64.84,51.49},
{"j",35.47,-566.66,65.33,42.61},
{"j",65.2,-560.56,58.65,15.19},
{"j",95.5,-566.31,57.09,15.19},
{"none",141.78,-562.55,60.38,12.13},
{"none",164.76,-559.57,64.68,12},
{"none",200.52,-560.83,57.78,12},
{"none",239.19,-559.03,60.04,12},
{"none",273.78,-563.8,56.23,12},
{"none",301.78,-564.39,51.32,12},
{"none",345.42,-566.55,61.74,14.99},
{"none",377.84,-565.04,55.72,15.87},
{"none",411.41,-558.54,54.31,15.87},
{"none",445.9,-561.15,59.55,15.29},
{"none",469.27,-565.33,62.88,15.29},
{"none",507.04,-568.09,50.02,14.92},
{"none",549.39,-561.76,59.3,16.11},
{"none",572.87,-569.53,54.99,17.29},
{"none",614,-566.87,52.71,17.29},
{"none",652.7,-565.31,60.28,17.29},
{"none",679.35,-566.31,54.55,17.29},
{"none",717.9,-565.72,50.03,17.29},
{"none",-736.52,-534.09,59.1,12},
{"none",-702.27,-538.19,65.94,12},
{"none",-668.9,-538.69,59.89,12},
{"none",-634.64,-537.18,59.53,12},
{"none",-595.56,-540.21,61.6,12},
{"none",-563.93,-540.63,51.57,12},
{"none",-524.2,-539.14,56,12},
{"none",-487.94,-536.75,53.98,12},
{"none",-463.26,-542.05,52.9,12},
{"none",-431.03,-533.09,66.26,12},
{"none",-388.5,-532.43,60.52,12},
{"j",-352.18,-539.11,58.64,12},
{"j",-325.49,-534.77,57.85,12},
{"j",-293.84,-533.33,50.78,12},
{"j",-251.11,-536.81,58.43,12},
{"j",-218.92,-533.93,50.66,12.08},
{"j",-185.65,-541.1,59.45,12},
{"j",-154.4,-542.44,51.83,12},
{"j",-117.13,-537.81,61.13,12},
{"j",-81.36,-535.14,50.43,12},
{"j",-52.39,-532.77,49.53,12.82},
{"j",-15.48,-531.85,60.84,12.82},
{"j",14.47,-537.1,59.17,19.28},
{"j",47.58,-538.44,62.76,13.88},
{"none",80.67,-533.38,57.99,14.46},
{"none",120.07,-533.8,52.21,14.46},
{"none",146.22,-541.86,54.81,12},
{"none",189.21,-536.07,63.5,12},
{"none",214.09,-542.04,59.03,12},
{"none",248.77,-532.8,60.16,12},
{"none",292.15,-533.85,60.22,15.38},
{"none",329.01,-540.14,63.2,13.82},
{"none",363.87,-537.68,64.9,15.87},
{"none",386.68,-532.68,51.77,15.87},
{"none",429.85,-539.56,52.19,15.75},
{"none",455.74,-532.34,56.81,15.02},
{"none",496.16,-540.46,53.96,15.29},
{"none",520.92,-540.21,56.96,13.5},
{"none",558.01,-539.15,59.12,16.11},
{"none",597.23,-531.15,60.67,17.29},
{"none",629.02,-541.97,55.26,17.29},
{"none",668.51,-537.24,50.12,17.29},
{"none",699.78,-537.35,58.73,17.29},
{"none",-711.3,-514.12,55.83,12},
{"none",-676.2,-507.58,57.63,12},
{"none",-646.29,-510.36,52.35,12},
{"none",-611.34,-512.96,65.69,12},
{"none",-572.51,-505.7,58.43,12},
{"none",-539.64,-506.18,53.48,12},
{"none",-510.25,-512.35,65.27,12},
{"none",-481.97,-503.88,59.34,12},
{"none",-447.59,-510.42,59.51,12},
{"none",-406.15,-507.95,60.1,12},
{"j",-370.09,-510.43,51.34,12},
{"j",-345.27,-505.27,50.49,12},
{"j",-309.48,-509.54,57.48,27.23},
{"j",-272.94,-505.7,49.71,27.23},
{"j",-241.55,-512.72,63.67,27.23},
{"j",-209.72,-511.23,52.84,12.13},
{"j",-170.61,-508.8,66.07,12},
{"j",-135.53,-512.89,59.63,12},
{"j",-105.99,-510.76,57.98,12},
{"j",-64.02,-507.1,63.63,12},
{"j",-27.27,-511.52,57.61,12},
{"j",-4.86,-514.41,55.87,12},
{"j",29.56,-505.56,63.17,12},
{"none",74.93,-514.82,57.88,13.21},
{"none",99.45,-514.33,53.55,13.21},
{"none",132.27,-507.57,60.6,12.1},
{"none",165.65,-506.21,55.99,12},
{"none",197.96,-513.09,61.67,12},
{"none",233.44,-508.58,63.79,12},
{"none",268.16,-513.2,63.73,13.84},
{"none",308.75,-512.87,60.24,17.32},
{"none",337.84,-512.58,63.05,17.32},
{"none",375.48,-506.96,51.68,15.87},
{"none",411.27,-509.88,57.83,15.87},
{"none",448.96,-504.25,53.07,14.71},
{"none",476.79,-514.47,50.66,12.88},
{"none",516.25,-505.65,52.23,14.2},
{"none",549.07,-509.11,50.39,16.11},
{"none",582.8,-503.5,57.96,16.93},
{"none",605.21,-515.28,54.71,17.29},
{"none",647.47,-505.07,53.63,16.93},
{"none",681.05,-507.98,65.5,17.07},
{"none",718.68,-514.32,53.46,17.29},
{"none",-727.32,-484.42,63.15,12},
{"none",-699.08,-477.72,53.54,12},
{"none",-666.09,-478,66.01,12},
{"none",-626.13,-488.14,65.01,12},
{"none",-599.13,-483.74,58.06,12},
{"none",-558.84,-479.8,49.92,12},
{"none",-524.31,-481.35,56.92,12},
{"none",-494.4,-478.53,63.95,12},
{"none",-463.14,-480.79,65.13,12},
{"none",-421.17,-487.04,51.6,12},
{"none",-392.94,-483.13,57.6,12},
{"j",-350.33,-484.12,52.27,12},
{"j",-324.3,-486.54,60.52,13.16},
{"j",-282.93,-478.28,53.42,27.23},
{"j",-255.52,-484,51.57,27.23},
{"j",-226.08,-481.49,57.66,25.23},
{"j",-193.02,-476.44,56.62,12},
{"j",-149.63,-478.07,51.41,12},
{"j",-123.28,-483.88,55.6,12},
{"j",-82.8,-486.03,63.02,12},
{"j",-50.24,-478.07,56.43,12},
{"j",-19.48,-485.39,62.66,12},
{"j",10.43,-479.37,53.49,12},
{"none",56.74,-487.06,57.07,12},
{"none",84.05,-482.53,59.01,12},
{"none",114.09,-477.15,54.39,12},
{"none",147.44,-478.99,51.43,12.51},
{"none",187.41,-483.17,53.89,12.51},
{"none",221.94,-480.78,51.38,12},
{"none",256.19,-481.03,62.57,12},
{"none",282.52,-477.94,58.36,17.32},
{"none",328.02,-482.22,64.08,17.32},
{"none",351.41,-482.62,57.76,17.32},
{"none",389.62,-483.59,64.06,14.28},
{"none",427.19,-483.38,60.27,14.13},
{"none",454.87,-487.89,52.78,13.7},
{"none",486.76,-481.1,53.93,13.82},
{"none",522.84,-487.91,61.4,14.83},
{"none",555.06,-487.63,63.16,16.11},
{"none",592.17,-487.18,62.08,16.56},
{"none",626.72,-484.35,60.9,16.69},
{"none",663.94,-487.64,53.93,16.69},
{"none",701,-479.45,63.37,16.69},
{"none",-717.31,-452.39,61.82,12},
{"none",-675.95,-451.83,58.88,12},
{"none",-650.2,-453.75,57.45,12},
{"none",-612.07,-460.18,49.95,12},
{"none",-577.81,-451.01,66.13,12},
{"none",-548.87,-461.03,63.58,12},
{"none",-506.93,-451.28,66,12},
{"none",-482.49,-453.79,53.01,12},
{"none",-445.88,-455.55,64.75,12},
{"none",-413.47,-456.44,54.54,12},
{"j",-373.13,-457.81,54.99,12},
{"j",-334.92,-451.7,66.07,12},
{"j",-303.42,-456.27,52.99,27.23},
{"j",-270.37,-461.04,51.18,27.23},
{"j",-236.27,-454.83,64.21,27.23},
{"j",-199.22,-450.15,51.5,12},
{"j",-173.08,-455.27,54.95,12},
{"j",-133.98,-453.98,54.42,12},
{"j",-106.46,-453.9,51.08,12},
{"j",-62.11,-450.26,55.88,12},
{"j",-32.69,-451.9,63.8,12},
{"j",-0.32,-451.55,63.8,12.52},
{"none",27.38,-456.34,63.11,12.37},
{"none",66.08,-455.3,65.38,12},
{"none",106.54,-455.4,52.54,12},
{"none",134.69,-453.86,55.75,12.51},
{"none",171.91,-453.36,64.16,12.51},
{"none",197.53,-456.16,54.77,12.51},
{"none",237.39,-453.07,54.53,12},
{"none",271.3,-460.72,64.87,15},
{"none",306.73,-459.35,65.64,17.32},
{"none",340.09,-459.9,51.35,17.32},
{"none",374.79,-452.27,60.19,14.66},
{"none",401.45,-454.09,53.36,13.21},
{"none",438.18,-454.89,53.88,12},
{"none",475.32,-451.03,60.59,15.84},
{"none",507.75,-457.86,50.21,16.28},
{"none",539.41,-460.01,49.64,16.28},
{"none",582.53,-457.63,60.56,16.09},
{"none",616.73,-453.58,60.43,16.3},
{"none",643.98,-459.22,55.76,16.69},
{"none",683.9,-450.22,52.92,16.18},
{"none",712.84,-458.44,51.39,16.69},
{"none",-725.2,-424.49,57.83,12},
{"none",-690.05,-428.78,60.4,12},
{"none",-666.87,-429.98,61.85,12},
{"none",-624.94,-427.16,55.56,12},
{"none",-598.73,-433.86,57.68,12},
{"none",-563.94,-422.53,54.75,12},
{"none",-533.89,-426.73,50.65,12},
{"none",-488.18,-424.54,65.1,12},
{"none",-456.81,-426.42,63.97,12},
{"none",-426.7,-426.4,60.26,12},
{"none",-390.17,-427.86,64.12,12},
{"j",-357.78,-431.14,59.8,13.99},
{"j",-324.47,-430.92,53,13.99},
{"j",-284.38,-424.74,51.74,20.43},
{"j",-258.08,-429.82,50.11,25.41},
{"j",-227.15,-422.27,52.6,14.7},
{"n",-190.57,-429.38,60.67,12},
{"n",-158.34,-429.38,63.58,12},
{"n",-125.37,-421.97,54.79,12},
{"n",-89.27,-428.4,65.27,12},
{"n",-56.49,-426.15,50.67,12},
{"n",-16.08,-429.14,54.87,12},
{"n",18.75,-429.95,60.96,12.52},
{"none",57.86,-430.65,49.34,12.52},
{"none",90.9,-433.22,51.83,12},
{"none",119.37,-425.37,62.33,12},
{"none",152.69,-425,51.54,12.51},
{"none",180.36,-431.01,55.87,12.51},
{"none",220.14,-422.64,51.92,12},
{"none",251.67,-423.21,60.02,12},
{"none",285.65,-427.38,53.16,15},
{"none",320.26,-429.82,50.93,16.15},
{"none",353.34,-430.37,63.05,16.15},
{"none",392.13,-424.31,51.83,13.68},
{"none",423.51,-429.33,52.83,12},
{"none",456.9,-430.84,54.72,13.82},
{"none",499.81,-424.04,61.4,16.33},
{"none",529.39,-428.37,60.4,16.33},
{"none",560.6,-432.09,55.62,16.33},
{"none",598.45,-425.68,57.5,15.08},
{"none",626.75,-422.97,59.11,12.63},
{"none",660.36,-425.89,63.18,12.74},
{"none",694.08,-429.89,60.29,13.04},
{"none",-715.49,-405.9,52.05,12},
{"none",-685.06,-405.94,50.71,12},
{"none",-645.6,-400.23,56.05,12},
{"none",-608.12,-398.93,54.56,12},
{"none",-578.75,-401.15,50.53,12},
{"none",-548.87,-405.44,59.46,12},
{"none",-516.22,-396.93,54.73,12},
{"none",-479.28,-402.51,53.75,12},
{"none",-440.43,-397.41,63.33,12},
{"none",-413.68,-402.47,50.05,13.39},
{"n",-371.41,-401.23,58.8,18.46},
{"n",-343.81,-406.3,56.96,18.21},
{"n",-311.63,-398.95,57.86,18.46},
{"n",-267.38,-401.1,59,12},
{"n",-233.35,-405.61,53.73,12},
{"n",-210.68,-397.66,59.6,12},
{"n",-166.59,-402.32,55.9,12},
{"n",-139.15,-405.76,55.42,12},
{"n",-96.14,-398.81,50.14,12},
{"n",-68.44,-394.75,51.97,12},
{"n",-27.12,-404.2,53.87,12},
{"n",5.76,-400.72,55.91,13.54},
{"n",29.68,-401.76,65.31,13.54},
{"none",62.56,-403.12,52.54,13.37},
{"none",105.99,-405.4,65.57,12},
{"none",136.25,-395.53,57.48,12},
{"none",174.12,-396.13,59.2,13.94},
{"none",207.04,-402.49,60.53,13.94},
{"none",231.22,-397.07,60.62,13.94},
{"none",271.04,-400.81,53.62,12.13},
{"none",301.72,-395.74,49.4,13.96},
{"none",342.84,-395.79,59.99,13.96},
{"none",376.85,-404.56,65.76,13.94},
{"none",410.98,-398.27,54.36,14.85},
{"none",438.29,-398.7,63.46,14.85},
{"none",482.7,-397.15,57.06,16.08},
{"none",513.29,-400.29,51.62,16.33},
{"none",542.88,-403.51,50.22,16.33},
{"none",574.94,-398.29,51.7,15.79},
{"none",618.83,-403.89,64.52,12.57},
{"none",648.19,-397.2,58.79,12},
{"none",677.37,-395.02,55.69,12},
{"none",710.63,-399.59,53.4,12},
{"none",-736.71,-368.88,63.56,12},
{"none",-702.66,-375.8,54.16,12},
{"none",-665.55,-373.38,62.18,12},
{"none",-633.62,-369.51,59.81,12},
{"none",-595.49,-371.03,50.78,12},
{"none",-557.66,-372.72,60.46,12},
{"none",-523.6,-370.47,61.37,12},
{"none",-498.59,-377.35,51.29,12},
{"none",-457.33,-375.79,50.44,12},
{"n",-419.32,-369.61,55.32,12},
{"n",-387.06,-371.3,59.65,17.93},
{"n",-361.99,-369.27,49.9,18.46},
{"n",-322.13,-375.74,60.72,18.46},
{"n",-292.31,-378.29,51,16.79},
{"n",-261.95,-368.41,54.46,13.05},
{"n",-215.17,-377.75,61.69,12},
{"n",-189.41,-373.46,62.29,12},
{"n",-148.81,-371.53,60.65,12},
{"n",-113.89,-368.91,61.3,12},
{"n",-90.79,-374.87,50.19,12},
{"n",-55.26,-374.7,50,12},
{"n",-21.87,-373.71,51.7,13.72},
{"n",12.57,-373.79,64.87,16.23},
{"n",50.15,-370.5,52.04,16.23},
{"none",87.83,-372.8,55.19,13.49},
{"none",119.65,-374.54,49.96,13.79},
{"none",154.96,-375.65,59.22,13.79},
{"none",182.97,-378.29,62.34,13.94},
{"none",220.3,-376.31,61.82,13.94},
{"none",249.35,-372.69,59.11,13.77},
{"none",286.5,-373.51,50.12,12},
{"none",324.38,-375.6,60.71,12},
{"none",355.58,-373.81,63.02,12},
{"none",387.62,-369.29,54.87,17.46},
{"none",423.97,-368.85,58.36,18.28},
{"none",460.03,-374.23,63.41,18.1},
{"none",493.44,-370.63,59.65,17.15},
{"none",531.78,-376.12,65.29,16.33},
{"none",557.79,-368.62,50.92,15.54},
{"none",589.84,-369.44,64.81,15.08},
{"none",625.32,-371.97,60.33,12},
{"none",669.95,-376.81,52.66,12},
{"none",692.32,-370.9,61.12,12},
{"none",-714.05,-341.68,64.86,12},
{"none",-683.83,-347.48,64.07,12},
{"none",-652.44,-349.29,61.75,12},
{"none",-614.93,-348.06,52.72,12},
{"none",-583.31,-345.76,63.88,12},
{"none",-543.07,-345.83,60.51,12},
{"none",-509.76,-341.96,63.62,12},
{"none",-479.15,-348.99,59.31,12},
{"none",-447.12,-346.76,56.94,12},
{"n",-405.3,-351.26,49.72,15.49},
{"n",-369.1,-345.16,61.48,18.46},
{"n",-333.54,-346.18,63.77,18.46},
{"n",-312.09,-345.34,58.37,18.46},
{"n",-265.67,-351.86,59.38,14.27},
{"n",-243.01,-340.32,60.2,14.27},
{"n",-206.78,-340.66,57.95,14.12},
{"n",-163.25,-350.12,59.61,12},
{"n",-138.09,-349.61,49.78,12},
{"n",-103.69,-340.92,60.86,12},
{"n",-64.6,-345.62,63.55,15.31},
{"n",-33.82,-352.12,52.81,15.51},
{"n",3.51,-344.57,52.98,16.23},
{"n",35.68,-349.36,53.21,16.23},
{"n",66.35,-349.13,56.44,16.23},
{"none",103.85,-344.15,49.79,14.82},
{"none",130.34,-340.53,63.51,14.82},
{"none",175.06,-349.69,64.6,14.82},
{"none",200.96,-346.54,53.21,13.94},
{"none",240.51,-351.51,54.46,13.94},
{"none",277.03,-341.15,49.57,13.19},
{"none",305.88,-347.66,59.73,12.23},
{"none",336.45,-350.04,50.07,12},
{"none",377.9,-349.6,51.21,17.13},
{"none",405.82,-344.66,60.42,19.97},
{"none",441.5,-351.32,62.86,19.91},
{"none",477.81,-346.38,60.5,18.77},
{"none",509.86,-348.68,53.45,15.03},
{"none",549.6,-345.15,59.88,13.95},
{"none",584.72,-347.16,59.27,12.52},
{"none",611.59,-350.74,63.61,12},
{"none",643.24,-340.29,52.11,12},
{"none",683.36,-345.35,58.65,12},
{"none",715.31,-346.39,55.89,12},
{"none",-735.21,-317.32,52.31,12},
{"none",-702.76,-322.99,50.81,12},
{"none",-668.94,-318.52,64.83,12},
{"none",-629.24,-316.72,62.06,12},
{"none",-592.05,-314.99,51.63,12},
{"none",-563.87,-321.72,64.04,12},
{"none",-528.8,-322.98,66.16,12},
{"none",-500,-319.46,56.85,12},
{"none",-459.4,-319.55,53.34,12},
{"none",-428.42,-314.49,60.81,12},
{"n",-387.68,-318.29,53.93,16.96},
{"n",-352.41,-313.89,63.21,16.74},
{"n",-321.7,-317.37,57.51,16.96},
{"n",-284.76,-316.63,59.54,14.27},
{"n",-255.71,-322.73,65.62,14.27},
{"n",-225.33,-317.17,58.6,14.27},
{"n",-184.12,-319.19,56.77,12.37},
{"n",-146.03,-322.05,52.54,12.37},
{"n",-125.94,-323.63,61.73,12.37},
{"n",-91.31,-315.9,64.85,15.38},
{"n",-47.94,-320.97,59.3,15.39},
{"n",-19.87,-322.99,53.64,15.96},
{"n",15.9,-315.73,58.97,16.23},
{"n",57.72,-317.75,60.56,16.23},
{"n",89.84,-315.71,65.42,15.16},
{"n",115.42,-324.28,59.31,15.16},
{"none",156.32,-324.91,64.38,15.16},
{"none",191.79,-324.19,62.37,13.6},
{"none",218.03,-314.48,53.57,14.17},
{"none",259.75,-319.33,60.42,13.86},
{"none",283.04,-314.85,60.21,13.86},
{"none",327.39,-321.39,62.73,13.52},
{"none",360.3,-318.75,51.17,12.71},
{"none",391.68,-317.69,50.99,19.9},
{"none",427.55,-318.31,62.29,19.97},
{"none",464.21,-318.31,58.48,19.97},
{"none",494.31,-317.29,51.7,16.63},
{"none",531.41,-315.87,56.67,12.96},
{"none",565.77,-322.24,53.94,12.55},
{"none",592.91,-323.17,64.02,12.55},
{"none",635.93,-318.77,52.62,12.07},
{"none",659.28,-315.35,60.3,12.07},
{"none",699.11,-318.23,51.89,12.07},
{"none",-708.15,-287.43,58.23,12},
{"none",-673.11,-292.65,60.55,12},
{"none",-652.81,-287.27,64.88,12},
{"none",-605.09,-295.17,58.23,12},
{"none",-580.29,-286.07,56.9,12},
{"none",-548.96,-296.58,61.88,12},
{"none",-508.1,-291.98,54.98,12},
{"none",-473.52,-293.66,53.87,12},
{"none",-440.45,-285.88,52.99,12},
{"n",-408.43,-288.17,62.72,12},
{"n",-378.03,-288.01,64.13,13.77},
{"n",-346.63,-293.5,53.75,14.71},
{"n",-309.19,-295.55,56.27,15.16},
{"n",-268.04,-297.26,65.41,14.27},
{"n",-244,-292.99,50.56,14.27},
{"n",-204.05,-290.42,52.08,14.12},
{"n",-163.06,-296.31,64.29,12.49},
{"n",-139.34,-286.1,50.97,14.75},
{"n",-101.69,-294.39,52.16,18.43},
{"n",-62.48,-287.02,53.17,18.45},
{"n",-36.54,-287.55,63.05,18.45},
{"n",1.65,-297.16,56.84,16.23},
{"n",30.79,-287.38,65.07,17.73},
{"n",61.62,-292.62,65.49,16.18},
{"none",101.43,-287.51,53.23,15.16},
{"none",135.96,-291.55,60.16,15.16},
{"none",172.84,-287.57,57.31,14.82},
{"none",200.67,-287.19,60.83,15.44},
{"none",239.46,-297.43,58.58,14.43},
{"none",278.96,-288.1,57.67,13.86},
{"none",302.54,-296.36,57.58,13.86},
{"none",338.72,-287.26,58.5,12.82},
{"none",374.4,-297.47,58.22,17.32},
{"none",409.26,-290.97,50.36,19.97},
{"none",435.76,-290.79,64.3,19.97},
{"none",478.71,-292.36,66.17,18.77},
{"none",515.43,-295.16,55.62,14.19},
{"none",546.96,-293.68,52.32,12.55},
{"none",583.16,-295.06,54.94,12.55},
{"none",619,-293.63,59.19,12.07},
{"none",648.38,-294.51,63.29,12.07},
{"none",674.34,-286.08,61.7,12.07},
{"none",714.85,-287.38,51.38,12.07},
{"none",-727.95,-268.99,59.08,12},
{"none",-693.4,-262.02,58.99,12},
{"none",-658.54,-263.26,52.11,12},
{"none",-634.62,-270.32,65.88,12},
{"none",-597.74,-263.53,66.13,12},
{"none",-556.07,-259.41,53.62,12},
{"none",-525.4,-264.39,63.4,12},
{"none",-493.15,-261.75,65.49,12},
{"none",-461.68,-269.94,56.32,12},
{"none",-423.59,-270.48,56.18,12},
{"n",-386.97,-266.21,50.51,12},
{"n",-358.35,-263.15,55.23,12},
{"n",-327.57,-265.68,59.87,12},
{"n",-291.84,-263.61,52.82,12.56},
{"n",-258.88,-263.5,51.77,14.12},
{"n",-220.37,-261.27,57.54,14.02},
{"n",-183.99,-263.74,59.28,12.49},
{"n",-155.75,-259.57,52.92,14.11},
{"n",-113.32,-260.63,52.59,18.25},
{"n",-79.5,-258.9,65.57,18.45},
{"n",-44.45,-264.72,54.45,19.13},
{"n",-23.44,-264.3,54.9,19.13},
{"n",16.82,-264.72,55,19.13},
{"n",48.9,-264.85,50.96,18.33},
{"none",83.67,-260.44,54.83,15.16},
{"none",114.11,-268.99,51.04,15.16},
{"none",159.96,-258.7,57.81,15.16},
{"none",183.24,-267.58,63.08,15.44},
{"none",224.14,-261.46,65.96,15.44},
{"none",248.23,-258.99,54.69,15.44},
{"none",289.2,-263.73,55.67,13.86},
{"none",323.71,-264.76,60.33,13.52},
{"none",358.47,-268.78,51.58,12},
{"none",388.96,-262.95,55.29,18.84},
{"none",420.88,-260.2,64.97,19.17},
{"none",459.24,-268.19,65.64,19.61},
{"none",492.15,-269.3,65.65,17.3},
{"none",523.53,-265.02,55.75,12.55},
{"none",567.03,-264.95,61.49,12.55},
{"none",594.91,-264.12,62.55,12.55},
{"none",634.98,-268.4,56.17,12.17},
{"none",663.52,-266.26,62.05,12.17},
{"none",692.63,-266.03,49.8,12.17},
{"none",-717.99,-238.6,60.48,12},
{"none",-685.24,-236.62,63.97,12},
{"none",-642.94,-232.2,53.89,12},
{"none",-616.11,-237.42,52.67,12},
{"none",-583.86,-243.26,52.85,12},
{"none",-543.06,-234.84,51.39,12},
{"none",-505.13,-241.97,66.1,12},
{"none",-477.96,-242.18,53.13,12},
{"none",-437.86,-234.14,51.04,12},
{"none",-409.58,-237.57,53.58,12},
{"n",-375.85,-239.05,65.61,12},
{"n",-337.68,-241.62,58.66,12},
{"n",-304.03,-238.91,64.75,12},
{"n",-269.37,-232.06,58.13,12},
{"n",-244.62,-241.65,49.31,12.14},
{"n",-205.29,-239,56.83,12.49},
{"n",-168.92,-233.4,65.96,13.85},
{"n",-138.78,-232.25,61.29,14.9},
{"n",-104.31,-236.92,52.37,18.45},
{"n",-63.38,-236.92,60.18,18.45},
{"n",-27.71,-238.85,52.66,19.13},
{"n",-6.64,-239,65.79,19.13},
{"none",29.69,-237.33,63.93,19.13},
{"none",72.9,-240.34,63.5,15.41},
{"none",103.71,-241.19,57.49,14.8},
{"none",142.27,-232.27,53.39,13.48},
{"none",169.29,-238.01,59.37,14.69},
{"none",206.65,-240.69,54.45,15.44},
{"none",242.55,-243.28,55.23,15.44},
{"none",271.89,-239.21,54.9,14.73},
{"none",306.2,-241.91,51.51,12.23},
{"none",343.63,-238.24,57.6,12},
{"none",367.16,-231.75,59.52,12},
{"none",406.55,-241.03,53.35,15.02},
{"none",445.63,-243.39,63.93,15.49},
{"none",471.98,-240.2,61.12,14.47},
{"none",504.59,-232.05,58.48,12},
{"none",545.34,-234.15,49.96,13.34},
{"none",578.51,-231.94,50.23,13.42},
{"none",618.6,-238.35,51.65,13.07},
{"none",652.93,-240.43,57.39,12.17},
{"none",677.78,-234.18,54.54,12.17},
{"none",712.19,-237.07,60.31,12.17},
{"none",-733.45,-211.34,64.6,12},
{"none",-700,-211.89,57.03,12},
{"none",-668.05,-207.04,52.26,12},
{"none",-623.58,-208.78,50.97,12},
{"none",-588.48,-213.76,63.26,12},
{"none",-561.26,-208.7,64.49,12},
{"none",-523.57,-206.12,50.16,12},
{"none",-495.09,-211.11,54.2,12},
{"none",-457.11,-204.31,60.59,12},
{"none",-427.95,-210.89,50.13,12},
{"n",-387.88,-211.87,49.49,12},
{"n",-350.71,-205.77,53.86,12},
{"n",-317.89,-213.37,61.98,12},
{"n",-286.18,-209.79,50.42,12},
{"n",-257.7,-207.1,57.71,12},
{"n",-218.8,-212.71,54.65,13.71},
{"n",-181.89,-211.11,49.68,13.83},
{"n",-151.19,-214.62,56.21,14.11},
{"n",-122.49,-204.55,60.46,16.73},
{"n",-86.27,-211.54,62.35,18.27},
{"n",-47.63,-212.96,55.3,19.13},
{"none",-15.22,-206.97,60.54,19.13},
{"none",19.34,-206.88,50.46,19.13},
{"none",57.7,-211.32,63.27,17.01},
{"none",87.79,-204.61,61.52,12.49},
{"none",120.22,-209.79,65.23,12},
{"none",159.23,-206.88,54.86,14.67},
{"none",189.54,-209.55,64.49,15.44},
{"none",216.96,-209.26,57.62,15.44},
{"none",260.18,-205.6,52.28,15.33},
{"none",294.76,-215.98,57.02,13.15},
{"none",328.73,-211.14,56.91,13.26},
{"none",363.48,-209.95,61.21,12.49},
{"none",385.79,-212.51,65.79,12},
{"none",423.42,-214.19,62.28,12},
{"none",463.18,-214.65,52.52,12},
{"none",490.71,-208,52.85,13.6},
{"none",529.2,-214.47,63.03,13.1},
{"none",559.77,-211.26,59.98,13.71},
{"none",589.16,-208.07,49.69,13.71},
{"none",622.37,-208.3,57.38,13.71},
{"none",665.72,-205.93,53.3,12.17},
{"none",692.64,-206.32,51.62,12.17},
{"none",-709.32,-181.38,49.47,12},
{"none",-676.99,-187.91,61.72,12},
{"none",-648.04,-188.4,58,12},
{"none",-616.91,-180.12,51.5,12},
{"none",-575.03,-181.7,49.33,12},
{"none",-549.18,-186.04,58.64,12},
{"none",-514.91,-181.64,65.73,12},
{"none",-471.06,-188.76,51.19,12},
{"none",-437.14,-181.1,61.45,12},
{"d",-403.99,-184.37,63.33,12},
{"d",-377.5,-181.77,59.69,12},
{"d",-337.89,-181.44,56.73,12},
{"n",-306.98,-186.18,56.66,12},
{"d",-278.86,-179.13,53.13,12},
{"n",-238.07,-179.11,51.3,13.79},
{"n",-209.44,-186.68,57.81,14.31},
{"n",-176.77,-185.3,54.94,14.4},
{"n",-141.26,-187.63,57.96,13.98},
{"n",-96.34,-186.03,56.89,16.79},
{"none",-68.82,-183.35,61.91,16.99},
{"none",-35.82,-180.07,66.11,18.78},
{"none",5.8,-178.51,51.44,18.31},
{"none",38.62,-187.66,51.63,18.96},
{"none",63.24,-178.39,51.5,27.82},
{"none",105.07,-178.77,56.72,32.79},
{"none",139.96,-188.17,55.05,13.48},
{"none",174.33,-184.26,65.81,14.35},
{"none",197.24,-184.92,50.6,14.35},
{"none",241.12,-183.56,58.86,15.64},
{"none",271.98,-177.33,62.63,16.89},
{"none",309.34,-179.56,63.27,28.09},
{"none",346.14,-180.45,51.18,36.62},
{"none",368.62,-184.5,50.68,31.87},
{"none",405.4,-179.14,60.63,16.96},
{"none",436.3,-187.93,51.19,12.58},
{"none",474.75,-179.17,54.05,14.07},
{"none",515.64,-177.5,52.89,15.71},
{"none",542.14,-187.05,65.02,15.71},
{"none",580.67,-187.17,61.31,14.72},
{"none",608.08,-186.95,63.94,13.71},
{"none",643.95,-183.02,50.89,12.42},
{"none",677.68,-185.43,51.83,12.01},
{"none",720.06,-188.77,61.71,12},
{"none",-731.46,-151.7,60.13,12},
{"none",-690.1,-153.08,53.17,12},
{"none",-667.35,-161.79,58.53,12},
{"none",-627.99,-156.7,62.97,12},
{"none",-597.9,-159.12,62.17,12},
{"none",-560.65,-157.82,54.99,12},
{"none",-525.09,-154.73,51.99,12},
{"none",-490.79,-155.88,52.07,12},
{"none",-459.47,-152.31,57.28,12},
{"none",-427.3,-155.18,54.06,12},
{"d",-393.46,-150.03,56.67,12},
{"d",-362.03,-159.18,62.09,12},
{"d",-326.82,-156.98,57.96,12},
{"d",-288.98,-159.94,59.79,12},
{"d",-253.66,-150.6,49.41,12},
{"d",-224.38,-160.44,50.29,14.4},
{"n",-181.13,-159.23,56.2,15.14},
{"n",-152.37,-161.01,54.14,15.14},
{"n",-118.76,-153.64,50.94,12.83},
{"none",-84.32,-150.71,58.46,12.44},
{"none",-48.01,-158.63,58.03,15.47},
{"none",-13.39,-153.72,61.42,23.21},
{"none",12.68,-150.73,58.82,28.67},
{"none",48.59,-159.13,51.43,52.78},
{"v",82.12,-158.76,62.81,52.78},
{"none",114.93,-161.42,62.94,52.78},
{"none",151.09,-159.68,54.24,39.15},
{"none",186.36,-156.35,63.81,12},
{"none",221.82,-159.79,61.4,14.11},
{"none",256.87,-150.8,52.04,16.97},
{"none",289.58,-151.8,56.01,17.81},
{"none",323.1,-157.88,62.74,49.25},
{"none",355.55,-159.62,62.34,49.25},
{"none",388.64,-158.23,61.8,49.25},
{"none",422.09,-156.96,65.31,15.57},
{"none",458.7,-159.37,52.75,15.57},
{"none",491.36,-157.71,62.19,15.71},
{"none",524.26,-156.29,58.36,16.03},
{"none",559.27,-159.08,64.48,15.78},
{"none",595.17,-157.22,63.57,15.78},
{"none",625.07,-152.25,60.98,15.05},
{"none",660.39,-156.93,50.73,12.6},
{"none",703.66,-155.82,55.37,12.6},
{"none",-708,-128.2,57.43,12},
{"none",-681.17,-132.85,53.87,12},
{"none",-641.57,-125.56,54.79,12},
{"none",-618.57,-128.04,49.35,12},
{"none",-581.32,-124.33,52,12},
{"none",-541.95,-129.9,65.92,12},
{"none",-508.83,-124.25,50.7,12},
{"d",-482.05,-127.13,65.16,12},
{"d",-445.91,-131.49,59.99,12},
{"d",-401.32,-130.23,52.97,12},
{"d",-380.99,-133.95,56.42,12},
{"d",-336.79,-123.72,52.09,12},
{"d",-299.6,-131.91,62.98,12},
{"d",-271.59,-123.89,58.43,12},
{"d",-238.91,-127.89,50.08,13.79},
{"d",-208.07,-125.63,52.5,15.14},
{"d",-163.7,-132.59,51.37,15.14},
{"d",-130.34,-130.46,64.94,14.6},
{"d",-103.85,-132.03,51.62,12.85},
{"none",-66.87,-126.15,56.89,14.88},
{"none",-36.25,-127.58,52.55,50.41},
{"none",-0.85,-134.29,62.75,51.44},
{"none",27.42,-127.55,60,51.44},
{"v",63.02,-125.09,52.84,52.78},
{"v",102.97,-129.67,51.17,52.78},
{"v",142.48,-129.85,60.66,39.15},
{"v",175.73,-125.4,61.43,37.81},
{"none",203.81,-133.68,50.12,14.89},
{"none",231.56,-127.66,66.01,15.87},
{"none",270.78,-130.5,62.02,17.81},
{"none",309.86,-129.05,52.46,28.09},
{"none",344.79,-131.65,63.91,49.25},
{"none",375.46,-124.61,54.49,49.25},
{"none",404.47,-125.16,63.68,45.59},
{"none",444.93,-130.23,52.43,15.57},
{"none",481.58,-127.56,56.1,14.57},
{"none",516.82,-123.69,50.51,15.98},
{"none",540.09,-126.5,60.95,16.03},
{"none",581.24,-124.35,58.31,16.03},
{"none",617.55,-132.44,61.97,15.74},
{"none",651.03,-127.61,59.69,12.76},
{"none",686.21,-130.26,66.25,12.6},
{"none",710.56,-125.83,54.74,12.6},
{"none",-729.94,-99.21,51.52,12},
{"none",-695.13,-104.63,55.83,12},
{"none",-665.86,-100.38,61.89,12},
{"none",-631.71,-98.11,54.66,12},
{"none",-599.98,-103.47,49.89,12},
{"none",-563.04,-96.2,59.52,12},
{"d",-527.65,-98.92,53.93,12},
{"d",-494.11,-100.88,66.14,12},
{"d",-453.09,-105.75,65.53,12},
{"d",-424.63,-102.99,60.67,12},
{"d",-391.37,-97.62,53.63,12},
{"d",-360.46,-97.87,49.41,12},
{"d",-318,-98.9,57.63,12},
{"d",-285.78,-101.22,52.27,12},
{"d",-261.21,-102.65,63.61,12},
{"d",-215.77,-107.16,54.46,15.14},
{"d",-181.43,-101.19,57.2,15.14},
{"d",-154.06,-106.64,59.05,15.14},
{"d",-123.68,-102.51,49.82,16.03},
{"d",-87.39,-103.62,60.58,18.65},
{"none",-55.9,-96.69,63.3,47.72},
{"i",-22.58,-98.92,49.71,51.44},
{"i",22.62,-100.5,64.07,51.44},
{"v",53.24,-107.36,63.71,52.78},
{"v",84.56,-99.7,62.75,52.78},
{"v",123.85,-100.59,57.02,42.99},
{"v",152.61,-96.73,49.67,39.15},
{"v",188.23,-104.14,63.77,14.76},
{"none",220.79,-102.33,64.06,15.87},
{"none",253.17,-102.42,61.88,17.01},
{"none",282.49,-104.26,57.08,17.81},
{"none",317.45,-97.54,51.07,44.4},
{"none",362.3,-98.4,65.23,49.25},
{"none",387.08,-97.54,62.77,49.25},
{"none",428.73,-103.94,53.17,17.41},
{"none",453.16,-105.21,59.74,15.57},
{"none",494.09,-101.55,50.34,14.57},
{"none",523.04,-102.64,65.8,16.03},
{"none",555.09,-97.98,50.23,16.03},
{"none",598.12,-105.66,60.5,16.03},
{"none",630.83,-103.34,57.57,14.55},
{"none",656.49,-96.32,63.87,12.68},
{"none",697.64,-104.16,51.91,12.6},
{"none",-714.9,-76.02,61.67,12},
{"none",-675.51,-77.8,58.87,12},
{"none",-651.08,-73.09,50.43,12},
{"none",-611.34,-70.69,55.4,12},
{"none",-577.9,-72.38,54.75,12},
{"d",-546.45,-69.64,62.75,12},
{"d",-510.28,-69.28,62.89,12},
{"d",-469.58,-70.22,58.24,12},
{"d",-443.87,-70.58,59.34,12},
{"d",-401.7,-77.69,59.4,12},
{"d",-374.28,-76.34,60.57,12},
{"d",-343.39,-77.51,56.29,12},
{"d",-308.42,-79.52,53.96,12},
{"d",-266.28,-68.59,59.62,12},
{"d",-237.45,-68.98,60.55,12},
{"d",-198.96,-70.95,49.56,12.79},
{"d",-170.55,-71.38,56.94,12.79},
{"d",-139.86,-78.98,54.97,15.58},
{"d",-106.1,-71.66,60.07,17},
{"i",-70.05,-78.44,64.53,51.92},
{"i",-30.67,-77.92,56.37,51.92},
{"i",-4.51,-78.33,58.36,51.92},
{"i",37.13,-75.22,65.28,51.44},
{"v",63.63,-78.82,58.14,50.09},
{"v",99.64,-71.93,52.23,50.09},
{"v",139.97,-75.6,50.67,38.22},
{"v",166.99,-73.8,59.81,38.22},
{"v",207.36,-79.34,52.19,34.63},
{"none",241.62,-74.92,51.96,15.87},
{"none",271.93,-74.37,64.83,17.81},
{"none",302.36,-73.67,52.58,23.63},
{"none",335.28,-71.39,52.17,45.59},
{"none",374.49,-73.67,53.2,45.59},
{"none",407.95,-72.44,51.53,45.59},
{"none",435.89,-68.56,58.57,13.33},
{"none",474.05,-74.77,56.45,14},
{"none",505.91,-79.15,50.49,13.33},
{"none",539.65,-78.96,52.17,16.03},
{"none",580.51,-70.6,57.01,15.88},
{"none",610.19,-77.2,65.14,15.88},
{"none",650.84,-78.35,52.65,12},
{"none",682.55,-78.95,62.67,12},
{"none",707.19,-79.2,52.78,12},
{"none",-737.97,-48.43,61.84,12},
{"none",-694.32,-52.72,57.27,12},
{"none",-666.04,-47.71,62.33,12},
{"none",-625.45,-43.74,49.79,12},
{"none",-600.03,-51.02,64.12,12},
{"none",-561.3,-52.22,56.88,12},
{"d",-533.6,-43.15,54.28,12},
{"d",-498.56,-49.94,61.57,12},
{"d",-458.11,-47.73,52.5,12},
{"d",-422.79,-50.49,50.76,12},
{"d",-384.55,-49.67,52.02,12},
{"d",-361.39,-43.91,51.55,12},
{"d",-323.51,-48.24,53.1,12},
{"d",-292.08,-41.27,60.69,16.91},
{"d",-256.23,-45.26,65.15,12},
{"d",-217.6,-51.33,56.14,12},
{"d",-192.71,-44.49,62.7,16.22},
{"d",-148.53,-43.37,61.94,15.62},
{"d",-119.57,-41.52,66.05,16.88},
{"i",-89.03,-52.28,64.81,34.61},
{"i",-57.17,-52.73,62.07,51.92},
{"i",-18.21,-48.05,56.1,51.92},
{"i",21.17,-51.37,53.72,50.41},
{"i",49.85,-45.68,61.92,24.33},
{"v",88.25,-51.31,56.25,22.9},
{"v",123.28,-51.86,49.93,31.52},
{"v",157.72,-44.73,60.46,38.22},
{"v",189.53,-46.44,51.03,45.17},
{"v",222.31,-45.77,65.61,45.17},
{"none",253,-48.43,58.56,36.22},
{"none",283.48,-41.68,62.11,17.76},
{"none",318.3,-49.49,61.81,23.63},
{"e",350.55,-45.03,58.92,30.07},
{"e",387.44,-51.59,65.03,31.32},
{"e",419.74,-43.12,60.05,23.38},
{"none",459.5,-52.74,56.96,12},
{"none",495.26,-44.98,63.71,12},
{"none",524.57,-50.77,55.38,12.29},
{"none",566.76,-41.74,53.06,15.88},
{"none",596.47,-51.3,56.91,15.88},
{"none",632.86,-52.65,55.57,13.31},
{"none",657.87,-52.44,50.52,12},
{"none",691.1,-45.79,54.8,12},
{"none",-718.66,-24.34,66.04,12},
{"none",-682.65,-20.3,52.71,12},
{"none",-645.54,-22.38,58.94,12},
{"none",-615.54,-16.58,54.23,12},
{"none",-573.36,-20.47,61.4,12},
{"d",-537.58,-23.24,59.91,12},
{"d",-510.78,-24.43,57.98,12},
{"d",-470.57,-18.03,65.3,12},
{"d",-444.33,-23.38,51.9,12},
{"d",-404.31,-15.25,50.55,12},
{"d",-374.54,-16.2,56.51,12.1},
{"d",-345.88,-21,60.43,13.88},
{"d",-309.7,-21.77,49.64,16.91},
{"d",-266.69,-18.03,57.81,17.06},
{"d",-241.02,-22.78,51.77,21},
{"d",-208.6,-15.95,53.75,34.01},
{"d",-167.66,-14.43,57,38.45},
{"d",-138.34,-24.54,56.38,38.79},
{"w",-104.84,-16.89,59.35,38.79},
{"i",-69.36,-20.7,59.61,51.92},
{"i",-36.63,-14.88,53.55,51.92},
{"i",-6.98,-17.47,60.15,51.92},
{"i",38.43,-23.11,56.14,22.9},
{"i",68.6,-24.94,52.39,22.9},
{"i",104.96,-17.35,54.65,21.94},
{"v",134.47,-17.01,50.56,38.22},
{"v",175.82,-22.94,57.74,45.17},
{"v",202.89,-21.46,57.46,45.17},
{"v",231.54,-23.1,56.24,45.17},
{"v",271.46,-17.73,57.86,31.48},
{"e",307.15,-24.84,58.93,20.3},
{"e",343.02,-20.88,58.93,18.37},
{"e",380.26,-24.59,63.45,18.37},
{"e",407.26,-25.8,63.61,15.15},
{"e",439.4,-17.87,52.02,12},
{"e",475.52,-23.32,64.95,12},
{"none",511.28,-13.93,50.99,12},
{"none",542.34,-18.89,65.62,12.31},
{"none",571.3,-19.88,59.12,13.17},
{"none",615.46,-23.39,62.78,13.65},
{"none",651.31,-22.23,57.49,12},
{"none",685.29,-15.77,58.57,12},
{"none",709.53,-16.65,61.52,12},
{"none",-725.67,7.81,64.01,12},
{"none",-690.72,1.9,54.39,12},
{"none",-668.41,9.51,58.46,12},
{"none",-630.69,2.6,65.22,12},
{"none",-601.13,8.5,64.42,12},
{"d",-554.32,3.66,51.24,12},
{"d",-528.72,6.28,53.87,12},
{"d",-496.3,11.24,54.61,12},
{"d",-459.8,11.79,55.57,12},
{"d",-427.03,5.87,50.35,12},
{"d",-389.11,7.36,54.23,12},
{"d",-352.95,6.98,54.17,12.1},
{"d",-322.76,6.56,57.47,16.91},
{"d",-287.72,8.02,65.75,17.06},
{"d",-260.83,2.49,59.93,17.06},
{"d",-221.86,7.14,56.05,24.53},
{"w",-187.37,8.43,63.33,37.97},
{"w",-148.47,5.75,55.47,38.79},
{"w",-124.4,6.8,52.83,38.79},
{"w",-81.51,1.69,54.71,38.51},
{"i",-51.98,11.28,62.69,17.67},
{"i",-21.23,4.3,62.15,29.95},
{"i",19.84,5.33,53.94,21.51},
{"i",54.74,8.37,50.84,22.9},
{"i",91.84,7.44,50.8,40.08},
{"i",124.52,7.83,50.33,40.08},
{"v",157.51,8.91,61.3,40.08},
{"v",190.93,1.83,50.91,45.17},
{"v",225.53,2.71,54.31,45.17},
{"v",251.4,9.62,57.78,40.67},
{"v",282.59,5.42,57.3,40.67},
{"e",318.94,7.71,63.85,19.01},
{"e",356.47,6.01,55.23,19.01},
{"e",386.14,3.19,53.84,19.01},
{"e",430.08,11.68,59.32,12},
{"e",455.33,12.7,63.28,12},
{"none",498.37,1.71,58.99,12},
{"none",521.57,4.03,65.2,14},
{"none",555.4,12.79,49.84,16.09},
{"none",600.67,5.17,53.86,14.69},
{"none",622.56,2.69,65.94,13.54},
{"none",656.38,1.42,56.78,12},
{"none",703.82,10.34,62.08,12},
{"none",-711.72,35.44,50.68,12},
{"none",-682.81,28.93,58.41,12},
{"none",-640.34,33.28,50.35,12},
{"none",-605.55,37.32,64.12,12},
{"none",-581.06,31.19,65.52,12},
{"d",-544.47,39.49,61.08,12},
{"d",-506.82,30.74,58.38,12},
{"d",-473.47,29.82,61.77,12},
{"d",-435.47,31.13,51.99,12},
{"d",-401.16,36.17,63.05,12},
{"d",-301.24,38.24,52.48,28.66},
{"d",-275.85,35.26,53.75,28.66},
{"d",-239.96,36.25,64.79,28.66},
{"w",-208.52,33.67,59.63,34.01},
{"w",-168.64,35.12,57.1,38.45},
{"w",-134.43,40.33,60.21,38.79},
{"w",-102.37,29.94,61.81,38.79},
{"w",-72.61,29.34,66.05,23.29},
{"i",-30.76,30.66,52.77,12},
{"i",6.46,32.77,56.59,20.8},
{"i",37.34,35.04,52.51,20.8},
{"i",66.17,39.97,56.4,22.11},
{"i",103.39,33.95,56.13,40.08},
{"i",138.71,40.14,65.57,40.08},
{"v",169.07,37.13,60.41,33.07},
{"v",199.7,36.47,50.95,38.62},
{"v",237.87,33.99,64.04,47.04},
{"v",268.77,36.06,51.52,47.04},
{"e",302.17,30.44,56.24,47.04},
{"e",338.51,39.26,65.33,19.01},
{"e",374.34,30.97,66.06,19.01},
{"e",403.39,39.53,62.79,16.6},
{"e",439.57,29.89,55.36,12},
{"e",476.52,28.91,50.51,12},
{"e",505.08,39.99,64.68,13.74},
{"none",537.56,30.58,53.24,16.61},
{"none",571.01,31.73,66.08,17.23},
{"none",612.2,28.82,49.53,17.23},
{"none",640.14,36.67,51.16,16.55},
{"none",676.58,36.81,53.04,15.81},
{"none",718.44,31.97,51.39,14},
{"none",-731.84,59.79,60.69,12},
{"none",-690.57,65.05,59.68,12},
{"none",-663.82,56.14,59.49,12},
{"none",-626.94,57.41,50.69,12},
{"none",-592.69,60.55,62.1,12},
{"d",-489.73,60.89,50.7,12},
{"d",-464.81,61.68,53.52,12},
{"d",-421.61,64.1,52.9,12},
{"w",-255.71,59.64,49.36,28.66},
{"w",-225.86,60.3,50.19,27.06},
{"w",-191.48,56.83,58.7,21.25},
{"w",-156.64,56.37,65.49,38.51},
{"w",-125.05,57.59,65.6,38.51},
{"w",-84.46,67.44,65.22,12.91},
{"i",-50.86,58.63,51.23,12},
{"i",-14.97,58.42,50.45,22.16},
{"i",20.53,58.02,54.19,22.16},
{"i",52.27,67.31,63.31,22.16},
{"i",91.84,58.35,65,40.08},
{"i",119.82,59.04,55.06,40.08},
{"i",146.14,62.15,61.62,40.08},
{"i",186.26,67.5,49.61,20.57},
{"v",222.37,58.19,59.06,40.67},
{"e",259.97,65.99,55.02,47.04},
{"e",291.47,64.28,59.91,47.04},
{"e",328.67,60.04,64.18,36.47},
{"e",350.95,64.85,60.25,19.01},
{"e",391.99,57.46,52.85,18.76},
{"e",424.93,66.09,57.32,15.17},
{"e",461.32,57.32,51.92,13.47},
{"e",488.95,67.03,59.14,15.17},
{"e",532.23,63.09,62.81,16.61},
{"none",557.82,60.35,54.49,17.23},
{"none",592.19,64.99,52.11,17.23},
{"none",626.45,65.65,50.94,17.23},
{"none",656.4,66.14,62.19,16.28},
{"none",692.46,62.41,57,16.28},
{"none",-717.87,93.08,62.82,12},
{"none",-681.13,87.84,54.19,12},
{"none",-651.01,86.47,51.49,12},
{"none",-611.01,89.04,52.17,12},
{"none",-579.16,92.42,53.59,12},
{"w",-269.36,90.02,55.23,28.66},
{"w",-231,91.11,52.53,28.66},
{"w",-201.88,90.57,51.52,12.67},
{"w",-166.49,84.86,59.69,12},
{"w",-138.2,88.25,51.82,12},
{"w",-101.34,87.09,63.8,12},
{"w",-64.63,89.93,55.55,12},
{"i",-30.52,84.19,61.82,12},
{"i",6.02,84.15,63.13,22.16},
{"i",36.54,91.73,63.45,22.16},
{"i",64.38,85.68,60.44,22.16},
{"i",95.65,91.78,54.98,12},
{"i",130.17,86.79,66.03,20.57},
{"i",169.12,89.85,61.24,20.57},
{"e",207.27,83.77,56.93,18.81},
{"e",231.56,83.25,54.51,47.04},
{"e",271.71,90.12,59.05,47.04},
{"e",301.44,92.98,54.63,42.19},
{"e",341.37,93.09,54.42,30.59},
{"e",378.45,83.55,53.46,16.15},
{"e",408.84,93.45,56,15.62},
{"e",438.37,94.8,65.55,17.32},
{"e",473.46,83.82,53.86,17.49},
{"e",507.1,93.41,51.11,18.45},
{"e",544.54,94.35,60.2,17.96},
{"none",575.45,87.6,55.63,17.23},
{"none",605.77,84.4,63.77,17.23},
{"none",646.35,89.53,60.22,16.28},
{"none",674.05,88.98,54.07,16.28},
{"none",720.98,93.28,54.32,19.33},
{"none",-736.14,120.11,59.72,12},
{"none",-699.31,119.76,49.48,12},
{"none",-656.09,119.32,52.45,12},
{"none",-631.95,113.85,62.02,12},
{"none",-595.24,112.22,51.79,12},
{"none",-562.06,112.85,54.58,12},
{"w",-248.65,115.49,51.34,22.03},
{"w",-224.45,121.34,59.41,23.54},
{"w",-187.09,119.29,61.01,14.1},
{"w",-154.01,120.83,65.47,12},
{"w",-117.89,120.95,60.12,12},
{"w",-79.09,111.37,65.37,12},
{"w",-44.26,117.39,57.78,12},
{"i",-12.11,120.97,60.93,13.85},
{"i",19.66,114.43,54.57,22.16},
{"i",50.04,114.47,52.39,22.16},
{"i",84.05,115.93,57.19,12},
{"i",112.61,117.57,54.33,27.38},
{"i",150.52,110.16,52.16,20.57},
{"i",183.35,119.25,57.66,27.38},
{"e",225.01,110.62,60.4,12},
{"e",254.38,122.12,64.44,26.88},
{"e",288.36,113.05,61.36,36.47},
{"e",326.96,118.83,58.7,36.47},
{"e",353.68,116.51,60.96,13.2},
{"e",391.58,117.29,60.06,12.06},
{"e",427.59,120.68,58.34,16.76},
{"e",464.94,111.1,63.89,18.45},
{"e",499.04,114.13,52.08,21.74},
{"e",526.93,120.9,53.41,49.06},
{"e",554.3,111.06,54.47,20.61},
{"none",599.82,114.44,65.25,47.85},
{"none",634.28,112.07,57.56,45.92},
{"none",662.08,120.53,61.46,47.85},
{"none",703.22,121.83,56.02,47.85},
{"none",-709.95,143.45,55.5,12},
{"none",-681.36,142.43,57.89,12},
{"none",-646.63,138.71,59.06,12},
{"none",-613.12,144.83,55.29,12},
{"none",-572.17,142.65,63.15,12},
{"m",-545.6,149.26,55.09,12},
{"w",-231.94,139.06,50.89,33.2},
{"w",-200.07,144.05,61.03,33.2},
{"w",-172.81,139.03,51.77,12},
{"w",-141.97,144.5,62.59,12},
{"w",-101.76,139.83,54.52,12},
{"w",-65.63,138.87,57.37,12},
{"w",-37.99,142.51,53.79,12},
{"i",-3.59,146.14,59.83,12},
{"i",29.57,145.71,64.26,12},
{"i",61.37,137.67,61.26,12},
{"i",104.17,139.43,54.33,27.38},
{"i",133.44,146.52,56.18,27.38},
{"i",166.96,138.71,50.34,27.38},
{"i",208.87,141.98,59.58,12},
{"e",242.7,145.26,53.13,12},
{"e",277.77,139.85,66.11,17.71},
{"e",309.84,144.41,61.12,13.7},
{"e",340.14,138.87,53.2,17.71},
{"e",368.43,149.31,51.56,12},
{"e",402.94,146.26,56.72,15.11},
{"e",443.74,141.9,62.68,17.61},
{"e",481.77,138.85,56,46.47},
{"e",505.92,147.93,49.39,49.79},
{"e",547.58,137.55,55.96,54.44},
{"none",577.59,138.93,54.91,54.44},
{"none",611.65,142.77,55.08,54.44},
{"none",648.19,139.34,60.78,47.85},
{"none",676.55,139.4,55.25,47.85},
{"none",715.4,139.87,54.51,47.85},
{"none",-732.27,171.03,59.39,12},
{"none",-690.42,166.52,62.46,12},
{"none",-664.33,176.19,53.11,12},
{"none",-628.76,176.16,51.15,12},
{"none",-601.22,168.66,64.06,12},
{"m",-566.3,174.77,59.8,12},
{"m",-521.79,170.17,58.11,12},
{"m",-496.83,167.8,54.14,12},
{"w",-253.17,176.32,59.39,33.2},
{"w",-218.31,169.98,54.45,33.2},
{"w",-186.02,165.98,60.16,14.35},
{"w",-150.44,172.48,60.03,23.63},
{"w",-113.73,174.66,60.71,34.54},
{"w",-89.44,175.55,65.98,34.54},
{"w",-49.32,168.7,59.64,14.34},
{"w",-22.9,168.04,54.53,14.1},
{"i",18.57,165.13,63.14,12},
{"i",55.03,165.26,60.62,12},
{"i",87.23,169.5,53.32,12},
{"i",120.3,171.71,50.59,27.38},
{"i",148.23,172.98,64.83,27.38},
{"i",190.66,168.25,63.92,19.25},
{"e",217.55,164.75,59.2,12},
{"e",257,172.66,58.82,12},
{"e",291.21,166.71,65.63,13.7},
{"e",324.56,169.3,55.04,13.7},
{"e",351.46,170.35,53.91,13.7},
{"e",392.33,171.02,52.73,12},
{"e",428.35,167.98,54.35,16.64},
{"e",465.22,175.65,62.19,40.75},
{"e",488.54,170.18,62.65,46.73},
{"x",533.77,165.22,57.65,54.44},
{"x",556.83,172.34,53.25,54.44},
{"x",592.37,170.97,50.8,54.44},
{"none",622.35,174.5,61.83,49.29},
{"none",662.02,168.4,61.82,47.85},
{"none",699.94,171.58,52.22,47.85},
{"none",-707.08,196.88,62.79,12},
{"none",-674.22,200.18,62.1,12},
{"none",-643.15,195.84,60.11,12},
{"none",-616.49,193.2,64.4,12},
{"m",-582.56,201.36,57.36,12},
{"m",-548.39,202.41,54.57,12},
{"m",-503.99,196.28,53.58,12},
{"m",-475.84,198.1,64.64,12},
{"m",-448.47,203.59,55.3,12},
{"w",-235.72,197.7,63.51,33.2},
{"w",-202.64,200.98,61.98,35.35},
{"w",-170.89,202.82,56.31,46.97},
{"w",-142.11,194.45,57.02,48.73},
{"w",-97.77,198.26,64.8,48.73},
{"w",-64.77,193.26,63.83,48.73},
{"w",-38.1,193.05,52.71,25.42},
{"i",3.4,191.75,53,17.53},
{"i",30.92,202.12,62.41,12.45},
{"i",73.14,196.75,49.79,12},
{"i",104.05,194.28,49.4,25.32},
{"i",133.77,201.12,61.43,13.99},
{"i",175.39,198.58,55,13.99},
{"e",210.63,198.14,62.69,12},
{"e",238.49,195.58,62.47,12},
{"e",265.29,202.16,49.74,12},
{"e",299.08,201.43,52.49,13.23},
{"e",341.49,193.98,56.57,13.7},
{"e",376.44,193.79,54.74,12},
{"e",404.58,200.88,52.35,12},
{"x",445.76,201.48,57.71,16.05},
{"x",481.93,203.25,56.77,46.47},
{"x",507.27,193.21,53.06,49.79},
{"x",550.79,192.51,58.05,54.44},
{"x",579.92,193.91,57.4,54.44},
{"x",606.1,203.67,50.19,48.2},
{"none",648.11,192.9,63.08,47.47},
{"none",683.55,202.78,65.71,17.18},
{"none",709.2,196.39,51.16,34.9},
{"none",-724.6,228.33,62.02,12},
{"none",-695.97,220.53,56.76,12},
{"none",-661.75,221.84,51.09,12},
{"m",-625.52,226.55,54,12},
{"m",-589.77,227.07,64.76,12},
{"m",-561.21,222.65,65.4,12},
{"m",-521.47,228.85,49.39,12},
{"m",-489.21,221.8,53.1,12},
{"m",-456.2,228.68,64.1,12},
{"m",-420.94,222.22,63.86,12},
{"m",-385.25,220.6,62.27,12},
{"w",-256.72,225.94,65.33,54.83},
{"w",-221.99,221.58,50.1,54.83},
{"w",-191.45,219.61,55.8,54.83},
{"w",-153.23,225.57,59.62,46.97},
{"w",-124.61,229.28,51.35,48.73},
{"w",-88.3,219.34,65.26,48.73},
{"w",-51.59,227.29,66.08,43.01},
{"i",-10.75,227.88,50.15,20.95},
{"i",21.14,222.37,59.97,15.24},
{"i",49.63,226.76,62.66,14.9},
{"i",88.12,230.44,52.58,12},
{"i",123.93,229.72,50.05,12},
{"x",159.33,229.21,56.87,12},
{"x",182.83,228.63,55.55,12},
{"e",224.96,222.57,50.72,12},
{"e",251.25,225.06,56.95,12},
{"e",282.62,230.01,57.29,12},
{"e",322.6,221,62.07,12},
{"e",363.34,229.75,57.21,12},
{"x",393.57,220.18,50.53,12},
{"x",423.48,225.47,64.73,12},
{"x",459.74,225.41,54.07,12},
{"x",499.4,219.84,63.16,16.33},
{"x",525.23,229.64,63.01,12},
{"x",558.31,222.1,59.53,12},
{"x",593.7,223.93,55.27,12.11},
{"x",628.19,226,59.62,12.67},
{"none",662.47,220.46,50.5,12.67},
{"none",699.39,222.23,52.44,12.67},
{"none",-717.37,257.08,64.5,12},
{"none",-675.32,247.44,58.66,12},
{"none",-642.49,248.09,51.43,12},
{"m",-605.77,251.47,65.18,12},
{"m",-572.01,257.96,51.59,12},
{"m",-548.96,251.89,57.73,12},
{"m",-507.21,253.4,65.51,12},
{"m",-477.11,248.86,59.82,12},
{"m",-443.49,250.96,50.27,12},
{"m",-412.49,254.94,64.97,12},
{"m",-376.37,253.68,64.16,12},
{"none",-300.96,253.4,57.46,51.59},
{"w",-276.5,251.88,58.29,51.59},
{"w",-241.86,247.27,54.53,54.83},
{"w",-206.48,249.99,55.04,54.83},
{"w",-174.73,252.1,52.92,46.97},
{"w",-134.74,257.4,65.37,48.73},
{"w",-98.38,250.56,49.58,48.73},
{"w",-66.96,253.43,65.06,48.73},
{"w",-29.66,248.59,63.08,25.42},
{"i",3.37,255.34,64.28,17.53},
{"i",38.17,254.27,55.18,14.9},
{"i",63.77,252.16,52.29,14.35},
{"i",95.48,258.02,50.59,15.1},
{"x",131.05,248.15,52.75,12},
{"x",172.45,254.58,63.24,12},
{"x",203.05,251.44,61.15,12},
{"x",239.19,256.37,65.14,12},
{"x",277.79,248.98,51.62,12},
{"x",302.05,253.28,55.33,12},
{"e",340.84,247.3,53.97,12},
{"x",367.94,256.94,55.77,12},
{"x",405.1,248.6,53.17,12},
{"x",438.42,247.96,56.85,12},
{"x",479.36,251.45,62.89,12},
{"x",505.24,253.32,50.16,12},
{"x",548.75,254.01,52.41,12},
{"x",571.25,257.32,61.99,14.21},
{"x",608.27,250.53,51.58,15.38},
{"x",640.83,251.57,53.94,15.38},
{"none",677.26,250.46,62.43,15.38},
{"none",720.65,252.52,50.8,15.38},
{"none",-726.42,275.69,50.24,12},
{"none",-693.79,284.76,59.98,12},
{"none",-669.64,282.53,51.13,12},
{"m",-624.79,282.22,52.35,12},
{"m",-596.81,282.86,55.38,12},
{"m",-565.97,282.51,60.49,12},
{"m",-522.98,283.25,51.74,12},
{"m",-494.62,279.7,62.65,12},
{"m",-460.2,280.61,50.14,12},
{"m",-430.8,275.89,63.92,12},
{"m",-390.23,279.94,50.44,21.01},
{"none",-362.65,276.23,54.14,52.44},
{"none",-317.03,273.7,62.03,52.44},
{"none",-292.86,274.91,61.91,52.44},
{"w",-252.14,278.12,60.64,54.83},
{"w",-222.49,276.43,65.37,54.83},
{"w",-193.24,278.96,62.29,54.83},
{"w",-146.87,274.97,64.73,25.88},
{"w",-118.19,274.23,56.18,25.88},
{"w",-87.85,284.12,54.12,18.18},
{"w",-56.31,278.05,58.4,17.18},
{"i",-17.71,273.39,57.42,17.18},
{"none",19.87,278.64,49.83,15.24},
{"none",45.12,284.04,50.51,15.11},
{"none",91.08,276.22,52.74,15.11},
{"x",124.29,283.68,63.52,14.14},
{"x",146.59,283.15,57.83,14.14},
{"x",182.78,278.72,57.99,13.17},
{"x",221.55,274.69,61.2,12},
{"x",252.17,274.61,55.31,12},
{"x",282.15,275.95,57.61,12},
{"x",328.81,284.37,62.47,12},
{"x",362.88,283.76,51.23,12},
{"x",386.43,284.67,63.5,12},
{"x",424.74,284.5,57.32,12},
{"x",453.12,278.17,54.61,12},
{"x",496.27,278.78,55.68,12},
{"x",523.27,282.84,56.9,12},
{"x",563.35,278.68,57.61,13.6},
{"x",601.77,279.65,60.34,15.51},
{"x",631.45,273.62,50.27,15.38},
{"none",659.22,275.37,62.96,15.38},
{"none",695.46,273.35,53.98,15.38},
{"none",-707.85,310.48,50.08,12},
{"none",-679.94,308.63,65.78,12},
{"m",-645.07,302.36,56.72,12},
{"m",-612.08,303.08,61.66,12},
{"m",-576.99,305.97,60.94,12},
{"m",-537.39,306.9,53.4,12},
{"m",-503.33,307.69,57.87,12},
{"m",-469.33,300.81,53.25,12},
{"m",-439.35,312.23,64.55,12},
{"m",-410.44,303.52,57.52,12},
{"none",-376.58,307.35,59.65,39.31},
{"none",-337.46,307.88,62.06,52.44},
{"none",-299.99,306.22,52.32,52.44},
{"none",-276.8,307.96,52.08,51.59},
{"w",-241.02,303.48,64.16,51.59},
{"none",-209.29,308.19,51.5,37.53},
{"none",-164.76,305.75,66.12,20.17},
{"none",-134.41,302.02,56.84,18.18},
{"none",-98.73,304.06,61.6,18.18},
{"w",-73.19,307.64,58.57,17.18},
{"none",-29.95,302.26,53.45,17.18},
{"none",-2.36,309.47,50.31,16.39},
{"none",30.38,309.54,60.97,15.11},
{"none",68.1,303.39,61.87,15.11},
{"none",97.43,302.18,61.27,15.11},
{"x",142.92,308.12,49.91,14.14},
{"x",170.3,302.58,53.48,14.07},
{"x",202.11,309.91,66.09,12},
{"x",231.97,311.75,65.67,12},
{"none",271.51,310.95,55.9,12},
{"x",312.94,308.8,50,12},
{"x",334.37,305.98,49.54,12},
{"x",367.63,311.84,54.88,12},
{"x",408.74,301.54,62.56,12},
{"x",435.74,309.78,51.79,12},
{"x",474.66,311.94,52.19,12.73},
{"x",510.63,312.26,56.88,14.18},
{"x",538.08,303.53,58.22,13.31},
{"x",577.37,301.29,63.73,15.51},
{"x",615.08,306.08,51.54,15.51},
{"x",645.49,301.46,61.59,15.51},
{"none",683.29,307.38,62.29,15.38},
{"none",718.56,304.83,53.35,15.38},
{"none",-733.23,330.84,49.84,12},
{"none",-703.74,338.6,56.37,12},
{"none",-665.75,339.18,51.97,12},
{"m",-623.79,329.84,62.06,12},
{"m",-601.75,329.76,60.55,12},
{"m",-567.87,338.1,59.11,12},
{"m",-533.83,338.71,60.17,12},
{"m",-497.46,337.51,53.35,12},
{"m",-454.1,332.4,65.09,12},
{"m",-424.91,330.27,49.62,12},
{"none",-393.17,331.64,53.92,22.89},
{"none",-359.55,332.33,50.12,52.44},
{"none",-325.35,336,63.49,52.44},
{"none",-285.64,337.75,54.83,50.17},
{"none",-254.29,339.51,53.25,40.38},
{"none",-221.86,331.25,50.29,31.69},
{"none",-187.7,334.83,64.98,18.6},
{"none",-149.96,333.23,63.16,16.94},
{"none",-121.55,337.47,66.29,15.46},
{"none",-91.16,337,52.14,16.12},
{"none",-51.83,337.36,52.77,16.12},
{"none",-18.77,328.46,58.83,17.18},
{"none",18.81,338.17,56.85,14.57},
{"none",53.54,334.64,51.82,15.11},
{"none",79.42,329.1,57.66,15.11},
{"x",120.77,331.63,55.55,14.14},
{"x",156.68,334.98,51.34,14.14},
{"x",186.6,332.73,66.07,12.34},
{"x",219.87,335.3,56.34,12.29},
{"none",254.33,332.63,64.17,12},
{"none",289.03,333.34,59.74,12.39},
{"x",324.41,327.8,62.89,12.03},
{"x",352.78,335.12,59.31,12.39},
{"x",393.49,332.25,52.66,12},
{"x",425.66,338.89,58.77,12.96},
{"x",453.65,330.69,64.69,12.94},
{"x",497.11,332.65,59.06,14.25},
{"x",531.81,332.45,55.99,14.87},
{"x",556.34,333.46,60.38,14.9},
{"x",592.48,332.98,64.98,15.51},
{"x",627.38,327.84,60.23,15.51},
{"x",659.38,334.18,55.89,15.36},
{"none",696.75,329.4,59.85,15.38},
{"none",-707,355.49,62.14,12},
{"none",-678.69,358.82,60.23,12},
{"m",-647.49,366.26,53.72,12},
{"m",-610.49,356.13,58.76,12},
{"m",-572.18,360.55,51.78,12},
{"m",-547.58,355.07,50.06,12},
{"m",-512.89,362.62,49.41,12},
{"m",-471.46,362.14,51.48,12},
{"m",-447.35,364.64,65.67,12},
{"m",-404.44,364.5,63.84,15.61},
{"none",-377.47,366.68,64.83,21.21},
{"none",-334.72,358.08,64.75,47.13},
{"none",-306.65,359,61.77,37.79},
{"none",-277.27,364.32,56.1,18.08},
{"none",-234.67,360.77,50.15,16.38},
{"none",-204.81,358.14,58.55,16.41},
{"none",-176.22,360.75,50.39,16.41},
{"none",-142.5,355.51,61.19,16.02},
{"none",-99.68,363.72,57.6,12},
{"none",-66,360.87,50.34,12.09},
{"none",-27.68,360.69,52.78,12.58},
{"none",-0.3,363.56,53.67,13.88},
{"none",29.94,363.03,51.9,13.88},
{"none",64.65,365.8,55.82,12.98},
{"none",105.02,358.77,51.64,12.91},
{"x",135.4,360.71,58.33,12.91},
{"x",174.44,356.39,50.36,13.39},
{"none",207.7,366.19,64.13,12.49},
{"none",235.48,355.96,53.88,12.49},
{"none",277.68,366.86,58.61,12.39},
{"none",312.38,361.42,64.1,12.39},
{"none",346.46,359.25,56.69,12.39},
{"x",376.63,357.11,61.25,12},
{"x",403.16,363.45,62.67,12},
{"x",435.99,366.5,52.16,12.96},
{"x",469.94,355.72,61.47,14.58},
{"x",508.9,364.96,50.73,15.53},
{"x",542.37,356.69,59.06,15.53},
{"none",584.78,362.27,64.73,14.87},
{"none",614.23,361.27,54.51,15.26},
{"none",642.72,361.6,64.45,15.26},
{"none",685.8,364.77,61.95,14.15},
{"none",712.34,363.57,60.51,14.15},
{"none",-727.96,386.91,65.4,12},
{"none",-698.26,390.73,54.92,12},
{"m",-661.28,390.87,52.91,12},
{"m",-628.18,384.48,50.5,12},
{"m",-588.26,382.21,62.93,12},
{"m",-556.29,392.35,50.33,12},
{"m",-523.23,392.71,60.56,12},
{"m",-488.89,386.99,49.74,12},
{"m",-457.5,382.99,55.24,12},
{"m",-423.31,392.48,60.53,12},
{"none",-390.99,383.43,63.7,16.06},
{"none",-350.23,384.9,65.83,16.06},
{"none",-328.17,392.31,66.14,16.06},
{"none",-283.13,387.86,55.4,12.2},
{"none",-258.17,385.88,60.64,13.66},
{"none",-222.97,387.91,50.67,15.79},
{"none",-189.95,392.93,61.73,15.79},
{"none",-148.86,385.93,51.95,15.55},
{"none",-120.4,382.75,51.7,14.63},
{"none",-86.56,390.22,56.59,12},
{"none",-52.77,382.98,60.39,12},
{"none",-15.33,382.73,57.06,12},
{"none",22.28,392.16,50.95,12},
{"none",55.75,388.9,61.1,12},
{"none",79.03,383.06,51.06,12},
{"none",122.36,386.41,62.08,12},
{"x",153.33,393.64,58.38,12},
{"none",189.07,391.72,54.31,12.49},
{"none",226.02,385.64,61.26,12.49},
{"none",252.43,383.82,58.89,12.49},
{"none",292.46,386.63,59.3,12.39},
{"none",316.91,387.35,57.52,12.39},
{"none",352.72,385.42,57.18,12.39},
{"x",394.45,386.41,64.18,12},
{"x",428.89,387.98,66.08,12.96},
{"x",455.42,385.88,50.84,12.96},
{"x",495.37,386.99,61.23,15.53},
{"x",529.56,388.79,55.91,15.53},
{"none",565.13,389.76,49.41,14.87},
{"none",592,388.5,65.11,14.87},
{"none",628.54,383.53,58.09,13.14},
{"none",665.67,387.03,62.58,13.03},
{"none",691.35,390.96,53.96,13.03},
{"none",-708.76,412.31,51.32,12},
{"m",-683.35,421.15,64.49,12},
{"m",-641.25,414.11,60.63,12},
{"m",-618.64,418.3,56.27,12},
{"m",-582.79,412.76,64.2,12},
{"m",-544.75,416.19,58.58,12},
{"m",-505.72,418.41,51.54,12},
{"m",-470.93,420.39,56.11,12},
{"m",-435.86,409.57,63.08,12},
{"none",-407.28,413.26,55.53,12},
{"none",-378.51,419.31,57.42,16.06},
{"none",-345.21,413.88,57.44,16.06},
{"none",-301.74,411.93,56.13,12.39},
{"none",-278.04,420.88,57.56,12.2},
{"none",-233.43,421.25,51.59,15.79},
{"none",-206.36,413.2,62.56,15.79},
{"none",-172.95,421.05,59.69,15.79},
{"none",-131.18,409.58,59.7,15.49},
{"none",-104.63,418.84,63.55,12.35},
{"none",-65.9,418.15,63.93,12},
{"none",-40.4,419.59,65.71,12},
{"none",3.06,410.03,51.99,12},
{"none",28.21,416.65,65.54,12},
{"none",66.29,411.06,64.42,12},
{"none",95.76,415.59,53.76,12},
{"none",129.93,416.64,58.78,12},
{"none",169.59,412.32,56.85,12},
{"none",210.36,419.92,55.56,12.49},
{"none",243.15,411.58,65.79,12.49},
{"none",278.72,416.24,50.52,12.39},
{"none",300.96,414.94,64.69,12.39},
{"none",345.85,419.91,64.47,12.39},
{"none",372.24,412.01,59.22,12},
{"x",413.51,420.13,58.42,12.76},
{"x",439.96,413.68,60.93,12.96},
{"x",469.71,419.84,51.98,14.58},
{"x",504.09,410.86,56.72,15.53},
{"none",544.41,417.28,62.07,15.53},
{"none",574.24,411.86,64.4,14.87},
{"none",606.15,419.47,60.02,14.09},
{"none",641.4,411.76,61.87,13.14},
{"none",678.38,413.36,58.45,13.03},
{"none",707.39,418.55,54.28,13.03},
{"none",-732.96,443.67,51.83,12},
{"m",-694.52,445.18,63.36,12},
{"m",-657.48,445.08,52.6,12},
{"m",-635.32,442.49,62.5,12},
{"m",-592.71,446.84,57.04,12},
{"m",-555.41,438.43,58.33,12},
{"m",-520.93,441.9,50.37,12},
{"m",-497.29,438.18,65.19,12},
{"m",-453.38,442.31,53.24,12},
{"m",-430.64,448.23,52.28,12},
{"none",-386.55,444.59,52.68,16.06},
{"none",-358.03,447.03,51.71,16.06},
{"none",-329.58,442.65,53.12,16.06},
{"none",-291.96,441.88,57.02,12},
{"none",-254.77,443.52,65.55,14.41},
{"none",-219.67,442.75,64.71,15.79},
{"none",-183.93,442.06,58.35,15.79},
{"none",-148.07,441.09,61.43,15.55},
{"none",-122.2,447.6,55.76,14.98},
{"none",-89.52,436.87,54,12},
{"none",-48.23,448.27,63.08,12},
{"none",-14.63,440.79,58.43,12},
{"none",15.05,448.29,59,12},
{"none",51.74,445.73,56.96,12},
{"none",86.29,439.07,53.73,12},
{"none",115.8,444.38,53.29,12},
{"none",159.64,436.56,64.82,12},
{"none",190.91,443.58,61.1,12.49},
{"none",214.58,448.47,54.19,12.49},
{"none",255.76,442.63,65.6,12.3},
{"none",282.33,438.07,61.68,12.39},
{"none",319.44,438.23,64.01,12.39},
{"none",359.01,447.12,61.41,12},
{"x",396.4,437.77,53.03,12},
{"x",428.34,445.75,63.25,12.96},
{"x",453.29,441.43,65.93,12.96},
{"x",486.87,445.68,51.25,15.53},
{"none",532.7,438.77,61.8,15.53},
{"none",567.45,440.85,50.89,14.87},
{"none",589.96,437.1,66.13,14.87},
{"none",626.97,446.66,57.33,13.14},
{"none",658.4,439.82,57.42,13.03},
{"none",693.09,444.9,50.17,13.03},
},
	curves = {
{116.2,-396.0,136.4,-396.0,138.8,-396.0,141.2,-396.1,143.6,-396.3,146.1,-396.5,148.5,-396.7,150.9,-397.0,153.3,-397.2,155.7,-397.5,158.1,-397.7,160.5,-398.0,162.9,-398.1,165.3,-398.3,167.7,-398.3,170.2,-398.3,172.6,-398.2,175.0,-397.9,177.4,-397.4,179.8,-396.6,182.1,-395.5,184.2,-394.0,186.1,-392.1,187.5,-389.9,188.6,-387.6,189.3,-385.2,189.7,-382.8,189.9,-380.4,190.0,-377.9,190.0,-375.5,189.9,-373.1,189.7,-370.7,189.4,-368.3,189.1,-365.9,188.8,-363.5,188.4,-361.1,188.0,-358.7,187.6,-356.3,187.2,-354.0,186.8,-351.6,186.4,-349.2,185.9,-346.8,185.5,-344.4,185.1,-342.0,184.8,-339.6,184.4,-337.2,184.1,-334.8,183.8,-332.4,183.6,-330.0,183.5},
{293.8,-330.0,183.5,-326.6,188.6,-323.4,193.8,-319.8,198.7,-315.0,202.4,-309.1,203.9,-302.9,203.9,-296.9,203.2,-290.8,202.1,-284.8,201.0,-278.8,200.1,-272.7,199.5,-266.6,199.2,-260.5,199.1,-254.3,199.0,-248.2,198.8,-242.1,198.6,-236.0,198.1,-229.9,197.3,-223.9,196.2,-218.0,194.5,-212.3,192.2,-207.1,189.2,-202.4,185.2,-198.4,180.6,-195.0,175.5,-192.0,170.1,-189.3,164.6,-186.9,159.0,-184.6,153.4,-182.4,147.7,-180.2,141.9,-178.1,136.2,-175.8,130.5,-173.5,124.8,-171.0,119.3,-168.2,113.8,-165.1,108.5,-161.5,103.6,-157.5,98.9,-153.4,94.4,-149.0,90.1,-144.5,86.0,-139.9,82.0,-135.2,78.0,-130.5,74.1,-125.8,70.2,-121.1,66.2,-116.6,62.1},
{234.7,-330.0,183.5,-327.2,187.5,-324.7,191.7,-322.1,195.8,-319.0,199.6,-315.0,202.4,-310.3,203.8,-305.4,204.1,-300.6,203.7,-295.7,203.0,-290.9,202.1,-286.1,201.2,-281.3,200.4,-276.4,199.8,-271.6,199.2,-266.7,198.6,-261.9,198.1,-257.0,197.4,-252.2,196.8,-247.3,196.1,-242.5,195.4,-237.7,194.7,-232.8,193.9,-228.0,193.1,-223.2,192.2,-218.4,191.3,-213.6,190.4,-208.8,189.4,-204.0,188.3,-199.3,187.2,-194.5,186.1,-189.8,184.8,-185.0,183.6,-180.3,182.3,-175.6,181.0,-170.9,179.6,-166.2,178.3,-161.5,176.9,-156.9,175.5,-152.2,174.1,-147.5,172.6,-142.8,171.2,-138.1,169.8,-133.5,168.4,-128.8,167.0,-124.1,165.6,-119.4,164.2,-114.7,162.8,-110.0,161.5},
{107.8,-116.6,62.1,-117.4,64.2,-118.3,66.3,-119.3,68.3,-120.3,70.3,-121.3,72.3,-122.3,74.3,-123.4,76.3,-124.4,78.3,-125.4,80.3,-126.5,82.3,-127.4,84.3,-128.4,86.4,-129.3,88.4,-130.1,90.5,-130.9,92.6,-131.6,94.7,-132.1,96.9,-132.6,99.1,-132.9,101.3,-133.1,103.6,-133.1,105.8,-132.9,108.1,-132.7,110.3,-132.3,112.5,-131.7,114.7,-131.1,116.9,-130.4,119.0,-129.7,121.1,-128.8,123.2,-128.0,125.3,-127.1,127.3,-126.1,129.3,-125.1,131.4,-124.1,133.4,-123.1,135.4,-122.1,137.4,-121.0,139.4,-120.0,141.3,-118.9,143.3,-117.9,145.3,-116.8,147.3,-115.8,149.3,-114.7,151.3,-113.7,153.3,-112.8,155.3,-111.8,157.3,-110.9,159.4,-110.0,161.5},
{216.5,-396.0,136.4,-398.9,139.8,-401.9,143.2,-404.8,146.7,-407.7,150.1,-410.7,153.5,-413.6,156.9,-416.5,160.4,-419.5,163.8,-422.4,167.2,-425.3,170.6,-428.3,174.1,-431.2,177.5,-434.1,180.9,-437.1,184.4,-440.0,187.8,-442.9,191.2,-445.9,194.6,-448.8,198.1,-451.7,201.5,-454.7,204.9,-457.6,208.3,-460.5,211.8,-463.5,215.2,-466.4,218.6,-469.3,222.1,-472.3,225.5,-475.2,228.9,-478.1,232.3,-481.1,235.8,-484.0,239.2,-486.9,242.6,-489.9,246.0,-492.8,249.5,-495.7,252.9,-498.7,256.3,-501.6,259.7,-504.5,263.2,-507.5,266.6,-510.4,270.0,-513.3,273.5,-516.3,276.9,-519.2,280.3,-522.1,283.7,-525.1,287.2,-528.0,290.6,-530.9,294.0,-533.9,297.4,-536.8,300.9},
{237.8,-330.0,183.5,-334.3,185.9,-338.6,188.4,-342.9,190.8,-347.2,193.3,-351.5,195.7,-355.8,198.2,-360.2,200.6,-364.5,203.1,-368.8,205.5,-373.1,207.9,-377.4,210.4,-381.7,212.8,-386.0,215.3,-390.3,217.7,-394.6,220.2,-398.9,222.6,-403.2,225.1,-407.5,227.5,-411.9,230.0,-416.2,232.4,-420.5,234.8,-424.8,237.3,-429.1,239.7,-433.4,242.2,-437.7,244.6,-442.0,247.1,-446.3,249.5,-450.6,252.0,-454.9,254.4,-459.3,256.9,-463.6,259.3,-467.9,261.7,-472.2,264.2,-476.5,266.6,-480.8,269.1,-485.1,271.5,-489.4,274.0,-493.7,276.4,-498.0,278.9,-502.3,281.3,-506.6,283.8,-511.0,286.2,-515.3,288.6,-519.6,291.1,-523.9,293.5,-528.2,296.0,-532.5,298.4,-536.8,300.9},
{173.3,-116.6,62.1,-113.2,61.0,-109.8,59.8,-106.3,58.7,-102.9,57.7,-99.4,56.7,-95.9,55.7,-92.4,54.8,-88.9,53.8,-85.5,52.9,-82.0,52.0,-78.5,51.1,-75.0,50.2,-71.5,49.3,-68.0,48.3,-64.5,47.4,-61.0,46.5,-57.5,45.5,-54.1,44.5,-50.6,43.5,-47.2,42.4,-43.7,41.3,-40.3,40.2,-36.9,39.0,-33.5,37.7,-30.2,36.3,-26.9,34.9,-23.6,33.4,-20.4,31.7,-17.2,30.0,-14.2,28.0,-11.3,25.9,-8.5,23.6,-5.9,21.1,-3.5,18.4,-1.3,15.6,0.7,12.5,2.5,9.4,4.1,6.2,5.6,2.9,7.0,-0.4,8.3,-3.8,9.5,-7.2,10.7,-10.6,12.0,-14.0,13.2,-17.4,14.6,-20.7,16.0,-24.0,17.6,-27.3},
{181.5,-110.0,161.5,-106.3,160.6,-102.6,159.7,-99.0,158.8,-95.3,157.8,-91.7,156.8,-88.0,155.8,-84.4,154.8,-80.8,153.7,-77.1,152.7,-73.5,151.6,-69.9,150.6,-66.2,149.5,-62.6,148.5,-58.9,147.5,-55.3,146.5,-51.6,145.5,-48.0,144.6,-44.3,143.7,-40.6,142.9,-36.9,142.1,-33.2,141.4,-29.4,140.8,-25.7,140.2,-21.9,139.8,-18.2,139.5,-14.4,139.2,-10.6,139.2,-6.8,139.2,-3.1,139.5,0.7,139.9,4.4,140.4,8.2,141.0,11.9,141.8,15.6,142.7,19.2,143.6,22.8,144.7,26.5,145.8,30.1,146.9,33.6,148.1,37.2,149.4,40.8,150.6,44.4,151.9,47.9,153.1,51.5,154.3,55.1,155.5,58.7,156.6,62.4,157.7,66.0,158.7},
{153.3,17.6,-27.3,19.9,-25.0,22.2,-22.8,24.6,-20.7,26.9,-18.5,29.2,-16.3,31.5,-14.1,33.7,-11.8,35.8,-9.4,37.8,-6.9,39.7,-4.3,41.3,-1.6,42.7,1.3,44.0,4.2,45.2,7.2,46.4,10.1,47.6,13.1,48.8,16.0,50.2,18.9,51.7,21.8,53.3,24.5,55.1,27.2,57.1,29.7,59.2,32.1,61.4,34.4,63.7,36.6,66.1,38.7,68.5,40.8,71.0,42.8,73.5,44.8,76.0,46.7,78.6,48.6,81.2,50.5,83.8,52.3,86.4,54.2,89.0,56.0,91.7,57.8,94.3,59.5,97.0,61.3,99.6,63.1,102.3,64.9,104.9,66.7,107.6,68.5,110.2,70.2,112.8,72.1,115.4,73.9,118.1,75.7,120.6,77.6,123.2,79.5},
{97.8,66.0,158.7,67.0,156.9,68.0,155.2,69.0,153.4,70.0,151.6,71.0,149.8,72.0,148.0,73.0,146.3,74.0,144.5,75.1,142.8,76.2,141.0,77.3,139.3,78.4,137.6,79.5,135.9,80.7,134.2,81.9,132.6,83.0,130.9,84.2,129.3,85.5,127.6,86.7,126.0,87.9,124.4,89.1,122.7,90.4,121.1,91.6,119.5,92.9,117.9,94.1,116.3,95.4,114.7,96.6,113.1,97.9,111.5,99.2,109.9,100.4,108.3,101.7,106.7,103.0,105.1,104.2,103.5,105.5,101.9,106.8,100.3,108.0,98.7,109.3,97.1,110.6,95.5,111.9,93.9,113.1,92.3,114.4,90.7,115.7,89.1,116.9,87.5,118.2,85.9,119.4,84.3,120.7,82.7,122.0,81.1,123.2,79.5},
{216.4,17.6,-27.3,20.8,-24.1,24.1,-21.1,27.5,-18.0,30.7,-14.9,33.9,-11.7,36.8,-8.3,39.5,-4.6,41.8,-0.8,43.8,3.3,45.7,7.4,47.5,11.5,49.3,15.6,51.2,19.7,53.2,23.7,55.6,27.6,58.3,31.2,61.6,34.2,65.3,36.9,69.1,39.3,72.9,41.7,76.5,44.4,79.8,47.4,82.5,51.1,84.3,55.2,85.5,59.5,86.2,64.0,86.7,68.5,87.0,73.0,87.1,77.5,87.0,82.0,86.9,86.5,86.6,91.0,86.3,95.5,85.8,100.0,85.3,104.4,84.8,108.9,84.1,113.4,83.4,117.8,82.6,122.3,81.7,126.7,80.6,131.1,79.5,135.4,78.0,139.7,76.1,143.8,73.8,147.6,71.1,151.3,68.5,154.9,66.0,158.7},
{562.0,-396.0,136.4,-396.5,148.1,-397.9,159.7,-398.5,171.4,-396.1,182.8,-387.9,190.9,-377.1,195.3,-365.7,198.0,-354.1,199.7,-342.5,200.8,-330.8,201.7,-319.1,202.3,-307.4,202.8,-295.7,202.2,-284.1,200.7,-272.5,199.4,-260.8,198.4,-249.1,197.4,-237.5,196.1,-226.0,194.1,-214.6,191.4,-203.5,187.8,-192.6,183.4,-181.9,178.7,-171.4,173.5,-161.0,168.0,-150.8,162.2,-140.8,156.2,-131.0,149.8,-121.3,143.2,-111.9,136.3,-102.6,129.1,-93.7,121.6,-85.0,113.7,-76.6,105.5,-68.4,97.2,-60.5,88.6,-52.6,79.9,-45.0,71.0,-37.5,62.0,-30.2,52.9,-23.0,43.6,-16.1,34.2,-9.3,24.6,-3.0,14.8,2.6,4.5,7.7,-6.1,12.5,-16.7,17.6,-27.3},
{540.3,123.2,79.5,115.9,88.1,108.2,96.3,100.4,104.4,92.8,112.7,85.9,121.6,80.6,131.5,78.4,142.5,78.7,153.7,80.9,164.8,85.3,175.1,92.5,183.6,102.8,188.2,113.8,190.1,125.1,190.6,136.3,190.2,147.5,189.1,158.7,187.4,169.7,185.1,180.5,182.2,191.2,178.5,201.6,174.2,211.7,169.2,221.3,163.4,230.2,156.5,237.7,148.2,242.6,138.1,244.8,127.1,245.0,115.8,243.7,104.6,241.2,93.7,237.8,82.9,233.1,72.7,227.2,63.1,220.6,54.1,213.4,45.4,205.9,36.9,198.3,28.7,190.5,20.6,182.7,12.5,175.0,4.3,167.3,-3.9,159.3,-12.0,151.3,-19.8,143.0,-27.5,134.8,-35.1,126.5,-42.7,118.2,-50.3,110.0,-58.1},
{405.0,123.2,79.5,117.8,86.0,112.1,92.2,106.3,98.3,100.4,104.4,94.7,110.6,89.3,117.1,84.4,124.0,80.6,131.5,78.7,139.7,78.3,148.1,79.0,156.5,80.9,164.7,83.9,172.6,88.4,179.7,94.9,185.1,102.9,187.6,111.3,188.2,119.7,187.9,128.1,187.0,136.5,186.0,144.9,185.0,153.3,184.1,161.7,183.4,170.1,183.3,178.5,183.7,186.9,184.6,195.3,185.8,203.6,187.2,211.9,188.7,220.2,190.3,228.5,192.0,236.7,193.6,245.0,195.3,253.3,196.9,261.6,198.5,269.9,199.9,278.2,201.2,286.6,202.2,295.0,202.9,303.5,203.0,311.8,202.0,320.1,200.3,328.1,197.6,335.5,193.6,341.8,188.0,345.6,180.6,347.7,172.4,349.8,164.2},
{409.0,110.0,-58.1,116.2,-52.2,122.4,-46.4,128.7,-40.7,135.0,-34.9,141.3,-29.1,147.5,-23.3,153.7,-17.5,159.8,-11.5,165.8,-5.5,171.7,0.7,177.5,6.9,183.3,13.1,189.2,19.3,195.1,25.4,201.0,31.6,206.8,37.9,212.4,44.2,217.9,50.8,223.2,57.5,228.1,64.4,232.5,71.7,236.4,79.3,239.0,87.4,239.9,95.8,239.5,104.3,238.4,112.8,237.3,121.2,236.7,129.7,237.5,138.2,240.5,146.1,244.9,153.4,250.1,160.2,255.7,166.6,261.6,172.7,267.9,178.5,274.4,184.0,281.2,189.2,288.2,193.9,295.6,198.1,303.5,201.5,311.8,202.9,320.2,201.6,328.1,198.4,335.3,193.9,341.7,188.2,345.6,180.7,347.6,172.5,349.8,164.2},
{146.9,349.8,164.2,351.6,161.8,353.5,159.3,355.4,156.9,357.3,154.6,359.2,152.2,361.2,149.8,363.1,147.4,365.0,145.0,366.8,142.6,368.7,140.1,370.4,137.6,372.1,135.1,373.7,132.5,375.2,129.8,376.6,127.1,377.7,124.2,378.6,121.3,379.4,118.3,379.9,115.3,380.4,112.3,380.9,109.3,381.4,106.3,382.0,103.3,382.7,100.3,383.7,97.4,384.9,94.6,386.5,92.0,388.4,89.6,390.7,87.5,393.1,85.7,395.6,84.0,398.3,82.4,401.0,81.0,403.7,79.7,406.5,78.4,409.4,77.3,412.2,76.1,415.1,75.1,417.9,74.0,420.8,72.9,423.7,71.8,426.6,70.8,429.5,70.0,432.5,69.2,435.5,68.5,438.4,67.9,441.4,67.2,444.4,66.5},
{208.1,349.8,164.2,354.1,164.4,358.5,164.3,362.8,164.1,367.1,163.9,371.5,163.9,375.8,164.1,380.1,164.6,384.3,165.8,388.2,167.5,391.9,169.9,395.2,172.6,398.3,175.7,401.2,178.9,403.8,182.3,406.4,185.8,408.9,189.4,411.3,193.0,413.8,196.5,416.2,200.1,418.7,203.6,421.2,207.2,423.6,210.8,426.0,214.5,428.3,218.1,430.5,221.8,432.8,225.6,435.0,229.3,437.2,233.0,439.3,236.8,441.5,240.5,443.6,244.3,445.8,248.1,447.9,251.9,450.0,255.7,452.1,259.5,454.2,263.2,456.3,267.0,458.4,270.8,460.5,274.6,462.6,278.4,464.7,282.2,466.8,286.0,468.9,289.8,471.0,293.6,473.1,297.4,475.3,301.1,477.4,304.9,479.6,308.7},
{313.2,444.4,66.5,438.0,68.0,431.7,69.4,425.4,71.2,419.3,73.5,413.2,75.8,407.1,78.2,401.2,80.9,395.5,84.0,390.2,87.9,385.9,92.7,382.6,98.4,380.1,104.4,378.3,110.7,377.1,117.1,376.4,123.5,376.2,130.1,376.8,136.6,378.0,143.0,379.7,149.3,381.8,155.4,384.4,161.4,387.3,167.2,390.9,172.7,395.1,177.7,399.6,182.4,404.3,187.0,408.9,191.6,413.2,196.5,417.3,201.6,421.0,206.9,424.6,212.4,428.1,217.9,431.5,223.4,434.8,229.0,438.1,234.7,441.4,240.3,444.6,246.0,447.8,251.7,451.0,257.4,454.1,263.1,457.3,268.8,460.4,274.5,463.6,280.2,466.7,285.9,469.9,291.6,473.1,297.3,476.3,303.0,479.6,308.7},
{563.9,110.0,-58.1,118.5,-50.0,127.2,-42.0,135.9,-34.1,144.5,-26.2,153.0,-18.1,161.4,-9.9,169.6,-1.5,177.6,7.1,185.7,15.6,193.9,24.1,202.0,32.6,209.9,41.3,217.5,50.3,224.7,59.5,231.2,69.3,236.6,79.8,239.6,91.1,239.7,102.8,238.2,114.4,236.8,126.1,237.5,137.8,242.0,148.6,249.4,157.7,258.1,165.5,267.4,172.7,277.0,179.4,286.7,186.1,296.3,192.8,305.5,200.2,313.2,209.0,319.3,219.1,327.0,227.8,337.9,232.0,349.6,232.6,361.3,232.0,373.0,231.0,384.7,230.4,396.5,230.7,408.0,232.8,418.6,237.7,428.0,244.8,436.4,253.0,444.0,262.0,451.1,271.3,458.1,280.8,465.0,290.3,472.1,299.6,479.6,308.7},
{649.2,17.6,-27.3,27.5,-18.0,36.8,-8.3,43.8,3.3,49.3,15.6,55.6,27.6,65.3,36.9,76.5,44.4,84.3,55.2,85.8,68.6,84.8,82.1,82.9,95.4,80.8,108.8,79.2,122.2,79.1,135.8,80.2,149.2,81.9,162.6,86.5,175.3,94.8,185.9,105.4,194.2,117.1,201.0,129.2,207.0,141.7,212.3,154.3,217.2,167.0,221.8,179.8,226.2,192.7,230.4,205.6,234.4,218.5,238.4,231.4,242.3,244.4,246.2,257.4,250.0,270.3,254.0,283.2,258.0,296.1,262.1,309.1,266.0,322.1,269.7,335.1,273.3,348.2,276.7,361.3,280.1,374.4,283.3,387.6,286.5,400.7,289.6,413.9,292.7,427.0,295.8,440.2,298.9,453.4,302.1,466.5,305.3,479.6,308.7},
{1007.5,-396.0,136.4,-397.6,157.3,-397.7,178.2,-384.0,192.9,-363.7,198.3,-342.9,200.8,-322.0,202.2,-301.0,202.6,-280.1,200.2,-259.2,198.3,-238.4,196.2,-217.8,192.3,-198.0,185.2,-180.0,174.6,-162.8,162.5,-145.7,150.3,-128.1,139.0,-109.1,130.1,-88.5,126.5,-67.6,128.2,-47.0,132.5,-26.5,137.0,-5.7,139.3,15.2,137.7,36.0,134.5,56.8,132.2,77.3,135.2,85.2,153.5,87.2,174.3,100.1,190.4,117.9,201.5,136.9,210.3,156.4,218.0,176.2,225.0,196.2,231.5,216.2,237.7,236.3,243.7,256.4,249.8,276.5,255.9,296.5,262.2,316.7,268.2,336.9,273.8,357.2,279.0,377.6,284.1,398.0,289.0,418.4,293.8,438.8,298.6,459.2,303.5,479.6,308.7},
{361.0,-396.0,136.4,-402.5,132.5,-409.1,129.1,-415.0,124.4,-418.6,117.9,-420.5,110.6,-421.7,103.2,-422.4,95.7,-422.7,88.2,-422.9,80.7,-422.7,73.1,-422.4,65.6,-421.8,58.1,-421.1,50.6,-420.1,43.2,-418.9,35.8,-417.5,28.4,-415.8,21.0,-413.8,13.8,-411.5,6.6,-408.7,-0.4,-405.5,-7.1,-401.5,-13.5,-396.8,-19.4,-391.4,-24.6,-385.5,-29.2,-379.2,-33.4,-372.7,-37.2,-366.0,-40.6,-359.2,-43.8,-352.3,-46.7,-345.2,-49.4,-338.1,-51.8,-331.0,-54.1,-323.8,-56.3,-316.5,-58.3,-309.3,-60.2,-302.0,-62.0,-294.6,-63.7,-287.3,-65.3,-279.9,-66.9,-272.5,-68.2,-265.1,-69.1,-257.5,-69.4,-250.0,-69.2,-242.5,-68.7,-235.0,-68.1,-227.5,-67.6,-220.0,-67.4},
{382.9,-220.0,-67.4,-228.0,-66.9,-235.8,-65.8,-243.7,-64.4,-251.6,-63.2,-259.6,-62.6,-267.5,-63.2,-275.0,-65.9,-281.0,-71.0,-285.9,-77.4,-290.0,-84.2,-293.5,-91.3,-296.7,-98.7,-299.4,-106.1,-301.9,-113.7,-304.0,-121.4,-305.8,-129.2,-307.3,-137.0,-308.4,-144.9,-309.0,-152.9,-309.0,-160.9,-308.1,-168.8,-306.0,-176.5,-302.0,-183.3,-296.5,-189.1,-290.1,-193.9,-283.2,-197.9,-276.1,-201.5,-268.8,-204.7,-261.4,-207.6,-253.9,-210.4,-246.4,-213.2,-239.0,-216.0,-231.5,-218.9,-224.2,-222.1,-217.1,-225.6,-209.8,-229.0,-202.5,-232.1,-195.1,-235.1,-187.7,-238.1,-180.3,-241.0,-172.9,-244.0,-165.6,-247.1,-158.3,-250.5,-151.3,-254.3,-144.8,-258.9,-139.6,-264.9,-136.7,-272.3,-134.2,-279.9},
{64.2,-134.2,-279.9,-133.3,-280.8,-132.4,-281.8,-131.5,-282.8,-130.5,-283.8,-129.6,-284.7,-128.7,-285.7,-127.8,-286.7,-126.9,-287.7,-126.0,-288.6,-125.0,-289.6,-124.1,-290.6,-123.2,-291.6,-122.3,-292.5,-121.4,-293.5,-120.5,-294.5,-119.5,-295.4,-118.6,-296.4,-117.7,-297.4,-116.8,-298.4,-115.9,-299.3,-115.0,-300.3,-114.0,-301.3,-113.1,-302.3,-112.2,-303.2,-111.3,-304.2,-110.4,-305.2,-109.5,-306.2,-108.5,-307.1,-107.6,-308.1,-106.7,-309.1,-105.8,-310.0,-104.9,-311.0,-103.9,-312.0,-103.0,-313.0,-102.1,-313.9,-101.2,-314.9,-100.3,-315.9,-99.4,-316.9,-98.4,-317.8,-97.5,-318.8,-96.6,-319.8,-95.7,-320.8,-94.8,-321.7,-93.9,-322.7,-92.9,-323.7,-92.0,-324.6,-91.1,-325.6,-90.2,-326.6},
{302.7,-90.2,-326.6,-92.3,-332.5,-94.6,-338.4,-97.0,-344.3,-99.4,-350.1,-101.7,-355.9,-103.9,-361.9,-105.9,-367.8,-107.6,-373.9,-109.0,-380.1,-110.0,-386.3,-110.8,-392.5,-111.3,-398.8,-111.7,-405.1,-111.9,-411.4,-111.9,-417.7,-111.9,-424.0,-111.7,-430.3,-111.5,-436.6,-111.1,-442.9,-110.8,-449.2,-110.3,-455.5,-109.8,-461.8,-109.3,-468.1,-108.7,-474.4,-108.1,-480.6,-107.5,-486.9,-106.8,-493.2,-106.1,-499.5,-105.4,-505.7,-104.7,-512.0,-103.8,-518.2,-102.9,-524.5,-101.9,-530.7,-100.8,-536.9,-99.7,-543.1,-98.6,-549.3,-97.4,-555.5,-96.1,-561.7,-94.9,-567.9,-93.6,-574.0,-92.3,-580.2,-91.0,-586.4,-89.7,-592.6,-88.5,-598.7,-87.2,-604.9,-86.0,-611.1,-84.8,-617.3,-83.6,-623.5},
{348.6,-134.2,-279.9,-132.5,-286.9,-130.8,-294.0,-129.0,-301.0,-127.2,-308.1,-125.4,-315.1,-123.6,-322.1,-121.7,-329.2,-120.0,-336.2,-118.2,-343.3,-116.6,-350.3,-115.0,-357.4,-113.6,-364.5,-112.2,-371.7,-111.0,-378.8,-110.0,-386.0,-109.2,-393.2,-108.5,-400.5,-108.1,-407.7,-107.8,-415.0,-107.6,-422.2,-107.6,-429.5,-107.5,-436.8,-107.5,-444.0,-107.6,-451.3,-107.6,-458.6,-107.5,-465.8,-107.4,-473.1,-107.2,-480.3,-106.9,-487.6,-106.5,-494.9,-105.8,-502.1,-105.0,-509.3,-104.1,-516.5,-103.0,-523.7,-101.9,-530.9,-100.6,-538.0,-99.4,-545.2,-98.0,-552.3,-96.6,-559.4,-95.2,-566.6,-93.7,-573.7,-92.2,-580.8,-90.7,-587.9,-89.2,-595.0,-87.8,-602.1,-86.3,-609.2,-84.9,-616.4,-83.6,-623.5},
{560.0,-396.0,136.4,-406.2,130.7,-415.5,123.8,-419.9,113.1,-421.2,101.6,-421.3,89.9,-420.6,78.3,-419.3,66.7,-417.7,55.1,-415.7,43.6,-413.3,32.2,-410.7,20.8,-407.9,9.5,-404.7,-1.7,-401.2,-12.8,-397.3,-23.8,-393.1,-34.7,-388.6,-45.5,-383.8,-56.1,-378.9,-66.7,-373.7,-77.2,-368.3,-87.5,-362.7,-97.7,-356.9,-107.9,-350.9,-117.9,-344.6,-127.7,-338.1,-137.4,-331.4,-146.9,-324.3,-156.2,-316.8,-165.2,-309.0,-173.8,-300.5,-181.8,-291.3,-189.0,-281.6,-195.4,-271.3,-201.0,-260.8,-206.0,-250.1,-210.7,-239.4,-215.3,-228.7,-220.0,-218.2,-225.1,-207.6,-229.9,-196.9,-234.4,-186.0,-238.8,-175.2,-243.1,-164.5,-247.6,-154.0,-252.8,-144.3,-259.3,-137.8,-268.8,-134.2,-279.9},
{555.3,110.0,-58.1,118.4,-50.1,126.9,-42.3,135.5,-34.5,144.0,-26.6,152.4,-18.7,160.7,-10.6,168.8,-2.4,176.6,6.1,184.6,14.5,192.6,22.8,200.6,31.2,208.4,39.7,216.0,48.4,223.2,57.5,229.8,67.0,235.4,77.1,239.2,88.0,239.9,99.5,238.7,111.1,237.1,122.5,236.9,134.1,240.0,145.1,246.1,155.0,253.3,164.0,261.3,172.4,269.8,180.2,278.8,187.4,288.3,194.0,298.5,199.5,309.5,202.8,320.9,201.5,331.3,196.4,340.5,189.4,348.3,180.9,354.8,171.4,360.6,161.3,365.8,151.0,370.7,140.5,375.3,129.9,379.0,119.0,381.1,107.6,384.0,96.4,390.9,87.3,400.7,81.2,411.2,76.5,422.1,72.4,433.1,69.1,444.4,66.5},
{732.1,-330.0,183.5,-345.1,185.4,-360.1,188.2,-375.2,190.1,-390.3,188.1,-401.7,178.3,-408.6,164.8,-413.0,150.2,-415.9,135.2,-417.9,120.1,-419.0,104.9,-419.1,89.6,-418.4,74.4,-417.0,59.2,-414.9,44.1,-412.2,29.1,-408.9,14.2,-405.0,-0.5,-400.4,-15.1,-395.2,-29.4,-389.4,-43.5,-383.2,-57.5,-376.6,-71.2,-369.7,-84.8,-362.4,-98.2,-354.8,-111.4,-346.8,-124.4,-338.3,-137.1,-329.4,-149.5,-320.0,-161.5,-309.8,-172.9,-298.7,-183.3,-286.4,-192.3,-273.3,-200.0,-259.5,-206.6,-245.5,-212.7,-231.5,-218.7,-217.8,-225.3,-203.8,-231.5,-189.7,-237.1,-175.5,-242.7,-161.6,-248.9,-148.4,-256.6,-136.5,-266.1,-126.1,-277.3,-116.8,-289.4,-108.0,-301.8,-99.3,-314.4,-90.2,-326.6},
},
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
	return add(self, { k = "text", f = size >= 14, x = x, y = y, w = w, h = h, text = text, s = size, c = opt.c or C.ink, al = opt.al or "l", va = opt.va or "c", wrap = opt.wrap or false, out = opt.out or false, a = opt.a or 0 })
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
		if c.k=="text" then s=at..c.text.."\1"..c.s.."\1"..hx(c.c).."\1"..c.al.."\1"..c.va.."\1"..(if c.wrap then 1 else 0)
		elseif c.k=="pic" then s=at..c.key.."\1"..hx(c.c).."\1"..c.rot
		else s=at..hx(c.c1).."\1"..hx(c.c2).."\1"..hx(c.sc or nil).."\1"..c.sw.."\1"..c.r.."\1"..(c.n or "") end
		if self.last[i]~=s then self.last[i]=s OUT("C",self.id,i,s) end
	end
	if self.sent~=self.n then self.sent=self.n OUT("L",self.id,self.n) for i=#self.last,self.n+1,-1 do self.last[i]=nil end end
end
return Paint

end
MODS.View=function(script,require)

-- 3D 場景：真實海岸線、城鎮、迷霧、船、鏡頭、砲火。
local Lighting = game:GetService("Lighting")
local Assets = require(script.Parent.Assets)
local Map = require(script.Parent.MapData)
local Nav = require(script.Parent.Nav)
local Npc = require(script.Parent.Npc)
local D = require(script.Parent.Data)
local Fight = require(script.Parent.Fight)
local SHIPS, FOES, PORTS, ROUTES, FOGS = D.SHIPS, D.FOES, D.PORTS, D.ROUTES, D.FOGS
local S = Map.S
local sin, cos, max, min, pi = math.sin, math.cos, math.max, math.min, math.pi
local clamp, V3 = math.clamp, Vector3.new
local TAU = pi * 2
local WAR = V3(9000, 0, 0) -- 海戰、編隊、船塢用的另一片海

local View = { T = 0, MS = .6, p = 4, at = 4, x = PORTS.W.sx, z = PORTS.W.sz, follow = true, yaw = -pi / 2, w = 932, h = 430, S = S, WAR = WAR }
local W -- 目前的世界
local folder, cam
local function rn(v) return (math.random() - .5) * 2 * v end
local wrap = Fight.wrap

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
function View.sea(dt)
	for _, w in waves do
		w.t.OffsetStudsU = (w.t.OffsetStudsU + dt * w.u) % w.n
		w.t.OffsetStudsV = (w.t.OffsetStudsV + dt * w.v) % w.n
	end
end
local MW, MD = Map.W * 4, Map.H * 4
local function water()
	workspace.Terrain:Clear()
	local sea = Instance.new("Folder"); sea.Name = "Sea"; sea.Parent = folder
	local x0, z0, sheet = Map.x0 * S, Map.z0 * S, Assets.sheet(1024)
	for i = 0, 11 do
		local p = sheet:Clone()
		p.TextureContent, p.CastShadow = Assets.sea[i + 1], false
		p.Position = V3(x0 + i % 4 * 1024 + 512, 0, z0 + i // 4 * 1024 + 512)
		p.Parent = sea
	end
	for i = 0, 1 do for j = 0, 1 do ripple(x0 + (i + .5) * MW / 2, z0 + (j + .5) * MD / 2, MW / 2, MD / 2, sea) end end
	flat(WAR.X, 0, WAR.Z, 2000, 2000, sea).Color = Color3.fromRGB(20, 92, 132)
	ripple(WAR.X, WAR.Z, 2000, 2000, sea)
end

-- ---------- 陸地、城鎮、樹、雲 ----------
local grown, clouds, routes, curves = {}, {}, {}, {}
local function props(progress)
	local land = Instance.new("Folder"); land.Name = "Land"; land.Parent = folder
	for i in Map.chunks do
		local k = "land" .. i - 1
		local p = Assets.mesh[k]
		p.CastShadow, p.CFrame, p.Parent = false, CFrame.new(Assets.center[k]), land
	end
	local function put(key, x, y, z, rot, k)
		local p = Assets.mesh[key]:Clone()
		p.Size *= k
		p.CFrame = CFrame.new(x * S, y, z * S) * CFrame.Angles(0, rot, 0) * CFrame.new(Assets.center[key] * k)
		p.CastShadow = false
		p.Parent = land
		return p
	end
	local KIND = { [0] = "town_a", "town_b", "town_c", "town_d", "town_e", "town_f" }
	for _, q in Map.props do
		local p = put(KIND[q[1]], q[2], q[4], q[3], q[5], q[6])
		if q[8] == 1 then grown[q[7]] = grown[q[7]] or {}; table.insert(grown[q[7]], p) end
	end
	progress(.2)
	for i, q in Map.trees do
		put("tree" .. q[1], q[2], q[4], q[3], q[5], q[6])
		if i % 400 == 0 then task.wait() end
	end
	progress(.5)
	-- 迷霧：一朵朵柔邊的雲疊起來，不同高度才有層次
	local sky = Instance.new("Folder"); sky.Name = "Clouds"; sky.Parent = folder
	local films = {}
	for i = 1, 3 do films[i] = Assets.film("Decal", "cloud" .. i) end
	for i, q in Map.clouds do
		local w = q[4] * S * 1.3
		local p = flat(q[2] * S, q[5] + (i * 7 % 5) * 2, q[3] * S, w, w, sky)
		p.Transparency = 1
		p.CFrame *= CFrame.Angles(0, i * 1.9, 0)
		local g = films[i % 3 + 1]:Clone()
		g.Parent = p
		clouds[q[1]] = clouds[q[1]] or {}
		table.insert(clouds[q[1]], { p = p, g = g, a = 0, at = p.Position, d = (i * 37 % 100) / 100 })
		if i % 400 == 0 then task.wait() end
	end
	-- 地圖外面整片都是雲
	local x0, z0 = Map.x0 * S, Map.z0 * S
	local x1, z1 = x0 + MW, z0 + MD
	for i = -2, 3 do for j = -2, 3 do
		local x, z = x0 + (i + .5) * 1400, z0 + (j + .5) * 1400
		local function slab(ax, bx, az, bz)
			ax, bx, az, bz = max(ax, x - 700), min(bx, x + 700), max(az, z - 700), min(bz, z + 700)
			if bx - ax < 1 or bz - az < 1 then return end
			flat((ax + bx) / 2, 10, (az + bz) / 2, bx - ax, bz - az, sky).Color = Color3.fromRGB(236, 242, 247)
		end
		slab(-1e5, x0, -1e5, 1e5); slab(x1, 1e5, -1e5, 1e5); slab(x0, x1, -1e5, z0); slab(x0, x1, z1, 1e5)
	end end
	progress(.8)
	-- 航線：海面上的虛線
	local lane = Instance.new("Folder"); lane.Name = "Routes"; lane.Parent = folder
	for r in ROUTES do
		local n = max(4, math.floor(ROUTES[r].len / 7))
		local g = { m = Instance.new("Folder"), parts = {} }
		for i = 0, n - 1 do
			local a, b = curves[r]((i + .2) / n), curves[r]((i + .75) / n)
			local p = Instance.new("Part")
			p.Anchored, p.CanCollide, p.CastShadow, p.CanQuery, p.CanTouch = true, false, false, false, false
			p.Material, p.Size = Enum.Material.Neon, V3(1.5, .2, (b - a).Magnitude * S)
			local A, B = V3(a.X * S, .9, a.Y * S), V3(b.X * S, .9, b.Y * S)
			p.CFrame = CFrame.lookAt((A + B) / 2, B)
			p.Parent = g.m
			g.parts[i + 1] = p
		end
		routes[r] = g
		g.lane = lane
	end
end
for r, c in Map.curves do
	curves[r] = function(u)
		local v = clamp(u, 0, 1) * 48
		local i = min(47, math.floor(v))
		local f, o = v - i, 2 + i * 2
		return Vector2.new(c[o] + (c[o + 2] - c[o]) * f, c[o + 1] + (c[o + 3] - c[o + 1]) * f)
	end
end
View.curves = curves

function View.build(progress)
	cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	folder = Instance.new("Folder"); folder.Name = "View"; folder.Parent = workspace
	water()
	props(progress)
	View.fxInit()
	task.spawn(function()
		local ok, err = pcall(Assets.loadFine)
		if not ok then warn("精細船模沒有準備好，先用一般船模：", err) end
	end)
end

-- 迷霧：船開過的地方，那裡的雲就散開
local fogN = -1
function View.reveal(dt)
	if W.fogN ~= fogN then
		fogN = W.fogN
		for k, l in clouds do if k ~= "none" then l.quiet = false; for _, c in l do if type(c) == "table" then c.to = if W:seen(c.at.X / S, c.at.Z / S) then 1 else 0 end end end end
	end
	for k, l in clouds do
		if l.quiet or k == "none" then continue end
		l.quiet = true
		for _, c in l do
			if type(c) ~= "table" or c.a == (c.to or 0) then continue end
			c.a = clamp(c.a + clamp(c.to - c.a, -dt * .6, dt * (.45 + c.d * .5)), 0, 1)
			c.g.Transparency = c.a
			c.p.Position = c.at + V3(0, c.a * 14, 0)
			if c.a ~= c.to then l.quiet = false elseif c.a == 1 then c.p.Parent = nil end
		end
	end
	for p, l in grown do
		local on = W.known[p] and W.dev[p] >= 60
		if l.on ~= on then l.on = on; for _, h in l do if typeof(h) == "Instance" then h.Transparency = if on then 0 else 1 end end end
	end
end
-- 重新開始時把雲放回來
function View.setWorld(w)
	W = w
	fogN = -1
	for _, l in clouds do
		l.quiet = false
		for _, c in l do if type(c) == "table" then if not c.p.Parent then c.p.Parent = folder.Clouds end; c.a = 0; c.g.Transparency = 0; c.p.Position = c.at end end
	end
end

-- ---------- 船 ----------
-- 海圖上的船：原本大小的一半
local SC = { boat = 1.15, caravel = 1, sloop = .875, brig = .66, galleon = .61, frigate = .56, heavy = .52, liner = .48 }
local units, moveP, moveC = {}, {}, {}
local fire, smokeAt, splash, spark
local function unit(key, type, team)
	local o = units[key]
	local fine = View.fine and Assets.fine[type] or false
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
function View.clearUnits() for k in units do drop(k) end end
function View.kick(key, v) local o = units[key]; if o then o.roll += v end end

-- s：x,z（stud）、h 船頭方向、v 速度、w 轉向、len、beam、id、hp、max、dead；k 放大倍率
local function pose(o, s, k, dt)
	do OUT("S", o.type, o.team or "", math.round(s.x*10)/10, math.round(s.z*10)/10, math.round(s.h*100)/100, s.len, s.beam, s.hp/s.max, s.dead, s.v) return end
	k = math.round(k * 25) / 25
	local z = o.base * k
	if o.k ~= k then
		o.k = k
		for i, p in o.parts do p.Size = o.size[i] * z end
		local h = o.off[o.hull] * z
		o.a.Position, o.b.Position = V3(s.beam * .22, .5, -s.len * .36) - h, V3(-s.beam * .22, .5, -s.len * .36) - h
		o.c.Position, o.d.Position = V3(s.beam * .44, .42, -s.len * .1) - h, V3(-s.beam * .44, .42, -s.len * .1) - h
	end
	local T, big = View.T, min(1, 16 / s.len)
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

-- 船隊在哪裡（海圖座標）
local function raidU(r, p) local u = clamp(70 / ROUTES[r].len, .12, .45); return if ROUTES[r].a == p then u else 1 - u end
local function along(f, P)
	local R = ROUTES[f.r]
	if f.loop then
		local e, q = raidU(f.r, f.from), min(P, 1 - P) * 2
		return if R.a == f.from then e * q else 1 - (1 - e) * q
	end
	return if f.from ~= R.a then 1 - P else P
end
local function sailing(f) return f.st == "sail" or f.st == "fight" or f.st == "sea" or f.st == "wreck" end
function View.whereIs(f) if f.i == 1 and W:free1() then local x, z = W:where(); return Vector2.new(x, z) end; if sailing(f) then return curves[f.r](along(f, f.p)) end; return Vector2.new(PORTS[f.port].sx, PORTS[f.port].sz) end
function View.meetAt(f) if f.i == 1 and W:free1() then return View.whereIs(f) end; return curves[f.r](if f.loop then raidU(f.r, f.from) else .5) end

local function slim(n) return if n > 6 then .72 elseif n > 3 then .85 else 1 end
local function bigFirst(l)
	l = table.clone(l)
	table.sort(l, function(a, b) local x, y = SHIPS[a.type].len, SHIPS[b.type].len; if x ~= y then return x > y end; return a.id < b.id end)
	return l
end
-- 停港：同一支船隊停成一群，大船靠碼頭，小船排外圈
local function berth(l, port, zone, far)
	local out, z, MS = {}, slim(#l) * View.MS, View.MS
	if #l == 0 then return out end
	local function size(s) return SHIPS[s.type].len * SC[s.type] * z + 5 * MS, SHIPS[s.type].beam * SC[s.type] * z + 6 * MS end
	local area = 0
	for _, s in l do local a, b = size(s); area += a * b end
	local wide = max((size(l[1])), math.sqrt(area) * 1.35)
	local rows, w = { {} }, 0
	for _, s in l do
		local q = size(s)
		if w > 0 and w + q > wide + 1 then table.insert(rows, {}); w = 0 end
		table.insert(rows[#rows], s)
		w += q
	end
	local P = PORTS[port]
	local a, off = math.rad(P.a), 2 + far * MS
	for n, row in rows do
		local deep, tot = 0, 0
		for _, s in row do local x, y = size(s); deep = max(deep, y); tot += x end
		local u = -tot / 2 + ((if n % 2 == 0 then 7 else -4) + zone * 62) * MS
		for _, s in row do
			local q = size(s)
			local c, d = u + q / 2, off + deep / 2 + (s.id % 3 - 1) * 1.5 * MS
			out[s] = { P.sx + sin(a) * d + cos(a) * c, P.sz + cos(a) * d - sin(a) * c, a + pi / 2 + (s.id * 7 % 5 - 2) * .06 }
			u += q
		end
		off += deep
	end
	return out
end

local function raidRoute(p) for r, R in ROUTES do if W:open(r) and (R.a == p or R.b == p) then return r end end; return nil end
function View.raiders()
	local v, out = W.rival, {}
	if not v then return out end
	local F = W.fleets[1]
	for _, p in W:left() do
		local duel = W:canDuel(p)
		if not duel and v.at ~= p then continue end
		local on = not F.pts and F.duty and F.duty.p == p and not F.legs and not F.loop and sailing(F)
		local r = if on then F.r else raidRoute(p)
		if r then table.insert(out, { p = p, duel = duel, foes = if duel then W:duel() else W:raid(), at = curves[r](if on then .5 else raidU(r, p)) }) end
	end
	return out
end

-- 海盜頭目：平常停在航線的三分之二處，主力來討伐時迎到中間
function View.bosses()
	local out, F = {}, W.fleets[1]
	for i, b in D.BOSSES do
		if not W:bossUp(i) then continue end
		local on = not F.pts and F.hunt == i and not F.legs and sailing(F)
		table.insert(out, { i = i, foes = b.foes, at = curves[b.r](if on then .5 else b.at or .68) })
	end
	return out
end

local LANE, HOT, BAD = Color3.fromRGB(214, 232, 226), Color3.fromRGB(255, 205, 60), Color3.fromRGB(255, 150, 120)
function View.mapShips(dt, pick)
	View.fine = false
	local live, MS = {}, View.MS
	local function put(key, type, team, x, z, h, v, id, fit, dead)
		live[key] = true
		local s, o = SHIPS[type], unit(key, type, team)
		local k = SC[type] * fit * MS
		local q = o.at
		if not q then q = { x = x, z = z, h = h }; o.at = q end
		local e = 1 - math.exp(-dt * 5)
		q.x += (x - q.x) * e; q.z += (z - q.z) * e
		q.h = wrap(q.h + wrap(h - q.h) * e * .7)
		pose(o, { x = q.x * S, z = q.z * S, h = q.h, v = v, w = 0, len = s.len * k * S, beam = s.beam * k * S, id = id, hp = 1, max = 1, dead = dead or 0 }, k * S, dt)
	end
	for _, f in W.fleets do
		local all = bigFirst(W:of(f.i))
		if #all == 0 then continue end
		if f.i == 1 and W:free1() then -- 主力自由航行：領頭船照路走，其他船跟在後面
			local z0, big = slim(#all) * MS, 0
			for _, s in all do big = max(big, SHIPS[s.type].len * SC[s.type]) end
			big *= z0
			local col, lead = if #all > 2 then 2 else 1, if f.pts then f.p * f.len else 0
			local lx, lz, lh = W:where()
			for n, s in all do
				local i = n - 1
				local back = i // col * big * 1.2
				local x, z, h = lx, lz, lh
				if f.pts and lead > back then x, z, h = Nav.along(f.pts, lead - back)
				else local d = back - lead; if f.pts then x, z, h = Nav.along(f.pts, 0) end; x -= sin(h) * d; z -= cos(h) * d end
				local side = if col > 1 then (i % 2 - .5) * big * .74 else 0
				put("s" .. s.id, s.type, nil, x + cos(h) * side, z - sin(h) * side, h, if f.st == "sail" then 9 elseif f.st == "sea" then (f.sail or 0) * 9 else 2, s.id, slim(#all), if f.st == "wreck" then min(2.2, .1 + f.t * .9) else nil)
			end
		elseif sailing(f) then
			local R, c, back = ROUTES[f.r], curves[f.r], f.from ~= ROUTES[f.r].a
			local z0, big = slim(#all) * MS, 0
			for _, s in all do big = max(big, SHIPS[s.type].len * SC[s.type]) end
			big *= z0
			local col = if #all > 2 then 2 else 1
			local rows = math.ceil(#all / col)
			local gap = min(big * 1.2 / R.len, .5 / rows)
			for n, s in all do
				local i = n - 1
				local row = i // col
				local home = f.loop and f.p > .5
				local lead = if f.loop then f.p else f.p * (1 + (rows - 1) * gap) - row * gap
				local U = along(f, clamp(lead, 0, 1))
				local e = (if back then -.01 else .01) * (if home then -1 else 1)
				local a, b, b0 = c(U), c(U + e), c(U - e)
				local side = (if col > 1 then (i % 2 - .5) * big * .74 else 0) + (if f.loop then row * big * .5 else 0)
				local h = math.atan2(b.X - b0.X, b.Y - b0.Y)
				put("s" .. s.id, s.type, nil, a.X + cos(h) * side, a.Y - sin(h) * side, h, if f.st == "sail" then 9 else 2, s.id, slim(#all))
			end
		else
			local n = 0
			for _, q in W.fleets do if q.i < f.i and q.port == f.port and not sailing(q) then n += 1 end end
			for s, q in berth(all, f.port, ({ 0, -1, 1 })[n + 1], 0) do put("s" .. s.id, s.type, nil, q[1], q[2], q[3], 0, s.id, slim(#all)) end
		end
	end
	local idle, home = {}, false
	for _, s in W.ships do if s.f == 0 then table.insert(idle, s) end end
	for _, q in W.fleets do if q.port == "W" and not sailing(q) and #W:of(q.i) > 0 then home = true end end
	idle = bigFirst(idle)
	for s, q in berth(idle, "W", 0, if home then 46 else 8) do put("s" .. s.id, s.type, nil, q[1], q[2], q[3], 0, s.id, slim(#idle)) end
	-- 航線的虛線只在選航線的畫面出現
	for r, g in routes do
		local show = pick == r
		if show then OUT("R", r, 1) end
		if g.on ~= show then g.on = show; g.m.Parent = if show then g.lane else nil end
		if show and g.col ~= HOT then g.col = HOT; for _, p in g.parts do p.Color = HOT; p.Transparency = 0 end end
	end
	-- 海盜：在航線附近遊蕩，看到值錢的貨會追
	local F = W.fleets[1]
	for r in ROUTES do
		local q = W.pack[r]
		if not q or not W:seen(q.x, q.z) or (F.duty or F.hunt) and F.r == r then continue end
		local l = W:foes(r)
		local n = if View.at > 1.3 then #l else min(1, #l)
		local go = q.on or q.busy <= 0
		for i = 1, n do
			local t = FOES[l[i]].type
			local gap = SHIPS[t].len * SC[t] * MS
			local back, side = (i - 1) // 2 * gap * 1.2 + (i - 1) % 2 * gap * .5, if n > 1 then ((i - 1) % 2 - .5) * gap * 1.1 else 0
			put("p" .. r .. "_" .. i .. l[i], t, "p", q.x - sin(q.h) * back + cos(q.h) * side, q.z - cos(q.h) * back - sin(q.h) * side, q.h, if q.on then 9 elseif go then 5 else 1, r * 3 + i, .92)
		end
		if q.busy > 0 and math.random() < dt * 4 then smokeAt(V3((q.x + rn(12 * MS)) * S, 6, (q.z + rn(12 * MS)) * S), 3) end
	end
	-- 來往的商船和漁船：只畫鏡頭附近、霧散開的地方
	View.npcs = {}
	if View.at > 1.15 then
		local far = View.w / View.at * .75 + 30
		for _, q in Npc.list(W) do
			if (q.x - View.x) ^ 2 + (q.z - View.z) ^ 2 > far * far or not W:seen(q.x, q.z) then continue end
			table.insert(View.npcs, q)
			local c, n = SHIPS[q.types[1]].len * SC[q.types[1]] * MS * .85, #q.types
			for i, t in q.types do
				local back, side = (i - 1) * c * .95, if n > 1 then ((i % 2) - .5) * c * .8 else 0
				put("n" .. q.id .. "_" .. i, t, "n", q.x - sin(q.h) * back + cos(q.h) * side, q.z - cos(q.h) * back - sin(q.h) * side, q.h, if q.kind == "fish" then 2 else 6, q.id + i, .85)
			end
		end
	end
	for _, q in View.bosses() do
		for i, k in q.foes do
			local t = FOES[k].type
			local a = View.T * .12 + (i - 2) * TAU / (#q.foes - 1)
			local d = if i == 1 then 0 else (11 + SHIPS[t].len * SC[t] * .2) * MS -- 旗艦在中間，手下圍一圈
			put("b" .. q.i .. i .. k, t, "p", q.at.X + sin(a) * d, q.at.Y + cos(a) * d, a + pi / 2, if i == 1 then 1 else 4, i * 7 + 1, if i == 1 then 1.15 else .85)
		end
	end
	for _, q in View.raiders() do
		for i, k in q.foes do
			local t = FOES[k].type
			local a = -View.T * .2 + (i - 1) * TAU / #q.foes
			local d = (13 + SHIPS[t].len * SC[t] * .12) * MS
			put("g" .. q.p .. i .. k, t, "g", q.at.X + sin(a) * d, q.at.Y + cos(a) * d, a - pi / 2, 5, i * 5 + 2, .85)
		end
	end
	for _, f in W.fleets do
		if f.st == "fight" and math.random() < dt * 5 then
			local c = View.meetAt(f)
			smokeAt(V3((c.X + rn(14 * MS)) * S, 6, (c.Y + rn(14 * MS)) * S), 4)
		end
	end
	View.wayTo(W.fleets[1])
	for k in units do if not live[k] then drop(k) end end
	flush()
end
-- 主力接下來要走的路：一段一段的金色虛線
local way = {}
function View.wayTo(f)
	do if f.pts and f.st == "sail" then local s=f.p*f.len local l={} local n=math.ceil((f.len-s)/8) for i=0,n do local x,z=Nav.along(f.pts,s+(f.len-s)*i/math.max(1,n)) table.insert(l,math.round(x*10)/10) table.insert(l,math.round(z*10)/10) end OUT("Y",table.concat(l,",")) end return end
	local n = 0
	if f.pts and f.st == "sail" then
		local s, gap = f.p * f.len, max(6, f.len / 60)
		s = math.ceil(s / gap) * gap
		while s + gap * .5 < f.len do
			n += 1
			local x, z, h = Nav.along(f.pts, s + gap * .25)
			local o = way[n]
			if not o then
				o = Instance.new("Part")
				o.Anchored, o.CanCollide, o.CastShadow, o.CanQuery, o.CanTouch = true, false, false, false, false
				o.Material, o.Color = Enum.Material.Neon, HOT
				way[n] = o
			end
			o.Size = V3(1.8 * View.MS, .2, gap * .5 * S)
			o.CFrame = CFrame.new(x * S, 1, z * S) * CFrame.Angles(0, h, 0)
			if o.Parent ~= folder then o.Parent = folder end
			s += gap
		end
	end
	for i = n + 1, #way do if way[i].Parent then way[i].Parent = nil end end
end

-- ---------- 編隊：船在海上排成兩排，往右航行 ----------
local ms = nil
function View.resetMuster() ms = nil end
function View.muster(dt, ids)
	if not ms then ms = { z = 0, at = {}, R = 0, fresh = true } end
	local m = ms
	View.fine = true
	m.z += dt * 7
	local l = {}
	for _, id in ids do local s = W:ship(id); if s then table.insert(l, s) end end
	l = bigFirst(l)
	local L = if #l > 0 then SHIPS[l[1].type].len else 10
	local tgt, back = {}, if #l > 3 then math.ceil(#l / 2) else 0
	for n, s in l do -- 大船在後排，小船在前排；兩排錯開
		local far = n <= back
		local k, i = if far then back else #l - back, if far then n else n - back
		tgt[s.id] = { ((k + 1) / 2 - i) * L * 1.3 + (if back == 0 then 0 elseif far then -.22 else .22) * L, if back > 0 then (if far then -.5 else .5) * L * 1.05 elseif #l > 1 then (i % 2 - .5) * L * .5 else 0 }
	end
	local R0 = max(L * 1.5, L * 1.3 * (if back > 0 then back else #l))
	m.R = if m.fresh then R0 else m.R + (R0 - m.R) * (1 - math.exp(-dt * 1.9))
	m.L = L
	for _, s in l do local t = tgt[s.id]; if not m.at[s.id] then m.at[s.id] = { x = t[1] - (if m.fresh then L * .4 else R0 * 1.2), z = t[2], type = s.type } end end
	local e, live = 1 - math.exp(-dt * 1.9), {}
	m.fresh = false
	for id, a in m.at do
		local t, q, v = tgt[id], SHIPS[a.type], 8
		if t then
			local dx = t[1] - a.x
			v += clamp(dx * .5, 0, 9)
			a.x += dx * e; a.z += (t[2] - a.z) * e
		else
			a.x -= dt * L * 1.5
			if a.x < -R0 * 1.6 then m.at[id] = nil; continue end
		end
		local key = "m" .. id
		live[key] = true
		pose(unit(key, a.type, nil), { x = WAR.X + a.x + m.z - 400, z = WAR.Z + a.z, h = pi / 2, v = v, w = 0, len = q.len, beam = q.beam, id = id, hp = 1, max = 1, dead = 0 }, 1, dt)
	end
	if m.z > 900 then m.z = 0; for _, o in units do o.trail:Clear(); o.trail2:Clear() end end
	for k in units do if not live[k] then drop(k) end end
	flush()
end
-- 編隊裡的一艘船在畫面上的位置：水面上的中心、左右半寬
function View.musterAt(id)
	local a = ms and ms.at[id]
	if not a then return nil end
	local x, q = a.x + ms.z - 400, SHIPS[a.type]
	return cam:WorldToViewportPoint(WAR + V3(x, 1, a.z)), cam:WorldToViewportPoint(WAR + V3(x + q.len * .62, 1, a.z)), cam:WorldToViewportPoint(WAR + V3(x, q.len * .7, a.z))
end
-- ---------- 船塢 ----------
local yard = nil
function View.yardShow(type, launch) View.clearUnits(); yard = { type = type, launch = launch, t = View.T } end
function View.yard(dt)
	if not yard then return end
	View.fine = true
	local s, t = SHIPS[yard.type], View.T - yard.t
	local e = if yard.launch then 1 - (1 - min(1, t / 2.4)) ^ 3 else 1
	if yard.launch and t > 1 and t < 1.9 then splash(WAR + V3(rn(s.beam), 0, s.len * .4), 6) end
	pose(unit("yard", yard.type, nil), { x = WAR.X, z = WAR.Z - s.len * 1.6 * (1 - e), h = 0, v = 0, w = 0, len = s.len, beam = s.beam, id = 1, hp = 1, max = 1, dead = 0 }, 1, dt)
	flush()
end

-- ---------- 砲火 ----------
local balls, puffs, pi0 = {}, {}, 0
function View.fxInit()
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
		em(a, "smoke", smoke, Color3.fromRGB(232, 228, 220), NumberSequence.new(3, 9), NumberRange.new(1, 2.2), NumberRange.new(2, 7), V3(0, 2, 0), 0, .35)
		em(a, "dark", smoke, Color3.fromRGB(58, 54, 52), NumberSequence.new(3, 8), NumberRange.new(1.4, 2.4), NumberRange.new(2, 5), V3(0, 3, 0), 0, .4)
		em(a, "splash", smoke, Color3.fromRGB(240, 252, 255), NumberSequence.new(1.6, 4), NumberRange.new(.6, 1.1), NumberRange.new(9, 17), V3(0, -26, 0), .1, .2)
		em(a, "wood", "rbxasset://textures/particles/sparkles_main.dds", Color3.fromRGB(255, 178, 84), NumberSequence.new(1.6, .3), NumberRange.new(.4, .9), NumberRange.new(8, 18), V3(0, -20, 0), .7, 0)
		em(a, "fire", "rbxasset://textures/particles/fire_main.dds", Color3.fromRGB(255, 150, 60), NumberSequence.new(4, 1), NumberRange.new(.4, .8), NumberRange.new(2, 6), V3(0, 5, 0), .9, .1)
		a.Parent = host
		puffs[i] = a
	end
	for i = 1, 90 do
		local p = Instance.new("Part")
		p.Shape, p.Size, p.Color, p.Material = Enum.PartType.Ball, V3(1.5, 1.5, 1.5), Color3.fromRGB(28, 28, 30), Enum.Material.SmoothPlastic
		p.Anchored, p.CanCollide, p.CanQuery, p.CastShadow, p.Transparency = true, false, false, false, 1
		p.Parent = folder
		balls[i] = p
	end
end
local function emit(pos, list)
	for k, n in list do OUT("F", k, n, pos.X, pos.Y, pos.Z) end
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

local function big(s, F) return if s.len > 40 then .95 elseif s.len > 25 then 1.2 elseif F.large then 1.8 else 1.5 end
View.big = big
local war = { x = 0, z = 0, R = nil }
function View.startWar(F)
	View.clearUnits()
	war = { x = 0, z = 0, R = nil }
	View.yaw = -pi / 2
	F.large = false
	for _, s in F.ships do if s.len > 40 then F.large = true end; s.px, s.pz, s.ph = s.x, s.z, s.h end
end
function View.endWar() View.clearUnits(); for _, b in balls do b.Transparency = 1 end end
-- k：兩個計算步之間的比例；extra：離上一步多少秒
function View.war(F, dt, k, extra)
	View.fine = #F.ships <= 6 -- 船多時用一般船模，避免變卡
	for _, s in F.ships do
		local z = big(s, F)
		pose(unit("w" .. s.id, s.type, if s.mine then nil else s.team or "p"), { x = WAR.X + s.px + (s.x - s.px) * k, z = WAR.Z + s.pz + (s.z - s.pz) * k, h = s.ph + wrap(s.h - s.ph) * k, v = s.v, w = s.w, len = s.len * z, beam = s.beam * z, id = s.id, hp = s.hp, max = s.max, dead = s.dead }, z, dt)
	end
	local i = 0
	for _, b in F.balls do
		if b.wait <= 0 and i < #balls then
			i += 1
			local p = balls[i]
			if p.Transparency ~= 0 then p.Transparency = 0 end
			OUT("B", WAR.X + b.x + b.vx * extra, b.y + b.vy * extra, WAR.Z + b.z + b.vz * extra)
			table.insert(moveP, p)
			table.insert(moveC, CFrame.new(WAR.X + b.x + b.vx * extra, b.y + b.vy * extra, WAR.Z + b.z + b.vz * extra))
		end
	end
	for j = i + 1, #balls do if balls[j].Transparency ~= 1 then balls[j].Transparency = 1 end end
	flush()
end
function View.warEvent(e, crowd)
	if e.k == "shot" then
		local b = e.b
		emit(WAR + V3(b.x, b.y, b.z), { smoke = if crowd > 30 then 1 else 3, fire = 1 })
		View.kick("w" .. b.s.id, .03 / max(1, b.s.guns / 5))
	elseif e.k == "hit" then spark(WAR + V3(e.x, e.y, e.z))
	elseif e.k == "splash" then splash(WAR + V3(e.x, .2, e.z), 5)
	elseif e.k == "sink" then
		for _ = 1, 6 do emit(WAR + V3(e.o.x + rn(e.o.len * .3), 2, e.o.z + rn(e.o.len * .3)), { fire = 8, dark = 6, wood = 8 }) end
	end
end

-- ---------- 鏡頭 ----------
local TILT, PMAX, FOV = { map = 1.05, war = 1.1 }, 7, 48
-- 拉近就放低：看全圖時幾乎往正下方看，航行時斜斜地看海
local function tilt() return TILT.map - .27 * clamp((View.at - 1.8) / 1.6, 0, 1) end
local tan = math.tan(math.rad(FOV / 2))
local pos, look, snap, lastMode, shake = V3(), V3(), true, "", 0
function View.snap() snap = true end
function View.shake(v) shake = max(shake, v) end
function View.known(free)
	local x0, x1, z0, z1 = 1e9, -1e9, 1e9, -1e9
	local function a(q) x0, x1, z0, z1 = min(x0, q.x), max(x1, q.x), min(z0, q.z), max(z1, q.z) end
	for p, q in PORTS do if W.known[p] then a(q) end end
	local e, f, g, h = W:bounds()
	x0, x1, z0, z1 = min(x0, e), max(x1, f), min(z0, g), max(z1, h)
	return x0 - 20, x1 + 20, z0 - 20, z1 + 20
end
function View.pmin(free)
	local a, b, c, d = View.known(free)
	return max(.75, min(2.4, View.w * .9 / (b - a), View.h * .7 / ((d - c) * sin(TILT.map))))
end
function View.zoom(k, free) View.p = clamp(View.p * k, View.pmin(free), PMAX) end
function View.drag(dx, dy, free)
	View.follow = false
	local a, b, c, d = View.known(free)
	View.x = clamp(View.x - dx / View.at, a, b)
	View.z = clamp(View.z - dy / View.at / sin(tilt()), c, d)
end
function View.spin(x, y, dx, dy)
	local s = sin(TILT.war)
	x -= View.w / 2; y = (y - View.h / 2) / s
	View.yaw += (x * dy / s - y * dx) / max(x * x + y * y, 1e4)
end
-- mode：map／muster／yard／war；focus：要框進畫面的點；panel：右邊面板寬
function View.camera(dt, mode, o)
	View.sea(dt)
	local VW, VH = View.w, View.h
	local asp, shift = VW / VH, o.panel or 0
	local P, L
	if mode == "yard" and yard then
		local len, t = SHIPS[yard.type].len, View.T - yard.t
		local a, r = .8 + sin(t * .22) * .22, (len * 1.45 + 5) * 1.12
		P, L = WAR + V3(sin(a) * r, len * .5 + 1.5, cos(a) * r), WAR + V3(0, len * .3, 0)
	elseif mode == "muster" and ms then
		-- 從側面斜斜看下去；上面留給人物和數值
		local e, r = .56, ms.R / (2 * tan * asp * .66)
		r = max(r, ms.L * 2.3 / (2 * tan * .62))
		local c = WAR + V3(ms.z - 400, 0, 0)
		L = c + V3(0, r * tan * .2, 0)
		P = L + V3(0, sin(e) * r, cos(e) * r)
		snap = true
	elseif mode == "war" then
		local F, e = o.F, TILT.war
		local cy, sy = cos(View.yaw), sin(View.yaw)
		local u0, u1, v0, v1, m0 = 1e9, -1e9, 1e9, -1e9, 0
		for _, s in F.ships do
			if s.dead >= 2.5 then continue end
			local u, v, m = s.x * cy - s.z * sy, s.x * sy + s.z * cy, s.len * .9 + 3
			u0, u1, v0, v1 = min(u0, u - m), max(u1, u + m), min(v0, v - m), max(v1, v + m)
			m0 = max(m0, s.len * big(s, F))
		end
		if u1 >= u0 then
			local d0 = clamp(max((v1 - v0) / 2 * sin(e) / (tan * .64), (u1 - u0) / 2 / (tan * asp * .88), m0 / (2 * tan * asp * .2)), 62, 330)
			local mu, mv = (u0 + u1) / 2, (v0 + v1) / 2 - d0 * tan * .09
			local cx, cz = mu * cy + mv * sy, -mu * sy + mv * cy
			local q = if war.R then 1 - math.exp(-dt * 2.4) else 1
			war.x += (cx - war.x) * q; war.z += (cz - war.z) * q
			war.R = if war.R then war.R + (d0 - war.R) * q else d0
		end
		local r = war.R or 120
		L = WAR + V3(war.x, 0, war.z)
		P = L + V3(sy * cos(e) * r, sin(e) * r, cy * cos(e) * r)
	else
		mode = "map"
		local e = tilt()
		local se = sin(e)
		if View.follow then local q = View.whereIs(W.fleets[1]); View.x, View.z = q.X, q.Y end
		View.p = clamp(View.p, View.pmin(o.free), PMAX)
		local p, x, z, sy = View.p, View.x, View.z, 0
		if o.focus and #o.focus > 0 then
			local x0, x1, z0, z1 = 1e9, -1e9, 1e9, -1e9
			for _, q in o.focus do x0, x1, z0, z1 = min(x0, q.X), max(x1, q.X), min(z0, q.Y), max(z1, q.Y) end
			p = min(4.6, (VW - shift) * .8 / (x1 - x0 + 34), VH * .62 / ((z1 - z0) * se + 30))
			x, z, sy = (x0 + x1) / 2, (z0 + z1) / 2, 0
		end
		View.at += (p - View.at) * (if snap then 1 else 1 - math.exp(-dt * (if o.touch then 30 else 4)))
		p = View.at
		View.MS = min(2.3, (1.5 / p) ^ (if p > 1.5 then .55 else .85))
		local r = VH / (2 * tan * p)
		L = V3(x, 0, z + sy / p / se) * S
		P = L + V3(0, se * r, cos(e) * r) * S
	end
	if shift > 0 then
		-- 面板佔右邊：把鏡頭往右移，主角就落在左邊空出來的地方
		local r = (P - L)
		local right = V3(0, 1, 0):Cross(r).Unit * (shift / VW * r.Magnitude * tan * asp)
		P += right; L += right
	end
	if mode ~= lastMode then lastMode = mode; snap = true end
	local k = if snap then 1 else 1 - math.exp(-dt * (if mode == "map" and o.touch then 40 else 4))
	snap = false
	pos = pos:Lerp(P, k); look = look:Lerp(L, k)
	local j = V3()
	if shake > 0 then j = V3(rn(shake), rn(shake), 0); shake = max(0, shake - dt * 2.4) end
	OUT("K", pos.X + j.X, pos.Y + j.Y, pos.Z + j.Z, look.X + j.X, look.Y + j.Y, look.Z + j.Z, mode)
	cam.FieldOfView = FOV
	cam.CFrame = CFrame.lookAt(pos + j, look + j)
	local near = mode == "muster" or mode == "yard"
	if View.near ~= near then
		View.near = near
		Lighting.FogStart, Lighting.FogEnd = if near then 180 else 1e5, if near then 760 else 1e5
	end
end
-- 螢幕上的一點（像素）→ 海圖座標
function View.toMap(px, py)
	local size = cam.ViewportSize
	local f = (look - pos).Unit
	local r = f:Cross(V3(0, 1, 0)).Unit
	local u = r:Cross(f)
	local d = f + r * ((px - size.X / 2) / (size.Y / 2) * tan) - u * ((py - size.Y / 2) / (size.Y / 2) * tan)
	if d.Y > -.01 then return nil end
	local t = -pos.Y / d.Y
	return (pos.X + d.X * t) / S, (pos.Z + d.Z * t) / S
end
-- 海圖座標 → 畫面座標（由 Client 換算成介面的點）
function View.toView(x, y, z) return cam:WorldToViewportPoint(V3(x * S, y * S, z * S)) end
function View.warToView(x, y, z) return cam:WorldToViewportPoint(WAR + V3(x, y, z)) end

return View

end
MODS.Town=function(script,require)
local Town={}
function Town.build() end function Town.load() end
local X0,Y0,IW,IH=0,0,1,1
function Town.show(place,port,w,h,right) local D=require(script.Parent.Data) local q=D.FAC[port] or {} IW=math.max(w,h*4/3) IH=IW/(4/3) X0,Y0=(w-IW)/2,(h-IH)/2 OUT("T",place,if q.pal then 1 else 0,if q.dock then 1 else 0,if q.inn then 1 else 0,right) end
function Town.hide() end
function Town.at(u,v) return X0+u*IW,Y0+v*IH end
return Town
end
MODS.Sheets=function(script,require)

-- 右邊的面板：買賣、航線、編隊、探索、提督、投資、行情、船塢、戰報。
local D = require(script.Parent.Data)
local Fight = require(script.Parent.Fight)
local Paint = require(script.Parent.Paint)
local View = require(script.Parent.View)
local SHIPS, FOES, GOODS, PORTS, ROUTES, FOGS, ADMS, RIVAL = D.SHIPS, D.FOES, D.GOODS, D.PORTS, D.ROUTES, D.FOGS, D.ADMS, D.RIVAL
local C, max, min, floor, ceil = Paint.C, math.max, math.min, math.floor, math.ceil
local FC = { Color3.fromHex("#e2572f"), Color3.fromHex("#1f8fae"), Color3.fromHex("#8a55b0") }
local NAME = { "主力船隊", "第二船隊", "第三船隊" }
local FOUND = {
	w = "這就是<em>地中海</em>！你看那海岸線，港口一座接一座。這裡的貨載得愈遠，愈值錢。", i = "義大利！<em>熱那亞的絲綢</em>載回里斯本，一趟抵得上以前十趟。",
	m = "馬德拉島！滿山都是甘蔗，<em>砂糖</em>往北邊、東邊都搶著要。", v = "這座城市真的蓋在水上！<em>威尼斯的玻璃</em>要小心搬，碎一片少一片。",
	e = "穿過一千座小島，看到<em>伊斯坦堡</em>了！市集裡的地毯堆得比桅杆還高。", x = "亞歷山卓！<em>香料</em>在這裡便宜得嚇人，載回里斯本，我們就發了。",
	d = "進到<em>北大西洋</em>了，浪好大！波爾多的葡萄又大又甜，北邊的人搶著要。", n = "<em>倫敦和阿姆斯特丹</em>！這裡的商人什麼都肯買，價錢也肯出。", j = "卑爾根，世界的北邊！<em>魚乾和木材</em>載回南邊，價錢翻好幾倍。",
}

return function(G)
	local X = { FC = FC, NAME = NAME, FOUND = FOUND, PW = 474 }
	local head, body, foot = nil, nil, nil -- 三個畫筆
	local PW, IW = X.PW, X.PW - 24
	local y = 0

	-- ---------- 小工具 ----------
	local function money(n)
		local s = tostring(math.abs(floor(n + .5)))
		repeat local k; s, k = s:gsub("^(%d+)(%d%d%d)", "%1,%2") until k == 0
		return s
	end
	local function sign(n) return (if n >= 0 then "＋" else "−") .. money(n) end
	local function cls(n) return if n >= 0 then C.up else C.dn end
	local function short(t) return if t == "brig" then "雙桅船" else (SHIPS[t].name:gsub("帆船", ""):gsub("三級", "")) end
	local function nm(s) return if s.old then "破漁船" else short(s.type) end
	local function two(p) local n = PORTS[p].name; return if utf8.len(n) > 3 then n:sub(1, utf8.offset(n, 3) - 1) else n end
	local function clock(t) t = max(0, ceil(t)); return ("%d:%02d"):format(t // 60, t % 60) end
	local function count(t) local n = 0; for _ in t do n += 1 end; return n end
	local function foePic(k) return "a-" .. (FOES[k].team or "p") .. "-" .. FOES[k].type end
	local function byPrice(l) l = table.clone(l); table.sort(l, function(a, b) return SHIPS[a].price > SHIPS[b].price end); return l end
	local function foeText(l)
		local m, o, out = {}, {}, {}
		for _, k in l do if not m[k] then m[k] = 0; table.insert(o, k) end; m[k] += 1 end
		for i, k in o do out[i] = FOES[k].title .. (if m[k] > 1 then "×" .. m[k] else "") end
		return table.concat(out, "、")
	end
	local function free() return next(G.W.hired) ~= nil end -- 雇到第一位提督後，才開放探索和投資
	-- 「開到某港」；已經在那裡就寫要去哪個設施
	local function goText(p, k)
		local W = G.W
		if W:here() == p then return "去" .. D.FACNAME[k] end
		return if #W:of(1) > 0 then ("在羅盤標出%s，開過去"):format(PORTS[p].name) else "先把船編進主力"
	end
	X.goText = goText
	-- 店裡的面板排在中間，左邊是米洛、右邊是指令；編隊整片都是海，只有挑船時才有面板
	local SHOP = { buy = true, sell = true, rush = true, market = true }
	function X.shop() return SHOP[G.sheet] == true end
	function X.bare() return G.sheet == "team" and not (G.draft and G.draft.pick) end
	function X.gapR() return if X.shop() or G.sheet == "team" then 92 else 0 end
	-- 多遠、哪個方向
	local WAY = { "往南", "往東南", "往東", "往東北", "往北", "往西北", "往西", "往西南" }
	function X.place(k) return (PORTS[k] or FOGS[k]).name end -- 記號可以是港口，也可以是還沒找到的海域
	function X.away(p)
		local a, d = G.W:bearing(p)
		return if d < 17 then "就在這裡" else (if d < 160 then "近" elseif d < 340 then "中" elseif d < 580 then "遠" else "很遠") .. "，" .. WAY[floor((a % (math.pi * 2)) / (math.pi / 4) + .5) % 8 + 1]
	end
	-- 主力正要去哪裡
	function X.whither(f)
		local p = if f.legs then f.legs[#f.legs].to else f.to
		return if p then PORTS[p].name else "海上"
	end
	X.money, X.sign, X.cls, X.short, X.two, X.clock, X.count, X.foePic, X.byPrice, X.free, X.nm = money, sign, cls, short, two, clock, count, foePic, byPrice, free, nm

	-- 勝算：在背景慢慢算，算好再更新
	local OD, busy = {}, nil
	local function okey(mine, foes)
		local l = {}
		for i, m in mine do l[i] = if type(m) == "table" then m.type .. "!" else m end
		table.sort(l)
		return table.concat(l, ",") .. "|" .. table.concat(foes, ",")
	end
	local function odds(mine, foes)
		if #mine == 0 then return nil end
		local key = okey(mine, foes)
		if OD[key] == nil and busy ~= key then
			busy = key
			task.spawn(function()
				local w = 0
				for i = 0, 15 do
					task.wait()
					if busy ~= key then return end
					if Fight.new(mine, foes, 1000 + i * 77):run().state == "won" then w += 1 end
				end
				OD[key], busy = w / 16, nil
			end)
		end
		return OD[key]
	end
	local function word(o)
		if not o then return "計算中", C.dim end
		if o >= .85 then return "穩贏", C.up elseif o >= .6 then return "有利", C.up elseif o >= .35 then return "危險", C.dn end
		return "很難贏", C.dn
	end

	-- ---------- 排版 ----------
	local function title(t, right)
		head:box(0, 0, PW, 44, "bar")
		head:text(16, 0, 300, 44, t, 19, { c = C.title })
		if right then head:box(PW - 118, 8, 62, 28, "alt", { act = right[2] }); head:text(PW - 118, 8, 62, 28, right[1], 13, { al = "c" }) end
		if X.shop() then return end
		head:box(PW - 46, 6, 36, 32, "alt", { act = "close" })
		head:text(PW - 46, 6, 36, 32, "×", 17, { al = "c" })
	end
	local function tabs(l)
		head:box(0, 0, PW, 44, "bar")
		local x = 12
		local w = (PW - 56 - x) / #l - 6
		for _, t in l do
			head:box(x, 6, w, 32, if t.on then "go" else "alt", { act = t.act, d = t.d })
			head:text(x, 6, w, 32, t.t, 14, { al = "c", c = if t.on then C.brown else C.ink })
			x += w + 6
		end
		head:box(PW - 46, 6, 36, 32, "alt", { act = "close" })
		head:text(PW - 46, 6, 36, 32, "×", 17, { al = "c" })
	end
	-- 下方按鈕列；sum = { 小標, 大字, 顏色, 補充 }
	local function buttons(l, sum)
		foot:box(0, 0, PW, 62, "foot")
		local x = 12
		if sum then
			foot:text(x, 6, 122, 16, sum[1], 12, { c = C.dim })
			foot:text(x, 20, 122, 22, sum[2], 19, { c = sum[3] })
			if sum[4] then foot:text(x, 42, 122, 14, sum[4], 11, { c = C.dim }) end
			x += 126
		end
		local tot, W0 = 0, PW - 12 - x - (#l - 1) * 8
		for _, b in l do tot += b.w or 1 end
		for _, b in l do
			local w = W0 * (b.w or 1) / tot
			local st = if b.off then "off" else b.st or "go"
			foot:box(x, 9, w, 44, st, { act = b.act, d = b.d, off = b.off })
			foot:text(x + 4, 9, w - 8, 44, b.t, if utf8.len(b.t) * 17 > w - 10 then 13 else 17, { al = "c", c = if st == "go" or st == "gohot" then C.brown else C.ink, wrap = true })
			x += w + 8
		end
	end
	local function lab(l, r, rc)
		body:text(12, y, IW, 20, l, 13, { c = C.dim })
		if r then body:text(12, y, IW, 20, r, 13, { c = rc or C.dim, al = "r" }) end
		y += 23
	end
	local function para(t, c)
		local h = Paint.height(t, 13, IW - 8)
		body:text(16, y, IW - 8, h + 4, t, 13, { c = c or C.dim, wrap = true, va = "t" })
		y += h + 10
	end
	X.odds, X.word = odds, word
	-- 平均分成 n 欄；fn(資料, x, y, 寬)
	local function grid(l, n, h, fn, gap)
		gap = gap or 8
		local w = (IW - (n - 1) * gap) / n
		for i, v in l do fn(v, 12 + (i - 1) % n * (w + gap), y + (i - 1) // n * (h + gap), w) end
		y += ceil(#l / n) * (h + gap)
	end
	local function mid(x, yy, w, t, s, c) body:text(x + 2, yy, w - 4, s + 6, t, s, { al = "c", c = c }) end
	-- 數字欄：上小字、下大字
	local function facts(l, h)
		grid(l, #l, h or 56, function(q, x, yy, w)
			body:box(x, yy, w, h or 56, "card")
			mid(x, yy + 7, w, q[1], 12, C.dim)
			if q[4] then for i, k in q[4] do body:pic(x + w / 2 + (i - 1 - (#q[4] - 1) / 2) * 25 - 17, yy + 22, 34, 28, k) end
			else mid(x, yy + 25, w, q[2], 18, q[3]) end
		end)
	end
	local function fleetStrip(types, i)
		body:box(12, y, IW, 40, "card")
		for n, t in byPrice(types) do if n <= 6 then body:pic(16 + (n - 1) * 34, y + 3, 42, 34, "a-" .. t) end end
		local g = 0
		for _, t in types do g += SHIPS[t].guns end
		body:pic(236, y + 12, 16, 16, "i-box", { c = C.gold }); body:text(256, y, 44, 40, tostring(G.W:cap(types)), 14)
		body:pic(302, y + 12, 16, 16, "i-gun", { c = C.gold }); body:text(322, y, 40, 40, tostring(g), 14)
		body:box(IW + 12 - 78, y + 5, 72, 30, "alt", { act = "team", d = { i = i } })
		body:text(IW + 12 - 78, y + 5, 72, 30, "改編隊", 13, { al = "c" })
		y += 48
	end
	local function skulls(x, yy, n) for i = 1, n do body:pic(x + (i - 1) * 14, yy, 14, 14, "i-skull", { c = C.dn }) end end
	local function warRow(mine, foes)
		local o = odds(mine, foes)
		local w, c = word(o)
		body:box(12, y, IW, 34, "card", { stroke = C.dn, sw = 1.5 })
		body:pic(20, y + 9, 16, 16, "i-skull", { c = C.dn })
		body:text(41, y, 220, 34, "路上有" .. foeText(foes), 13)
		body:text(12, y, IW - 10, 34, ("勝算 <font color=\"#%s\" size=\"17\">%s</font>%s"):format(c:ToHex(), w, if o and o < .6 then "，多帶一艘再去" else ""), 13, { al = "r" })
		y += 42
	end
	local function stats(s)
		local l = { { "i-gun", s.guns, 28, .5, "每側大砲" }, { "i-box", s.cargo, 70, .7, "載貨" }, { "i-fast", s.speed, 15, 1, "速度" }, { "i-shield", s.hp, 2600, .5, "耐久" } }
		grid(l, 4, 58, function(q, x, yy, w)
			body:box(x, yy, w, 58, "card")
			body:pic(x + 8, yy + 7, 16, 16, q[1], { c = C.gold })
			body:text(x + 26, yy + 5, w - 30, 20, q[5], 11, { c = C.dim })
			body:text(x + 8, yy + 24, w - 16, 18, tostring(q[2]), 16)
			body:box(x + 8, yy + 45, w - 16, 5, "pill", { r = 3 })
			body:box(x + 8, yy + 45, max(4, (w - 16) * (q[2] / q[3]) ^ q[4]), 5, "line", { r = 3 })
		end)
	end
	local function goodGrid(l, fn) -- fn(貨) → { v, vc, small, sc, on, hot, dim, act, d }
		grid(l, max(2, #l), 104, function(g, x, yy, w)
			local q = fn(g)
			body:box(x, yy, w, 104, if q.hot then "hot" elseif q.on then "on" else "card", { act = q.act, d = q.d, off = q.dim })
			body:pic(x + w / 2 - 24, yy + 5, 48, 46, "a-" .. g, { a = if q.dim then .6 else 0 })
			mid(x, yy + 49, w, GOODS[g].name, 13)
			mid(x, yy + 65, w, q.v, 17, q.vc)
			mid(x, yy + 85, w, q.small, 11, q.sc or C.dim)
		end)
	end

	-- ---------- 買賣 ----------
	local function rushRow(q, here)
		local W = G.W
		local from, tip = nil, "多載的照行情賣"
		for _, p in W:dests(q.p) do if W:made(p, q.g) and (not from or PORTS[p].price[q.g] < PORTS[from].price[q.g]) then from = p end end
		if from then tip = PORTS[from].name .. "買得到" end
		body:box(12, y, IW, 44, "card", { stroke = C.gold, sw = 2 })
		body:pic(16, y + 3, 38, 38, "a-" .. q.g)
		body:text(60, y + 4, 300, 17, PORTS[q.p].name .. "急單・" .. tip, 12, { c = C.dim })
		body:text(60, y + 21, 300, 19, ("%d 箱%s，三倍價"):format(q.n, GOODS[q.g].name), 15, { c = C.gold })
		body:text(12, y, IW - 12, 44, clock(q.t1 - W.t), 18, { al = "r" })
		y += 52
	end
	local TINT = { salt = "#efe6d0", oil = "#a8b545", wine = "#8b4f9a", food = "#d9b45a", wool = "#cfc4b4", cloth = "#4f86b8", coral = "#e2705a", glass = "#7fd0d6", silk = "#d57fae", carpet = "#b5452f", spice = "#d8862a", sugar = "#f6f3ea", fish = "#7f9db5", wood = "#8a5f38" }
	-- 一種貨一列：左邊名字和說明，中間價錢，右邊減、數量、加
	local function lotRow(g, price, note, nc, n, full)
		body:box(12, y, IW, 58, if n > 0 then "on" else "card", { act = "fill", d = { g = g } })
		body:pic(18, y + 6, 46, 46, "a-" .. g)
		body:text(72, y + 7, 120, 22, GOODS[g].name, 17)
		body:text(72, y + 31, 170, 18, note, 12, { c = nc })
		body:text(200, y + 7, 70, 22, tostring(price), 18, { al = "r", c = C.gold })
		local x = 12 + IW - 146
		for i, q in { { "−", -1, n <= 0 }, { "＋", 1, n >= full } } do
			local bx = x + (i - 1) * 100
			body:box(bx, y + 9, 40, 40, if q[3] then "off" else "alt", { act = "lot", d = { g = g, v = q[2] }, off = q[3] }); body:text(bx, y + 9, 40, 40, q[1], 19, { al = "c" })
		end
		body:text(x + 40, y + 9, 60, 40, tostring(n), 18, { al = "c", c = if n > 0 then C.gold else C.dim })
		y += 64
	end
	-- 船艙：一條長條，每種貨一段顏色，準備買的也算進去
	local function holdBar(lot, tail)
		local W = G.W
		local cap, used, x, l = W:cap(W:types(W.fleets[1])), 0, 12 + 12, {}
		local w = IW - 24
		body:box(12, y, IW, 74, "card")
		body:box(x, y + 31, w, 13, "pill", { r = 6 })
		local sum = {}
		for _, g in D.GOOD_ORDER do local n = W:held(g) + (lot[g] or 0); if n > 0 then sum[g] = n; used += n end end
		for _, g in D.GOOD_ORDER do
			local n = sum[g]
			if not n then continue end
			local k = w * n / max(1, cap)
			body:box(x, y + 31, max(2, k), 13, "line", { c1 = Color3.fromHex(TINT[g]), r = 2 })
			x += k
			table.insert(l, GOODS[g].name .. " " .. n)
		end
		body:text(24, y + 6, 120, 20, "船艙", 13, { c = C.dim })
		body:text(12, y + 5, IW - 12, 22, ("%d / %d 箱"):format(used, cap), 16, { al = "r", c = C.gold })
		body:text(24, y + 49, w, 18, if #l > 0 then table.concat(l, "　") else "還是空的", 12, { c = C.dim })
		if tail then body:text(12, y + 49, IW - 12, 18, tail, 12, { al = "r", c = C.dim }) end
		y += 82
	end
	-- 已找到的港口裡，哪裡收購價最高
	local function best(g)
		local W, m = G.W, nil
		for _, p in D.PORT_ORDER do if W.known[p] and not W:made(p, g) and (not m or W:price(p, g) > W:price(m, g)) then m = p end end
		return m
	end
	X.best = best
	function X.buy()
		local W, d = G.W, G.draft
		local f = W.fleets[1]
		local p, lot, n = f.port, d.lot, 0
		title(PORTS[p].name .. "交易所・買貨")
		head:text(PW - 160, 0, 146, 44, clock(W.tick) .. " 後變價", 12, { al = "r", c = C.dim })
		for g in lot do lot[g] = min(lot[g], W:room(lot, g)); n += lot[g] end
		for _, g in PORTS[p].made do
			local b, full = best(g), W:room(lot, g)
			lotRow(g, floor(W:price(p, g) * W:perk(f, "buy") + .5), if full == 0 and W:held() < W:cap(W:types(f)) and W:held(g) < W:lim(p) and n == 0 then "金幣不夠" elseif b then ("%s賣 %d"):format(PORTS[b].name, floor(W:price(b, g) + .5)) else "特產", C.up, lot[g] or 0, full)
		end
		holdBar(lot, ("發展度 %d，每種最多 %d 箱"):format(floor(W.dev[p]), W:lim(p)))
		local cost = W:lotCost(lot)
		buttons({ { t = if n > 0 then ("買下 %d 箱，裝船"):format(n) elseif W:held() > 0 then "已經裝好了" else "點貨物就會裝滿", act = "load", off = n == 0, st = if G.tut < 8 then "gohot" else "go" } }, { "貨款", money(cost), C.ink, if cost > W.gold then "賒帳 " .. money(cost - W.gold) else "金幣 " .. money(W.gold) })
	end
	function X.sell()
		local W, d = G.W, G.draft
		local f = W.fleets[1]
		local h, p, Q = f.hold, f.port, W.rush
		title(PORTS[p].name .. "交易所・賣貨")
		head:text(PW - 160, 0, 146, 44, clock(W.tick) .. " 後變價", 12, { al = "r", c = C.dim })
		if not h then
			para("船上沒有貨。先買這裡的特產，載去別的港口賣。")
			return buttons({ { t = "去買貨", act = "deal", d = { k = "buy" } } })
		end
		local v, c, n = 0, 0, 0
		for _, q in h.l do
			local k = min(q.n, d.lot[q.g] or 0)
			d.lot[q.g] = k
			local full = W:worthOf(p, q, max(1, k))
			local gain = full - q.cost * max(1, k) / q.n
			if k > 0 then v += full; c += q.cost * k / q.n; n += k end
			lotRow(q.g, floor(W:price(p, q.g) + .5), if Q and Q.p == p and Q.g == q.g then "急單三倍價！" elseif W:made(p, q.g) then "這裡是產地，只退原價" else ("這樣賣%s %s"):format(if gain >= 0 then "賺" else "虧", money(gain)), if gain >= 0 then C.up else C.dn, k, q.n)
		end
		holdBar({}, nil)
		buttons({ { t = if n > 0 then ("賣掉，得 %s 金幣"):format(money(v)) else "先選要賣幾箱", act = "unload", off = n == 0, st = if G.tut < 8 then "gohot" else "go" } }, { "賺賠", sign(v - c), cls(v - c), if h.debt >= 1 then "還賒帳 " .. money(h.debt) else ("賣 %d 箱"):format(n) })
	end
	function X.rush()
		title("急單")
		if G.W.rush then
			rushRow(G.W.rush, G.W:here())
			para("用主力船隊送到，要的箱數算三倍價，多載的照行情賣。時間到就沒了，不送也不會扣錢。")
			buttons({ { t = if G.W.mark == G.W.rush.p then "羅盤已經指著" .. PORTS[G.W.rush.p].name else "在羅盤標出" .. PORTS[G.W.rush.p].name, act = "mark", d = { p = G.W.rush.p, on = true } } })
		else para("現在沒有急單。有港口急著要貨時，會寫在這裡；到旅店也能打聽。") end
	end
	function X.openTrade(k)
		G.setMode("town")
		local W = G.W
		local h = W.fleets[1].hold
		if #W:crew(1) == 0 then return X.openTeam(1) end
		if not k then
			k = "buy"
			if h then for _, q in h.l do if not W:made(W.fleets[1].port, q.g) then k = "sell" end end end
		end
		local lot = {}
		if k == "sell" and h then for _, q in h.l do lot[q.g] = q.n end end
		G.draft = { lot = lot }
		G.open(k)
	end
	-- 米洛在店裡說的話
	function X.hint()
		local W = G.W
		local p, h, s = W.fleets[1].port, W.fleets[1].hold, G.sheet
		if s == "market" then return "去過的港口，價錢我都記在帳上。上面選貨，下面從<em>最貴</em>的港口排起。點港口做<em>記號</em>，羅盤會指著它。" end
		if s == "rush" then return "急單要自己送，提督不會幫忙喔。" end
		if s == "sell" then return if h then "點貨物可以全賣或不賣，也能用加減留一些去別的港口。" else "船艙空了，再買點貨吧！" end
		if h then return "貨裝好了！按<em>離開</em>，再到碼頭按<em>出航</em>。" end
		local m, v = nil, 0
		for _, g in PORTS[p].made do local b = best(g); if b then local k = W:price(b, g) / W:price(p, g); if k > v then m, v = g, k end end end
		return if m then ("%s在<em>%s</em>能賣 <em>%d</em>。可以混著裝，幾種貨一起載！"):format(GOODS[m].name, PORTS[best(m)].name, floor(W:price(best(m), m) + .5)) else "可以混著裝，幾種貨一起載！"
	end

	-- ---------- 編隊 ----------
	function X.openTeam(i)
		local W = G.W
		W.fleets[i].stopped = false
		G.draft = { i = i, ids = table.clone(W:crew(i)) }
		G.setMode("muster")
		G.open("team")
	end
	-- 挑船的面板；平常的編隊畫面由 Hud 直接畫在海上
	function X.team()
		local W, d = G.W, G.draft
		if not d.pick then return end
		local l, old = {}, d.sel and W:ship(d.sel)
		for _, s in W:spare() do if not table.find(d.ids, s.id) then table.insert(l, s) end end
		table.sort(l, function(a, b) if SHIPS[a.type].price ~= SHIPS[b.type].price then return SHIPS[a.type].price > SHIPS[b.type].price end; return a.id < b.id end)
		title(if old then "把" .. nm(old) .. "換成哪一艘" else "選一艘編入船隊")
		grid(l, 3, 112, function(s, x, yy, w)
			local q = SHIPS[s.type]
			body:box(x, yy, w, 112, "card", { act = "ship", d = { id = s.id } })
			body:pic(x + w / 2 - 44, yy + 1, 88, 68, "a-" .. s.type)
			mid(x, yy + 67, w, nm(s), 14)
			mid(x, yy + 89, w, ("砲 %d　貨 %d"):format(q.guns, q.cargo), 12, C.dim)
		end)
		if #l == 0 then
			para("船都在船隊裡了。造一艘新的，就能編進來。")
			buttons({ { t = goText(W:nearest(function(p) return W:builds(p, "boat") end) or "W", "dock"), act = "visit", d = { k = "dock", t = "boat" } } })
		end
	end

	-- ---------- 提督的航線 ----------
	function X.openRoute(i)
		local W = G.W
		local f = W.fleets[i]
		local ids = W:crew(i)
		if not f.adm then return X.openAdm() end
		if #ids == 0 then return X.openTeam(i) end
		local types, v, list = W:typesOf(ids), {}, W:routes()
		for _, r in list do local e = W:guess(r, types, "auto", "auto", W:budget(f), f); v[r] = (e.out + e.back) / e.time * 60 end
		table.sort(list, function(a, b) if v[a] ~= v[b] then return v[a] > v[b] end; return a < b end)
		local o = W:plan(i) or f.prev
		G.draft = { i = i, ids = table.clone(ids), list = list, v = v, r = if o then o.r else list[1], out = if o then o.out else "auto", back = if o then o.back else "auto" }
		G.open("route")
	end
	function X.route()
		local W, d = G.W, G.draft
		local f, types, R = W.fleets[d.i], W:typesOf(d.ids), ROUTES[d.r]
		local cap, foes, k0, m0 = W:cap(types), W:foes(d.r), W:perk(f, "buy"), W:budget(f)
		local e = W:guess(d.r, types, d.out, d.back, m0, f)
		local tot = e.out + e.back
		if d.pick then
			local out = d.pick == "out"
			local a, b = if out then R.a else R.b, if out then R.b else R.a
			local bud = if out then m0 else m0 + max(0, e.out)
			title(PORTS[a].name .. " → " .. PORTS[b].name)
			lab("載什麼貨", "買價 → 賣價")
			goodGrid(PORTS[a].made, function(g)
				local v, no = W:leg(a, b, g, cap, bud, k0), W:afford(a, g, 1, bud, k0) == 0
				return { v = if no then "錢不夠" else sign(v), vc = if no then C.dn else cls(v), small = ("%d → %d"):format(floor(W:price(a, g) + .5), floor(W:price(b, g) + .5)), on = d[d.pick] == g, act = "good", d = { g = g } }
			end)
			para("一座港口只賣自己的特產。同一種貨一直賣，價格會愈來愈低。")
			buttons({ { t = "返回", act = "unpick", st = "alt" }, { t = "讓" .. ADMS[f.adm].name .. "挑", act = "good", d = { g = "auto" }, w = 2 } })
			return
		end
		title(ADMS[f.adm].name .. "的航線", if #d.list > 6 then { if d.more then "收起" else "全部", "more" } else nil)
		fleetStrip(types, d.i)
		lab("走哪條航線", "每分鐘大約賺")
		local show = {}
		for i, r in d.list do if d.more or i <= 6 then table.insert(show, r) end end
		if not table.find(show, d.r) then show[#show] = d.r end
		grid(show, 3, 46, function(r, x, yy, w)
			local q = ROUTES[r]
			body:box(x, yy, w, 46, if d.r == r then "on" else "card", { act = "route", d = { r = r } })
			mid(x, yy + 4, w, two(q.a) .. " ～ " .. two(q.b), 14)
			body:text(x + 8, yy + 25, w - 16, 16, sign(d.v[r] or 0), 13, { c = cls(d.v[r] or 0) })
			skulls(x + w - 8 - #W:foes(r) * 14, yy + 26, #W:foes(r))
		end)
		lab("載什麼貨", "點貨物可以更換")
		local function port(x, p) body:box(x, y, 88, 92, "wood"); body:text(x + 4, y, 80, 92, PORTS[p].name, 15, { al = "c", wrap = true }) end
		port(12, R.a); port(12 + IW - 88, R.b)
		for i, k in { "out", "back" } do
			local g, v, yy = if i == 1 then e.g1 else e.g2, if i == 1 then e.out else e.back, y + (i - 1) * 48
			local x, w = 108, IW - 192
			body:box(x, yy, w, 44, "card", { act = "pick", d = { k = k } })
			body:pic(if i == 1 then x + w - 26 else x + 8, yy + 13, 18, 18, if i == 1 then "i-r" else "i-l", { c = C.gold })
			if g then body:pic(x + 32, yy + 3, 38, 38, "a-" .. g) end
			body:text(x + 76, yy + 3, w - 100, 19, if g then GOODS[g].name else "空船", 14)
			body:text(x + 76, yy + 22, w - 100, 17, if g then sign(v) else "沒有賺頭", 13, { c = if g then cls(v) else C.dim })
			if d[k] == "auto" then body:text(x + 60, yy + 3, w - 92, 19, "自動挑", 11, { c = C.gold, al = "r" }) end
		end
		y += 100
		if #foes > 0 then warRow(W:arm(types, f), foes) end
		local l = { { t = if f.order then "更新命令" else "出航", act = "sail", w = 2 } }
		if f.order then table.insert(l, 1, { t = "回港", act = "stop", st = "alt" }) end
		buttons(l, { "一趟來回", sign(tot), cls(tot), floor(e.time + .5) .. " 秒" })
	end

	-- ---------- 提督 ----------
	function X.openAdm(a)
		local W = G.W
		if not a then for _, k in D.ADM_ORDER do if not W.hired[k] then a = k; break end end end
		G.draft = { a = a or W.fleets[2].adm or "martha" }
		G.open("adm")
	end
	local function admFleet(a) for _, f in G.W.fleets do if f.adm == a then return f.i end end; return nil end
	function X.adm()
		local W, d = G.W, G.draft
		local a, has, at = ADMS[d.a], W.hired[d.a], admFleet(d.a)
		title("提督")
		lab("提督會帶船隊自己買貨、賣貨")
		grid(D.ADM_ORDER, 3, 152, function(k, x, yy, w)
			local q, i = ADMS[k], admFleet(k)
			body:box(x, yy, w, 152, if k == d.a then "on" else "card", { act = "who", d = { a = k } })
			body:pic(x + w / 2 - 38, yy + 3, 76, 76, "f-" .. k, if W.hired[k] then nil else { a = .35 })
			mid(x, yy + 80, w, q.name, 15)
			mid(x, yy + 102, w, q.perk, 12, C.up)
			mid(x, yy + 125, w, if W.hired[k] then (if i then (if i == 1 then "主力副官" else "帶" .. NAME[i]) else "待命中") elseif W.known[D.HOME[k]] then "在" .. PORTS[D.HOME[k]].name else "還沒找到", 13, if W.hired[k] then C.gold else C.dim)
		end)
		if has then
			para(if at == 1 then "主力還是你親自帶，副官把專長帶上船。" else "換位置後，下一趟生效。")
			local l = {}
			for i = if count(W.hired) > 2 then 1 else 2, 3 do
				table.insert(l, { t = if i == 1 then (if at == 1 then "主力副官" else "當主力副官") else (if at == i then "正在帶" else "去帶") .. NAME[i], act = "lead", d = { i = i }, off = at == i })
			end
			return buttons(l)
		end
		local p = D.HOME[d.a]
		para(if W.known[p] then ("%s在%s的旅店，主力開過去就能雇，要 %s 金幣。"):format(a.name, PORTS[p].name, money(a.price)) else a.name .. "在還沒找到的港口。繼續往前探索吧。")
		buttons({ { t = if W.known[p] then goText(p, "inn") else "還沒找到", act = "visit", d = { k = "inn", p = p }, off = not W.known[p] } })
	end

	-- ---------- 船隊管理：三支船隊一頁看完 ----------
	function X.fleets()
		local W = G.W
		title("船隊管理")
		for i, f in W.fleets do
			local l, H = W:types(f), 100
			local stop, sail = f.stopped and f.st == "idle" and f.adm ~= nil, f.st == "sail" or f.st == "fight"
			local x0, yy = if f.adm then 96 else 44, y + 60
			body:box(12, y, IW, H, if i == 1 then "on" else "card", { stroke = if stop or f.st == "fight" then C.dn else nil, sw = 2 })
			body:box(19, y - 2, 18, 25, "red", { c1 = FC[i], r = 2 }); body:text(19, y - 2, 18, 22, tostring(i), 13, { al = "c" })
			if f.adm then body:pic(42, y + 5, 48, 48, "f-" .. f.adm) end
			body:text(x0, y + 5, 150, 20, if i == 1 or not f.adm then NAME[i] else ADMS[f.adm].name, 16)
			local t, c = nil, C.dim
			if i == 1 then t, c = "你親自帶・" .. #l .. " 艘", C.gold
			elseif not f.adm then t = "還沒有提督"
			elseif stop then t, c = "打輸了，停在港口", C.dn
			elseif #l == 0 then t = "還沒有船"
			elseif f.order then t = "自動跑商・" .. #l .. " 艘" else t = "停在港口・" .. #l .. " 艘" end
			body:text(x0, y + 27, 150, 18, t, 12, { c = c })
			for n, k in byPrice(l) do if n <= 6 then body:pic((if f.adm then 200 else 176) + (n - 1) * 25, y + 3, 56, 44, "a-" .. k) end end
			if i > 1 and f.order and #f.hist > 0 then local v = W:rate(f); body:text(IW - 110, y + 5, 112, 20, sign(v) .. "/分", 15, { al = "r", c = cls(v) }) end
			local bs = {}
			if i > 1 and not f.adm then
				body:text(24, yy, 260, 30, if #W.ships > 1 then "雇到提督就會自己賺錢" else "先造第二艘船", 13, { c = C.dim })
				bs = { { "找提督", "alt", "adm" } }
			else
				if f.st == "fight" then body:text(24, yy, 190, 30, "正在交戰", 14, { c = C.dn })
				elseif i == 1 then
					local far = if sail then f.dur * (1 - f.p) else 0
					if f.legs then for _, q in f.legs do far += q.dur or W:time(q.r, l, W:perk(f, "speed")) * .35 end end
					body:text(24, yy, 196, 30, if sail and f.hunt and not W.beat[f.hunt] then "去討伐" .. D.BOSSES[f.hunt].name elseif f.prey then "去打海盜" elseif f.st == "wreck" then "水糧用完，等人來救" elseif f.st == "sea" then (if f.hold then "停在海上，載著貨" else "停在海上") elseif sail then ("往%s，還要 %d 秒"):format(X.whither(f), ceil(far)) elseif f.hold then "到" .. PORTS[f.port].name .. "，貨還沒賣" else "停在" .. PORTS[f.port].name, 14)
				elseif stop then body:text(24, yy, 190, 30, "請重設航線", 14, { c = C.dn })
				elseif f.order then
					local R = ROUTES[f.order.r]
					local from = if sail then f.from else f.port
					local to, k = if sail then f.to else (if f.port == R.a then R.b else R.a), if sail then f.p else 0
					body:text(24, yy, 50, 30, two(from), 13); body:text(150, yy, 50, 30, two(to), 13, { al = "r" })
					body:box(76, yy + 12, 74, 6, "pill", { r = 3 }); body:box(76, yy + 12, max(3, 74 * k), 6, "line", { r = 3 }); body:pic(76 + 74 * k - 9, yy + 4, 18, 18, "i-fast", { c = C.gold })
				else body:text(24, yy, 190, 30, if #l == 0 then "先編船進來" else "還沒設定航線", 13, { c = C.dim }) end
				bs = { { "編隊", if #l == 0 then "gohot" else "alt", "team" } }
				if i == 1 then
					if count(W.hired) > 2 then table.insert(bs, { "副官", "alt", "adm" }) end
					if f.st == "fight" then table.insert(bs, { "觀戰", "gohot", "watch" }) elseif not W:here() then table.insert(bs, { "看位置", "alt", "zfollow" }) end
				else
					table.insert(bs, { "航線", if stop or #l > 0 and not f.order then "gohot" else "alt", "route0" })
					table.insert(bs, { "換提督", "alt", "adm" })
				end
			end
			for n, q in bs do local x = IW + 6 - (#bs + 1 - n) * 78; body:box(x, yy, 72, 31, q[2], { act = q[3], d = { i = i, a = f.adm } }); body:text(x, yy, 72, 31, q[1], 14, { al = "c", c = if q[2] == "gohot" then C.brown else nil }) end
			y += H + 8
		end
	end

	-- ---------- 旅店 ----------
	function X.inn()
		local W = G.W
		local p, who = W:here() or W.fleets[1].port, nil
		title("旅店・" .. PORTS[p].name)
		for _, k in D.ADM_ORDER do if D.HOME[k] == p and not W.hired[k] then who = k end end
		if who then
			local a = ADMS[who]
			local lack, few = a.price - W.gold, #W.ships < 2
			body:box(12, y, IW, 84, "on")
			body:pic(20, y + 4, 76, 76, "f-" .. who)
			body:text(108, y + 6, 220, 24, a.name .. "在這裡吃早餐", 17)
			body:text(108, y + 32, 220, 18, "專長：" .. a.perk, 13, { c = C.up })
			body:text(108, y + 54, 220, 18, if few then "先造新船，舊船才能交給提督" elseif not W.fleets[2].adm then "雇來帶第二船隊，自己跑商" elseif not W.fleets[3].adm then "雇來帶第三船隊，自己跑商" else "雇來當主力船隊的副官", 13, { c = C.dim })
			local off = lack > 0 or few
			body:box(IW - 112, y + 22, 114, 40, if off then "off" else "gohot", { act = "hire", d = { a = who }, off = off })
			body:text(IW - 112, y + 22, 114, 40, if few then "要兩艘船" elseif lack > 0 then "差 " .. money(lack) else "雇用 " .. money(a.price), 15, { al = "c", c = if off then nil else C.brown })
			y += 90
		else para("今天沒有提督在這裡。看板娘正在擦桌子，過去聊聊吧。") end
		local o = {}
		for _, k in D.ADM_ORDER do if k ~= who then table.insert(o, k) end end
		lab("其他提督在哪裡")
		grid(o, #o, 56, function(k, x, yy, w)
			local i = admFleet(k)
			body:box(x, yy, w, 56, "card"); body:pic(x + 5, yy + 3, 50, 50, "f-" .. k)
			body:text(x + 60, yy + 6, w - 62, 20, ADMS[k].name, 15)
			body:text(x + 60, yy + 30, w - 62, 18, if W.hired[k] then (if i == 1 then "主力副官" elseif i then "帶" .. NAME[i] else "待命中") elseif W.known[D.HOME[k]] then PORTS[D.HOME[k]].name .. "的旅店" else "還不知道在哪", 12, { c = C.dim })
		end)
		lab("向看板娘打聽消息")
		local wait = W.tipT - W.t
		local t2 = if not W.known.w then "找到地中海後才有" elseif W.rush then PORTS[W.rush.p].name .. "正急著要貨" elseif wait > 0 then ("%s 後再來問"):format(clock(wait)) else D.TIP.cost .. " 金幣"
		grid({ { "i-skull", "海盜頭目在哪裡？", "免費", "gossip", false }, { "i-box", "哪裡急著要貨？", t2, "tip", not W:canTip() } }, 2, 52, function(q, x, yy, w)
			body:box(x, yy, w, 52, if q[5] then "off" else "alt", { act = q[4], off = q[5] }); body:pic(x + 10, yy + 15, 22, 22, q[1], { c = C.gold })
			body:text(x + 40, yy + 5, w - 44, 22, q[2], 15); body:text(x + 40, yy + 28, w - 44, 18, q[3], 12, { c = C.gold })
		end)
		if X.said then
			local h = Paint.height(X.said, 14, IW - 28) + 16
			body:box(12, y, IW, h, "bub"); body:text(26, y, IW - 28, h, X.said, 14, { c = C.brown, wrap = true })
			y += h + 6
		end
	end
	function X.gossip()
		local W = G.W
		for i, b in D.BOSSES do
			if W.beat[i] then continue end
			X.said = if not W:open(b.r) then "聽說有個叫" .. b.name .. "的，不過要先找到更遠的海才碰得到。"
				else ("%s就在%s，身邊有 %d 艘船。"):format(b.name, b.sea, #b.foes) .. (if W.task[i] then "你已經接了委託，小心點喔！" else "想拿懸賞金，要先去王宮接委託。")
			return
		end
		X.said = "海盜頭目都被你打跑了，大家都在聊你呢！"
	end

	-- ---------- 王宮 ----------
	function X.palace()
		local W = G.W
		local q, nx = D.RANKS[W.rank], D.RANKS[W.rank + 1]
		title("王宮・" .. PORTS[W:here() or W.fleets[1].port].name)
		body:box(12, y, IW, 64, "on")
		body:text(26, y + 8, 200, 30, q.name, 23, { c = C.gold })
		body:text(12, y + 6, IW - 14, 20, if nx then ("功績 %d / %d"):format(W.merit, nx.need) else "功績 " .. W.merit, 15, { al = "r" })
		body:text(12, y + 26, IW - 14, 16, if nx then ("再 %d 點升%s"):format(nx.need - W.merit, nx.name) else "最高的爵位", 12, { al = "r", c = C.dim })
		local k = if nx then math.clamp((W.merit - q.need) / (nx.need - q.need), 0, 1) else 1
		body:box(24, y + 45, IW - 24, 10, "pill", { r = 5 })
		if k > 0 then body:box(24, y + 45, max(10, (IW - 24) * k), 10, "go", { r = 5 }) end
		y += 70
		lab("爵位愈高，每支船隊能帶愈多船")
		grid(D.RANKS, 4, 50, function(v, x, yy, w)
			body:box(x, yy, w, 50, if v == q then "on" else "card"); mid(x, yy + 3, w, v.name, 15, if v.need <= W.merit then C.gold else C.dim); mid(x, yy + 25, w, "最多 " .. v.ships .. " 艘", 14)
		end)
		local l = {}
		for i, b in D.BOSSES do
			if W.beat[i] and not W.paid[i] then table.insert(l, { "i-coin", "打倒" .. b.name, ("懸賞金 %s　功績 ＋%d"):format(money(b.gold), D.MERIT.boss), "領取", "claim", i, "gohot" })
			elseif W:canTask(i) then table.insert(l, { "i-skull", "討伐" .. b.name, ("懸賞金 %s　功績 ＋%d"):format(money(b.gold), D.MERIT.boss), "接下", "accept", i, "gohot" })
			elseif W.task[i] and not W.beat[i] then table.insert(l, { "i-skull", "討伐" .. b.name, "在" .. b.sea .. "，打贏再回來領賞", "看看", "boss", i, "alt" }) end
		end
		local n = count(W.own) - W.ownPaid
		if n > 0 then table.insert(l, { "i-crown", ("獨佔了 %d 座港口"):format(n), ("功績 ＋%d"):format(n * D.MERIT.own), "領取", "claim", 0, "gohot" })
		elseif W.rival then table.insert(l, { "i-crown", "獨佔更多港口", ("每座功績 ＋%d，打贏綠鷹會長就能獨佔"):format(D.MERIT.own), nil }) end
		lab("國王的委託", if #l == 0 then nil else "接下後再去打")
		if #l == 0 then para("現在沒有委託。先往東探索，再回來看看。") end
		grid(l, 1, 42, function(v, x, yy, w)
			body:box(x, yy, w, 42, "card"); body:pic(x + 12, yy + 10, 22, 22, v[1], if v[1] == "i-coin" or v[1] == "i-crown" then nil else { c = C.gold })
			body:text(x + 46, yy + 2, 220, 20, v[2], 15); body:text(x + 46, yy + 22, 290, 16, v[3], 12, { c = C.up })
			if v[4] then body:box(x + w - 88, yy + 5, 78, 32, v[7], { act = v[5], d = { i = v[6] } }); body:text(x + w - 88, yy + 5, 78, 32, v[4], 14, { al = "c", c = if v[7] == "gohot" then C.brown else nil }) end
		end)
	end

	-- ---------- 投資、綠鷹商會、獨佔 ----------
	local function ownCards()
		facts({ { "佔有率", "100%", C.gold }, { "這裡賣貨", "＋10%", C.gold }, { "每分鐘稅收", "＋" .. RIVAL.tax, C.gold } })
		lab("獨佔的港口", G.W:owned() .. "／" .. #D.PORT_ORDER, C.gold)
	end
	local function duelWhy()
		local W = G.W
		return if #W:crew(1) == 0 then "主力還沒有船" elseif not W:able() then "主力船隊正在忙" else nil
	end
	local function boss(t1, t2, c)
		body:box(12, y, IW, 70, "card")
		body:pic(16, y + 2, 66, 66, "f-boss")
		body:text(90, y + 6, IW - 88, 26, t1, 15)
		body:text(90, y + 32, IW - 88, 34, t2, 13, { c = c or C.dim, wrap = true, va = "t" })
		y += 78
	end
	-- 發展度：現在幾點、資金還剩多少、到了會怎樣
	local function devCard(p, more)
		local W = G.W
		local a, f = W.dev[p], W.fund[p]
		local b, c = W:goal(p), W:goal(p, more)
		lab(("發展度 <font color=\"#ffd873\" size=\"17\">%d</font>%s"):format(floor(a), if more > 0 and c > a + .5 then (" → 投資後 %d"):format(floor(c)) else ""), if f > 0 then ("資金剩 %s，%s 後到 %d"):format(money(f), clock((b - a) / D.GROW * 60), floor(b)) elseif a >= 100 then "已經最高" else "沒有資金，不會成長", if f > 0 then C.up else C.dim)
		body:box(12, y, IW, 14, "pill", { r = 7 })
		if c > a then body:box(12, y, max(8, IW * c / 100), 14, "green", { r = 7, a = .6 }) end
		body:box(12, y, max(8, IW * a / 100), 14, "green", { r = 7 })
		y += 20
		local nx, cheap = nil, function(d) return floor(D.DEVBUY * (d - 30) / 70 * 100 + .5) end
		local rise = function(d) return floor(D.DEVSELL * (d - 30) / 70 * 100 + .5) end
		local function pm(v) return if v >= 0 then ("＋%d%%"):format(v) else ("−%d%%"):format(-v) end
		if G.World.has(p, "dock") then for _, t in D.ORDER do if not nx and D.DOCKDEV[t] > a then nx = t end end end
		facts({ { "一趟最多買", W:lim(p) .. " 箱", C.ink }, { "特產價格", pm(-cheap(a)), if a >= 30 then C.up else C.dn }, { "收購價格", pm(rise(a)), if a >= 30 then C.up else C.dn },
			if not G.World.has(p, "dock") then { "造船廠", "沒有", C.dim } elseif nx then { "發展到 " .. D.DOCKDEV[nx], "造" .. short(nx), C.gold } else { "造船廠", "全都能造", C.up } }, 50)
	end
	function X.invest()
		local W, d = G.W, G.draft
		local p = d.port
		local f, a, v = W.fleets[1], W.share[p], W.rival
		local sellFirst = f.hold and W:able() and { t = if W:here() then "先去賣貨" else "先賣掉船上的貨", act = "main", off = not W:here() } or nil
		local c, up = W:investCost(p), W:nextShare(p) - a
		local lack, here1 = c - W.gold, W:here() == p
		if W.own[p] then
			title(PORTS[p].name .. "・你獨佔的港口")
			local can = W:canInvest(p)
			devCard(p, if can then c else 0)
			ownCards()
			para("獨佔的港口，一趟能買的箱數加倍，賣多了也比較不會跌價。")
			return buttons({ { t = if not can then "資金已經夠發展到最高" elseif not here1 then "到當地才能投資" elseif lack > 0 then ("還差 %s 金幣"):format(money(lack)) else ("投資 %s 金幣"):format(money(c)), act = "invest", off = not can or not here1 or lack > 0 } })
		end
		if W:canDuel(p) then
			local foes = W:duel()
			local o, why, l = odds(W:arm(W:types(f), f), foes), duelWhy(), {}
			local w, wc = word(o)
			title(PORTS[p].name .. "・最後決戰")
			boss("「想要這個港口？先過我這關！」", ("綠鷹在%s只剩 0%%，會長親自帶船來了"):format(PORTS[p].name))
			for i, k in foes do l[i] = foePic(k) end
			facts({ { "對手", "", nil, l }, { "你的勝算", w, wc }, { "打輸它拿回", RIVAL.back .. "%", C.dn } }, 60)
			para(("打贏就獨佔%s，以後再也不會被搶。"):format(PORTS[p].name), C.up)
			if o and o < .6 then para("現在去很危險，先換更大的船，或多帶幾艘。", C.dn) end
			return buttons({ { t = "先準備一下", act = "close", st = "alt" }, sellFirst or { t = why or "親自決戰", act = "strike", off = why ~= nil } })
		end
		if v then
			local b, here, foes = v.share[p], v.at == p, W:raid()
			local o = if here then odds(W:arm(W:types(f), f), foes) else nil
			local w, wc = word(o)
			local why = if here then duelWhy() elseif v.at then "它在" .. PORTS[v.at].name else "它的船隊剛撤退"
			title(PORTS[p].name .. "・商會之爭")
			boss(RIVAL.name .. "會長 奧古斯特", if here then ("船隊就在港外，每分鐘搶走你 %d%%"):format(RIVAL.grab) else "船隊不在這裡，暫時搶不走", if here then C.dn else C.dim)
			body:box(12, y, IW, 16, "pill", { r = 8 })
			if a > 0 then body:box(12, y, IW * a / 100, 16, "go", { r = 8 }) end
			if b > 0 then body:box(12 + IW * (1 - b / 100), y, IW * b / 100, 16, "green", { r = 8 }) end
			y += 19
			body:text(12, y, IW, 18, ("你 %d%%"):format(a), 13, { c = C.gold })
			if a + b < 100 then body:text(12, y, IW, 18, ("還沒人佔 %d%%"):format(100 - a - b), 12, { c = C.dim, al = "c" }) end
			body:text(12, y, IW, 18, ("綠鷹 %d%%"):format(b), 13, { c = C.up, al = "r" })
			y += 25
			devCard(p, if W:canInvest(p) then c else 0)
			grid({ { "花錢投資", ("你 ＋%d%%"):format(up), "先佔空的，再搶綠鷹的" }, { "打敗它的船隊", ("綠鷹 −%d%%"):format(min(b, RIVAL.beat)), if here then ("%d 艘　勝算 <font color=\"#%s\">%s</font>"):format(#foes, wc:ToHex(), w) else "等它來這裡搶的時候再打" } }, 2, 70, function(q, x, yy, ww)
				body:box(x, yy, ww, 70, "card")
				mid(x, yy + 5, ww, q[1], 12, C.dim); mid(x, yy + 22, ww, q[2], 18, C.gold); mid(x, yy + 47, ww, q[3], 12)
			end)
			para("把綠鷹壓到 0，就能決戰獨佔這裡。投資的錢會慢慢變成發展度。")
			return buttons({ { t = if not here1 then "到當地才能投資" elseif lack > 0 then "還差 " .. money(lack) else "投資 " .. money(c), act = "invest", off = not here1 or lack > 0 or not W:canInvest(p), st = if here then "alt" else "go" }, here and sellFirst or { t = why or "派主力迎戰", act = "strike", off = why ~= nil } })
		end
		local b, full = W:nextShare(p), not W:canInvest(p)
		title("總督府・" .. PORTS[p].name)
		lab("你的佔有率", ("%d%%%s"):format(a, if full then "" else (" → %d%%"):format(b)), C.gold)
		body:box(12, y, IW, 16, "pill", { r = 8 })
		body:box(12, y, max(8, IW * b / 100), 16, "go", { r = 8, a = .5 })
		if a > 0 then body:box(12, y, max(8, IW * a / 100), 16, "go", { r = 8 }) end
		y += 26
		devCard(p, if full then 0 else c)
		lab("佔有率到了就拿到")
		grid({ { 50, "進貨便宜", "少 5%" }, { 75, "賣貨更貴", "多 5%" }, { 100, "獨佔", "要打贏對手" } }, 3, 72, function(q, x, yy, w)
			local got, nxt = a >= q[1] and q[1] < 100, a < q[1] and b >= q[1] and q[1] < 100
			body:box(x, yy, w, 72, if nxt then "hot" elseif got then "on" else "card")
			mid(x, yy + 5, w, q[1] .. "%", 12, C.gold); mid(x, yy + 23, w, q[2], 14); mid(x, yy + 47, w, if got then "已拿到" elseif nxt then "這次拿到" else q[3], 12, if got or nxt then C.up else C.dim)
		end)
		buttons({ { t = if full then "已經最高" elseif not here1 then "到當地才能投資" elseif lack > 0 then ("還差 %s 金幣"):format(money(lack)) else ("投資 %s 金幣"):format(money(c)), act = "invest", off = full or not here1 or lack > 0, w = 2 } })
	end
	-- 討伐海盜頭目
	function X.openBoss(i) G.draft = { boss = i, r = D.BOSSES[i].r }; G.open("boss") end
	function X.boss()
		local W, i = G.W, G.draft.boss
		local q, f, l = D.BOSSES[i], W.fleets[1], {}
		local types = W:types(f)
		local o = odds(W:arm(types, f), q.foes)
		local w, wc = word(o)
		local s = SHIPS[q.plan]
		title("討伐・" .. q.name)
		body:box(12, y, 118, 132, "bub")
		body:text(12, y + 6, 118, 20, "懸賞", 15, { al = "c", c = C.brown })
		body:pic(24, y + 24, 94, 72, "a-p-" .. FOES[q.foes[1]].type)
		body:text(12, y + 92, 118, 16, q.name, 13, { al = "c", c = C.brown })
		body:text(12, y + 107, 118, 18, money(q.gold), 15, { al = "c", c = Color3.fromHex("#b5451c") })
		local x, ww = 138, IW - 126
		body:text(x + 2, y, ww, 34, q.say, 14, { c = C.gold, wrap = true })
		body:text(x + 2, y + 36, ww, 16, "打贏拿到", 12, { c = C.dim })
		body:box(x, y + 54, ww, 78, "hot")
		body:pic(x + 6, y + 58, 92, 70, "a-" .. q.plan)
		body:text(x + 104, y + 61, ww - 110, 20, s.name .. "的設計圖", 15)
		body:text(x + 104, y + 82, ww - 110, 16, ("每側 %d 門砲，載貨 %d 箱"):format(s.guns, s.cargo), 12, { c = C.dim })
		body:text(x + 104, y + 101, ww - 110, 18, "有圖才能在造船廠建造", 12, { c = C.up })
		y += 140
		for k, e in q.foes do l[k] = foePic(e) end
		facts({ { "對手", "", nil, l }, { "你的勝算", w, wc }, { "這片海", #q.safe .. " 條航線變安全", C.up } }, 60)
		fleetStrip(types, 1)
		if o and o < .6 and W.task[i] then para("打不贏，先換更大的船，或多帶幾艘再來。", C.dn) end
		if not W.task[i] then
			local p = W:nearest(function(k) return G.World.has(k, "pal") end)
			local before = i > 1 and not W.beat[i - 1]
			para(if before then ("先打倒%s，國王才會發這張懸賞。"):format(D.BOSSES[i - 1].name) else "先到王宮接下委託，打贏才領得到懸賞金。", C.gold)
			return buttons({ { t = "先準備一下", act = "close", st = "alt" }, { t = if before then "還沒有委託" else goText(p, "pal"), act = "visit", d = { k = "pal", p = p }, off = before, w = 1.6 } })
		end
		local why = duelWhy() or not W:bossUp(i) and "還找不到他" or nil
		buttons({ { t = "先準備一下", act = "close", st = "alt" }, if f.hold and W:able() then { t = if W:here() then "先去賣貨" else "先賣掉船上的貨", act = "main", off = not W:here(), w = 1.6 } else { t = why or "親自討伐", act = "hunt", off = why ~= nil, w = 1.6 } })
	end
	-- 拿到設計圖
	function X.plan()
		local q = D.BOSSES[G.draft.boss]
		local s = SHIPS[q.plan]
		title("打倒" .. q.name .. "！")
		body:box(12, y, IW, 176, "bub")
		body:text(28, y + 9, 300, 22, s.name .. "・設計圖", 17, { c = C.brown })
		body:text(IW - 90, y + 9, 86, 22, ("長 %d 公尺"):format(s.len), 13, { al = "r", c = C.brown })
		body:pic(12 + IW / 2 - 98, y + 26, 196, 148, "a-" .. q.plan)
		y += 184
		local at = {}
		for _, p in D.PORT_ORDER do if G.W.known[p] and G.W:builds(p, q.plan) then table.insert(at, PORTS[p].name) end end
		facts({ { "到王宮領賞", "＋" .. money(q.gold), C.gold }, { q.sea, "不再有海盜", C.up }, { "造價", money(s.price), C.ink } })
		para(if #at > 0 then ("%s可以造，主力開過去就能下訂。"):format(table.concat(at, "、")) else ("要有發展度 %d 的港口才造得出來，先去投資港口吧。"):format(D.DOCKDEV[q.plan]), C.ink)
		buttons({ { t = "回海圖", act = "close" } })
	end
	function X.own()
		title("獨佔" .. PORTS[G.draft.own].name .. "！")
		ownCards()
		buttons({ { t = "收下港口", act = "ok" } })
	end
	-- 行情：一次看一種貨，價格由高到低
	function X.market()
		local W, d, l, ps = G.W, G.draft, {}, {}
		local f = W.fleets[1]
		local here = f.port
		local mine = {}
		local function add(g, m) if not table.find(l, g) then table.insert(l, g) end; mine[g] = mine[g] or m end
		if f.hold then for _, q in f.hold.l do add(q.g, true) end end
		for _, g in PORTS[here].made do add(g, true) end
		for _, g in D.GOOD_ORDER do for _, p in D.PORT_ORDER do if W.known[p] and W:made(p, g) then add(g) end end end
		local g = if d.g and table.find(l, d.g) then d.g else l[1]
		title("各港收購價")
		head:text(PW - 160, 0, 146, 44, clock(W.tick) .. " 後變價", 12, { al = "r", c = C.dim })
		local cw = (IW + 5) / 7
		for i, k in l do
			local x, yy = 12 + (i - 1) % 7 * cw, y + (i - 1) // 7 * 53
			body:box(x, yy, cw - 5, 48, if k == g then "on" else "card", { act = "mkgood", d = { g = k }, r = 8 })
			body:pic(x + (cw - 5) / 2 - 15, yy + 1, 30, 30, "a-" .. k)
			body:text(x, yy + 30, cw - 5, 16, GOODS[k].name, 11, { al = "c", c = if k == g then C.gold elseif mine[k] then C.ink else C.dim })
		end
		y += ceil(#l / 7) * 53 + 3
		local n, src = W:held(g), {}
		for _, p in D.PORT_ORDER do if W.known[p] and W:made(p, g) then table.insert(src, PORTS[p].name) end end
		body:text(12, y, IW, 20, GOODS[g].name .. (if W:made(here, g) then "　這裡買 " .. floor(W:price(here, g) * W:perk(f, "buy") + .5) else "　這裡收 " .. floor(W:price(here, g) + .5)) .. (if n > 0 then ("　船上 %d 箱"):format(n) else ""), 13, { c = C.gold })
		body:text(12, y, IW, 20, "產地 " .. table.concat(src, "、", 1, min(3, #src)) .. (if #src > 3 then "…" else ""), 12, { al = "r", c = C.dim })
		y += 25
		for _, p in D.PORT_ORDER do if W.known[p] and p ~= here then table.insert(ps, p) end end
		table.sort(ps, function(a, b)
			local ma, mb = W:made(a, g) and true or false, W:made(b, g) and true or false
			if ma ~= mb then return mb end
			return W:price(a, g) > W:price(b, g)
		end)
		local top = 1
		for _, p in ps do if not W:made(p, g) then top = max(top, W:price(p, g)) end end
		for _, p in ps do
			local on, v, m = W.mark == p, W:price(p, g), W:made(p, g)
			body:box(12, y, IW, 38, if on then "on" else "card", { act = "mark", d = { p = p } })
			body:text(24, y, 100, 38, PORTS[p].name, 14, { c = if on then C.gold else nil })
			if on then body:pic(24 + Paint.width(PORTS[p].name, 14) + 4, y + 12, 14, 14, "i-star", { c = C.gold }) end
			if m then
				body:text(130, y, 120, 38, "這裡是產地", 12, { c = C.dim })
			else
				body:text(116, y, 50, 38, tostring(floor(v + .5)), 16, { al = "r", c = if v > W:price(here, g) * 1.5 then C.up else C.ink })
				body:box(178, y + 16, max(4, (IW - 290) * v / top), 7, "line", { r = 3 })
			end
			body:text(12, y, IW - 12, 38, X.away(p), 12, { al = "r", c = C.dim })
			y += 43
		end
	end

	-- ---------- 船塢 ----------
	X.yardTab, X.yardSel, X.mine, X.sure, X.wipe = "build", "boat", nil, false, false
	local function yardTabs() tabs({ { t = "造船", on = X.yardTab == "build", act = "tab", d = { t = "build" } }, { t = "我的船 " .. #G.W.ships, on = X.yardTab == "own", act = "tab", d = { t = "own" } } }) end
	function X.yard()
		local W = G.W
		yardTabs()
		if X.yardTab == "own" then
			local s = W:ship(X.mine) or W.ships[1]
			X.mine = s.id
			local q, f, ok = SHIPS[s.type], nil, W:canSell(s)
			for i = 1, 3 do if table.find(W:crew(i), s.id) then f = i end end
			if not f and s.f > 0 then f = s.f end
			grid(W.ships, 4, 80, function(o, x, yy, w)
				body:box(x, yy, w, 80, if o.id == X.mine then "on" else "card", { act = "mine", d = { id = o.id } })
				body:pic(x + w / 2 - 37, yy + 2, 74, 56, "a-" .. o.type)
				mid(x, yy + 57, w, nm(o), 13)
				if o.f > 0 then body:box(x + 5, yy, 17, 22, "red", { c1 = FC[o.f], r = 2 }); body:text(x + 5, yy, 17, 20, tostring(o.f), 12, { al = "c" }) end
			end)
			lab(("<font color=\"#fff3d6\" size=\"16\">%s</font>　%s"):format(if s.old then "破漁船" else q.name, if f then "在" .. NAME[f] else "停在港口"))
			stats(q)
			if f then para("要賣這艘，先把它移出船隊。") elseif not ok then para("這是最後一艘船，不能賣。") end
			if f then buttons({ { t = "調整" .. NAME[f], act = "team", d = { i = f } } })
			elseif X.sure then buttons({ { t = "取消", act = "nosell", st = "alt" }, { t = "確定賣掉，拿 " .. money(W:worth(s)), act = "sell", w = 2 } })
			else buttons({ { t = ("賣掉，拿回 %s 金幣"):format(money(W:worth(s))), act = "ask", off = not ok } }) end
			return
		end
		local has, s = {}, SHIPS[X.yardSel]
		local here = W:here() or W.fleets[1].port
		lab(PORTS[here].name .. "的造船廠", if W:biggest(here) then ("發展度 %d・最大能造%s"):format(floor(W.dev[here]), short(W:biggest(here))) else nil)
		local function where(t) return W:nearest(function(p) return W:builds(p, t) end) end
		for _, q in W.ships do has[q.type] = (has[q.type] or 0) + 1 end
		grid(D.ORDER, 4, 94, function(t, x, yy, w)
			local q = SHIPS[t]
			body:box(x, yy, w, 94, if t == X.yardSel then "on" else "card", { act = "see", d = { t = t } })
			local lock = W:locked(t)
			if lock then -- 還沒有設計圖：只看得到黑影，上面寫要打誰
				body:pic(x + 5, yy + 4, 16, 16, "i-skull", { c = C.dn })
				body:text(x + 24, yy + 3, w - 26, 18, D.BOSSES[lock].name, 12, { c = C.dn })
			elseif not W:builds(here, t) then
				local p = where(t)
				mid(x, yy + 3, w, if p then PORTS[p].name .. "能造" else "要發展度 " .. D.DOCKDEV[t], 12, C.gold)
			else
				body:pic(x + 5, yy + 5, 14, 14, "i-coin")
				body:text(x + 22, yy + 3, w - 24, 18, money(q.price), 13, { c = if W.gold >= q.price then C.up else C.gold })
			end
			body:pic(x + w / 2 - 38, yy + 15, 76, 60, "a-" .. t, if lock then { c = Color3.fromHex("#1a2b33"), a = .15 } else nil)
			mid(x, yy + 72, w, short(t), 13)
			if has[t] then body:text(x, yy + 20, w - 6, 16, "有 " .. has[t], 11, { al = "r", c = C.up }) end
		end)
		lab(("<font color=\"#fff3d6\" size=\"16\">%s</font>　%s，長 %d 公尺"):format(s.name, s.role, s.len))
		stats(s)
		if G.studio then body:box(12, y, 200, 26, "pill", { act = "cheat", r = 6 }); body:text(12, y, 200, 26, "測試用：加 50,000 金幣", 12, { al = "c", c = C.dim }) end
		body:box(IW - 128, y, 140, 26, "pill", { act = "reset", r = 6 })
		body:text(IW - 128, y, 140, 26, if X.wipe then "再按一次就清除進度" else "從頭開始", 12, { al = "c", c = if X.wipe then C.dn else C.dim })
		y += 34
		local lack, lock = s.price - W.gold, W:locked(X.yardSel)
		if lock then
			local up = W:bossUp(lock)
			return buttons({ { t = if up then "去討伐" .. D.BOSSES[lock].name else "還沒找到" .. D.BOSSES[lock].name, act = "boss", d = { i = lock }, off = not up } }, { "造價", money(s.price), C.gold, "要先有設計圖" })
		end
		if not W:builds(here, X.yardSel) then
			local p = where(X.yardSel)
			if not p then
				local g = W:grow()
				para(("這種船要在發展度 %d 的港口才造得出來。投資港口，發展度就會慢慢上升。"):format(D.DOCKDEV[X.yardSel]))
				return buttons({ { t = if g == here then "去總督府投資這裡" else "去投資" .. PORTS[g].name, act = "visit", d = { k = "gov", p = g } } }, { "造價", money(s.price), C.gold, "港口還太小" })
			end
			return buttons({ { t = goText(p, "dock"), act = "visit", d = { k = "dock", p = p, t = X.yardSel } } }, { "造價", money(s.price), C.gold, "到了才付錢" })
		end
		buttons({ { t = if lack > 0 then ("還差 %s 金幣"):format(money(lack)) else "造" .. s.name, act = "buy", off = lack > 0 } })
	end
	function X.launch()
		local W, d = G.W, G.draft
		local q = SHIPS[d.type]
		title(q.name .. "下水！")
		body:pic(12, y, IW, 130, "a-" .. d.type)
		y += 134
		stats(q)
		para(if d.type == "liner" then "海上最強的船到手了！" elseif d.swap then "換成主力船後，破漁船就空下來了，可以雇提督來開。" else "新船先停在港口，編進船隊才會開始工作。")
		buttons({ { t = "繼續造船", act = "yard", st = "alt" }, if d.swap then { t = "換成主力船", act = "assign", d = { i = 1 } } else { t = "去編隊", act = "muster" } })
	end
	-- ---------- 戰報 ----------
	function X.report()
		local q = G.draft.q
		title(if q.won then "打贏了！" else "打輸了")
		body:box(12, y, IW, 72, "card")
		local function row(l, x0, w, dead)
			local s = min(50, (w - 54) / max(1, #l - 1))
			for i, k in l do body:pic(x0 + (i - 1) * s, y + 14, 54, 44, k, { c = if dead(i) then Color3.fromRGB(90, 90, 100) else nil, a = if dead(i) then .5 else 0 }) end
		end
		local mine, foes = {}, {}
		for i, t in q.types do mine[i] = "a-" .. t end
		for i, k in q.foes do foes[i] = foePic(k) end
		row(mine, 18, 185, function(i) return q.hurt[i] >= 1 end)
		row(foes, 254, 185, function() return q.won end)
		body:pic(12 + IW / 2 - 14, y + 22, 28, 28, "i-sw", { c = C.gold })
		y += 80
		facts({ { "命中", tostring(q.stat.hits), C.ink }, { if q.won then "戰利品" else "損失貨物", if q.won then "＋" .. money(q.loot) else "−" .. money(q.lost), cls(if q.won then 1 else -1) }, { "修理費", if q.fix > 0 then "−" .. money(q.fix) else "0", if q.fix > 0 then C.dn else C.ink } })
		if q.won then
			para(if q.hunt then D.BOSSES[q.hunt].sea .. "以後不再有海盜。懸賞金記得到王宮領。" elseif q.duty then (if q.duty.duel then PORTS[q.duty.p].name .. "以後就是你的了。" else ("綠鷹在%s的佔有率 −%d%%，暫時撤退了。"):format(PORTS[q.duty.p].name, RIVAL.beat)) else (if (q.stolen or 0) > 0 then ("從他們船上找到搶來的貨，賣了 %s。"):format(money(q.stolen)) else "這一帶會安全一陣子。"), C.ink)
			if q.piece then para("從旗艦上搜到一片藏寶圖！", C.gold) end
		else
			para(if q.duty or q.hunt then "火力不足。換更大的船，或多帶幾艘再來。" else "護航火力不足。多帶一艘戰船，或先走安全的航線。", C.dn)
			para("船不會消失，" .. (if q.duty then (if q.duty.duel then ("但綠鷹拿回 %d%% 佔有率。"):format(RIVAL.back) else "回港修好再試。") elseif q.hunt then D.BOSSES[q.hunt].name .. "還在原地，準備好再來。" elseif q.free then "還能繼續開，附近那隊海盜暫時不會再來。" else "會到下一個港口待命。"))
		end
		buttons({ { t = "回海圖", act = "back" } })
	end

	-- 畫出目前的面板，回傳內容高度
	function X.draw(h, b, f)
		head, body, foot = h, b, f
		h:begin(); b:begin(); f:begin()
		y = 8
		X[G.sheet]()
		h:commit(); b:commit(); f:commit()
		return y
	end
	return X
end

end
MODS.Hud=function(script,require)

-- 海圖上的介面：金幣、目標、船隊卡片、港口招牌、米洛、戰報、飛金幣、觀戰。
local D = require(script.Parent.Data)
local Paint = require(script.Parent.Paint)
local View = require(script.Parent.View)
local World = require(script.Parent.World)
local Town = require(script.Parent.Town)
local Npc = require(script.Parent.Npc)
local PORTS, FOGS, ADMS, SHIPS, FOES, ROUTES, RIVAL = D.PORTS, D.FOGS, D.ADMS, D.SHIPS, D.FOES, D.ROUTES, D.RIVAL
local C, max, min, clamp, floor = Paint.C, math.max, math.min, math.clamp, math.floor
local K, X0, Z0 = 22, 8, 43
local function geo(o, a) -- 經緯度 → 海圖座標（和網頁版相同的麥卡托投影）
	local function mer(v) return math.deg(math.log(math.tan(math.pi / 4 + math.rad(v) / 2))) end
	return (o - X0) * K, -(mer(a) - mer(Z0)) * K
end
local LAND = { { "直布羅陀海峽", -5.6, 35.5 }, { "聖文森角", -9.3, 37.3 }, { "巴利阿里群島", 2.6, 39.9 }, { "里昂灣", 4.4, 42.6 }, { "薩丁尼亞島", 8.9, 40.2 }, { "科西嘉島", 9.1, 42.2 }, { "第勒尼安海", 12, 39.6 }, { "西西里島", 14, 37.6 }, { "馬爾他", 14.4, 35.6 }, { "愛奧尼亞海", 18.6, 37.2 }, { "亞得里亞海", 16.2, 42.6 }, { "克里特島", 24.9, 35.2 }, { "愛琴海", 25.2, 38.1 }, { "達達尼爾海峽", 26.2, 40.3 }, { "羅得島", 28.1, 36.2 }, { "利比亞海", 21, 33.2 }, { "比斯開灣", -4.4, 45.6 }, { "菲尼斯特雷角", -8.9, 43 }, { "英吉利海峽", -2, 50.2 }, { "多佛海峽", 1.4, 50.8 }, { "北海", 3, 55.6 }, { "挪威海", 3.2, 58.8 }, { "大西洋", -13.4, 35.2 } }
for _, q in LAND do q[2], q[3] = geo(q[2], q[3]); q.a = 0 end
local LOCKX, LOCKZ = geo(-12, 46)
local TAGX = { G = -22, V = 22, W = -20, O = 14, L = -20, K = 20, I = -34, A = 26 }
local SHOW = { "inn", "dock", "pal" } -- 港口牌上標出來的特別設施
-- 街景上招牌的位置（佔整張圖的比例）
local SPOT = { dock = { .118, .475 }, inn = { .315, .425 }, mkt = { .518, .405 }, gov = { .73, .455 }, pal = { .80, .235 } }

return function(G, X)
	local H = { pops = {}, fly = {}, news = {}, shown = -1, bump = 0 }
	local money, sign, cls, two, clock, free = X.money, X.sign, X.cls, X.two, X.clock, X.free
	local FC, NAME = X.FC, X.NAME

	-- ---------- 目標 ----------
	local function own(t) local n = 0; for _, s in G.W.ships do if s.type == t and not s.old then n += 1 end end; return n end
	local function bigger(t) for _, s in G.W.ships do if SHIPS[s.type].price >= SHIPS[t].price then return true end end; return false end
	H.own, H.bigger = own, bigger
	-- 有沒有已找到的港口造得出這種船（半秒查一次）
	local canB = {}
	local function seekShip(t)
		local q = canB[t]
		if not q or View.T > q[1] or View.T < q[1] - 1 then q = { View.T + .5, false }; canB[t] = q; for _, p in D.PORT_ORDER do if G.W.known[p] and G.W:builds(p, t) then q[2] = true end end end
		return q[2]
	end
	local function rich(t) return function() return if G.W.gold >= SHIPS[t].price then "dock:" .. t else nil end end
	-- 造船的目標：還沒有港口造得出來時，先說要把哪個港發展到幾點
	local function make(t, text) return function()
		local W = G.W
		if seekShip(t) then return text end
		local g = W:grow()
		return ("把%s發展到 %d，才能造%s"):format(PORTS[g].name, D.DOCKDEV[t], X.short(t))
	end end
	local function yard(t) return function() return if not seekShip(t) then "gov" elseif G.W.gold >= SHIPS[t].price then "dock:" .. t else nil end end
	local function fog() return nil end
	local function none() return nil end
	-- 主力船隊夠強了，才提示可以去打頭目
	local ENOUGH = { 18000, 60000, 240000, 720000 }
	local function beat(i) return function() return G.W.beat[i] end end
	local function boss(i) return function()
		local W, sum = G.W, 0
		for _, t in W:types(W.fleets[1]) do sum += SHIPS[t].price end
		if not W:bossUp(i) or sum < ENOUGH[i] then return nil end
		if not W.task[i] then return "pal" end
		return if W:able() then "boss" .. i else nil
	end end
	local function hunt(i, t) return function() return (if G.W:canTask(i) then "到王宮接委託，討伐" else "打倒") .. D.BOSSES[i].name .. (if G.W:canTask(i) then "" else "，拿" .. t .. "設計圖") end end
	local GOALS = {
		{ "買第一批貨出航", function() return G.W.trips > 0 end, function() return "f1" end },
		{ "把貨賣掉", function() return G.W.trips > 1 or G.W.earned > 0 end, function() return G.W:ready() and "f1" or nil end },
		{ ("存 %d 金幣，換一艘卡拉維爾"):format(SHIPS.caravel.price), function() return bigger("caravel") end, function() return if G.W.gold >= SHIPS.caravel.price then "dock:caravel" elseif G.W:ready() then "f1" else nil end },
		{ ("存 %d 金幣，雇提督開舊船"):format(ADMS.martha.price), free, function() return if G.W.gold >= ADMS.martha.price then "inn:W" elseif G.W:ready() then "f1" else nil end },
		{ "往東開進霧裡，找到地中海", function() return G.W.known.w end, fog, "w" },
		{ "投資一個港口", function() for _, v in G.W.level do if v > 0 then return true end end; return false end, function() return if G.W.gold >= D.INVEST[1] then "gov" else nil end },
		{ "往東找到義大利", function() return G.W.known.i end, fog, "i" },
		{ make("sloop", "造一艘單桅快船"), function() return bigger("sloop") end, yard("sloop") },
		{ function() return ("集齊藏寶圖（%d／%d）"):format(X.count(G.W.pieces), D.PIECES) end, function() return G.W.rich end, none },
		{ "打退一次綠鷹商會", function() return G.W.rival and G.W.rival.beaten > 0 or G.W:owned() > 0 end, none },
		{ make("brig", "造一艘雙桅橫帆船"), function() return bigger("brig") end, yard("brig") },
		{ hunt(1, "蓋倫"), beat(1), boss(1) },
		{ "打贏決戰，獨佔一座港口", function() return G.W:owned() > 0 end, none },
		{ make("galleon", "造一艘蓋倫帆船"), function() return bigger("galleon") end, yard("galleon") },
		{ hunt(2, "巡防艦"), beat(2), boss(2) },
		{ make("frigate", "造一艘巡防艦"), function() return bigger("frigate") end, yard("frigate") },
		{ function() return ("獨佔 %d 座地中海港口（%d／%d）"):format(D.NORTH, G.W:owned(), D.NORTH) end, function() return G.W:north() end, none },
		{ "往北探索比斯開灣", function() return G.W.known.d end, fog, "d" },
		{ "到達倫敦和阿姆斯特丹", function() return G.W.known.n end, fog, "n" },
		{ hunt(3, "重巡防艦"), beat(3), boss(3) },
		{ make("heavy", "造一艘重巡防艦"), function() return bigger("heavy") end, yard("heavy") },
		{ hunt(4, "戰列艦"), beat(4), boss(4) },
		{ make("liner", "造出三級戰列艦"), function() return own("liner") > 0 end, yard("liner") },
		{ function() return ("獨佔所有港口（%d／%d）"):format(G.W:owned(), #D.PORT_ORDER) end, function() return G.W:owned() >= #D.PORT_ORDER end, none },
	}
	local function goal()
		if G.W:claims() > 0 then return "到王宮領賞，累積功績", "pal" end
		for _, g in GOALS do if not g[2]() then return if type(g[1]) == "function" then g[1]() else g[1], g[3](), g[4] end end
		return "目標全部完成", nil
	end

	function H.region() local _, _, k = goal(); return k end -- 現在的目標是哪片還沒找到的海

	-- ---------- 米洛 ----------
	local function rich2(t) return (t:gsub("<em>", "<font color=\"#b5451c\">"):gsub("</em>", "</font>")) end
	local function W1() return G.W.fleets[1] end
	local function coach()
		local s, at, open = G.tut, G.mode == "town" and not G.sheet, G.mode == "map" and not G.sheet
		if s == 1 then
			if at then return "這就是港口。買賣都在<em>交易所</em>，點進去吧！" end
			if G.sheet == "buy" then return "鹽在這裡只要 <em>10</em>，塞維亞賣 <em>21</em>。點一下<em>海鹽</em>，就會裝滿。" end
		elseif s == 2 then
			if at then return "還沒買貨呢，再進<em>交易所</em>一次。" end
			if G.sheet == "buy" then return "就是這樣！按下面<em>買下裝船</em>。" end
		elseif s == 3 then
			if at then return "貨上船了，按右下的<em>出航</em>！" end
			if G.sheet then return "買好了！按右邊的<em>離開</em>，我們去碼頭。" end
		elseif s == 4 then
			if at then return "按<em>出航</em>，把鹽載去塞維亞賣掉。" end
			if open then return if G.W:near() == "O" then "塞維亞到了！按下面<em>進塞維亞港</em>。" elseif (W1().sail or 0) == 0 then "按右邊的<em>全帆</em>，船就會走；或<em>點海面</em>，舵手會開過去。" else "左下的<em>船舵</em>按住往左右推就轉彎。外圈的<em>星星</em>是塞維亞的方向。" end
		elseif s == 5 then
			if at then return "到塞維亞了！進<em>交易所</em>把海鹽賣掉。" end
			if G.sheet == "sell" then return "按下面<em>賣掉</em>，海鹽就換成金幣。" end
		elseif s == 6 then
			if at then return "別空船回去！進<em>交易所</em>買橄欖油。" end
			if G.sheet == "buy" then return "賺到了！<em>橄欖油</em>在這裡便宜，里斯本卻搶著要。裝滿帶回去。" end
			if G.sheet == "sell" then return "賺到了！別空船回去，按右邊<em>買貨</em>。" end
		elseif s == 7 then
			if at then return "來回都載貨，才是好商人。<em>出航</em>！" end
			if G.sheet then return "裝好了，<em>離開</em>交易所，開回里斯本吧。" end
			if open then return ("開回里斯本。路上的船也可以<em>點點看</em>，會告訴你哪裡缺貨。") end
		end
		return nil
	end
	-- 解鎖新東西時才出現，每種只說一次
	local HINTS = {
		{ "free", function(W) return G.mode == "map" and W.known.w and W.fleets[1].hold ~= nil end, "黑帆船會看你載了什麼，<em>貨夠值錢才搶</em>。被追就往港口開，或把他們甩開。空船他們不理你。", "知道了" },
		{ "sup", function(W) return G.mode == "map" and (W.fleets[1].used or 0) > W:range() * .3 end, "船舵外圈那排燈是<em>水糧</em>，離港愈遠愈少。經過去過的港口附近就會<em>自動補滿</em>；用完船會進水下沉，得請附近的船救助。", "知道了" },
		{ "town", function() return G.mode == "town" end, "這就是港口！點房子就能進去：<em>交易所</em>買賣貨物，<em>造船廠</em>換船，<em>旅店</em>找人。每個港有的都不一樣喔。", "知道了" },
		{ "pal", function(W) return W:canTask(1) and own("brig") > 0 and W:ready() end, "<em>王宮</em>在發懸賞單，要抓海盜頭目<em>獨眼鯊</em>！接下委託，打贏能領賞金、升爵位，船隊也能帶更多船。", "去王宮", function() Paint.act("visit", { k = "pal" }) end },
		{ "credit", function(W) return W:ready() and not W.fleets[1].hold and W.gold < 120 and bigger("caravel") end, "錢花光也別怕！我跟港口說好了，貨可以<em>先賒帳，賣掉再付</em>。照樣出航吧！", "去交易所", function() Paint.act("main") end },
		{ "ship", function(W) return not bigger("caravel") and W.gold >= SHIPS.caravel.price end, "錢存夠了！去<em>里斯本的造船廠</em>換一艘<em>卡拉維爾</em>吧，載的貨是破漁船的三倍多。", "去造船廠", function() Paint.act("visit", { k = "dock", t = "caravel" }) end },
		{ "hire", function(W) return bigger("caravel") and not free() and #W:spare() > 0 and W.gold >= ADMS.martha.price end, "你換了新船，破漁船就空著了。雇個提督來開，它就會<em>自己跑里斯本和塞維亞</em>！", "去旅店", function() Paint.act("visit", { k = "inn", p = "W" }) end },
		{ "fog", function(W) return free() and not W.known.w and W:ready() and W.t > (G.saw.hireT or 0) + 12 end, "舊船有人顧了，我們去找<em>地中海</em>吧！出航往東，直接<em>開進霧裡</em>，經過的地方霧就會散。", "在羅盤標出來", function() Paint.act("mark", { p = "w", on = true }) end },
		{ "invest", function(W) if not W.known.w or W.gold < D.INVEST[1] + 150 then return false end; for _, v in W.level do if v > 0 then return false end end; return true end, "港口一次只肯賣我們幾箱貨。<em>投資港口</em>，錢會慢慢變成<em>發展度</em>：能買更多箱、物價更好，還能造更大的船。", "去總督府", function() local h = G.W:here(); Paint.act("visit", { k = "gov", p = h or "W" }) end },
		{ "fogN", function(W) return W.known.w and not W.known.i and W:ready() and W.t > (G.saw.fogT or 0) + 90 end, "再往東就是<em>義大利</em>，那裡的絲綢最值錢。要不要去找找看？", "在羅盤標出來", function() Paint.act("mark", { p = "i", on = true }) end },
		{ "boss", function(W) return free() and own("brig") > 0 and W:bossUp(1) and W.task[1] and W:ready() and not W.fleets[1].hold end, "錢會自己賺，接下來換你出手了！<em>獨眼鯊</em>占著西地中海，打贏他就能拿到<em>蓋倫的設計圖</em>，那片海也不會再有海盜。", "去看看", function() X.openBoss(1) end },
	}
	H.queue = {}
	function H.later(fn) table.insert(H.queue, fn) end
	function H.think()
		if G.talk and not G.talk.btn and View.T > (G.flashT or 0) then G.talk = nil end
		if G.W.known.w and not G.saw.fogT then G.saw.fogT = G.W.t end
		if free() and not G.saw.hireT then G.saw.hireT = G.W.t end
		if G.tut < 8 or G.mode ~= "map" and G.mode ~= "town" or G.sheet or G.watch or G.talk and G.talk.btn or G.W.fleets[1].st == "wreck" then return end
		if not G.talk then
			for _, h in HINTS do
				if not G.saw[h[1]] and h[2](G.W) then G.saw[h[1]] = true; G.sfx("ding"); G.say("", h[3], h[4], h[5]); return end
			end
		end
		if #H.queue > 0 then table.remove(H.queue, 1)() end
	end
	local function drawMilo(p)
		if G.watch or G.sheet == "report" then return end
		local t = G.talk or { text = coach() }
		if X.shop() then -- 店裡：米洛站在左邊，下面是他說的話
			local wl = View.w - X.PW - 8 - X.gapR() - 14
			local fh = View.h - 142 -- 上面留給金幣
			local fw = min(wl - 10, fh * 380 / 508)
			p:pic((wl - fw) / 2 + 4, View.h - 92 - fw * 508 / 380, fw, fw * 508 / 380, "s-milo")
			local say = t.text or X.hint()
			p:box(8, View.h - 104, wl, 96, "bub")
			p:text(22, View.h - 98, 160, 18, "米洛", 13, { c = Color3.fromHex("#8a5a24") })
			p:text(22, View.h - 80, wl - 28, 70, rich2(say), 14, { c = C.brown, wrap = true, va = "t" })
			return
		end
		if not t.text then return end
		local wide = not G.sheet or X.bare()
		local w0 = View.w - (if wide then 0 else X.PW + 16)
		local big = t.btn and G.sheet ~= "own"
		local fw = if big then 150 else 74
		local bw = min(w0 - fw - 24, if big then 420 else 330)
		local th = Paint.height(t.text, 15, bw - 28)
		local bh = th + (if big then 82 else 36)
		local x = if big and not G.sheet then (View.w - fw - bw) / 2 else 10
		local yb = View.h - (if not wide or big then 12 elseif G.mode == "map" and W1().st ~= "idle" then 140 else 84)
		if big then p:pic(x, View.h - fw * 508 / 380, fw, fw * 508 / 380, "s-milo") -- 立繪貼著畫面下緣
		else p:pic(x, yb - fw, fw, fw, "f-milo") end
		x += fw + 4
		p:box(x, yb - bh, bw, bh, "bub")
		p:text(x + 14, yb - bh + 7, 100, 18, "米洛", 13, { c = Color3.fromHex("#8a5a24") })
		p:text(x + 14, yb - bh + 26, bw - 28, th + 4, rich2(t.text), 15, { c = C.brown, wrap = true, va = "t" })
		if big then
			p:box(x + bw - 164, yb - 48, 150, 38, "go", { act = "ok" })
			p:text(x + bw - 164, yb - 48, 150, 38, t.btn, 16, { al = "c", c = C.brown })
		end
	end

	-- ---------- 座標換算 ----------
	local function at(x, y, z)
		local v = View.toView(x, y, z)
		return (v.X - G.ox) / G.scale, (v.Y - G.oy) / G.scale, v.Z > 0
	end
	local function inside(x, y) return x > 20 and x < View.w - 20 and y > 40 and y < View.h - 80 end
	function H.pop(x, y, z, text, kind, war)
		table.insert(H.pops, { x = x, y = y, z = z, text = text, kind = kind, t = 0, war = war })
		if #H.pops > 12 then table.remove(H.pops, 1) end
	end
	function H.coins(x, y, z, n)
		local a, b, ok = at(x, y, z)
		if not ok then return end
		for i = 1, n do table.insert(H.fly, { x = a, y = b, mx = a + (math.random() - .5) * 100, my = b - 30 - math.random() * 40, t = 0, d = .75 + i * .07 }) end
	end
	function H.addNews(f, q)
		table.insert(H.news, { f = f.i, a = f.adm, won = q.won, stop = f.lostStop, a1 = (if f.adm then ADMS[f.adm].name else NAME[f.i]) .. (if q.won then "打贏了" else "打輸了"),
			a2 = (if q.won then "戰利品 ＋" .. money(q.loot) else "損失貨物 " .. money(q.lost)) .. (if q.fix > 0 then "，修理費 " .. money(q.fix) else "") .. (if f.lostStop then "，到港後停下等你" else ""), t = if q.won then 3.5 else 6 })
		if #H.news > 2 then table.remove(H.news, 1) end
	end

	-- ---------- 港口招牌等浮在海圖上的東西 ----------
	local hot = nil
	local function tags(p, dt)
		local W = G.W
		local lim = View.w - (if G.sheet then X.PW + 16 else 0)
		local mini = View.at < 1.6
		local calm = View.at >= 2.1 and not G.sheet
		local me = View.whereIs(W.fleets[1])
		local function by(q, d) return (q.X - me.X) ^ 2 + (q.Y - me.Y) ^ 2 < d * d end
		for _, k in D.PORT_ORDER do
			if not W.known[k] then continue end
			local q = PORTS[k]
			local x, y, ok = at(q.x, 4, q.z - 11)
			if not ok then continue end
			local name, own1 = q.name, W.own[k]
			local size = if mini then 12 else 15
			local fs = {}
			for _, n in SHOW do if World.has(k, n) then table.insert(fs, n) end end
			local tw = Paint.width(name, size)
			local w, h = tw + (if own1 then 34 else 18) + #fs * 16, size + (if W.rival and not own1 then 17 else 11)
			x = x - w / 2 + (if mini then TAGX[k] or 0 else 0)
			y -= if mini then 12 else 16
			local r = if not calm and not G.sheet and W.rush and W.rush.p == k then W.rush else nil
			if r then x, y = clamp(x, 6, lim - w - 6), clamp(y, 66, View.h - 190)
			elseif y < (if calm then 8 else 56) or y > View.h - 60 or x < -w * .5 or x > lim - w * .5 then continue end
			if calm then -- 航行時只浮出名字，不擋海
				local nx = clamp(q.x and x + w / 2 or x, 50, lim - 50)
				p:box(nx - tw / 2 - 12, y - 4, tw + 24, 32, "none", { act = "port", d = { p = k } })
				p:text(nx - 90, y, 180, 24, name, 15, { al = "c", c = if W.mark == k or H.hotPort == k then C.gold else C.ink, out = Color3.fromRGB(10, 50, 66) })
				if own1 then p:pic(nx - tw / 2 - 24, y + 5, 18, 13, "i-crown") end
				if W.rush and W.rush.p == k then p:pic(nx + tw / 2 + 6, y + 5, 15, 15, "i-star", { c = C.gold }) end
				continue
			end
			p:box(x, y, w, h, if H.hotPort == k or G.card == k or W.mark == k then "woodhot" else "wood", { act = "port", d = { p = k }, r = 6 })
			p:text(x + 9, y + 1, w - 18, size + 8, name, size)
			for n, q2 in fs do p:pic(x + 11 + tw + (n - 1) * 16, y + (size + 9) / 2 - 7, 14, 14, "i-" .. q2, { c = C.gold }) end
			if own1 then p:pic(x + w - 24, y + h / 2 - 7, 18, 13, "i-crown")
			elseif W.rival then
				p:box(x + 7, y + h - 8, w - 14, 4, "pill", { r = 2 })
				if W.share[k] > 0 then p:box(x + 7, y + h - 8, (w - 14) * W.share[k] / 100, 4, "line", { r = 2 }) end
				local v = W.rival.share[k]
				if v > 0 then p:box(x + 7 + (w - 14) * (1 - v / 100), y + h - 8, (w - 14) * v / 100, 4, "green", { r = 2, stroke = C.black, sw = 0 }) end
			end
			if r then
				local ux = if x > View.w * .5 then x - 172 else x + w + 6
				p:box(ux, y - 8, 166, 50, "panel", { act = "port", d = { p = k }, r = 8 })
				p:pic(ux + 4, y - 4, 40, 40, "a-" .. r.g)
				p:text(ux + 48, y - 5, 116, 18, ("急需 %d 箱%s"):format(r.n, D.GOODS[r.g].name), 13)
				p:text(ux + 48, y + 13, 116, 16, "三倍價・剩 " .. clock(r.t1 - W.t), 12, { c = C.gold })
				p:box(ux + 48, y + 32, max(2, 110 * clamp((r.t1 - W.t) / D.RUSH.time, 0, 1)), 4, "line", { r = 2 })
			end
		end
		-- 綠鷹
		for _, q in View.raiders() do
			local x, y, ok = at(q.at.X, 10, q.at.Y)
			if not ok or G.sheet and not inside(x, y) then continue end
			if calm and (x < 0 or x > lim or y < 0 or y > View.h or not q.duel and not by(q.at, 75)) then continue end
			local t = if q.duel then "會長來決戰" else ("%s・%d 艘"):format(RIVAL.name, #q.foes)
			local w = Paint.width(t, 13) + 18
			x, y = clamp(x - w / 2, 6, max(6, lim - w - 66)), clamp(y - 46, 74, View.h - 130)
			p:box(x, y, w, 26, if q.duel then "red" else "green", { act = "gov", d = { p = q.p }, r = 6 })
			p:text(x, y, w, 26, t, 13, { al = "c" })
		end
		-- 海盜頭目
		if free() then
			for _, q in View.bosses() do
				local x, y, ok = at(q.at.X, 10, q.at.Y)
				if not ok or G.sheet and G.sheet ~= "boss" and not inside(x, y) then continue end
				local b = D.BOSSES[q.i]
				local w = Paint.width(b.name, 14) + 42
				if calm and not by(q.at, 110) then continue end
				if x < -w or x > lim + w or y < 30 or y > View.h - 60 then continue end
				x, y = clamp(x - w / 2, 6, max(6, lim - w - 66)), clamp(y - (if mini then 30 else 52), 60, View.h - 130)
				p:box(x, y, w, 28, "red", { act = "boss", d = { i = q.i }, stroke = if hot == "boss" .. q.i then Color3.fromHex("#ffe98a") else nil, sw = 3 })
				p:pic(x + 8, y + 5, 18, 18, "i-skull", { c = C.gold })
				p:text(x + 29, y, w - 34, 28, b.name, 14)
			end
		end
		-- 靠近的船才浮出名字
		if calm then
			local function nm(x, y, z, t, c)
				local a, b, ok = at(x, y, z)
				if ok and a > 40 and a < lim - 40 and b > 30 and b < View.h - 20 then p:text(a - 90, b - 34, 180, 20, t, 13, { al = "c", c = c, out = Color3.fromRGB(10, 50, 66) }) end
			end
			for _, q in View.npcs or {} do if (q.x - me.X) ^ 2 + (q.z - me.Y) ^ 2 < 48 ^ 2 or G.npc and G.npc.id == q.id then nm(q.x, 6, q.z, q.name) end end
			for r, q in W.pack do if W:seen(q.x, q.z) and (q.on or by(Vector2.new(q.x, q.z), 75)) then nm(q.x, 8, q.z, if q.on then "海盜追來了！" elseif q.busy > 0 then "海盜正在搶船" else "海盜", C.dn) end end
		end
		-- 經過有名的地方，浮出地名
		local f, near, d = W.fleets[1], nil, 52
		if (f.st == "sail" or f.st == "sea") and not G.sheet and not (G.talk and G.talk.btn) then
			local q = View.whereIs(f)
			for _, l in LAND do local r = math.sqrt((l[2] - q.X) ^ 2 + (l[3] - q.Y) ^ 2); if r < d then d, near = r, l end end
		end
		for _, l in LAND do
			l.a = clamp(l.a + (if l == near then dt else -dt) * 1.2, 0, 1)
			if l.a > 0 and not G.sheet then
				local x, y = at(l[2], 2, l[3])
				p:text(clamp(x, 110, View.w - 110) - 110, clamp(y, 110, View.h - 130) - 16, 220, 32, l[1], 22, { al = "c", a = 1 - l.a * .9, out = Color3.fromRGB(10, 50, 66) })
			end
		end
	end

	local function flying(p, dt)
		for i = #H.pops, 1, -1 do
			local q = H.pops[i]
			q.t += dt
			if q.t > 1.5 then table.remove(H.pops, i); continue end
			local x, y, ok
			if q.war then
				if not G.watch then table.remove(H.pops, i); continue end
				local v = View.warToView(q.x, q.y, q.z)
				x, y, ok = (v.X - G.ox) / G.scale, (v.Y - G.oy) / G.scale, v.Z > 0
			else
				if G.mode ~= "map" or G.watch then continue end
				x, y, ok = at(q.x, q.y, q.z)
			end
			if not ok then continue end
			p:text(clamp(x, 100, View.w - 100) - 150, clamp(y, 80, View.h - 130) - 20 - q.t * 26, 300, 30, q.text, if q.kind == "big" then 24 else 19, { al = "c", c = if q.kind == "bad" then C.dn elseif q.kind == "big" then C.gold else C.up, out = C.black, a = max(0, q.t - 1) * 2 })
		end
		for i = #H.fly, 1, -1 do
			local q = H.fly[i]
			q.t += dt / q.d
			if q.t >= 1 then table.remove(H.fly, i); H.bump = .18; continue end
			local gx, gy, x, y = G.gx + 12, 14, 0, 0
			if q.t < .3 then local k = 1 - (1 - q.t / .3) ^ 2; x, y = q.x + (q.mx - q.x) * k, q.y + (q.my - q.y) * k
			else local k = ((q.t - .3) / .7) ^ 2; x, y = q.mx + (gx - q.mx) * k, q.my + (gy - q.my) * k end
			p:pic(x, y, 22, 22, "i-coin")
		end
	end

	-- ---------- 固定的介面 ----------
	-- 點港口跳出的小卡
	local function portCard(p)
		local W, k = G.W, G.card
		if not W.known[k] then G.card = nil; return end
		local l, note = {}, {}
		for _, n in { "mkt", "gov", "inn", "dock", "pal" } do if World.has(k, n) then table.insert(l, n) end end
		for _, a in D.ADM_ORDER do if D.HOME[a] == k and not W.hired[a] then table.insert(note, ADMS[a].name .. "在旅店") end end
		if W:biggest(k) then table.insert(note, "船廠造到" .. X.short(W:biggest(k))) end
		local names = {}
		for i, g in PORTS[k].made do names[i] = D.GOODS[g].name end
		table.insert(note, "特產" .. table.concat(names, "、"))
		local war = W.rival and (W.rival.at == k or W:canDuel(k))
		local w, h = 320, if war then 222 else 178
		local x, y = clamp(View.w / 2 - w / 2 - 30, 8, View.w - w - 60), max(58, (View.h - h) / 2 - 30)
		p:box(x, y, w, h, "bar"); p:box(x + 5, y + 5, w - 10, h - 10, "panel")
		p:text(x + 18, y + 10, 160, 28, PORTS[k].name, 20, { c = C.gold })
		p:text(x + 120, y + 14, w - 166, 20, ("發展度 %d　"):format(W.dev[k] // 1) .. (if W.own[k] then "你獨佔" else ("佔有率 %d%%"):format(W.share[k])), 13, { al = "r", c = C.up })
		p:box(x + w - 40, y + 10, 28, 28, "alt", { act = "uncard" }); p:text(x + w - 40, y + 10, 28, 28, "×", 15, { al = "c" })
		local cw = (w - 28 - (#l - 1) * 5) / #l
		for i, n in l do
			local cx = x + 14 + (i - 1) * (cw + 5)
			p:box(cx, y + 42, cw, 50, "card"); p:pic(cx + cw / 2 - 11, y + 46, 22, 22, "i-" .. n, { c = C.gold }); p:text(cx, y + 71, cw, 18, D.FACNAME[n], 12, { al = "c" })
		end
		p:text(x + 18, y + 96, w - 36, 18, table.concat(note, "　"), 12, { c = C.dim })
		local by = y + 122
		if war then
			p:box(x + 14, by, w - 28, 38, "red", { act = "gov", d = { p = k } }); p:text(x + 14, by, w - 28, 38, if W:canDuel(k) then "會長來決戰，去迎戰" else "綠鷹正在搶這裡，去迎戰", 15, { al = "c" })
			by += 44
		end
		local here = W:here() == k
		local t = if here then "回港口" elseif not W:able() then "主力正在忙" else ("往%s開（%s）"):format(PORTS[k].name, X.away(k))
		local off = not here and not W:able()
		p:box(x + 14, by, w - 28, 42, if off then "off" else "gohot", { act = if here then "town" else "toport", d = { p = k }, off = off })
		p:text(x + 14, by, w - 28, 42, t, 16, { al = "c", c = if off then nil else C.brown })
	end
	-- 點海盜跳出的小卡：先看勝算，再決定要不要打
	local function foeCard(p)
		local W, r = G.W, G.foe
		local l = W:foes(r)
		if #l == 0 then G.foe = nil; return end
		local a, b = W:pirateAt(r)
		local loot = W.pir[r].loot or 0
		local w, h = 262, 150
		local sx, sy = at(a, 4, b)
		local x, y = clamp(sx - w / 2, 8, View.w - w - 60), clamp(sy - h - 26, 58, View.h - h - 80)
		local f = W.fleets[1]
		local t, c = X.word(X.odds(W:arm(W:types(f), f), l))
		p:box(x, y, w, h, "bar"); p:box(x + 5, y + 5, w - 10, h - 10, "panel")
		p:text(x + 16, y + 9, 170, 26, ("海盜 %d 艘"):format(#l), 17, { c = C.dn })
		p:box(x + w - 38, y + 9, 27, 27, "alt", { act = "uncard" }); p:text(x + w - 38, y + 9, 27, 27, "×", 15, { al = "c" })
		for i, k in l do if i <= 3 then p:pic(x + 12 + (i - 1) * 32, y + 35, 46, 38, X.foePic(k)) end end
		p:text(x + 120, y + 40, w - 136, 28, "你的勝算　" .. t, 15, { al = "r", c = c })
		local off = not W:able()
		p:text(x + 16, y + 76, w - 32, 20, if loot > 0 then ("船上有搶來的貨，值 %s"):format(money(loot)) else ("貨值 %s 以上他們才會搶"):format(money(W:greed(r))), 13, { c = if loot > 0 then C.gold else C.dim })
		p:box(x + 12, y + 100, w - 24, 38, if off then "off" else "gohot", { act = "prey", off = off })
		p:text(x + 12, y + 100, w - 24, 38, if off then "主力正在忙" else "開過去打", 16, { al = "c", c = if off then nil else C.brown })
	end
	-- 點路過的船：打招呼，聽聽行情
	local function npcCard(p)
		local q0, q = G.npc, nil
		for _, k in View.npcs or {} do if k.id == q0.id then q = k end end
		if not q or View.T > q0.t then G.npc = nil; return end
		local x, y = at(q.x, 6, q.z)
		local a = if q.kind == "fish" then "在這附近捕魚" elseif q.robbed then ("%s → %s，貨被搶光了"):format(PORTS[q.from].name, PORTS[q.to].name) else ("%s → %s，載著%s"):format(PORTS[q.from].name, PORTS[q.to].name, D.GOODS[q.g].name)
		local w = max(200, Paint.width(q.name, 15), Paint.width(a, 13), Paint.width(q0.tip, 13) + 26) + 32
		w = min(w, 340)
		local th = Paint.height(q0.tip, 13, w - 30)
		local h = 58 + th
		x, y = clamp(x - w / 2, 8, View.w - w - 8), y + 16
		if q0.go then h += 40 end
		if y + h > View.h - 70 then y = max(44, y - h - 60) end
		p:box(x, y, w, h, "bub", { act = "uncard" })
		p:text(x + 15, y + 7, w - 30, 20, q.name, 15, { c = C.brown })
		p:text(x + 15, y + 27, w - 30, 18, a, 13, { c = Color3.fromHex("#7a6240") })
		p:text(x + 15, y + 47, w - 30, th + 4, "「" .. q0.tip .. "」", 13, { c = Color3.fromHex("#8a4a14"), wrap = true, va = "t" })
		if q0.go then
			p:box(x + w - 129, y + h - 43, 116, 34, "gohot", { act = "seahere" })
			p:text(x + w - 129, y + h - 43, 116, 34, "船開到這裡", 14, { al = "c", c = C.brown })
		end
	end
	-- 目標在哪個港口的哪棟房子（找路比較花時間，半秒算一次）
	local seek, seekT = nil, -1
	local function aim(target)
		H.hotPort, H.hotKind = nil, nil
		if not target then return end
		local kind, arg = target:match("^(%a+):?(%w*)$")
		if kind ~= "dock" and kind ~= "inn" and kind ~= "pal" and kind ~= "gov" then return end
		local W = G.W
		if seek ~= target or View.T > seekT then
			seek, seekT = target, View.T + .5
			H.seekPort = if kind == "inn" then arg elseif kind == "gov" then W:grow() else W:nearest(function(p) return if kind == "dock" then W:builds(p, arg) else World.has(p, "pal") end)
		end
		H.hotPort, H.hotKind = H.seekPort, kind
	end
	-- 港口街景：房子上掛招牌，點了進去
	local function town(p)
		local W, w, h = G.W, View.w, View.h
		local k = W:here() or W.fleets[1].port
		if G.sheet then return end
		local tw = Paint.width(PORTS[k].name, 22) + 40
		p:box(w - tw - 10, 8, tw, 42, "wood"); p:text(w - tw - 10, 8, tw, 42, PORTS[k].name, 22, { al = "c", c = C.gold })
		if G.talk and G.talk.btn then return end
		local made = true -- 船上只有這裡買的貨，就不用催著去賣
		if W.fleets[1].hold then for _, q in W.fleets[1].hold.l do if not W:made(k, q.g) then made = false end end end
		for n, q in SPOT do
			if not World.has(k, n) or G.tut < 8 and n ~= "mkt" then continue end
			local sx, sy = Town.at(q[1], q[2])
			local x, y = (sx - G.ox) / G.scale, (sy - G.oy) / G.scale
			local bw = Paint.width(D.FACNAME[n], 16) + 44
			x, y = clamp(x - bw / 2, 4, w - bw - 4), clamp(y - 17, 56, h - 130)
			local on = if G.tut < 8 then G.tut < 3 or G.tut == 5 or G.tut == 6 else H.hotPort == k and H.hotKind == n or n == "mkt" and W:held() > 0 and not made
			p:box(x, y, bw, 34, if on then "woodhot" else "wood", { act = "enter", d = { k = n } })
			p:pic(x + 9, y + 8, 18, 18, "i-" .. n, { c = C.gold }); p:text(x + 31, y, bw - 34, 34, D.FACNAME[n], 16)
		end
		local some = #W:of(1) > 0
		local names = {}
		for i, g in PORTS[k].made do names[i] = D.GOODS[g].name end
		local t = ("發展度 %d　%s　特產 %s"):format(W.dev[k] // 1, if W.own[k] then "你獨佔" else ("占有率 %d%%"):format(W.share[k]), table.concat(names, "、"))
		if G.tut >= 8 then
			p:box(12, h - 42, Paint.width(t, 13) + 26, 30, "dim", { r = 10 }); p:text(25, h - 42, 460, 30, t, 13)
			p:box(w - 274, h - 58, 92, 46, "alt", { act = "fleets" }); p:text(w - 274, h - 58, 92, 46, "船隊", 16, { al = "c" })
			local bad = not some
			for n = 2, 3 do local q = W.fleets[n]; if q.stopped and q.st == "idle" and q.adm then bad = true end end
			if bad then p:box(w - 200, h - 68, 22, 22, "red", { r = 11 }); p:text(w - 200, h - 68, 22, 22, "!", 14, { al = "c" }) end
		end
		if G.tut ~= 3 and G.tut ~= 4 and G.tut < 7 then return end -- 教學：貨買好了才出航
		p:box(w - 172, h - 58, 160, 46, if some then (if W:held() > 0 then "gohot" else "go") else "off", { act = "leave", off = not some })
		p:pic(w - 142, h - 47, 24, 24, "i-yard", { c = if some then C.brown else nil }); p:text(w - 112, h - 58, 96, 46, if some then "出航" else "沒有船", 19, { c = if some then C.brown else nil })
	end
	-- 店裡右邊的指令
	local function shopBar(p)
		local l = { { "買貨", "deal", "i-box", "buy" }, { "賣貨", "deal", "i-coin", "sell" } }
		if G.tut >= 8 then for _, q in { { "急單", "deal", "i-star", "rush" }, { "行情", "deal", "i-scale", "market" } } do table.insert(l, q) end end
		table.insert(l, { "離開", "close", "i-l" })
		local ch = min(76, (View.h - 16) / 5)
		for i, q in l do
			local x, y = View.w - 86, 8 + (i - 1) * ch
			local hint = G.tut == 3 and i == #l or G.tut == 6 and G.sheet == "sell" and i == 1
			p:box(x, y, 78, ch - 6, if G.sheet == q[4] then "on" elseif hint then "gohot" else "alt", { act = q[2], d = { k = q[4] } })
			p:pic(x + 27, y + ch * .1, 24, 24, q[3], { c = if hint then C.brown elseif q[3] == "i-coin" then nil else C.gold })
			p:text(x, y + ch * .1 + 26, 78, 20, q[1], 15, { al = "c", c = if hint then C.brown elseif G.sheet == q[4] then C.gold else nil })
			if q[4] == "rush" and G.W.rush then p:box(x + 60, y - 3, 20, 20, "red", { r = 10 }); p:text(x + 60, y - 3, 20, 20, "1", 13, { al = "c" }) end
		end
	end
	-- 編隊：上面是人物和船隊數值，下面整片海是船
	local INKY = Color3.fromHex("#7a5a30")
	local function team(p)
		local W, d, w, h = G.W, G.draft, View.w, View.h
		local f, types = W.fleets[d.i], W:typesOf(d.ids)
		local a, g, c, hp, v = if f.adm then ADMS[f.adm] else nil, 0, 0, 0, if #types > 0 then 99 else 0
		for _, t in types do local q = SHIPS[t]; g += q.guns; c += q.cargo; hp += q.hp; v = min(v, q.speed) end
		local bw = w - 210
		p:box(8, 6, bw, 74, "bub")
		if d.i == 1 or f.adm then p:pic(16, 11, 62, 62, "f-" .. (if d.i == 1 then "milo" else f.adm)) else p:pic(26, 21, 42, 42, "i-adm", { c = INKY }) end
		p:text(88, 12, 140, 26, NAME[d.i], 19, { c = C.brown })
		p:text(88, 42, 150, 20, if d.i == 1 then D.RANKS[W.rank].name .. (if a then "　副官 " .. a.name else "") else (if a then "提督 " .. a.name else "還沒有提督"), 13, { c = INKY })
		local x0, sw = 236, (bw - 240) / 4
		for i, q in { { "i-fast", "航速", v }, { "i-gun", "大砲", g }, { "i-box", "載貨", c }, { "i-shield", "耐久", hp } } do
			local x = x0 + (i - 1) * sw
			p:pic(x, 21, 22, 22, q[1], { c = INKY }); p:text(x + 27, 11, 70, 16, q[2], 12, { c = INKY }); p:text(x + 27, 26, 80, 24, money(q[3]), 18, { c = C.brown })
		end
		p:text(x0, 54, bw - 240, 18, ("船 %d / %d 艘"):format(#types, W:maxf()) .. (if f.st ~= "idle" and f.st ~= "dock" then "　到下一個港口才會換" else "　航速看最慢的船，水糧看最小的船"), 12, { c = INKY })
		for i, q in W.fleets do
			local x = w - 196 + (i - 1) * 64
			p:box(x, 6, 58, 58, if i == d.i then "on" else "card", { act = "team", d = { i = i } })
			if i == 1 or q.adm then p:pic(x + 4, 10, 50, 50, "f-" .. (if i == 1 then "milo" else q.adm), { a = if i == d.i then 0 else .3 }) else p:pic(x + 15, 20, 28, 28, "i-adm", { c = C.dim }) end
			p:text(x, 64, 58, 18, ({ "主力", "二隊", "三隊" })[i], 12, { al = "c", c = if i == d.i then C.gold else C.ink })
		end
		if d.pick then return end
		-- 船：點了選起來
		for _, id in d.ids do
			local q, e, top = View.musterAt(id)
			if not q then continue end
			local x, y, u, t = (q.X - G.ox) / G.scale, (q.Y - G.oy) / G.scale, math.abs(e.X - q.X) / G.scale, (top.Y - G.oy) / G.scale
			local s = W:ship(id)
			if d.sel == id then p:box(x - u, y - u * .22, u * 2, u * .44, "dim", { r = 60, c1 = C.gold, a = .72, stroke = C.gold, sw = 3 }) end
			p:box(x - u * .8, t, u * 1.6, y - t + u * .2, "none", { act = "sel", d = { id = id } })
			if s then p:text(x - 60, y + u * .2 + 2, 120, 18, X.nm(s), 13, { al = "c", c = if d.sel == id then C.gold else C.ink, out = Color3.fromRGB(10, 50, 66) }) end
		end
		if #d.ids == 0 then p:text(0, h * .5, w - 90, 30, "這支船隊還沒有船，按右邊「編入」", 17, { al = "c", out = Color3.fromRGB(10, 50, 66) }) end
		local s = d.sel and W:ship(d.sel)
		if s then
			local q = SHIPS[s.type]
			p:box(12, h - 68, 228, 56, "dim", { r = 10 })
			p:text(24, h - 65, 210, 24, if s.old then "破漁船" else q.name, 15, { c = C.gold })
			p:text(24, h - 40, 214, 20, ("砲 %d　貨 %d　耐久 %s　航速 %d"):format(q.guns, q.cargo, money(q.hp), q.speed), 12)
		end
		local l = { { if s then "換船" else "編入", "pickship", if s then "i-team" else "i-yard", not s and #d.ids >= W:maxf() }, { "移出", "out", "i-r", not s } }
		if d.i == 1 then if X.count(W.hired) > 2 then table.insert(l, { "副官", "adm", "i-adm" }) end
		else
			if f.adm then table.insert(l, { "航線", "route0", "i-scale", #types == 0 }) end
			table.insert(l, { "提督", "adm", "i-adm" })
		end
		table.insert(l, { "關閉", "close", "i-l" })
		local ch = min(70, (h - 96) / 5)
		for i, q in l do
			local x, y = w - 86, if i == #l then h - ch - 2 else 90 + (i - 1) * ch
			p:box(x, y, 78, ch - 6, if q[4] then "off" else "alt", { act = q[2], d = { i = d.i, a = f.adm }, off = q[4] })
			p:pic(x + 28, y + 5, 22, 22, q[3], { c = if q[4] then C.dim else C.gold }); p:text(x, y + 28, 78, ch - 36, q[1], 14, { al = "c", c = if q[4] then C.dim else nil })
		end
	end
	-- 羅盤：箭頭是船頭方向，星星是做了記號的港口
	-- 船舵：按住往左右推就轉彎；外圈是羅盤和水糧（剩多少就亮多少）
	local turn = 0
	function H.wheelAt() return 66, View.h - 68, 58 end
	local function compass(p, dt)
		local W, f = G.W, G.W.fleets[1]
		local cx, cy, R = H.wheelAt()
		local on = f.st == "sea" or f.st == "sail" and W:able()
		p:box(cx - R, cy - R, R * 2, R * 2, "dim", { r = R, a = .3 })
		local left = W:left1() / W:range()
		local low = left < .3
		for i = 0, 23 do
			local a = i / 24 * math.pi * 2
			local lit = i / 24 < left
			p:box(cx + math.sin(a) * (R - 6) - 2.5, cy - math.cos(a) * (R - 6) - 2.5, 5, 5, "line", { r = 2.5, c1 = if not lit then C.black elseif low then Color3.fromHex("#ff9a3c") else Color3.fromHex("#7fdc96"), a = if lit then 0 else .55 })
		end
		turn += ((if f.st == "sea" then f.rud or 0 else 0) * 75 - turn) * min(1, dt * 9)
		p:pic(cx - 42, cy - 42, 84, 84, "i-wheel", { rot = turn, a = if on then 0 else .5 })
		if G.helm then p:pic(cx - 8, cy - 8, 16, 16, if (f.rud or 0) < 0 then "i-l" else "i-r", { c = C.brown, a = if (f.rud or 0) == 0 then 1 else 0 }) end
		if low then p:text(cx - 60, cy - R - 21, 120, 18, if left <= 0 then "水糧用完了" else "水糧快用完了", 12, { al = "c", c = Color3.fromHex("#ffb867"), out = Color3.fromRGB(10, 50, 66) }) end
		if W.mark then
			local b, n = W:bearing(W.mark), X.place(W.mark)
			local x = cx + R + 6
			p:box(x, cy + 14, 14 + max(Paint.width(n, 14), Paint.width(X.away(W.mark), 12)), 42, "dim", { r = 10, a = .45 })
			p:pic(cx + math.sin(b) * (R - 3) - 10, cy + math.cos(b) * (R - 3) - 10, 20, 20, "i-star", { c = Color3.fromHex("#ffe98a") })
			p:text(x + 6, cy + 17, 200, 20, n, 14, { c = C.gold, out = Color3.fromRGB(10, 50, 66) })
			p:text(x + 6, cy + 36, 200, 18, X.away(W.mark), 12, { out = Color3.fromRGB(10, 50, 66) })
		end
	end
	-- 船帆：全帆、半帆、收帆（停船）
	local function sails(p)
		local W, f, w = G.W, G.W.fleets[1], View.w
		if f.st ~= "sea" and not (f.st == "sail" and W:able()) then return end
		local v = f.sail or (if f.st == "sail" then 1 else 0)
		for i, q in { { "全帆", 1, "i-sail2" }, { "半帆", .5, "i-sail1" }, { "收帆", 0, "i-sail0" } } do
			local y, on = View.h - 222 + (i - 1) * 50, v == q[2]
			local call = G.tut < 8 and i == 1 and v == 0
			p:box(w - 74, y, 62, 46, if on or call then "gohot" else "wood", { act = "canvas", d = { v = q[2] }, r = 8 })
			p:pic(w - 57, y + 3, 29, 23, q[3], { a = if on or call then 0 else .15 })
			p:text(w - 74, y + 26, 62, 18, q[1], 13, { al = "c", c = if on or call then C.brown else C.gold })
		end
	end
	-- 發現港口：上方浮出來幾秒，不擋航行
	function H.found(p, k) H.new = { p = p, k = k, t = 6 } end
	local function banner(p, dt)
		local q = H.new
		if not q then return end
		q.t -= dt
		if q.t <= 0 then H.new = nil; return end
		local a, w = clamp(1 - q.t * 2, 0, 1), 330
		local x = View.w / 2 - w / 2
		p:box(x, 48, w, 74, "bub", { a = a })
		p:text(x, 53, w, 26, "發現" .. PORTS[q.p].name .. "！", 19, { al = "c", c = C.brown, a = a })
		local n = {}
		for i, g in PORTS[q.p].made do n[i] = D.GOODS[g].name end
		p:text(x, 79, w, 18, "特產 " .. table.concat(n, "、") .. "　免費拿到 10% 佔有率", 13, { al = "c", c = Color3.fromHex("#7a6240"), a = a })
		p:text(x, 97, w, 18, if q.k and not G.W.rich then ("找到一片藏寶圖（%d／%d）"):format(X.count(G.W.pieces), D.PIECES) else "開過去就能進港做生意", 13, { al = "c", c = Color3.fromHex("#8a4a14"), a = a })
	end
	function H.hud(p, dt)
		local W, w, h = G.W, View.w, View.h
		p:begin()
		local g, target = goal()
		hot = if G.sheet or G.watch or G.talk and G.talk.btn then nil else target
		aim(hot)
		if H.shown ~= W.gold then H.shown = if H.shown < 0 or math.abs(W.gold - H.shown) < 1 then W.gold else H.shown + (W.gold - H.shown) * (1 - math.exp(-dt * 7)) end
		H.bump = max(0, H.bump - dt)
		if G.watch then
			-- 觀戰
			local F, q = G.watch.F, G.watch.q
			local function hp(my) local a, b = 0, 0; for _, s in F.ships do if s.mine == my then a += s.hp; b += s.max end end; return a / max(1, b) end
			for _, s in F.ships do
				if s.dead > 0 or G.sheet then continue end
				local u = s.len * View.big(s, F) * .62 + 3
				local v = View.warToView(s.x - math.sin(View.yaw) * u, 3, s.z - math.cos(View.yaw) * u)
				if v.Z <= 0 then continue end
				local x, y = clamp((v.X - G.ox) / G.scale, 40, w - 40), clamp((v.Y - G.oy) / G.scale, 58, h - 40)
				p:box(x - 27, y, 54, 7, "pill", { r = 3, stroke = C.black, sw = 1 })
				p:box(x - 26, y + 1, max(2, 52 * s.hp / s.max), 5, "line", { c1 = if s.mine then C.up else Color3.fromHex("#ff6a4a"), r = 3 })
			end
			if not G.sheet then
				p:box(w / 2 - 194, 5, 388, 50, "wood")
				local team = FOES[q.foes[1]].team
				p:text(w / 2 - 180, 11, 150, 20, NAME[G.watch.f.i], 13); p:text(w / 2 + 30, 11, 150, 20, if G.watch.boss then D.BOSSES[G.watch.boss].name elseif team then RIVAL.name else "海盜", 13, { al = "r" })
				p:text(w / 2 - 20, 8, 40, 44, "VS", 17, { al = "c", c = C.gold })
				for i, my in { true, false } do
					local x = if i == 1 then w / 2 - 180 else w / 2 + 30
					local k = hp(my)
					p:box(x, 33, 150, 9, "pill", { r = 4 })
					p:box(if i == 1 then x else x + 150 * (1 - k), 33, max(2, 150 * k), 9, "line", { c1 = if my then C.up else Color3.fromHex("#ff6a4a"), r = 4 })
				end
				p:box(w - 232, h - 54, 108, 42, "alt", { act = "vfast" }); p:text(w - 232, h - 54, 108, 42, if G.watch.sp == 1 then "快轉 2×" else "正常速度", 15, { al = "c" })
				p:box(w - 116, h - 54, 104, 42, "go", { act = "vskip" }); p:text(w - 116, h - 54, 104, 42, "看結果", 16, { al = "c", c = C.brown })
			end
			flying(p, dt); p:commit()
			return
		end
		if G.mode == "map" then tags(p, dt) elseif G.mode == "town" then town(p) end
		if X.shop() then shopBar(p) elseif G.sheet == "team" and G.draft then team(p) end
		-- 左上角：金幣和日期；點一下叫出快轉、聲音、縮放
		local gt, per, m = money(H.shown), W:income(), floor(W.t / 60)
		local date = ("%d 年 %d 月"):format(1502 + m // 12, m % 12 + 1)
		local inc = if per ~= 0 and G.mode ~= "map" then sign(per) .. "/月" else ""
		if G.sheet ~= "team" then
			local a, b = Paint.width(gt, 15), if inc ~= "" then Paint.width(inc, 12) + 10 else 0
			p:box(G.gx, 8, a + b + 142, 30, "dim", { act = "tools", r = 15, a = if H.bump > 0 then .1 else .45 })
			p:pic(G.gx + 6, 12, 22, 22, "i-coin")
			p:text(G.gx + 33, 8, a + 6, 30, gt, 15, { c = C.gold })
			if b > 0 then p:text(G.gx + 39 + a, 8, b, 30, inc, 12, { c = cls(per) }) end
			p:text(G.gx + a + b + 32, 8, 98, 30, date, 12, { al = "r" })
			if G.tools and not G.sheet then
				for i, q in { { G.fast .. "×", "fast" }, { "", "mute" }, { "＋", "zin" }, { "－", "zout" } } do
					if i > 2 and G.mode ~= "map" then continue end
					local x = G.gx + (i - 1) * 48
					p:box(x, 44, 42, 42, "wood", { act = q[2], r = 21 }); p:text(x, 44, 42, 42, q[1], 16, { al = "c" })
					if i == 2 then p:pic(x + 11, 55, 20, 20, if G.mute then "i-mut" else "i-snd", { c = C.gold }) end
				end
			end
		end
		-- 目標：在港口一直看得到，出航後幾秒就收起來
		if not G.sheet and not (G.talk and G.talk.btn) and G.tut >= 8 and (G.mode == "town" or G.mode == "map" and View.T < (G.goalT or 0)) then
			local tw = Paint.width(g, 14) + 46
			local x = clamp(w / 2 - tw / 2, G.gx + 250, max(G.gx + 250, w - tw - 150))
			p:box(x - 8, 8, tw + 16, 32, "ribbon")
			p:pic(x + 10, 16, 16, 16, "i-star", { c = C.gold }); p:text(x + 32, 8, tw, 32, g, 14)
		end
		if not G.sheet and G.mode == "map" then
			local f = W.fleets[1]
			if not (G.talk and G.talk.btn) then
				if f.st ~= "idle" then compass(p, dt); if f.st ~= "fight" then sails(p) end end
				if not G.sheet then banner(p, dt) end
				local bad = #W:crew(1) == 0
				for n = 2, 3 do local q = W.fleets[n]; if q.stopped and q.st == "idle" and q.adm then bad = true end end
				if G.tut >= 8 then
					p:box(w - 62, h - 62, 50, 50, "wood", { act = "fleets", r = 21 }); p:pic(w - 49, h - 49, 24, 24, "i-team", { c = C.gold })
					if bad then p:box(w - 28, h - 70, 22, 22, "red", { r = 11 }); p:text(w - 28, h - 70, 22, 22, "!", 14, { al = "c" }) end
				end
				if G.tut >= 8 and f.st == "sail" and f.pts and W:able() then
					if G.back and View.T < G.back.t then
						p:box(w - 188, h - 58, 104, 42, "alt", { act = "goback" }); p:text(w - 188, h - 58, 104, 42, "回原航線", 14, { al = "c" })
					end
				end
				local k = W:here() or W:near()
				if k and f.st ~= "idle" and k == f.port and (f.gone or 99) < 30 then k = nil end -- 剛出航，不催人回港
				if k then
					local t = (if W:here() then "回到" else "進") .. PORTS[k].name .. "港"
					local bw = Paint.width(t, 19) + 52
					p:box(w / 2 - bw / 2, h - 60, bw, 48, "gohot", { act = if W:here() then "town" else "dock", d = { p = k } })
					p:text(w / 2 - bw / 2, h - 60, bw, 48, t, 19, { al = "c", c = C.brown })
				end
				if G.card then portCard(p) end
				if G.foe then foeCard(p) end
				if G.npc then npcCard(p) end
				if f.st == "fight" and f.fight then
					p:box(w / 2 - 150, h - 134, 300, 50, "wood", { stroke = C.dn, sw = 3 })
					for i, k in f.fight.foes do if i <= 3 then p:pic(w / 2 - 146 + (i - 1) * 26, h - 130, 44, 40, X.foePic(k)) end end
					p:text(w / 2 - 44, h - 134, 90, 50, "主力交戰中", 14)
					p:box(w / 2 + 58, h - 128, 84, 38, "gohot", { act = "watch" }); p:text(w / 2 + 58, h - 128, 84, 38, "觀戰", 16, { al = "c", c = C.brown })
				end
			end
		end
		if G.mode == "map" then
			for i = #H.news, 1, -1 do H.news[i].t -= dt; if H.news[i].t <= 0 then table.remove(H.news, i) end end
			for i, q in H.news do
				local nw = max(150, Paint.width(q.a2, 12) + 60)
				local y = 12 + i * 48
				p:box(10, y, nw, 42, "wood"); p:box(10, y + 5, 5, 32, "red", { c1 = FC[q.f], r = 2 })
				if q.a then p:pic(18, y + 2, 38, 38, "f-" .. q.a) end
				p:text(60, y + 3, nw, 19, q.a1, 14, { c = if q.won then C.up else C.dn }); p:text(60, y + 21, nw, 17, q.a2, 12)
			end
		end
		drawMilo(p)
		flying(p, dt)
		p:commit()
	end
	return H
end

end
CLIENT=function(script,require)

-- 主程式：載入、輸入、按鈕動作、事件、存檔。規則在 World，畫面在 View／Sheets／Hud。
local Players, RS, Run, UIS, Http, Gui = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("UserInputService"), game:GetService("HttpService"), game:GetService("GuiService")
local StarterGui, SoundService = game:GetService("StarterGui"), game:GetService("SoundService")
local M = RS:WaitForChild("Game")
local D, World, Fight = require(M:WaitForChild("Data")), require(M:WaitForChild("World")), require(M:WaitForChild("Fight"))
local Npc, Nav = require(M:WaitForChild("Npc")), require(M:WaitForChild("Nav"))
local Assets, Paint, View, Town = require(M:WaitForChild("Assets")), require(M:WaitForChild("Paint")), require(M:WaitForChild("View")), require(M:WaitForChild("Town"))
local SHIPS, FOES, GOODS, PORTS, FOGS, ADMS, RIVAL = D.SHIPS, D.FOES, D.GOODS, D.PORTS, D.FOGS, D.ADMS, D.RIVAL
local C, max, min, clamp, floor = Paint.C, math.max, math.min, math.clamp, math.floor
local remotes = RS:WaitForChild("Remotes")

pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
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
local safe = frame(ui, "Safe")
local root = frame(ui, "Root")
local scaler = Instance.new("UIScale")
scaler.Parent = root
local G = { W = World.new(), World = World, inTown = false, place = "street", card = nil, after = nil, sheet = nil, draft = nil, mode = "map", talk = nil, tut = 0, saw = {}, memo = {}, started = false, seenWar = false, fast = 1, mute = false, watch = nil, scale = 1, ox = 0, oy = 0, gx = 12, studio = Run:IsStudio() }
local function resize()
	local s = safe.AbsoluteSize
	if s.X < 10 then return end
	local k = clamp(min(s.X / 860, s.Y / 400), .5, 1.7)
	G.scale, scaler.Scale = k, k
	View.w, View.h = s.X / k, s.Y / k
	root.Size = UDim2.fromOffset(View.w, View.h)
	local d = safe.AbsolutePosition - full.AbsolutePosition
	G.ox, G.oy = d.X, d.Y
	local bar = Gui.TopbarInset
	G.gx = max(12, (bar.Min.X - safe.AbsolutePosition.X) / k + 6)
	if G.gx > View.w * .4 then G.gx = 64 end
end

-- 載入畫面
local cover = frame(screen("Cover", Enum.ScreenInsets.None, 9), "Cover")
cover.BackgroundTransparency, cover.BackgroundColor3 = 0, C.sea
local tip = Instance.new("TextLabel")
tip.BackgroundTransparency, tip.Font, tip.TextColor3, tip.TextSize, tip.Size, tip.Position = 1, Enum.Font.GothamBold, C.ink, 22, UDim2.new(1, 0, 0, 40), UDim2.new(0, 0, .5, -50)
tip.Text = "正在準備船和地圖"
tip.Parent = cover
local track = Instance.new("Frame")
track.Size, track.Position, track.BackgroundColor3, track.BorderSizePixel = UDim2.fromOffset(320, 12), UDim2.new(.5, -160, .5, 4), C.dark, 0
track.Parent = cover
local fill = Instance.new("Frame")
fill.BackgroundColor3, fill.BorderSizePixel = C.gold, 0
fill.Parent = track
local function progress(v) fill.Size = UDim2.fromScale(clamp(v, 0, 1), 1) end
progress(0)

-- ---------- 聲音（內建音效） ----------
local SND = { click = { "clickfast.wav", .35, 1 }, coin = { "electronicpingshort.wav", .35, 1.5 }, ding = { "electronicpingshort.wav", .4, 1 }, win = { "victory.wav", .5, 1 }, warn = { "bass.wav", .6, .8 }, sink = { "impact_water.mp3", .7, .6 }, horn = { "bass.wav", .5, .55 }, gun = { "collide.wav", .5, .55 }, hit = { "collide.wav", .4, .9 }, splash = { "impact_water.mp3", .25, 1.3 } }
local pool = {}
local function sfx(k, vol)
	if G.mute then return end
	local q = SND[k]
	local l = pool[k]
	if not l then l = { i = 0 }; pool[k] = l end
	l.i = l.i % 4 + 1
	local s = l[l.i]
	if not s then
		s = Instance.new("Sound")
		s.SoundId, s.Parent = "rbxasset://sounds/" .. q[1], SoundService
		l[l.i] = s
	end
	s.Volume, s.PlaybackSpeed = q[2] * (vol or 1), q[3] * (.95 + math.random() * .1)
	s:Play()
end
G.sfx = sfx

-- ---------- 面板 ----------
local X = require(M:WaitForChild("Sheets"))(G)
local H = require(M:WaitForChild("Hud"))(G, X)
local hudRoot = frame(root, "Hud")
local hud = Paint.new(hudRoot)
local panel = frame(root, "Panel")
panel.BackgroundTransparency, panel.BackgroundColor3, panel.Active, panel.Visible, panel.ZIndex = 0, C.sea, true, false, 5
local function image(name, z)
	local e = Instance.new("ImageLabel")
	e.Name, e.BackgroundTransparency, e.ZIndex, e.Size = name, 1, z, UDim2.fromScale(1, 1)
	e.Parent = panel
	return e
end
-- 底是海圖布，最上面蓋一圈黃銅框（不擋手指）
local cloth, brass = image("Cloth", 0), image("Brass", 20)
cloth.ScaleType, brass.ScaleType = Enum.ScaleType.Crop, Enum.ScaleType.Slice
brass.Position, brass.Size = UDim2.fromOffset(-5, -5), UDim2.new(1, 10, 1, 10)
for _, e in { panel, cloth } do local r = Instance.new("UICorner"); r.CornerRadius = UDim.new(0, 8); r.Parent = e end
local headF, footF = frame(panel, "Head"), frame(panel, "Foot")
local bodyF = Instance.new("ScrollingFrame")
bodyF.BackgroundTransparency, bodyF.BorderSizePixel, bodyF.ScrollBarThickness, bodyF.ScrollBarImageColor3, bodyF.ScrollingDirection = 1, 0, 5, C.brass, Enum.ScrollingDirection.Y
bodyF.Parent = panel
local pHead, pBody, pFoot = Paint.new(headF), Paint.new(bodyF), Paint.new(footF)
local function draw()
	if not G.sheet then return end
	panel.Visible = not X.bare()
	if not panel.Visible then return end
	local PW, h = X.PW, View.h - (if G.sheet == "team" then 96 else 16)
	panel.Position, panel.Size = UDim2.fromOffset(View.w - PW - 8 - X.gapR(), if G.sheet == "team" then 88 else 8), UDim2.fromOffset(PW, h)
	headF.Size = UDim2.fromOffset(PW, 45)
	bodyF.Position, bodyF.Size = UDim2.fromOffset(0, 45), UDim2.fromOffset(PW, h - 45 - 62)
	footF.Position, footF.Size = UDim2.fromOffset(0, h - 62), UDim2.fromOffset(PW, 62)
	local tall = X.draw(pHead, pBody, pFoot)
	if pFoot.n == 0 then bodyF.Size = UDim2.fromOffset(PW, h - 45 - 7) end -- 沒有底部按鈕的面板，內容放到底
	bodyF.CanvasSize = UDim2.fromOffset(0, tall)
end
local function save() if G.loaded then G.dirty = true end end
function G.setMode(m)
	if G.mode == m then if m == "muster" then View.resetMuster() end; return end
	View.clearUnits()
	View.resetMuster()
	G.mode = m
end
function G.open(name)
	if G.talk and G.talk.btn and G.tut >= 8 then G.talk = nil end
	if G.sheet ~= name then bodyF.CanvasPosition = Vector2.zero end
	G.sheet, G.card = name, nil
	draw()
end
local function close()
	G.sheet, G.draft = nil, nil
	panel.Visible = false
	if not G.W:here() then G.inTown = false end
	G.place = "street"
	G.setMode(if G.watch then "war" elseif G.inTown then "town" else "map")
end
local function openTown() G.inTown, G.card, G.foe, G.npc, G.after = true, nil, nil, nil, nil; close() end
function G.say(mood, text, btn, act) G.talk = { mood = mood, text = text, btn = btn, act = act } end
function G.flash(text) G.talk = { mood = "", text = text }; G.flashT = View.T + 3.2 end
local function em(s) return "<em>" .. s .. "</em>" end

-- ---------- 觀戰 ----------
local function startWatch(f)
	if not f.fight or G.watch then return end
	close()
	local q = f.fight
	local F = Fight.new(q.mine, q.foes, q.seed)
	G.watch = { f = f, F = F, q = q, boss = f.hunt, acc = 0, sp = 1, over = false, done = 0, pt = 0 }
	G.setMode("war")
	View.startWar(F)
end
local function report()
	local w = G.watch
	w.over = true
	local W = G.W
	W:settle(w.f)
	local keep = {}
	for _, e in W.events do if e.k == "boss" or e.k == "chest" or e.k == "own" or e.k == "duel" then table.insert(keep, e) end end
	W.events = keep
	save()
	sfx(if w.q.won then "win" else "sink")
	G.draft = { q = w.q }
	G.open("report")
end
local function fightTick(dt)
	local w = G.watch
	local F, S = w.F, 1 / 30
	if not w.over or F.state ~= "fight" then w.acc += dt * w.sp end
	local n = 0
	while w.acc >= S do
		n += 1
		if n > 8 then w.acc = 0; break end
		w.acc -= S
		for _, s in F.ships do s.px, s.pz, s.ph = s.x, s.z, s.h end
		F:step(S)
		for _, e in F.events do
			View.warEvent(e, #F.balls)
			if e.k == "shot" then if math.random() < 12 / max(12, #F.balls * 1.6) then sfx("gun", .8) end
			elseif e.k == "hit" then
				sfx("hit", .8); View.shake(.3)
				if e.rake and View.T - w.pt > 1.6 then w.pt = View.T; H.pop(e.x, e.y + 5, e.z, "貫穿船身，傷害加倍", if e.o.mine then "bad" else "big", true) end
			elseif e.k == "splash" then if math.random() < .4 then sfx("splash", .7) end
			elseif e.k == "sink" then sfx("sink"); View.shake(.8) end
		end
		table.clear(F.events)
	end
	View.war(F, dt * w.sp, w.acc / S, w.acc)
	if F.state ~= "fight" and not w.over then w.done += dt; if w.done > 2.2 then report() end end
end

-- ---------- 事件 ----------
local function ownScene(p, n)
	sfx("win"); close()
	G.draft = { own = p }
	G.open("own")
	local all = #D.PORT_ORDER
	G.talk = { mood = "joy", text = if n >= all then em("從里斯本到伊斯坦堡，海上全是我們的旗！") .. "當初那艘破漁船，你還記得嗎？" else em("整個" .. PORTS[p].name .. "都是我們的了！") .. ("還有 %d 座港口。綠鷹下次會帶更強的船來，我們也要換大船。"):format(all - n), btn = "收下港口", act = function() close() end }
end
local enter
local SAVE = { wreck = true, tow = true, claim = true, boss = true, sold = true, result = true, port = true, found = true, invest = true, chest = true, own = true, rival = true, rush = true }
local function events()
	local W = G.W
	local l = W.events
	W.events = {}
	for _, e in l do
		local onMap = G.mode == "map" and not G.watch
		if e.k == "sold" then
			local P = PORTS[e.p]
			if onMap then
				H.pop(P.sx, 14, P.sz, X.sign(e.inc), if e.inc < 0 then "bad" else nil)
				if e.inc > 0 then H.coins(P.sx, 10, P.sz, clamp(floor(e.inc / 90), 3, 9)) end
				if e.rush > 0 then H.pop(P.sx, 26, P.sz, "急單完成！", "big") end
				if e.inc > 0 then sfx("coin") end
			end
		elseif e.k == "rush" then
			if onMap then sfx("ding", .6) end
			if not G.saw.rush then
				G.saw.rush = true
				H.later(function() local q = W.rush; if q then G.say("joy", PORTS[q.p].name .. "急著要" .. em(GOODS[q.g].name) .. "！用主力船隊送過去，付" .. em("三倍價") .. "。時間到就沒了，不送也不會扣錢。", "交給我") end end)
			end
		elseif e.k == "rushEnd" then if e.ok then sfx("win") end
		elseif e.k == "rival" then H.later(function() G.say("", "綠帆的船？是" .. em(RIVAL.name) .. "，來搶港口了！招牌下的長條，" .. em("黃的是我們，綠的是他們") .. "。點港口就能反擊。", "看我的") end)
		elseif e.k == "raid" then
			if G.saw.raid and onMap then H.pop(PORTS[e.p].x, 16, PORTS[e.p].z, "綠鷹來搶港口了", "bad") end
			G.saw.raid = true
		elseif e.k == "duel" then
			H.later(function() if not W:canDuel(e.p) then return end; sfx("warn"); G.say("", ("綠鷹在%s撐不住了！"):format(PORTS[e.p].name) .. em("會長親自帶船來決戰") .. "。打贏，這座港口就是我們的。", "去看看", function() Paint.act("gov", { p = e.p }) end) end)
		elseif e.k == "boss" then H.later(function() sfx("win"); close(); G.draft = { boss = e.i, r = D.BOSSES[e.i].r }; G.open("plan") end)
		elseif e.k == "own" then H.later(function() ownScene(e.p, e.n) end)
		elseif e.k == "pirates" then if onMap then local a, b = W:pirateAt(e.r); if W:seen(a, b) then H.pop(a, 16, b, "海盜變多了", "bad") end end
		elseif e.k == "meet" then
			if e.f.i == 1 then
				sfx("warn")
				if not G.seenWar and not G.sheet and not (G.talk and G.talk.btn) then G.seenWar = true; startWatch(e.f) end
			end
		elseif e.k == "result" then
			if e.f.i > 1 then H.addNews(e.f, e.q); if not G.watch then sfx(if e.q.won then "ding" else "sink", .7) end
			elseif not G.watch then
				local c = View.meetAt(e.f)
				if onMap then H.pop(c.X, 18, c.Y, if e.q.won then "打贏了 ＋" .. X.money(e.q.loot) elseif e.q.duty or e.q.hunt then "打輸了" else "打輸了，貨被搶走", if e.q.won then "big" else "bad") end
				sfx(if e.q.won then "win" else "sink")
			end
		elseif e.k == "port" then
			if G.tut == 4 and W:here() == "O" then G.tut = 5 elseif G.tut == 7 and W:here() == "W" then G.tut = 8 end
			if onMap and not G.sheet and not (G.talk and G.talk.btn) then
				sfx("ding")
				local q = G.after
				openTown(); if q then if q.p == W:here() and W:at(q.k) then enter(q.k, q.t) else G.after = q end end
			end
		elseif e.k == "claim" then
			sfx("win"); H.bump = .3
			if e.up then local r = D.RANKS[W.rank]; G.say("joy", "國王封你為" .. em(r.name) .. "了！從現在起，每支船隊" .. em(("最多能帶 %d 艘船"):format(r.ships)) .. "。", "太好了") end
		elseif e.k == "found" then
			sfx("win"); H.found(e.p, e.area)
			if not W.mark and onMap then W.mark = e.p end
			if e.area and onMap and not (G.talk and G.talk.btn) then G.say("joy", X.FOUND[e.area]); G.flashT = View.T + 7 end
		elseif e.k == "chase" then
			if onMap then sfx("warn"); G.flash(em("海盜盯上我們的貨了！") .. "往港口開，或想辦法甩開他們。") end
		elseif e.k == "escape" then if onMap and G.talk and not G.talk.btn then G.flash("甩掉海盜了，好險！") end
		elseif e.k == "rob" then if onMap and W:seen(e.x, e.z) then H.pop(e.x, 14, e.z, e.s.name .. "被搶了！", "bad") end
		elseif e.k == "low" then
			sfx("warn"); G.flash(em("水糧快不夠了！") .. "再不回頭就到不了" .. em(PORTS[e.p].name) .. "，補給過再往前吧。")
		elseif e.k == "wreck" then
			sfx("sink"); G.helm, G.back, G.talk, View.follow = nil, nil, nil, true
			G.card, G.foe, G.npc = nil, nil, nil
		elseif e.k == "tow" then
			sfx("coin"); G.flash("得救了！我們回到" .. em(PORTS[e.p].name) .. "，船和貨都還在。換更大的船，就能開得更遠。"); G.flashT = View.T + 6
		elseif e.k == "aground" then
			if onMap then sfx("splash"); G.flash(if e.edge then "再過去就是海圖外面了，換個方向吧。" else "前面是岸，船停下來了。轉個方向再" .. em("張帆") .. "。") end
		elseif e.k == "invest" then H.pop(PORTS[e.p].x, 20, PORTS[e.p].z, if e.got == 25 then "港口變大了！" elseif e.got > 0 then "新獎勵！" else "佔有率上升", "big")
		elseif e.k == "dock" then
			if W.known[e.p] and not W:locked(e.t) and not H.bigger(e.t) then sfx("ding"); H.later(function() G.flash(em(PORTS[e.p].name) .. "發展起來了，造船廠現在能造" .. em(X.short(e.t)) .. "！") end) end
		elseif e.k == "chest" then G.say("joy", "藏寶圖拼起來了，埋的就在里斯本港底下！挖出 " .. em(X.money(D.TREASURE) .. " 金幣") .. "。這下能造更大的船了！", "太棒了") end
		if SAVE[e.k] then save() end
	end
end

-- ---------- 按鈕 ----------
local A = {}
local function intro()
	G.say("", "你來啦！我是管帳的" .. em("米洛") .. "。先說壞消息：我們只剩" .. em(("這艘破漁船和 %d 金幣"):format(G.W.gold)) .. "。好消息是，塞維亞正缺海鹽，載過去就能賺一倍！", "好，出發", function() G.tut = 1; openTown() end)
end
local function go(quiet) G.card, G.foe, G.npc = nil, nil, nil; View.follow = true; G.inTown = false; G.started = true; if not quiet then sfx("horn") end; save(); close() end
local function sell1(W) for _, s in W.ships do if W:canSell(s) then return s end end; return W.ships[1] end
A.close = function()
	if G.sheet == "report" then return A.back() end
	if G.sheet == "own" and G.talk and G.talk.act then return A.ok() end
	if G.sheet == "team" and G.draft.pick then G.draft.pick = false; return draw() end
	close()
end
A.ok = function() local t = G.talk; G.talk = nil; if t and t.act then t.act() end end
A.back = function() View.endWar(); G.watch = nil; close(); View.snap() end
A.main = function() if G.W:here() then openTown() end end -- 買賣一律進港後走進交易所
-- 進某棟房子（主力已經停在這裡）
function enter(k, t)
	local W = G.W
	if not W:at(k) then return end
	if G.sheet then close() end
	G.inTown = true
	if k == "mkt" then if #W:of(1) > 0 then X.openTrade() end; return end
	if k == "dock" then return A.yard({ t = t }) end
	G.setMode("town")
	if k == "gov" then G.draft = { port = W:here() }; G.open("invest"); return end
	G.place = if k == "inn" then "inn" else "pal"
	X.said = nil
	G.open(if k == "inn" then "inn" else "palace")
end
A.enter = function(d) enter(d.k, d.t) end
A.town = function() if not G.W:here() then return end; openTown() end
A.map = function() G.inTown = false; close(); View.follow = true end
-- 船帆：1 全帆、.5 半帆、0 收帆
A.canvas = function(d) if G.W:setSail(d.v) then G.back, View.follow = nil, true; sfx("splash", .6); save() end end
-- 點錯海面：回到改方向之前的航線
A.goback = function()
	local W, b = G.W, G.back
	G.back = nil
	if b and (if b.hunt then W:hunt(b.hunt) elseif b.prey then W:attack(b.prey) else W:sail(b.x, b.z)) then go(true) end
end
A.seahere = function() local q = G.npc; if q and q.x and G.W:able() and G.W:sail(q.x, q.z) then go(true); sfx("splash") end end
A.mkgood = function(d) G.draft.g = d.g; draw() end
A.uncard = function() G.card, G.foe, G.npc = nil, nil, nil end
A.tools = function() G.tools = not G.tools end
A.prey = function() local r = G.foe; G.foe = nil; if r and G.W:attack(r) then go() end end
A.fleets = function() if G.sheet then close() end; G.open("fleets") end
-- 出航：離開碼頭，之後點海面自己開
A.leave = function()
	local W = G.W
	if not W:leave() then return end
	if G.tut == 3 then G.tut = 4 end
	if G.tut == 4 then W.mark = "O" elseif G.tut == 7 then W.mark = "W" elseif not W.mark then W.mark = H.region() end
	View.p, G.goalT = (if G.tut < 8 then 3.6 else 4.6), View.T + 6
	go()
end
A.dock = function(d) if G.W:dock(d.p) then G.card, G.foe, G.npc = nil, nil, nil; events() end end
-- 開到某個港口外面，靠近了再按進港
local function toPort(p)
	local W, P = G.W, PORTS[p]
	if W:near() == p then return end
	if W:sail(P.sx, P.sz) then go(true); H.pop(P.sx, 4, P.sz, "開過去", "") else G.flash("現在開不過去。") end
end
A.toport = function(d) toPort(d.p) end
A.mark = function(d)
	local W = G.W
	W.mark = if W.mark == d.p and not d.on then nil else d.p
	sfx("ding"); save(); draw()
end
-- 去辦一件事：在當地就直接進去；不在就在羅盤標出來，自己開過去，進港後自動打開
A.visit = function(d)
	local W = G.W
	local p = d.p or W:nearest(function(q) return if d.k == "dock" and d.t then W:builds(q, d.t) else World.has(q, d.k) end)
	if not p then return end
	if W:here() == p then return enter(d.k, d.t) end
	if #W:of(1) == 0 then X.openTeam(1); return G.flash("主力還沒有船，先編一艘進來。") end
	if G.sheet then close() end
	if W:here() then openTown() end
	W.mark = p
	G.after = { k = d.k, p = p, t = d.t }
	save()
	G.flash("羅盤的星星指著" .. em(PORTS[p].name) .. "。" .. (if W:here() then "按" .. em("出航") .. "開過去吧！" else "開過去吧！"))
end
A.gossip = function() X.gossip(); draw() end
A.tip = function() if G.W:tip() then sfx("coin"); local q = G.W.rush; X.said = ("%s急著要%s，付三倍價！快用主力送過去。"):format(PORTS[q.p].name, GOODS[q.g].name); G.saw.rush = true; save(); draw() end end
A.accept = function(d) if G.W:accept(d.i) then sfx("ding"); save(); draw() end end
A.claim = function(d) if G.W:claim(d.i) then draw() end end
-- 交易所裡的指令：買貨、賣貨、急單、行情
A.deal = function(d) if G.W:at("mkt") then X.openTrade(d.k) end end
A.team = function(d) if G.sheet then close() end; X.openTeam(d.i or 1) end
A.route0 = function(d) if G.sheet then close() end; X.openRoute(d.i) end
A.adm = function(d) if G.sheet then close() end; X.openAdm(d.a) end
A.who = function(d) G.draft.a = d.a; draw() end
A.lead = function(d)
	local W = G.W
	W:lead(G.draft.a, d.i)
	if d.i > 1 then
		if #W:crew(d.i) == 0 and #W:spare() > 0 then W:setShips(d.i, { W:spare()[1].id }) end
		if not W:plan(d.i) then W:auto(d.i) end
	end
	save(); draw()
end
A.hire = function(d)
	local W, a = G.W, d.a
	if not W:hire(a) then return end
	local f, n = nil, ADMS[a].name
	for _, q in W.fleets do if q.adm == a then f = q end end
	sfx("win"); G.started = true; close()
	if not f then save(); X.openAdm(a); return end
	if f.i == 1 then save(); return G.say("joy", n .. "來當你的" .. em("副官") .. "！主力還是你親自帶，不過現在" .. em(ADMS[a].perk) .. "。想換人就到「船隊」裡換。", "太好了") end
	if #W:crew(f.i) == 0 and #W:spare() > 0 then W:setShips(f.i, { W:spare()[1].id }) end
	local on = #W:crew(f.i) > 0 and W:auto(f.i)
	save()
	G.say("joy", if on then n .. "上船了！從現在起，" .. em(X.NAME[f.i] .. "會自己賺錢") .. "，看左上角的數字就知道。你就帶主力往前闖吧！" else "歡迎" .. n .. "！不過" .. em("現在沒有空船") .. "，去造船廠造一艘，再編進" .. X.NAME[f.i] .. "。", "太好了")
end
A.port = function(d)
	local W = G.W
	if G.tut < 8 then if W:able() and not W:here() then toPort(d.p) end; return end
	if G.sheet then return end
	G.card = if G.card == d.p then nil else d.p
end
A.gov = function(d) if G.sheet then close() end; G.inTown = false; G.setMode("map"); G.draft = { port = d.p }; G.open("invest") end
A.invest = function() if G.W:invest(G.draft.port) then sfx("coin"); sfx("ding"); save(); draw() end end
A.strike = function() if G.W:strike(G.draft.port) then go() end end
A.boss = function(d) if G.sheet then close() end; G.inTown = false; G.setMode("map"); X.openBoss(d.i) end
A.hunt = function() if G.W:hunt(G.draft.boss) then go() end end
local function lotMax(g) if G.sheet == "sell" then return G.W:held(g) end; return G.W:room(G.draft.lot, g) end
local function picked() if G.tut == 1 then G.tut = 2 end; draw() end
A.fill = function(d) local l, m = G.draft.lot, lotMax(d.g); l[d.g] = if (l[d.g] or 0) >= m then 0 else m; picked() end
A.lot = function(d) -- 船愈大，一次加減愈多
	local l, W = G.draft.lot, G.W
	local cap = W:cap(W:types(W.fleets[1]))
	l[d.g] = clamp((l[d.g] or 0) + d.v * max(1, floor(cap / 100 + .5) * 5), 0, lotMax(d.g))
	picked()
end
A.load = function()
	if G.W:buyLot(G.draft.lot) == 0 then return end
	if G.tut == 2 or G.tut == 1 then G.tut = 3 elseif G.tut == 6 then G.tut = 7 end
	G.draft.lot = {}
	sfx("coin"); save(); draw()
end
A.unload = function()
	local g0 = G.W.gold
	if G.W:sellLot(G.draft.lot) == 0 then return end
	if G.tut == 5 then G.tut = 6 end
	if G.W.gold > g0 then H.bump = .3 end
	sfx("coin"); events(); save()
	if G.W:held() == 0 then X.openTrade("buy") else draw() end
end
A.yard = function(d)
	if not G.W:at("dock") then return A.visit({ k = "dock", t = d and d.t }) end
	if G.sheet then close() end
	G.inTown = true
	local sel = "liner"
	if H.own("caravel") == 0 then sel = "caravel"
	elseif H.own("boat") == 0 and not H.bigger("sloop") then sel = "boat"
	else for _, t in D.ORDER do if t ~= "boat" and not H.bigger(t) then sel = t; break end end end
	if d and d.t then sel = d.t end
	X.yardSel, X.wipe, X.sure, X.yardTab = sel, false, false, "build"
	G.setMode("yard"); View.yardShow(sel); G.open("yard")
end
A.see = function(d) if X.yardSel ~= d.t then X.yardSel = d.t; View.yardShow(d.t) end; draw() end
A.mine = function(d) X.mine, X.sure, X.yardSel = d.id, false, G.W:ship(d.id).type; View.yardShow(X.yardSel); draw() end
A.tab = function(d)
	X.yardTab, X.sure = d.t, false
	bodyF.CanvasPosition = Vector2.zero
	if d.t == "own" then A.mine({ id = sell1(G.W).id }) else draw() end
end
A.ask = function() X.sure = true; draw() end
A.nosell = function() X.sure = false; draw() end
A.sell = function()
	X.sure = false
	if G.W:sell(X.mine) > 0 then sfx("coin"); H.bump = .3; save(); A.mine({ id = sell1(G.W).id }) end
	draw()
end
A.cheat = function() if G.studio then G.W.gold += 50000; sfx("coin"); draw() end end
A.reset = function()
	if not X.wipe then X.wipe = true; draw(); return end
	G.W = World.new()
	G.seenWar, G.started, G.tut, G.saw, G.memo, G.talk = false, false, 0, {}, {}, nil
	table.clear(H.queue); table.clear(H.news)
	View.setWorld(G.W); View.follow = true; View.p = 4
	G.inTown, G.after = false, nil
	save(); close(); intro()
end
A.buy = function()
	local W, t = G.W, X.yardSel
	if not W:buy(t) then return end
	sfx("win"); sfx("coin")
	View.yardShow(t, true)
	local swap, f = true, nil
	for _, id in W:crew(1) do if not W:ship(id).old then swap = false end end
	for i = 2, 3 do if W.fleets[i].adm and (not f or #W:crew(i) < #W:crew(f)) then f = i end end
	save()
	G.draft = { type = t, swap = swap, f = f }
	G.open("launch")
end
A.assign = function(d)
	local W, i = G.W, d.i
	local s, keep, out = W.ships[#W.ships], {}, nil
	for _, id in W:crew(i) do if i > 1 or not W:ship(id).old then table.insert(keep, id) end end
	if #keep >= W:maxf() then
		for _, id in keep do local q = W:ship(id); if not out or SHIPS[q.type].price < SHIPS[out.type].price then out = q end end
		table.remove(keep, table.find(keep, out.id))
	end
	close()
	table.insert(keep, s.id)
	W:setShips(i, keep)
	if i > 1 and not W:plan(i) then W:auto(i) end
	X.openTeam(i)
	if out then G.flash(("船隊滿 %d 艘了，我把"):format(W:maxf()) .. em(X.nm(out)) .. "換下來停在港口，不要的話可以賣掉。") end
	save()
end
-- 編隊：點海上的船選起來，再換船或移出
A.sel = function(d) local q = G.draft; q.sel = if q.sel == d.id then nil else d.id end
A.muster = function() close(); X.openTeam(1); G.flash("按" .. em("編入") .. "，選剛造好的船。要給別支船隊，先點右上角換隊。") end
A.pickship = function() G.draft.pick = true; G.open("team") end
A.out = function()
	local q = G.draft
	local i = table.find(q.ids, q.sel)
	if not i then return end
	table.remove(q.ids, i); q.sel = nil
	G.W:setShips(q.i, table.clone(q.ids))
	save()
end
A.ship = function(d)
	local q = G.draft
	local l, i = q.ids, if q.sel then table.find(q.ids, q.sel) else nil
	if i then l[i] = d.id elseif #l < G.W:maxf() then table.insert(l, d.id) else return G.flash(em(D.RANKS[G.W.rank].name) .. "的船隊最多 " .. em(G.W:maxf() .. " 艘") .. "。先移一艘出去，或到王宮升爵位。") end
	q.sel, q.pick = if i then d.id else nil, false
	G.W:setShips(q.i, table.clone(l))
	save(); draw()
end
A.more = function() G.draft.more = not G.draft.more; draw() end
A.route = function(d) local q = G.draft; q.r, q.out, q.back = d.r, "auto", "auto"; draw() end
A.pick = function(d) G.draft.pick = d.k; draw() end
A.unpick = function() G.draft.pick = nil; draw() end
A.good = function(d) local q = G.draft; q[q.pick] = d.g; q.pick = nil; draw() end
A.sail = function()
	local q = G.draft
	G.W.fleets[q.i].stopped = false
	G.W:setOrder(q.i, { r = q.r, out = q.out, back = q.back })
	G.started = true; sfx("horn"); save(); close()
end
A.stop = function() G.W:recall(G.draft.i); save(); close() end
A.watch = function() if G.sheet then close() end; startWatch(G.W.fleets[1]) end
A.vfast = function() local w = G.watch; if w then w.sp = if w.sp == 1 then 2 else 1 end end
A.vskip = function() local w = G.watch; if w and not w.over then report() end end
A.fast = function() G.fast = if G.fast == 1 then 2 elseif G.fast == 2 then 5 else 1 end
A.mute = function() G.mute = not G.mute end
A.zin = function() View.zoom(1.6, X.free()) end
A.zout = function() View.zoom(1 / 1.6, X.free()) end
A.zfollow = function() if G.sheet then G.inTown = false; close() end; View.follow = true; View.p = max(View.p, 3.6) end
Paint.act = function(name, d) sfx("click"); A[name](d) end
WEB = { G = G, X = X, Paint = Paint, View = View, save = function() if G.loaded and G.started then sendSaveNow() end end }

-- ---------- 手指和滑鼠 ----------
local touch, fingers = {}, 0
local function begin(io, busy)
	if busy then return end
	local t = io.UserInputType
	if t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1 then
		touch[if t == Enum.UserInputType.Touch then io else "mouse"] = io.Position
		fingers = X.count(touch)
	end
end
local function gap() local l = {}; for _, p in touch do table.insert(l, p) end; return (l[1] - l[2]).Magnitude end
-- 點一下海圖：港口、海盜、頭目跳小卡，霧就去探索，海面就開過去
local tapAt, tapT, moved = nil, 0, 0
local function tapMap(px, py)
	local W = G.W
	if G.watch or G.sheet or G.mode ~= "map" or G.tut < 8 and G.tut ~= 4 and G.tut ~= 7 or G.talk and G.talk.btn then return end
	local inset = game:GetService("GuiService"):GetGuiInset()
	local x, z = View.toMap(px + inset.X, py + inset.Y)
	if not x then return end
	-- 其他船隊：看手指離船多遠（螢幕上的距離），附近就選最近的那隊，不改航向
	local function ship()
		local hit, near = nil, 1
		for _, q in View.npcs or {} do
			local v = View.toView(q.x, 2, q.z)
			local r = math.sqrt((v.X - px - inset.X) ^ 2 + (v.Y - py - inset.Y) ^ 2) / ((if q.kind == "fish" then 34 else 46) * G.scale)
			if v.Z > 0 and r < near then hit, near = q, r end
		end
		if hit then sfx("ding", .7); G.npc = { id = hit.id, tip = Npc.tip(W, hit), t = View.T + 7, x = x, z = z, go = W:able() and Nav.free(x, z) } end
		return hit
	end
	if G.card or G.foe or G.npc then
		local again = G.npc
		G.card, G.foe, G.npc = nil, nil, nil
		if again then ship() end
		return
	end
	local MS = View.MS
	local function by(a, b, d) return (a - x) ^ 2 + (b - z) ^ 2 < (d * MS) ^ 2 end
	for _, q in View.bosses() do if X.free() and by(q.at.X, q.at.Y, 20) then return A.boss({ i = q.i }) end end
	for _, q in View.raiders() do if by(q.at.X, q.at.Y, 17) then return A.gov({ p = q.p }) end end
	for r, q in W.pack do if W:seen(q.x, q.z) then if by(q.x, q.z, 15) then G.foe = r; sfx("click"); return end end end
	for _, k in D.PORT_ORDER do local q = PORTS[k]; if W.known[k] and (by(q.x, q.z, 9) or by(q.sx, q.sz, 9)) then sfx("click"); if W:able() and W:here() ~= k then return toPort(k) end; return A.port({ p = k }) end end
	if ship() then return end
	if not W:able() then return G.flash(if #W:of(1) == 0 then "主力還沒有船，先編一艘進來。" elseif W.fleets[1].st == "fight" then "正在交戰，打完再走！" else "這趟要先走完，才能改去別的地方。") end
	local f = W.fleets[1]
	local bx, bz = W:ends()
	local b = if f.st == "sail" and bx then { x = bx, z = bz, hunt = f.hunt, prey = f.prey, t = View.T + 6 } else nil
	if W:sail(x, z) then go(true); G.back = b; sfx("splash"); if not W:lasts(f.pts) then G.flash("那裡很遠，" .. em("水糧不夠") .. "一次開到。先靠近去過的港口補給比較穩。") end else G.flash("那裡是陸地，船開不過去。") end
end
-- 船舵：手指按在舵上往左右推；電腦可以用 A、D 或左右鍵轉舵，W、S 或上下鍵升降帆
local keys = {}
local function sailable() return G.mode == "map" and not G.sheet and not G.watch and G.W and not (G.talk and G.talk.btn) and (G.tut >= 8 or G.tut == 4 or G.tut == 7) end
local function steer(v) if v ~= 0 then G.back, View.follow = nil, true end; G.W:steer(v) end
local function push(io) -- 手指離舵心多遠，舵就轉多少
	local cx = H.wheelAt()
	local d = ((io.Position.X - G.ox) / G.scale - cx) / 34
	steer(if math.abs(d) < .2 then 0 else clamp(d, -1, 1))
end
local function grab(io)
	if G.helm or not sailable() or G.W.fleets[1].st == "idle" or G.W.fleets[1].st == "fight" then return false end
	local cx, cy, R = H.wheelAt()
	if ((io.Position.X - G.ox) / G.scale - cx) ^ 2 + ((io.Position.Y - G.oy) / G.scale - cy) ^ 2 > (R + 6) ^ 2 then return false end
	G.helm = if io.UserInputType == Enum.UserInputType.Touch then io else "mouse"
	G.card, G.foe, G.npc = nil, nil, nil
	push(io)
	return true
end
local function letgo() G.helm = nil; if G.W then G.W:steer(0) end end
local LEFT, RIGHT = { [Enum.KeyCode.A] = true, [Enum.KeyCode.Left] = true }, { [Enum.KeyCode.D] = true, [Enum.KeyCode.Right] = true }
local UP, DOWN = { [Enum.KeyCode.W] = true, [Enum.KeyCode.Up] = true }, { [Enum.KeyCode.S] = true, [Enum.KeyCode.Down] = true }
local function keyed(k, on)
	if on and (UP[k] or DOWN[k]) and sailable() then
		local v = G.W.fleets[1].sail or 0
		A.canvas({ v = clamp(v + (if UP[k] then .5 else -.5), 0, 1) })
	elseif LEFT[k] or RIGHT[k] then
		keys[if LEFT[k] then 1 else 2] = on or nil
		if sailable() or not on then steer((if keys[2] then 1 else 0) - (if keys[1] then 1 else 0)) end
	end
end
UIS.InputBegan:Connect(function(io, busy)
	if io.UserInputType == Enum.UserInputType.Keyboard then if not busy then keyed(io.KeyCode, true) end; return end
	if not busy and (io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1) and grab(io) then return end
	begin(io, busy)
	if busy then return end
	if fingers == 1 then tapAt, tapT, moved = io.Position, View.T, 0 else tapAt = nil end
end)
UIS.InputEnded:Connect(function(io)
	local t = io.UserInputType
	if t == Enum.UserInputType.Keyboard then return keyed(io.KeyCode, false) end
	if G.helm and (io == G.helm or G.helm == "mouse" and t == Enum.UserInputType.MouseButton1) then return letgo() end
	if tapAt and fingers == 1 and (t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1) then
		if moved < 12 and View.T - tapT < .5 then tapMap(tapAt.X, tapAt.Y) end
		tapAt = nil
	end
	if io.UserInputType == Enum.UserInputType.MouseButton1 then touch.mouse = nil else touch[io] = nil end
	fingers = X.count(touch)
end)
UIS.InputChanged:Connect(function(io, busy)
	local t = io.UserInputType
	if t == Enum.UserInputType.MouseWheel then if not busy and G.mode == "map" and not G.sheet then View.zoom(math.exp(io.Position.Z * .18), X.free()) end; return end
	if G.helm and (io == G.helm or G.helm == "mouse" and t == Enum.UserInputType.MouseMovement) then return push(io) end
	local k = if t == Enum.UserInputType.MouseMovement then "mouse" elseif t == Enum.UserInputType.Touch then io else nil
	local old = k and touch[k]
	if not old then return end
	local d, g0 = (io.Position - old) / G.scale, if fingers == 2 then gap() else 0
	touch[k] = io.Position
	moved += math.abs(d.X) + math.abs(d.Y)
	if G.watch then if not G.sheet then View.spin((io.Position.X - G.ox) / G.scale, io.Position.Y / G.scale, d.X, d.Y) end
	elseif G.mode == "map" and not G.sheet then
		if g0 > 20 then View.zoom(gap() / g0, X.free()) end
		G.dragT = View.T
		if fingers == 1 then View.drag(d.X, d.Y, X.free()) elseif fingers == 2 then local f = View.follow; View.drag(d.X / 2, d.Y / 2, X.free()); View.follow = f end
	end
end)

-- ---------- 存檔 ----------
local function pack()
	local W = G.W
	local o = W:save()
	local fl = {}
	for i, f in W.fleets do
		local q = table.clone(f)
		if q.st == "fight" then if q.was == "sea" then q.st = "sea" elseif q.pts then q.st, q.met = "sail", false else q.st, q.met, q.p = "sail", false, .49 end; q.fight = nil end
		q.fight = nil
		fl[i] = q
	end
	o.fleets = fl
	return Http:JSONEncode({ v = 1, o = o, seenWar = G.seenWar, started = G.started, tut = G.tut, saw = G.saw, memo = G.memo })
end
local sendSave
sendSaveNow = function() sendSave() end
function sendSave()
	G.dirty = false
	local ok, s = pcall(pack)
	if ok then remotes.Save:FireServer(s) else warn("存檔失敗", s) end
end

-- ---------- 鏡頭要框進哪些港口 ----------
local function focus()
	local s, d = G.sheet, G.draft
	if not s then return nil end
	local l = {}
	local function add(q) table.insert(l, Vector2.new(q.x, q.z)) end
	local function lane(r) local R = D.ROUTES[r]; for i = 0, 6 do table.insert(l, View.curves[r](i / 6)) end; if PORTS[R.a] then add(PORTS[R.a]) end; if PORTS[R.b] then add(PORTS[R.b]) end end
	if s == "route" and d.r then lane(d.r)
	elseif s == "boss" or s == "plan" then lane(d.r)
	elseif s == "invest" then add(PORTS[d.port]); table.insert(l, Vector2.new(PORTS[d.port].sx, PORTS[d.port].sz))
	elseif s == "own" then add(PORTS[d.own])
	end
	return l
end

-- ---------- 開始 ----------
resize()
safe:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
local okUI, err = pcall(Assets.loadUI)
if okUI then
	local s = Assets.skin
	cloth.ImageContent, brass.ImageContent, brass.SliceCenter, brass.SliceScale = s.sea.img, s.frame.img, s.frame.rect, 1 / s.frame.px
	task.spawn(Paint.loadFont)
end
if okUI then okUI, err = pcall(Assets.load, function(v) progress(v * .55) end) end
if not okUI then
	tip.Text = "圖和船模載入失敗：請在體驗設定打開「允許 Mesh / Image API」"
	warn("素材載入失敗", err)
	return
end
View.build(function(v) progress(.55 + v * .45) end)
local raw = nil
for _ = 1, 3 do
	local ok, a, b = pcall(function() return remotes.Load:InvokeServer() end)
	if ok and a then raw = b; G.loaded = true; break end
	task.wait(1)
end
if raw then
	local ok, e = pcall(function()
		local q = Http:JSONDecode(raw)
		G.W = World.load(q.o)
		G.seenWar, G.started, G.tut, G.saw, G.memo = q.seenWar, q.started, q.tut, q.saw or {}, q.memo or {}
	end)
	if not ok then warn("存檔讀不回來，這次不覆蓋舊存檔", e); G.loaded = false; G.W = World.new() end
end
if not G.loaded then G.flash("這次讀不到存檔，現在的進度不會保存。") end
View.setWorld(G.W)
resize()
Town.build(full)
task.spawn(function() local ok, e = pcall(Town.load); if not ok then warn("港口圖載入失敗", e) end end)
-- 教學做到一半離開的，回來接著教
if G.tut == 0 then intro() elseif G.tut < 8 then
	local W = G.W
	local f, goods = W.fleets[1], W:held() > 0
	local second = goods and f.hold.l[1].g == "oil" or not goods and W.earned > 0
	if W:here() then G.tut = if W:here() == "W" then (if second then 8 elseif goods then 3 else 1) elseif goods then (if second then 7 else 5) else 6 else G.tut = if second then 7 else 4 end
	W.mark = if second then "W" else "O"
end
if G.tut > 0 and G.W:ready() then openTown() end
cover:Destroy()

local acc, redraw, wait = 0, 0, 0
Run.RenderStepped:Connect(function(dt)
	dt = min(dt, .1)
	View.T += dt
	local W = G.W
	if G.started and not G.watch then
		acc += dt * G.fast
		while acc > .05 do acc -= .05; W:step(.05) end
	end
	events()
	-- 拖開看別處，放手幾秒後鏡頭回到船上
	if not View.follow and G.mode == "map" and not G.sheet and fingers == 0 and (W.fleets[1].st == "sail" or W.fleets[1].st == "sea" and (W.fleets[1].sail or 0) > 0) and View.T - (G.dragT or 0) > 4 then View.follow = true end
	-- 船沉了：先讓人看到船在海上沉下去，米洛才開口求救
	local wreck = W.fleets[1]
	if wreck.st == "wreck" and wreck.t > 2.5 and G.mode == "map" and not G.sheet and not G.watch and not (G.talk and G.talk.btn) then
		local fee = W:towFee()
		G.say("", "水糧用完，大家沒力氣顧船……" .. em("船進水，快沉了！") .. "附近有船經過，請他們拖我們回" .. em(PORTS[(W:haven())].name) .. "吧" .. (if fee > 0 then ("，謝禮 %s 金幣。"):format(X.money(fee)) else "。"), "請附近的船救助", function() if W:rescue() then sfx("horn"); View.snap(); events() end end)
	end
	H.think()
	if G.watch then fightTick(dt)
	elseif G.mode == "muster" then View.muster(dt, if G.draft and G.draft.ids then G.draft.ids else {})
	elseif G.mode == "yard" then View.yard(dt)
	else View.mapShips(dt * (if G.started then G.fast else 1), if (G.sheet == "route" or G.sheet == "boss" or G.sheet == "plan") and G.draft then G.draft.r else nil); View.reveal(dt) end
	if G.mode == "town" and not G.watch then
		local s = full.AbsoluteSize
		Town.show(G.place, W:here() or W.fleets[1].port, s.X, s.Y, G.ox + (if X.shop() then View.w + 200 else View.w - X.PW - 6) * G.scale)
	else Town.hide() end
	View.camera(dt, if G.watch then "war" elseif G.mode == "town" then "map" else G.mode, { F = G.watch and G.watch.F, panel = if X.bare() then 86 elseif G.sheet and G.mode ~= "town" then X.PW + 8 + X.gapR() else 0, focus = focus(), free = X.free(), touch = fingers > 0 })
	H.hud(hud, dt)
	redraw += dt
	if redraw > .3 then redraw = 0; draw() end
	wait += dt
	if G.dirty and wait > 8 or wait > 45 and G.loaded and G.started then wait = 0; sendSave() end
end)

end
return function(w,h,sx,sy,sw,sh,save)
SAVE0=save
local function size(w,h,sx,sy,sw,sh) VW,VH=w,h FULL,SAFE,SAFEP=V3(w,h),V3(sw,sh),V3(sx,sy) if RESIZE then RESIZE() end end
size(w,h,sx,sy,sw,sh)
local rs=game:GetService("ReplicatedStorage") local g=Instance.new("Folder") g.Name="Game" g.Parent=rs
local rem=Instance.new("Folder") rem.Name="Remotes" rem.Parent=rs
local L=Instance.new("RemoteFunction") L.Name="Load" L.Parent=rem rawset(L,"InvokeServer",function() return true,if SAVE0~="" then SAVE0 else nil end)
local S=Instance.new("RemoteEvent") S.Name="Save" S.Parent=rem rawset(S,"FireServer",function(_,t) OUT("V",t) end)
MODS.Assets=true local loaded={} for n in MODS do local m=Instance.new("ModuleScript") m.Name=n m.Parent=g end
function REQ(m) local n=m.Name if not loaded[n] then loaded[n]={MODS[n]({Parent=g},REQ)} end return loaded[n][1] end
local Index=REQ(g.AssetIndex)
Rect={new=function(...) return {...} end} Font={new=function(i) return {i} end,fromEnum=function(i) return {i} end}
local SK={} for n,q in Index.skin do SK[n]={img={},px=q[4],t=q[5],r=q[6],b=q[7],l=q[8],rect={}} end
local A={skin=SK,rect=Index.rect,image={{},{}},tex={},mesh={}} loaded.Assets={A}
function A.loadUI() end function A.load(p) p(1) end A.fine=setmetatable({},{__index=function() return true end}) A.center=setmetatable({},{__index=function() return V3() end}) A.mesh=setmetatable({},{__index=function() local p=Instance.new('MeshPart') p.Size=V3(1,1,1) return p end}) A.sea={} function A.loadFine() end function A.film(c) local d=Instance.new(c) d.OffsetStudsU=0 d.OffsetStudsV=0 return d end function A.sheet() local p=Instance.new("MeshPart") p.Size=V3(1,1,1) return p end
function A.blob() local m=REQ(g.MapData) local b=buffer.create(m.W*m.H*2) for i=0,40 do buffer.writeu8(b,40*m.W+40+i,100) buffer.writeu8(b,m.W*m.H+40*m.W+40+i,2) end return b end
function A.ship(t,team,fine) assert(({boat=1,caravel=1,sloop=1,brig=1,galleon=1,frigate=1,heavy=1,liner=1})[t]) return {team=team,parts={Instance.new("MeshPart")},off={V3()},size={V3(1,1,1)},base=1,hull=1} end

local D=REQ(g.Data) local Map=REQ(g.MapData)
for k,q in D.PORTS do OUT("P",k,q.x,q.z) end
for r,c in Map.curves do OUT("U",r,table.concat(c,",",2)) end
task.spawn(function() CLIENT({Parent=g},REQ) end)
local fg={}
local function flush() local s=table.concat(BUF,"\2") BUF={} return s end
local ev=function(k,io) for _,f in HANDLERS[k] or {} do f(io,false) end end
return function(cmd,a,b,c,d,e,f)
	if cmd=="step" then
		PUMP()
		local G=WEB and WEB.G
		if HANDLERS.RenderStepped then for _,f in HANDLERS.RenderStepped do f(a) end end
		if G then
			local W=G.W local kn={} for k,v in W.known do if v then table.insert(kn,k) end end table.sort(kn)
			local q=nil if FOGW~=W or FOGN~=W.fogN then FOGW,FOGN=W,W.fogN OUT("H",REQ(g.Nav).packFog(W.fog)) end
			OUT("G",G.sheet or "",G.mode,G.scale,G.ox,G.oy,WEB.View.w,WEB.View.h,WEB.X.PW,if WEB.Paint.all[4] and WEB.Paint.all[4].n>0 then 1 else 0,table.concat(kn,","),if q then q.X else "",if q then q.Y else "",W.t,if G.watch then 1 else 0,WEB.X.gapR(),if WEB.X.bare() then 1 else 0,if G.sheet=="team" then 88 else 8,if G.tools then 1 else 0)
		end
	elseif cmd=="size" then size(a,b,c,d,e,f)
	elseif cmd=="act" then local p=WEB.Paint.all[a] local q=p and p.cmds[b] if q and q.act then WEB.Paint.act(q.act,q.d or {}) end
	elseif cmd=="down" then fg[a]={UserInputType="UserInputType.Touch",Position=V3(b,c)} ev("InputBegan",fg[a])
	elseif cmd=="move" then if fg[a] then fg[a].Position=V3(b,c) ev("InputChanged",fg[a]) end
	elseif cmd=="up" then if fg[a] then ev("InputEnded",fg[a]) fg[a]=nil end
	elseif cmd=="wheel" then ev("InputChanged",{UserInputType="UserInputType.MouseWheel",Position=V3(0,0,a)})
	elseif cmd=="key" then ev(if b then "InputBegan" else "InputEnded",{UserInputType="UserInputType.Keyboard",KeyCode="KeyCode."..a})
	elseif cmd=="save" then if WEB then WEB.save() end
	elseif cmd=="eval" then return tostring(loadstring and "" or "") end
	return flush()
end
end
