using System;
using System.IO;
using System.Diagnostics;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Threading;
using System.Text.RegularExpressions;

namespace OrchidAudio {
[ComImport,Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")] class MMDevices {}
[ComImport,Guid("0BD7A1BE-7A1A-44DB-8397-CC5392387B5E"),InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface Outputs { void GetCount(out uint n); void Item(uint i,out Device d); }
[ComImport,Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"),InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface Devices {void EnumAudioEndpoints(int flow,uint states,out Outputs devices); void GetDefaultAudioEndpoint(int flow,int role,out Device d);}
[ComImport,Guid("D666063F-1587-4E43-81F1-B948E807363F"),InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface Device {
 void Activate(ref Guid id,int context,IntPtr p,[MarshalAs(UnmanagedType.IUnknown)]out object a);
 void Skip(); void GetId([MarshalAs(UnmanagedType.LPWStr)]out string id);
}
[ComImport,Guid("5CDF2C82-841E-4546-9722-0CF74078229A"),InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface Endpoint {
 void S0(); void S1(); void S2(); void S3(); void SetScalar(float f,ref Guid g); void S5(); void GetScalar(out float f);
 void S7(); void S8(); void S9(); void S10(); void SetMute(int m,ref Guid g); void GetMute(out int m);
}
[ComImport,Guid("77AA99A0-1BD6-484F-8BC7-2C654C9A9B6F"),InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface Manager {void S0(); void S1(); void GetSessionEnumerator(out Sessions list);}
[ComImport,Guid("E2F5BB11-0570-40CA-ACDD-3AA01277DEE8"),InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface Sessions {void GetCount(out int n); void GetSession(int i,[MarshalAs(UnmanagedType.IUnknown)]out object session);}
[ComImport,Guid("BFB7FF88-7239-4FC9-8FA2-07C950BE9C6D"),InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface Control {
 void GetState(out int state); void S1(); void S2(); void S3(); void S4(); void S5(); void S6(); void S7(); void S8(); void S9(); void S10();
 void GetProcessId(out int pid);
}
[ComImport,Guid("87CE5498-68D6-44E5-9215-6DA47EF883D8"),InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface Volume {void SetMasterVolume(float v,ref Guid g); void GetMasterVolume(out float v); void SetMute(int m,ref Guid g); void GetMute(out int m);}
class Channel {
 public string Key,Route=""; public int Pid;
 public bool Active;
 public int Level,Muted;
 public Action<int,bool> Write;
 public Channel(string k,bool a,float v,int m,Action<int,bool> w) {
  Key=k;Active=a;Level=(int)Math.Round(v*100);Muted=m;Write=w;
 }
}
public static class Mixer {
 static string[] fixedRows={"master","spotify","discord","firefox"};
 static List<string> games=new List<string>();
 static string devId="",token="";
 static Guid context=Guid.NewGuid();
 static string dir;
 static string stage="INIT";
 static void Report(string message){
   for(int i=0;i<5;i++){
    try{
     using(FileStream file=new FileStream(PathFor("Levels.txt"),FileMode.Create,FileAccess.Write,FileShare.ReadWrite)){
      byte[] data=System.Text.Encoding.ASCII.GetBytes(message);
      file.Write(data,0,data.Length);
     }
     return;
    } catch(IOException){Thread.Sleep(12);}
   }
 }
 static void Fail(Exception ex){
  Report("ERROR "+stage+" "+ex.HResult.ToString("X8"));
 }
 static string PathFor(string name){return Path.Combine(dir,name);}
 static void Release(object x){if(x!=null && Marshal.IsComObject(x))Marshal.ReleaseComObject(x);}

 [StructLayout(LayoutKind.Sequential)] struct Rect {public int left,top,right,bottom;}
 [StructLayout(LayoutKind.Sequential)] struct Info {public int size;public Rect monitor,work;public uint flags;}
 [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
 [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr hwnd,out int pid);
 [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr hwnd,out Rect rect);
 [DllImport("user32.dll")] static extern bool IsZoomed(IntPtr hwnd);
 [DllImport("user32.dll")] static extern IntPtr MonitorFromWindow(IntPtr hwnd,uint flags);
 [DllImport("user32.dll",EntryPoint="GetMonitorInfoW")] static extern bool GetMonitorInfo(IntPtr mon,ref Info info);
 static string lastGame="";
 static int lastPid=-1;
 static bool idle=false, auto=true;
 static DateTime lastIdle=DateTime.MinValue;
 static int Foreground(out bool full){
  full=false;
  IntPtr h=GetForegroundWindow();
  if(h==IntPtr.Zero)return -1;
  int pid;GetWindowThreadProcessId(h,out pid);
  Info i=new Info();i.size=Marshal.SizeOf(typeof(Info));Rect r;
  if(!IsZoomed(h) && GetWindowRect(h,out r) && GetMonitorInfo(MonitorFromWindow(h,2),ref i)){
   Rect m=i.monitor;
   full=Math.Abs(r.left-m.left)<=3 && Math.Abs(r.top-m.top)<=3 &&
        Math.Abs(r.right-m.right)<=3 && Math.Abs(r.bottom-m.bottom)<=3;
  }
  return pid;
 }
 static bool Known(string key){return games.Contains(key);}
 static bool Candidate(string key){
  return auto && Regex.IsMatch(key,@"^[a-z0-9_.-]{1,50}$") && Array.IndexOf(fixedRows,key)<0 &&
   !Regex.IsMatch(key,@"^(game|chrome|msedge|brave|opera|vivaldi|explorer|vlc|mpv|steam|steamwebhelper|rainmeter|applicationframehost|msedgewebview2|obs64|teams|ms-teams|system|gamebar|shellexperiencehost)$");
 }
 static string Normalize(string key){
  if(key=="discordcanary"||key=="discordptb"||key=="discorddevelopment"||key=="discordapp")return "discord";
  return key;
 }
 static void UpdateFocus(List<Channel> rows,int pid,bool full){
  foreach(Channel c in rows)if(c.Pid==pid && c.Active && (Known(c.Key)||(full && Candidate(c.Key)))){
   lastGame=c.Key;lastPid=pid;return;
  }
 }
 static string SelectGame(List<Channel> channels){
  foreach(Channel c in channels)if(c.Active && c.Key==lastGame && c.Pid==lastPid)return c.Key;
  foreach(bool active in new bool[]{true,false})
   foreach(string key in games)
    foreach(Channel c in channels)if(c.Key==key && c.Active==active)return key;
  return "game";
 }
 static bool DiscordOpen(){
  foreach(string name in new string[]{"Discord","DiscordCanary","DiscordPTB","DiscordDevelopment"}){
   Process[] ps=Process.GetProcessesByName(name);
   foreach(Process p in ps)p.Dispose();
   if(ps.Length>0)return true;
  }
  return false;
 }
 static string Render(List<Channel> channels,string command){
  string game=SelectGame(channels);
  string[] cmd=command.Split(' ');
  string output=token;
  for(int i=0;i<5;i++){
   string key=i==4?game:fixedRows[i];
   List<Channel> group=channels.FindAll(delegate(Channel c){return c.Key==key;});
   if(group.Count==0){output+=" "+key+((key=="discord" && idle)?" -2 0":" -1 0");continue;}
   Channel rep=group.Find(delegate(Channel c){return c.Active;})??group[0];
   group.RemoveAll(delegate(Channel c){return c.Route!=rep.Route;});
   bool muted=group.TrueForAll(delegate(Channel c){return c.Muted!=0;});
   if(cmd.Length==4 && cmd[0]==token && cmd[1]==(i+1).ToString() && cmd[2]==key){
    int value;
    bool toggle=cmd[3]=="mute";
    if(toggle || (Int32.TryParse(cmd[3],out value) && value>=0 && value<=100)){
     int target=toggle?(muted?0:1):Int32.Parse(cmd[3]);
     foreach(Channel c in group){
      c.Write(target,toggle);
      if(toggle)c.Muted=target;else c.Level=target;
     }
     if(toggle)muted=!muted;
    }
   }
   output+=" "+key+" "+rep.Level+" "+(muted?"1":"0");
  }
  return output;
 }
 static string Query(Devices devices,string command){
  Device d=null; object master=null;
  List<object> release=new List<object>();
  List<Channel> rows=new List<Channel>();
  try{
   stage="DEVICE"; devices.GetDefaultAudioEndpoint(0,1,out d);
   string id; stage="DEVICE ID"; d.GetId(out id);
   if(id!=devId || token==""){token=Guid.NewGuid().ToString("N"); devId=id;}
   Guid iid=typeof(Endpoint).GUID;
   stage="MASTER"; d.Activate(ref iid,23,IntPtr.Zero,out master);
   Endpoint ep=(Endpoint)master;
   float f;int m;
   stage="VOLUME"; ep.GetScalar(out f);ep.GetMute(out m);
   rows.Add(new Channel("master",true,f,m,delegate(int v,bool mute){if(mute)ep.SetMute(v,ref context);else ep.SetScalar(v/100f,ref context);}));
   bool full;int fg=Foreground(out full);
   Scan(d,id,rows,release,fg,full);
   Outputs outputs=null;
   try{
    devices.EnumAudioEndpoints(0,1,out outputs);
    uint n;outputs.GetCount(out n);
    for(uint j=0;j<n;j++){
     Device other=null;
     try{
      outputs.Item(j,out other);string route;other.GetId(out route);
      if(route!=id)Scan(other,route,rows,release,fg,full);
     }catch(COMException){}finally{Release(other);}
    }
   }catch(COMException){}finally{Release(outputs);}
   UpdateFocus(rows,fg,full);
   if(DateTime.UtcNow>=lastIdle){
    lastIdle=DateTime.UtcNow.AddSeconds(3);
    try{idle=!rows.Exists(delegate(Channel c){return c.Key=="discord";}) && DiscordOpen();}catch{idle=false;}
   }
   stage="APPLY"; return Render(rows,command);
  }finally{
   foreach(object o in release)Release(o);
   Release(master);Release(d);
  }
 }
 static void Scan(Device d,string id,List<Channel> rows,List<object> release,int fg,bool full){
   object manager=null; Sessions list=null; float f;int m;
   try{
    Guid iid=typeof(Manager).GUID;
   stage="MANAGER"; d.Activate(ref iid,23,IntPtr.Zero,out manager);
   stage="SESSIONS"; ((Manager)manager).GetSessionEnumerator(out list);
   int count;list.GetCount(out count);
   for(int i=0;i<count;i++){
    try{
     object obj;list.GetSession(i,out obj);release.Add(obj);
     Control ctl=(Control)obj;
     int state,pid;ctl.GetState(out state);if(state==2)continue;
     ctl.GetProcessId(out pid);if(pid<=0)continue;
     string key;
     using(Process p=Process.GetProcessById(pid)){key=p.ProcessName.ToLowerInvariant();}
     key=Normalize(key);
     if(key=="master" || key=="game" || (Array.IndexOf(fixedRows,key)<1 && !Known(key) && !(full && pid==fg && Candidate(key)) && !(pid==lastPid && key==lastGame)))continue;
     Volume volume=(Volume)obj;
     volume.GetMasterVolume(out f);volume.GetMute(out m);
     rows.Add(new Channel(key,state==1,f,m,delegate(int v,bool mute){if(mute)volume.SetMute(v,ref context);else volume.SetMasterVolume(v/100f,ref context);}){Pid=pid,Route=id});
    }catch(Exception){continue;}
   }

   }finally{Release(list);Release(manager);}
 }
 static void Loop(){
  Devices devices=null;
  try{
   stage="COM"; devices=(Devices)new MMDevices();
   string last="",seq="";
   DateTime next=DateTime.MinValue,beat=next;
   string request=PathFor("Request.txt");
   while(true){
    string command="";
    try{
     stage="REQUEST"; if(File.Exists(request)){
      string[] msg=File.ReadAllText(request).Trim().Split('|');
      if(msg.Length==3 && msg[0]!=seq && msg[2]=="end"){
       seq=msg[0]; command=msg[1];
      }
     }
     if(command!="" || DateTime.UtcNow>=next){
      string text=Query(devices,command);
      if(text!=last || DateTime.UtcNow>=beat){
       stage="WRITE"; Report(DateTimeOffset.UtcNow.ToUnixTimeSeconds()+" "+text);
       last=text; beat=DateTime.UtcNow.AddSeconds(2);
      }
      next=DateTime.UtcNow.AddMilliseconds(500);
     }
    }catch(Exception ex){
     try{Fail(ex);}catch{}
     Thread.Sleep(1500);
    }
    Thread.Sleep(50);
   }
  }finally{Release(devices);}
 }
 static string AppKey(string input){
  string key=Normalize(Regex.Replace(input.Trim().ToLowerInvariant(),@"\.exe$",""));
  if(!Regex.IsMatch(key,@"^[a-z0-9_.-]{1,50}$") || key=="master" || key=="game")return "";
  return key;
 }
 static void Configure(string file){
  var settings=new Dictionary<string,string>(StringComparer.OrdinalIgnoreCase);
  foreach(string raw in File.ReadAllLines(file)){
   string line=raw.Trim();
   int eq=line.IndexOf('=');
   if(eq>0 && !line.StartsWith(";"))settings[line.Substring(0,eq).Trim()]=line.Substring(eq+1).Trim();
  }
  string[] rows={"master","spotify","discord","firefox"};
  string value;
  for(int i=1;i<4;i++){
   if(settings.TryGetValue("MixerApp"+i,out value))rows[i]=AppKey(value);
   if(rows[i]=="" || Array.IndexOf(rows,rows[i],0,i)>=0)throw new FormatException("MixerApp"+i);
  }
  fixedRows=rows;
  games.Clear();
  if(settings.TryGetValue("GameApps",out value)){
   foreach(string item in value.Split(',')){
    string key=AppKey(item);
    if(key!="" && Array.IndexOf(fixedRows,key)<0 && !games.Contains(key))games.Add(key);
   }
  }
  auto=!settings.TryGetValue("AutoDetectGames",out value) || value!="0";
 }
 public static void Start(string folder,string settingsFile){
  Configure(settingsFile);
  dir=folder;
  Thread t=new Thread(new ThreadStart(delegate(){try{Loop();}catch(Exception e){try{Fail(e);}catch{}}})); t.SetApartmentState(ApartmentState.MTA); t.IsBackground=true; t.Start();t.Join();
 }
 public static void Test(){
  token="demo";games.Clear();games.Add("falloutnv");games.Add("javaw");
  int writes=0;
  Action<int,bool> record=delegate(int v,bool mute){writes++;};
  List<Channel> a=new List<Channel>{new Channel("master",true,.6f,0,record),new Channel("firefox",false,.3f,0,record),new Channel("firefox",true,.7f,0,record),new Channel("falloutnv",false,.2f,0,record),new Channel("javaw",true,.4f,0,record)};
  if(Render(a,"")!="demo master 60 0 spotify -1 0 discord -1 0 firefox 70 0 javaw 40 0")throw new Exception("rows");
  Render(a,"old 1 master 88");Render(a,"demo 1 master 101");Render(a,"demo 5 falloutnv 52"); Render(a,"demo 2 spotify 1");
  if(writes!=0)throw new Exception("guard");
  Render(a,"demo 4 firefox 45");Render(a,"demo 4 firefox mute");
  if(writes!=4 || a[1].Level!=45 || a[2].Muted!=1)throw new Exception("group");
  Render(a,"demo 4 firefox mute");Render(a,"demo 1 master 0");Render(a,"demo 5 javaw 100");
  if(a[1].Muted!=0 || a[0].Level!=0 || a[4].Level!=100)throw new Exception("controls");
  a.RemoveAt(4);if(SelectGame(a)!="falloutnv")throw new Exception("switch");
  games.Add("sniperelite4_dx11");games.Add("sniperelite4_dx12");
  foreach(string key in new string[]{"sniperelite4_dx11","sniperelite4_dx12"}){
   a.Add(new Channel(key,true,.5f,0,record){Pid=14,Route="speakers"});
   UpdateFocus(a,14,false);
   if(SelectGame(a)!=key)throw new Exception("sniper");
   a.RemoveAt(a.Count-1);
  }
  idle=true;
  if(!Render(a,"").Contains("discord -2 0"))throw new Exception("idle");
  a.Add(new Channel(Normalize("discordptb"),false,.3f,0,record){Route="main"});
  a.Add(new Channel("discord",true,.6f,0,record){Route="headset"});
  Render(a,"demo 3 discord 33");
  if(a[4].Level!=30||a[5].Level!=33)throw new Exception("routing");
  a.Add(new Channel("othergame",true,.4f,0,record){Pid=22});
  UpdateFocus(a,22,true);UpdateFocus(a,1,false);
  if(SelectGame(a)!="othergame" || Candidate("firefox") || Candidate("vlc"))throw new Exception("detection");
  games.Clear();token="";lastGame="";lastPid=-1;idle=false;
 }
}
}
