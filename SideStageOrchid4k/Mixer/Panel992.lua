local labels={sniperelite4_dx11='Sniper Elite 4',sniperelite4_dx12='Sniper Elite 4',sniperelite4='Sniper Elite 4',master='Master',spotify='Spotify',discord='Discord',firefox='Firefox',game='Game',javaw='Java',falloutnv='New Vegas', ['minecraft.windows']='Minecraft'}
local function palette() return {SKIN:GetVariable('SuiteGold'),SKIN:GetVariable('SuiteAccent'),SKIN:GetVariable('SuiteShine'),SKIN:GetVariable('SuiteRose'),SKIN:GetVariable('SuiteAlt')} end
local tint
local last,levels,token,drag,seq,path,started = {},{},nil,nil,0,nil,nil
local dim
local function set(id,k,v)
 local key=id..k
 if last[key]~=v then SKIN:Bang('!SetOption',id,k,tostring(v)) last[key]=v end
end
local function paint(i)
 local v=levels[i]
 local on=v and v.p>=0
 local color=on and (v.m and SKIN:GetVariable('SuiteDim') or tint[i]) or dim
 local x=math.floor(500*(on and v.p or 0)/100+0.5)
 local id='Rail'..i
 set('Label'..i,'Text',v and (labels[v.key] or v.key:sub(1,12)) or (i==1 and 'Master' or i==5 and 'Game' or SKIN:GetVariable('MixerApp'..(i-1)):sub(1,12)))
 set('Label'..i,'FontColor',on and SKIN:GetVariable('SuiteText') or dim)
 set('Read'..i,'Text',on and (v.m and 'MUTE' or v.p..'%') or (v and v.p==-2 and 'IDLE' or '--'))
 set('Read'..i,'FontColor',color)
 set('Mute'..i,'Text',on and (v.m and 'OFF' or 'ON') or '--')
 set('Mute'..i,'FontColor',color)
 set(id,'Shape2','Rectangle 12,20,'..math.max(2,x)..',10,4 | Fill Color '..color..' | StrokeWidth 0')
 set(id,'Shape3','Ellipse '..(x+12)..',25,10,10 | Fill Color '..color..' | StrokeWidth 0')
end
function Initialize()
 tint=palette()
 dim=SKIN:GetVariable('SuiteDim')
 path=SKIN:GetVariable('CURRENTPATH')
 started=os.time()
end
local function offline(msg)
 token=nil
 levels={}
 for i=1,5 do paint(i) end
 set('Status','Text',msg)
end
function Update()
 local file=io.open(path..'Levels.txt','rb')
 local line=''
 if file then line=file:read(512) or '' file:close() end
 if line:match('^ERROR') then offline(line:sub(1,36)) return 0 end
 if line=='STARTING' or line=='COMPILING' then
  if os.time()-started>12 then offline(line..' TIMEOUT') else offline(line) end
  return 0
 end
 local stamp,k,rest=line:match('^(%d+) (%x+) (.+)$')
 if not stamp or math.abs(os.time()-tonumber(stamp))>6 then
  if os.time()-started>7 then
   local worker=SKIN:GetMeasure('AudioWorker'):GetValue()
   if not file then offline('NO FILE  /  RUN '..worker)
   elseif line=='' then offline('EMPTY RESPONSE')
   elseif not stamp then offline('FORMAT ERROR')
   else offline('STALE  /  RUN '..worker) end
  end
  return 0
 end
 local entries={}
 for key,val,m in rest:gmatch('([%w_%.%-]+) (%-?%d+) ([01])') do
  entries[#entries+1]={key=key,p=tonumber(val),m=m=='1'}
 end
 if #entries~=5 then offline('ROW ERROR') return 0 end
 if k~=token then drag=nil end
 token=k
 for i,v in ipairs(entries) do
  local old=levels[i]
  if not old or old.key~=v.key or v.p<0 or (drag~=i and (not old.untilTime or os.time()>=old.untilTime or (v.p==old.p and v.m==old.m))) then
   if old and old.key~=v.key and drag==i then drag=nil end
   levels[i]=v
  end
  paint(i)
 end
 set('Status','Text','APP OUTPUTS')
 return 1
end

local function send(i,p)
 local v=levels[i]
 if not token or not v or v.p<0 then return end
 local file=io.open(path..'Request.txt','wb')
 if not file then set('Status','Text','WRITE ERROR') return end
 seq=seq+1
 file:write(os.time()..'.'..seq..'|'..token..' '..i..' '..v.key..' '..p..'|end')
 file:close()
 v.untilTime=os.time()+1
 paint(i)
 SKIN:Bang('!UpdateMeter','*')
 SKIN:Bang('!Redraw')
end
function toggle(i)
 local v=levels[i]
 if not v or v.p<0 then return end
 v.m=not v.m
 send(i,'mute')
end
function change(i,p)
 local v=levels[i]
 if not v or v.p<0 then return end
 p=math.min(100,math.max(0,math.floor(p+0.5)))
 if p~=v.p then v.p=p send(i,p) end
end
function step(i,d)
 if levels[i] then change(i,levels[i].p+d) end
end
function begin(i,x)
 if not levels[i] or levels[i].p<0 then return end
 drag=i
 change(i,(x-12)*100/500)
 SKIN:Bang('!CommandMeasure','Pointer','Start')
end
function move(x)
 if drag then change(drag,(x-316)*100/500) end
end
function finish()
 drag=nil
 SKIN:Bang('!CommandMeasure','Pointer','Stop')
end
