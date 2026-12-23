#!/usr/bin/env python3
"""Jugador torpe: el bot sin ensayar, con reflejos lentos y despistes. Mide muertes y segundos por fase.
uso: STELLA=... humano.py bucle vueltas semilla [cuadros de reflejo]"""
import sys,os,random,collections; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from emu import Emu; import bot
class Previsto:                                            # sabe donde estara cuando lleguen sus pulsaciones
    def __init__(s,e,q): s.e,s.q=e,q
    def __getitem__(s,n):
        v=s.e[n]
        if n=='hx' and s.e['phase']!=1: v=round(v+sum(('R' in k)-('L' in k) for k in s.q)*(.75 if s.e['phase']==0 else 1))
        if n=='hy' and s.e['phase']==0: v=round(v+sum(('U' in k)*.5-('D' in k) for k in s.q))
        return v
L,V,S=map(int,sys.argv[1:4]); R=int(sys.argv[4]) if len(sys.argv)>4 else 12; random.seed(S); bot.R=R
e=Emu(); q=collections.deque(['']*R); M=collections.Counter(); T=collections.Counter(); W=collections.Counter(); C=collections.Counter()
for i in range(60): e.step()
for i in range(S*7): e.step()
for v in range(V):
    for p in range(4):
        e['phase']=p; e['sub']=0; e['loopn']=L; e['state']=2; e['req']=1; e['lives']=5; e['hst']=0; e['oa',2]=0
        for i in range(4): e.step()
        C[p]+=1; dist=0
        for i in range(60*150):
            if e['phase']!=p or e['state']!=2: break
            e['lives']=5
            if dist: dist-=1; k=''
            else:
                k=bot.keys(Previsto(e,q),i); dist=random.randrange(10,30) if random.random()<.004 else 0
            q.append(k); d0=e['dying']; pre=(e['sub'],e['las'],e['hst'],e['bar'] if p==0 else 0,[(e['ot',j],e['ox',j]-e['hx'],e['oy',j]) for j in range(3)])
            ks=q.popleft()
            if 'F' in ks and p in(0,2) and 'F' in q[0]: pass
            e.step(ks); T[p]+=1
            if e['dying'] and not d0:
                M[p]+=1
                c='rayo' if p==3 and e['las'] else 'lava' if p==2 and e['hy']<17 else 'lanza' if p==1 and abs(e['m1x']-80)<16 and e['m1y']<150 else 'agotado' if p==0 and pre[3]<=1 else 'golpe'
                W[p,c]+=1
        else: W[p,'atascado']+=1
print(f'bucle {L+1} reflejos {R}:',' | '.join(f'F{p+1} {M[p]/C[p]:.1f} muertes {T[p]/60/C[p]:.0f}s' for p in range(4)),dict(W),'mal' if e.bad else '')
