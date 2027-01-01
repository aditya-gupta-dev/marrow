#!/usr/bin/env python3
"""keyboard.py COMBO...  e.g. super+F10  a  Escape  'text:clip'   (virtual keyboard with the real us keymap)"""
import os,socket,struct,sys,time,array
C={'volup':115,'voldn':114,'mute':113,'lightdn':224,'F1':59,'F2':60,'Escape':1,'BackSpace':14,'Tab':15,'Return':28,'super':125,'ctrl':29,'alt':56,'shift':42,'Up':103,'Down':108,'Left':105,'Right':106,'F9':67,'F10':68,'space':57,'k':37,'slash':53,',':51,'.':52,'-':12}
for i,c in enumerate('1234567890'): C[c]=2+i
for r,b in(('qwertyuiop',16),('asdfghjkl',30),('zxcvbnm',44)):
    for i,c in enumerate(r): C[c]=b+i
MOD={'shift':1,'ctrl':4,'alt':8,'super':64}
s=socket.socket(socket.AF_UNIX); s.connect(os.environ['XDG_RUNTIME_DIR']+'/'+os.environ['WAYLAND_DISPLAY'])
U=lambda *a: struct.pack('<%dI'%len(a),*a)
def req(o,op,b=b'',fd=None):
    m=struct.pack('<II',o,((8+len(b))<<16)|op)+b
    if fd is None: s.sendall(m)
    else: s.sendmsg([m],[(socket.SOL_SOCKET,socket.SCM_RIGHTS,array.array('i',[fd]))])
def st(t): t=t.encode()+b'\0'; return U(len(t))+t+b'\0'*(-len(t)%4)
req(1,1,U(2)); req(1,0,U(3)); g={}; buf=b''; done=False
while not done:
    buf+=s.recv(65536)
    while len(buf)>=8:
        o,w=struct.unpack('<II',buf[:8]); n=w>>16
        if len(buf)<n: break
        b=buf[8:n]; buf=buf[n:]
        if o==2: nm,l=struct.unpack('<II',b[:8]); g.setdefault(b[8:7+l].decode(),nm)
        if o==3: done=True
req(2,0,U(g['wl_seat'])+st('wl_seat')+U(1,4)); i='zwp_virtual_keyboard_manager_v1'; req(2,0,U(g[i])+st(i)+U(1,5)); req(5,0,U(4,6))
k=open(os.path.dirname(os.path.abspath(__file__))+'/us.xkb','rb').read()+b'\0'; f=os.memfd_create('k'); os.write(f,k); req(6,0,U(1,len(k)),f); time.sleep(.15)
T=lambda:int(time.time()*1000)&0xffffffff
def combo(c):
    p=c.split('+'); m=0
    for x in p[:-1]: m|=MOD[x]; req(6,1,U(T(),C[x],1)); req(6,2,U(m,0,0,0)); time.sleep(.02)
    req(6,1,U(T(),C[p[-1]],1)); time.sleep(.03); req(6,1,U(T(),C[p[-1]],0))
    for x in reversed(p[:-1]): m&=~MOD[x]; req(6,1,U(T(),C[x],0)); req(6,2,U(m,0,0,0))
    time.sleep(.05)
for a in sys.argv[1:]:
    if a=='hold': time.sleep(600)
    elif a.startswith('press:'):
        c,d=a[6:].split(','); req(6,1,U(T(),C[c],1)); time.sleep(float(d)); req(6,1,U(T(),C[c],0))
    elif a.startswith('text:'):
        for ch in a[5:]: combo('space' if ch==' ' else ch)
    else: combo(a)
time.sleep(.15)
