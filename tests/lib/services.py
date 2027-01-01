"""Stand-ins for logind, NetworkManager, BlueZ and the power profiles on a private bus."""
import dbus,dbus.service,dbus.mainloop.glib,sys,os
from gi.repository import GLib
dbus.mainloop.glib.DBusGMainLoop(set_as_default=True)
bus=dbus.bus.BusConnection(sys.argv[1]); log=open(sys.argv[2],'w',buffering=1); RF=os.environ.get('MARROW_RFKILL','/nonexistent'); BLOCK=RF+'.blocked'
P='org.freedesktop.DBus.Properties'; OM='org.freedesktop.DBus.ObjectManager'; O=dbus.ObjectPath
names=[dbus.service.BusName(n,bus) for n in ('org.freedesktop.login1','org.freedesktop.NetworkManager','org.bluez','net.hadess.PowerProfiles')]
def d(**k): return dbus.Dictionary(k,'sv')
def later(ms,f,*a): GLib.timeout_add(ms,lambda: (f(*a),False)[1])
class Obj(dbus.service.Object):
    def __init__(s,path,props): s.path=path; s.p=props; super().__init__(bus,path)
    @dbus.service.method(P,in_signature='s',out_signature='a{sv}')
    def GetAll(s,i): return s.p.get(i,{})
    @dbus.service.method(P,in_signature='ssv')
    def Set(s,i,n,v): log.write(f'Set {n} {v}\n'); s.check(n,v); s.put(i,n,v)
    def check(s,n,v): pass
    def put(s,i,n,v): s.p[i][n]=v; s.PropertiesChanged(i,{n:v},[])
    @dbus.service.signal(P,signature='sa{sv}as')
    def PropertiesChanged(s,i,c,x): pass
class Session(dbus.service.Object):
    @dbus.service.method('org.freedesktop.login1.Session',in_signature='ssu')
    def SetBrightness(s,a,b,c):
        log.write(f'SetBrightness {a} {b} {c}\n')
        # Only the screenshots have lights of their own, and those should stay as they were set.
        f=f'/run/user/1000/sys/{a}/{b}/brightness'
        if os.path.exists(f): open(f,'w').write(f'{c}\n')
class Tree(dbus.service.Object):
    def __init__(s,path): s.all={}; super().__init__(bus,path)
    def add(s,o): s.all[o.path]=o; s.InterfacesAdded(O(o.path),o.p); return o
    def drop(s,path):
        if path in s.all: o=s.all.pop(path); s.InterfacesRemoved(O(path),list(o.p)); o.remove_from_connection()
    @dbus.service.method(OM,out_signature='a{oa{sa{sv}}}')
    def GetManagedObjects(s): return {O(k):v.p for k,v in s.all.items()}
    @dbus.service.signal(OM,signature='oa{sa{sv}}')
    def InterfacesAdded(s,p,i): pass
    @dbus.service.signal(OM,signature='oas')
    def InterfacesRemoved(s,p,i): pass
# ---- NetworkManager
N='org.freedesktop.NetworkManager'; R='/org/freedesktop/NetworkManager'; air=Tree('/org/freedesktop'); conns={}; num=[20]
class Conn(Obj):
    def __init__(s,ssid,psk,used):
        num[0]+=1; s.ssid=ssid; s.psk=psk; s.used=used; super().__init__(f'{R}/Settings/{num[0]}',{}); conns[s.path]=s
    @dbus.service.method(N+'.Settings.Connection',out_signature='a{sa{sv}}')
    def GetSettings(s): return {'connection':d(id=s.ssid,type='802-11-wireless',timestamp=dbus.UInt64(s.used)),'802-11-wireless':d(ssid=dbus.ByteArray(s.ssid.encode()),mode='infrastructure')} if s.ssid!='eth' else {'connection':d(id='eth',type='802-3-ethernet')}
    @dbus.service.method(N+'.Settings.Connection')
    def Delete(s): log.write(f'Delete {s.ssid}\n'); conns.pop(s.path); s.remove_from_connection()
class Settings(dbus.service.Object):
    @dbus.service.method(N+'.Settings',out_signature='ao')
    def ListConnections(s): return [O(p) for p in conns]
class AP(Obj):
    def __init__(s,i,ssid,strength,flags,wpa,rsn):
        s.ssid=ssid; super().__init__(f'{R}/AccessPoint/{i}',{N+'.AccessPoint':d(Ssid=dbus.ByteArray(ssid.encode()),Strength=dbus.Byte(strength),Flags=dbus.UInt32(flags),WpaFlags=dbus.UInt32(wpa),RsnFlags=dbus.UInt32(rsn),Frequency=dbus.UInt32(5180))})
