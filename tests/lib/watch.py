"""Asks Hyprland, and watches for what marrow leaves when something closes."""
import socket,os,json,time,sys
d=os.environ['XDG_RUNTIME_DIR']+'/hypr/'+os.environ['HYPRLAND_INSTANCE_SIGNATURE']
def ask(q):
    s=socket.socket(socket.AF_UNIX); s.connect(d+'/.socket.sock'); s.sendall(q.encode()); b=b''
    while (x:=s.recv(65536)): b+=x
    return b.decode()
def wounds():
    o=[]
    for m,v in json.loads(ask('j/layers')).items():
        for l,ls in v['levels'].items():
            for s in ls:
                if s['namespace'] in ('marrow-wound','marrow-cat'): o.append((m,int(l),s['x'],s['y'],s['w'],s['h']))
    return o
def watch(secs):
    t=time.time(); seen=[]; most=0; last=first=None
    while time.time()-t<secs:
        w=wounds(); most=max(most,len(w))
        for x in w:
            if x not in seen: seen.append(x)
        if w:
            last=time.time()-t
            if first is None: first=last
        time.sleep(.01)
    return seen,most,first,last
