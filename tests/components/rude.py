import socket,os,time,sys
A=os.environ['XDG_RUNTIME_DIR']+'/marrow-components.sock'
def c():
    s=socket.socket(socket.AF_UNIX); s.connect(A); s.settimeout(1); return s
def ans(s):
    try: return s.recv(4096)
    except (TimeoutError,ConnectionError) as e: return type(e).__name__.encode()
def ok(n,g,w): print(('PASS ' if g==w else 'FAIL ')+n+('' if g==w else f': got {g!r} want {w!r}'),flush=True)
def hello(n):
    s=c()
    try: s.sendall(f'hello\t1\t{n}\tT {n}\tdrop\n'.encode())
    except OSError: pass # one too many is hung up on at once
    return s
s=c(); s.sendall(b'GET / HTTP/1.1\r\n\r\n'); ok('no hello',ans(s),b'refused\tSay hello first.\n'); ok('then hung up',ans(s),b'')
s=c(); s.sendall(b'hello\t1\tquit\n'); ok('a word of marrow\'s own',ans(s).split(b'\t')[0],b'refused')
s=c(); s.sendall(b'hello\t9\tx\n'); ok('another version',ans(s).split(b'\t')[0],b'refused')
a=hello('a'); ok('welcome',ans(a),b'welcome\t1\n'); b=hello('a'); ok('twice',ans(b).split(b'\t')[0],b'refused')
a.sendall(b'begin\nrow\tx\tghost\tName\ndance\nend\n'); time.sleep(.2); ok('says what is wrong',ans(a).count(b'error'),2)
a.sendall(b'begin\n'+b'row\t\xff\xfe\t\t\xc3\x28\x00\x07\t\t7\n'+b'level\t\t\t99999999999\nlevel\tz\t\t-5\n'+b'text\t'+b'W'*60000+b'\nend\n'); time.sleep(.3)
os.system(os.environ['MARROW']+' a; sleep .5; grim -o T1 '+os.environ['OUT']+'/odd.png')
a.sendall(b'begin\n'+b'row\tq\t\tmany\n'*5000+b'end\n'); time.sleep(.5); os.system('grim -o T1 '+os.environ['OUT']+'/many.png'); ok('too much is said once',ans(a).count(b'error'),1)
for part in (b'beg',b'in\nti',b'tle\tSplit',b' line\tmore\nen',b'd\n'): a.sendall(part); time.sleep(.05)
time.sleep(.3); os.system('grim -o T1 '+os.environ['OUT']+'/split.png')
ok('still there',ans(a) in(b'TimeoutError',b'open\n'),True)
d=hello('d'); ans(d); d.sendall(b'x'*200000); time.sleep(.3); ok('an endless line is cut off',ans(d) in(b'',b'ConnectionResetError'),True)
e=hello('e'); ans(e); t=time.time(); n=0
try:
    while time.time()-t<4: e.sendall(b'nonsense\n'*500); n+=500
except OSError: pass
ok('one that never listens is cut off',time.time()-t<3.5,True)
many=[hello(f'm{i}') for i in range(20)]; time.sleep(.4); got=[ans(m) for m in many]; ok('sixteen at most',sum(g==b'welcome\t1\n' for g in got),15)
os.system('grim -o T1 '+os.environ['OUT']+'/crowd.png')
[m.close() for m in many]; time.sleep(.3)
f=hello('f'); ok('room again',ans(f),b'welcome\t1\n')