W=N+'.Device.Wireless'
class Dev(Obj):
    st=100
    @dbus.service.signal(N+'.Device',signature='uuu')
    def StateChanged(s,new,old,why): pass
    def go(s,new,why=0): old=s.st; s.st=new; s.p[N+'.Device']['State']=dbus.UInt32(new); s.StateChanged(new,old,why)
    @dbus.service.method(W,in_signature='a{sv}')
    def RequestScan(s,o): log.write('RequestScan\n'); later(700,late)
    @dbus.service.method(N+'.Device')
    def Disconnect(s): log.write('Disconnect\n'); leave(); s.go(30,39)
def late():
    if f'{R}/AccessPoint/9' not in air.all: air.add(AP(9,'Late arrival',88,1,0,0x188))
def leave():
    dev.put(W,'ActiveAccessPoint',O('/')); nm.put(N,'PrimaryConnectionType',''); nm.put(N,'PrimaryConnection',O('/'))
def arrive(ap):
    active.p[N+'.Connection.Active']['SpecificObject']=O(ap); dev.put(W,'ActiveAccessPoint',O(ap)); dev.go(100); nm.put(N,'PrimaryConnectionType','802-11-wireless'); nm.put(N,'PrimaryConnection',O(R+'/ActiveConnection/1'))
def start(c,ap):
    leave(); dev.go(40); want={'Cellar 5G':'correcthorse','Attic':'atticnew1'}.get(c.ssid)
    def end():
        if want and c.psk!=want: dev.go(60); dev.go(120,7); dev.go(30)
        else: c.used=99; arrive(ap)
    later(500,end)
class NM(Obj):
    @dbus.service.method(N,in_signature='ooo',out_signature='o')
    def ActivateConnection(s,c,dv,ap): log.write(f'Activate {conns[c].ssid}\n'); start(conns[c],ap); return O(R+'/ActiveConnection/1')
    @dbus.service.method(N,in_signature='a{sa{sv}}oo',out_signature='oo')
    def AddAndActivateConnection(s,c,dv,ap):
        w=c.get('802-11-wireless-security',{}); a=air.all[ap]; log.write(f"Add {a.ssid} {w.get('key-mgmt','-')} {w.get('psk','-')}\n")
        n=Conn(a.ssid,str(w.get('psk','')),50); start(n,ap); return O(n.path),O(R+'/ActiveConnection/1')
bare=os.environ.get('BARE')
nm=air.add(NM(R,{N:d(Devices=dbus.Array([O(R+'/Devices/3')],'o'),WirelessEnabled=dbus.Boolean(True),PrimaryConnection=O(R+'/ActiveConnection/1'),PrimaryConnectionType='802-11-wireless',State=dbus.UInt32(70))}))
active=air.add(Obj(R+'/ActiveConnection/1',{N+'.Connection.Active':d(Type='802-11-wireless',SpecificObject=O(R+'/AccessPoint/7'),Id='Ward 13')}))
for a in [AP(1,'',60,1,0,0x188),AP(2,'Visitors',40,0,0,0),AP(3,'Cellar 5G',31,1,0,0x188),AP(4,'Cellar 5G',70,1,0,0x588),AP(5,'Attic',50,1,0x144,0),AP(6,'Lab',30,1,0,0x288),AP(7,'Ward 13',74,1,0,0x188)]: air.add(a)
dev=air.add(Dev(R+'/Devices/3',{N+'.Device':d(DeviceType=dbus.UInt32(2),State=dbus.UInt32(100)),W:d(ActiveAccessPoint=O(R+'/AccessPoint/7'),Bitrate=dbus.UInt32(5)),N+'.Device.Statistics':d(RefreshRateMs=dbus.UInt32(0))}))
Settings(bus,R+'/Settings'); [Conn(*x) for x in [('eth','',0),('Ward 13','x',90),('Attic','attic-old',10)]]
# ---- BlueZ
B='org.bluez'; D='org.bluez.Device1'; E='org.bluez.Error.'; root=Tree('/'); agent=[None]
class Err(dbus.DBusException):
    def __init__(s,n,m): super().__init__(m); s._dbus_error_name=E+n
