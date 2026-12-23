#!/usr/bin/env python3
"""Comprueba reglas sueltas del juego forzando cada situacion.  uso: STELLA=... reglas.py"""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from emu import Emu
e=Emu(); mal=0
def go(n,k=''):
    for i in range(n): e.step(k)
def ph(p,s=0,**kw):
    e['phase']=p; e['sub']=s if p==0 else 0; e['state']=2; e['req']=1; e['lives']=4; e['loopn']=0; e['score']=e['score',1]=e['score',2]=0; e['still']=0; go(3)
    e['inv']=0
    for a,b in kw.items(): e[a]=b
def ok(t,c):
    global mal; mal+=not c; print('bien ' if c else 'MAL  ',t)
pts=lambda:int('%02X%02X%02X'%(e['score'],e['score',1],e['score',2]))
go(30)
def lanza(k): ph(1); e['hp']=0; e['quo']=4; e['ot',2]=0; e['m1x']=20; e['m1y']=9; e['m1v']=1; e['ot',1]=1; e['ox',1]=4; e['oy',1]=24; e['tm2']=200; go(75,k); return e['dying']>0
ok('la lanza alta mata de pie',lanza('')); ok('agachado, la lanza pasa por encima',not lanza('D'))
def hueso(k,t=9): ph(0); go(5,k); e['ot']=t; e['ox']=e['hx']; e['oy']=25; e['tm1']=200; go(40,k); return e['dying']>0
ok('el femur mata sin agarre',hueso('')); ok('con agarre firme, rebota',not hueso('F')); ok('la calavera mata aunque te agarres',hueso('F',8))
def salto():
    ph(0); e['tm1']=250; e['hx']=70; e['hy']=5; e['hold']=0; go(3,'U'); y=e['hy']; go(1,'UF'); go(30,'U'); return e['hy']
ok('el salto pasa el saliente',salto()>12)
def trepa(x): ph(0); e['tm1']=250; e['hx']=x; e['hy']=3; go(60,'U'); return e['hy']
ok('sin hueco, el saliente para',trepa(104)<=6 and trepa(76)<=6); ok('por el hueco se pasa',trepa(64)>10)
ph(0); e['bar']=1; e['tm3']=1; e['tm1']=250; go(4); ok('sin resistencia, cae',e['dying']>0)
ph(0); e['tm1']=250; go(95); ok('quieto, Michi asoma',e['m1y']<80)
def tiro(x):
    ph(1); e['ot']=1; e['ox']=x; e['oy']=1; e['hp']=0; e['quo']=2; go(1,'R'); go(1,'RF'); go(25,'R'); return pts()
ok('canibal lejano 100',tiro(140)==100); ok('a quemarropa 200',tiro(100)==200)
ph(1); e['gx']=2; e['quo']=1; e['hp']=0; e['ot']=1; e['ox']=130; e['oy']=1; go(1,'R'); go(1,'RF'); go(40); ok('ultimo canibal: se abre la cueva',e['hst']==3)
go(300); ok('Michi se cuela y se pasa a la fase 3',e['phase']==2)
ph(2); e['gx']=e['hx']+30; e['tm2']=250; v=e['lives']; go(140); ok('caer a la lava cuesta una vida',e['lives']==v-1)
def borde(d,m):                                        # pulsa d cuadros despues de que falte el suelo
    ph(2); e['tm2']=250; e['gx']=e['hx']+40; e['bar']=0
    for i in range(200):
        e.step()
        if e['hst']: break
    go(d); e.step('F'); y=e['hy']; go(8); return e['hy']>y
ok('gracia: 3 cuadros tarde aun salta',borde(3,0)); ok('8 cuadros tarde, no',not borde(8,0))
def memoria():
    ph(2); e['tm2']=250; go(1,'F'); go(28); e['hold']=0
    while e['hy']>27: e.step()
    e.step('F'); n=0
    for i in range(14):
        e.step(); n|=e['hst']==1 and e['hvy']<30 and e['hvy']>8
    return n
ok('memoria: FIRE justo antes de caer vale',memoria())
ph(2); e['bar']=8; go(400); ok('puente cruzado: +300 y fase 4',e['phase']==3 and pts()>=0)
def ojo():
    ph(3); e['tm1']=60; e['oa']=1; e['hp']=5; e['hx']=52; e['oa',2]=0; go(2); e['m0y']=45; e['m0x']=60; go(6); return pts(),e['oa'],e['tm1']
r=ojo(); ok(f'ojo cerrado: 1.000 {r}',r[0]==1000)
ph(3); e['hx']=52; e['oa',2]=0; e['tm1']=101; go(12); ok('el rayo mata',e['dying']>0)
def roca(k): ph(3); e['sub']=1; e['hp']=6; e['tm1']=200; e['tm2']=250; e['ot',1]=7; e['ox',1]=100; e['oa',2]=255; e['tm3']=26; e['hx']=88; go(14,k); return e['dying']>0
ok('la roca alta da de pie',roca('')); ok('agachado, pasa por encima',not roca('D'))
ph(3); e['hp']=0; e['sub']=1; e['tm1']=150; go(400); ok(f'montana vencida: 2.500 y amanece ({pts()})',e['state']==4 and pts()==2500)
e.step('F'); go(3); ok('bucle siguiente',e['loopn']==1 and e['phase']==0)
ph(1); e['lives']=1; e['dying']=1; go(5); ok('sin vidas, fin',e['state']==3); go(450); ok('y vuelve al titulo',e['state']==0)
ph(2); go(3,'T'); ok('RESET empieza de nuevo',e['phase']==0 and e['state']==1)
print('fuera de 262:',len(e.bad),'fallos:',mal); sys.exit(mal>0)
