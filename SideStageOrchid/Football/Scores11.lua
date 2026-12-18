
-- Iterate top-level objects in a JSON array, respecting quoted braces.
local function items(src)
 local i,depth,quoted,escaped,start=0,0,false,false,0
 return function()
  while i<#src do
   i=i+1
   local c=src:sub(i,i)
   if quoted then
    if escaped then escaped=false elseif c=='\\' then escaped=true elseif c=='"' then quoted=false end
   elseif c=='"' then quoted=true
   elseif c=='{' then
    if depth==0 then start=i end
    depth=depth+1
   elseif c=='}' then
    depth=depth-1
    if depth==0 then return src:sub(start,i) end
   elseif c==']' and depth==0 then return nil end
  end
 end
end
local function field(s,k)
 return s:match('"'..k..'"%s*:%s*"([^"]*)"') or ''
end
local function collect(raw,teams,rows)
 local wanted={}
 for t in teams:gmatch('%w+') do wanted[t:upper()]=true end
 for e in items(raw) do
  local comp=e:match('"competitors"%s*:%s*%[(.*)') or ''
  local a,h,matched=nil,nil,false
  local statusBlock=e:match('"status"%s*:%s*%{(.-)%}%s*%}') or ''
  local state=field(statusBlock,'state')
  for side in items(comp) do
   local ab=field(side,'abbreviation')
   if wanted[ab] then matched=true end
   if ab:match('^%w+$') then
    local sc=side:match('"score"%s*:%s*"?(%d+)') or ''
    local name=ab..(state=='pre' and '' or ' '..sc)
    if field(side,'homeAway')=='home' then h=name else a=name end
   end
  end
  if matched and a and h then
   local status=field(statusBlock,'shortDetail'):gsub('[^%w%s:/%.%-]','')
   if state=='pre' then
    local y,m,d,H,M=field(e,'date'):match('^(%d+)%-(%d+)%-(%d+)T(%d+):(%d+)')
    if y and tonumber(H) and tonumber(m)<=12 and tonumber(d)<=31 then
     local stamp=os.time{year=tonumber(y),month=tonumber(m),day=tonumber(d),hour=tonumber(H),min=tonumber(M),sec=0}
     if stamp then
      local utc=os.date('!*t',stamp)
      utc.isdst=nil
      status=os.date('%a %b %d   %I:%M %p',stamp+os.difftime(stamp,os.time(utc)))
     end
    end
   end
   local line=a..'    @    '..h..'        '..status
   table.insert(rows,state=='in' and 1 or #rows+1,line)
  end
 end
end

local entries={Nfl={},College={}}
local label={Nfl='loading',College='loading'}
local updated={}
local startTime=os.time()
local leagues={}
function Initialize()
 if (SKIN:GetVariable('NFLTeams') or ''):find('%w') then table.insert(leagues,'Nfl') end
 if (SKIN:GetVariable('CollegeTeams') or ''):find('%w') then table.insert(leagues,'College') end
end
function failed(k)
 if entries[k] then label[k]='download failed' entries[k]={} end
end
function ready(k)
 if k~='Nfl' and k~='College' then return end
 entries[k]={}
 local f=io.open(SKIN:GetVariable('CURRENTPATH')..'DownloadFile\\'..k..'.json','rb')
 if not f then label[k]='cache unavailable' return end
 local s=f:read(6000001) or ''
 f:close()
 if #s>6000000 then label[k]='feed too large' return end
 if s:sub(1,2)==string.char(31,139) then label[k]='compressed' return end
 if s:lower():sub(1,500):find('<html',1,true) then label[k]='HTML response' return end
 local pos=s:find('"events"%s*:%s*%[')
 if not pos then label[k]='missing events' return end
 local t={}
 local ok=pcall(collect,s:sub(pos),SKIN:GetVariable(k=='Nfl' and 'NFLTeams' or 'CollegeTeams'),t)
 if not ok then label[k]='format changed' return end
 entries[k]=t
 updated[k]=os.time()
 label[k]=''
end
function Update()
 local now=os.time()
 local rows,errors={},{}
 if #leagues==0 then return 'Right-click > Edit Orchid Suite settings to add teams.' end
 for _,k in ipairs(leagues) do
  if label[k]=='loading' and now-startTime>25 then label[k]='timeout' end
  if label[k]=='' and now-updated[k]>300 then label[k]='stale' end
  if label[k]~='' then
   table.insert(errors,(k=='Nfl' and 'NFL ' or 'College ')..label[k])
  else
   for _,line in ipairs(entries[k]) do table.insert(rows,line) end
  end
 end
 if #errors>0 then table.insert(rows,table.concat(errors,'   /   ')) end
 if #rows==0 then return 'No favorites on the current scoreboards' end
 return rows[1+math.floor(now/10)%#rows]
end
