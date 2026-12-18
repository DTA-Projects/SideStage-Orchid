local focus,started,elapsed,limit
local function show(id,v) SKIN:Bang('!SetOption',id,'Text',v) end
local function seconds()
 return elapsed+(started and math.max(0,os.time()-started) or 0)
end
local function fmt(t)
 return string.format('%02d:%02d:%02d',math.floor(t/3600),math.floor(t/60)%60,t%60)
end
function Initialize()
 focus=SKIN:GetVariable('TimerType')=='Focus'
 started=nil elapsed=0 limit=60*math.max(1,math.min(999,math.floor(tonumber(SKIN:GetVariable('FocusMinutes')) or 25)))
end
function reset()
 started=nil elapsed=0
 show('Toggle','Start')
 show('Mode',focus and 'FOCUS' or 'STOPWATCH')
 if not focus then show('SplitTime','Split    --:--:--') end
end
function preset(m) limit=m*60 reset() end
function split() show('SplitTime','Split    '..fmt(seconds())) end
function toggle()
 if started then
  elapsed=seconds() started=nil show('Toggle','Resume')
 else
  if focus and elapsed>=limit then reset() end
  started=os.time() show('Toggle','Pause')
 end
end
function Update()
 local t=seconds()
 if not focus then return fmt(t) end
 if t>=limit and started then
  started=nil elapsed=limit show('Mode','COMPLETE') show('Toggle','Restart')
 end
 t=math.max(0,limit-t)
 return string.format('%02d:%02d',math.floor(t/60),t%60)
end
