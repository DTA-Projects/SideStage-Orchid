
local last={}
local function put(id,v)
 if last[id]~=v then SKIN:Bang('!SetOption',id,'Text',v) last[id]=v end
end
local function summary(v,m)
 if v then return v..'%' end
 return string.format('%.0f%%',SKIN:GetMeasure(m):GetValue())
end
local function temp(v)
 if not v then return '--' end
 return v..string.char(176)..'C'
end
local since=os.time()
local sample=nil
function Update()
 local f=io.open(SKIN:GetVariable('CURRENTPATH')..'OrchidReadings.txt','rb')
 local time,src,c,ct,g,gt
 if f then
  local s=f:read(120) or ''
  f:close()
  time,src,c,ct,g,gt=s:match('^(%d+) (%a+) ([%d%-]+) ([%d%-]+) ([%d%-]+) ([%d%-]+)$')
 end
 if time then sample={time,src,c,ct,g,gt}
 elseif sample then time,src,c,ct,g,gt=sample[1],sample[2],sample[3],sample[4],sample[5],sample[6] end
 local fresh=time and math.abs(os.time()-tonumber(time))<=5
 if not time or math.abs(os.time()-tonumber(time))>5 or (src~='AB' and src~='HWiNFO') then
  src='WINDOWS'
  c,ct,g,gt=nil,nil,nil,nil
 end
 c,ct,g,gt=tonumber(c),tonumber(ct),tonumber(g),tonumber(gt)
 put('CpuPct',summary(c,'Processor'))
 put('GpuPct',summary(g,'Load'))
 put('GpuLabel',g and 'GPU' or 'GPU ENGINE')
 put('CpuHeat',temp(ct))
 put('GpuHeat',temp(gt))
 if src=='AB' then src='AFTERBURNER' end
 if src~='WINDOWS' and (not c or not g) then src=src..' + WIN' end
 if src=='WINDOWS' then
  if fresh then src='WAITING FOR AB'
  elseif os.time()-since<7 then src='STARTING'
  else src='READER OFFLINE' end
 end
 put('Provider',src)
 return 0
end