class Mgr(Obj):
    @dbus.service.method(B+'.AgentManager1',in_signature='os',sender_keyword='who')
    def RegisterAgent(s,p,c,who=None): log.write(f'RegisterAgent {p} {c}\n'); agent[0]=(who,p)
    @dbus.service.method(B+'.AgentManager1',in_signature='o')
    def RequestDefaultAgent(s,p): pass
    @dbus.service.method(B+'.AgentManager1',in_signature='o')
    def UnregisterAgent(s,p): log.write('UnregisterAgent\n'); agent[0]=None
class Adapter(Obj):
    def check(s,n,v):
        if n=='Powered' and v and os.path.exists(BLOCK):
            # the kernel lets go a moment after the block is lifted
            if os.path.exists(RF) and os.path.getsize(RF)>=8: os.unlink(BLOCK)
            raise Err('Blocked','Blocked through rfkill')
    @dbus.service.method(B+'.Adapter1')
    def StartDiscovery(s): log.write('StartDiscovery\n'); later(500,near)
    @dbus.service.method(B+'.Adapter1')
    def StopDiscovery(s): log.write('StopDiscovery\n')
    @dbus.service.method(B+'.Adapter1',in_signature='o')
    def RemoveDevice(s,p): log.write(f'RemoveDevice {p}\n'); root.drop(p)
class Dv(Obj):
    def __init__(s,i,name,icon,paired,conn,how=None,rssi=None,battery=None):
        p=d(Address=f'00:0{i}',Icon=icon,Alias=name or f'00-0{i}',Paired=dbus.Boolean(paired),Trusted=dbus.Boolean(paired),Connected=dbus.Boolean(conn),UUIDs=dbus.Array(['a'],'s'),ManufacturerData=dbus.Dictionary({dbus.UInt16(76):dbus.ByteArray(b'abc')},'qv'))
        if name: p['Name']=name
        if rssi: p['RSSI']=dbus.Int16(rssi)
        x={D:p}
        if battery: x[B+'.Battery1']=d(Percentage=dbus.Byte(battery))
        s.how=how; super().__init__(f'/org/bluez/hci0/dev_{i}',x)
    @dbus.service.method(D,async_callbacks=('ok','err'))
    def Pair(s,ok,err):
        log.write(f"Pair {s.p[D]['Alias']}\n"); a=dbus.Interface(bus.get_object(*agent[0],introspect=False),B+'.Agent1'); me=O(s.path)
        def yes(*r):
            if s.how=='pin' and r and str(r[0])!='4711': return err(Err('AuthenticationFailed','no'))
            log.write(f"Paired {s.p[D]['Alias']} {r[0] if r else ''}\n"); s.put(D,'Paired',dbus.Boolean(True)); ok()
        def no(e): log.write(f'Agent said {e.get_dbus_name()}\n'); err(Err('AuthenticationFailed','no'))
        if s.how=='match': a.RequestConfirmation(me,dbus.UInt32(49213),reply_handler=yes,error_handler=no)
        elif s.how=='pin': a.RequestPinCode(me,reply_handler=yes,error_handler=no)
        elif s.how=='dead': later(300,lambda: err(Err('ConnectionAttemptFailed','Page Timeout')))
        else: later(300,yes)
    @dbus.service.method(D)
    def CancelPairing(s): log.write('CancelPairing\n')
    @dbus.service.method(D,async_callbacks=('ok','err'))
    def Connect(s,ok,err): log.write(f"Connect {s.p[D]['Alias']}\n"); later(300,lambda: (s.put(D,'Connected',dbus.Boolean(True)),ok()) if s.how!='away' else err(Err('Failed','Host is down')))
    @dbus.service.method(D)
    def Disconnect(s): log.write(f"Unlink {s.p[D]['Alias']}\n"); s.put(D,'Connected',dbus.Boolean(False))
def near():
    for x in [(3,'Pixel','phone',False,False,'match',-50),(4,'Old mouse','input-mouse',False,False,'pin',-70),(5,'','',False,False,None,-80)]:
        if f'/org/bluez/hci0/dev_{x[0]}' not in root.all: root.add(Dv(*x))
Ad=B+'.Adapter1'; root.add(Mgr('/org/bluez',{B+'.AgentManager1':d()})); A=root.add(Adapter('/org/bluez/hci0',{Ad:d(Powered=dbus.Boolean(True),Alias='laptop')}))
root.add(Dv(1,'Headphones','audio-headphones',True,True,battery=64)); root.add(Dv(2,'MX Keys','input-keyboard',True,False,'away'))
Obj('/net/hadess/PowerProfiles',{'net.hadess.PowerProfiles':d(ActiveProfile='balanced')}); Session(bus,'/org/freedesktop/login1/session/auto')
GLib.MainLoop().run()
