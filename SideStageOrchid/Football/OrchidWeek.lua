local stamp=''
function Update()
 local now=os.date('*t')
 local d=os.date('%Y-%j')
 if d==stamp then return 0 end
 stamp=d
 local today=(now.wday+5)%7
 now.hour=12 now.min=0 now.sec=0 now.isdst=nil
 local noon=os.time(now)
 SKIN:Bang('!SetOption','Month','Text',os.date('%b  %Y',noon))
 for i=0,6 do
  local when=noon+(i-today)*86400
  SKIN:Bang('!SetOption','Day'..i,'Text',os.date('%a  %d',when))
  SKIN:Bang('!SetOption','Day'..i,'FontColor',i==today and '255,119,183' or (i>=5 and '228,157,222' or '255,242,250'))
  SKIN:Bang('!SetOption','Day'..i,'StringStyle',i==today and 'Bold' or 'Normal')
 end
 return today
end
