#!/usr/bin/env python3
"""pointer.py CMD...  move X,Y | glide X0,Y0,X1,Y1,MS | click [BTN] | down | up | scroll N | sleep S  (raw Wayland virtual pointer, output T1 1920x1080)"""
import os,socket,struct,sys,time
s=socket.socket(socket.AF_UNIX); s.connect(os.environ['XDG_RUNTIME_DIR']+'/'+os.environ['WAYLAND_DISPLAY'])
def req(o,op,b=b''): s.sendall(struct.pack('<II',o,((8+len(b))<<16)|op)+b)
def st(t): t=t.encode()+b'\0'; return struct.pack('<I',len(t))+t+b'\0'*(-len(t)%4)
U=lambda *a: struct.pack('<%dI'%len(a),*[x&0xffffffff for x in a])
req(1,1,U(2)); req(1,0,U(3)); g={}; outs=[]; buf=b''; done=False
def pump(until):
    global buf
    while not until():
        buf+=s.recv(65536)
        while len(buf)>=8:
            o,w=struct.unpack('<II',buf[:8]); n=w>>16
            if len(buf)<n: break
            ev(o,w&0xffff,buf[8:n]); buf=buf[n:]
fl={}
def ev(o,op,b):
    if o==1 and op==0: print('ERR',b); sys.exit(1)
    if o==2 and op==0:
        name,l=struct.unpack('<II',b[:8]); i=b[8:8+l-1].decode(); v=struct.unpack('<I',b[8+(l+3)//4*4:][:4])[0]
        g.setdefault(i,(name,v))
        if i=='wl_output': outs.append(name)
    if o==3: fl['a']=1
    if o==9: fl['b']=1
pump(lambda:'a' in fl)
n,v=g['zwlr_virtual_pointer_manager_v1']; i='zwlr_virtual_pointer_manager_v1'; req(2,0,U(n)+st(i)+U(1,4)); req(4,0,U(0,5))
W,H=1920,1080  # whole layout
def sync(): fl.pop('b',None); 
def t(): return int(time.time()*1000)&0xffffffff
it=iter(sys.argv[1:]); a=list(it); k=0
while k<len(a):
    c=a[k]; k+=1
    if c=='move': x,y=map(int,a[k].split(',')); k+=1; req(5,1,U(t(),x,y,W,H)); req(5,4)
    elif c in('click','rclick'):
        b=0x110 if c=='click' else 0x111
        req(5,2,U(t(),b,1)); req(5,4); time.sleep(.04); req(5,2,U(t(),b,0)); req(5,4)
    elif c=='down': req(5,2,U(t(),0x110,1)); req(5,4)
    elif c=='up': req(5,2,U(t(),0x110,0)); req(5,4)
    elif c=='scroll':
        N=int(a[k]); k+=1
        for _ in range(abs(N)):
            d=1 if N>0 else -1; req(5,5,U(0)); req(5,7,U(t(),0,d*15*256,d)); req(5,4); time.sleep(.03)
    elif c=='sweep':
        x0,x1,y,ms=map(int,a[k].split(',')); k+=1; n=ms//7
        for i in range(n+1): req(5,1,U(t(),x0+(x1-x0)*i//n,y,W,H)); req(5,4); time.sleep(.007)
    elif c=='glide':  # the way a hand moves: off quickly, and slower towards the end
        x0,y0,x1,y1,ms=map(int,a[k].split(',')); k+=1; n=max(1,ms//7)
        for i in range(n+1): e=1-(1-i/n)**3; req(5,1,U(t(),round(x0+(x1-x0)*e),round(y0+(y1-y0)*e),W,H)); req(5,4); time.sleep(.007)
    elif c=='hold': time.sleep(600)
    elif c=='sleep': time.sleep(float(a[k])); k+=1; continue
    time.sleep(.05)
time.sleep(.1)
