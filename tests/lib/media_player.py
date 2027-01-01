"""A media player that plays nothing, for the music components."""
import dbus,dbus.service,dbus.mainloop.glib,os,time
from gi.repository import GLib
dbus.mainloop.glib.DBusGMainLoop(set_as_default=True); bus=dbus.SessionBus(); I='org.mpris.MediaPlayer2.Player'
n=dbus.service.BusName('org.mpris.MediaPlayer2.test',bus); log=open(os.environ['OUT']+'/player.log','w',buffering=1)
class M(dbus.service.Object):
    s='Playing'; i=0; at=107.0; t0=time.time(); songs=[('Raining Blood','Slayer'),('Black Sabbath','Black Sabbath')]
    def pos(s): return s.at+(time.time()-s.t0 if s.s=='Playing' else 0)
    def p(s): t=s.songs[s.i]; return dbus.Dictionary({'PlaybackStatus':s.s,'CanControl':True,'CanPlay':True,'CanPause':True,'CanSeek':True,'CanGoNext':True,'CanGoPrevious':True,'Position':dbus.Int64(s.pos()*1e6),'Metadata':dbus.Dictionary({'mpris:trackid':dbus.ObjectPath('/t/%d'%s.i),'mpris:length':dbus.Int64(254000000),'xesam:title':t[0],'xesam:artist':dbus.Array([t[1]],'s')},'sv')},'sv')
    def move(s,at): s.at,s.t0=at,time.time()
    def tell(s): s.PropertiesChanged(I,s.p(),[])
    @dbus.service.method('org.freedesktop.DBus.Properties',in_signature='s',out_signature='a{sv}')
    def GetAll(s,i): return s.p()
    @dbus.service.method('org.freedesktop.DBus.Properties',in_signature='ss',out_signature='v')
    def Get(s,i,k): return s.p()[k]
    @dbus.service.signal('org.freedesktop.DBus.Properties',signature='sa{sv}as')
    def PropertiesChanged(s,a,b,c): pass
    @dbus.service.method(I)
    def PlayPause(s): s.move(s.pos()); s.s='Paused' if s.s=='Playing' else 'Playing'; log.write('PlayPause\n'); s.tell()
    @dbus.service.method(I)
    def Next(s): log.write('Next\n'); s.i=1-s.i; s.move(0); s.tell()
    @dbus.service.method(I)
    def Previous(s): log.write('Previous\n'); s.i=1-s.i; s.move(0); s.tell()
    @dbus.service.method(I,in_signature='ox')
    def SetPosition(s,t,x): log.write('SetPosition %d\n'%(x/1e6)); s.move(x/1e6)
    @dbus.service.method(I,in_signature='x')
    def Seek(s,x): log.write('Seek %d\n'%(x/1e6)); s.move(s.pos()+x/1e6)
M(bus,'/org/mpris/MediaPlayer2'); GLib.MainLoop().run()
