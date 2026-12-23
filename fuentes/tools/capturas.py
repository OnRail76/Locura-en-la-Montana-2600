#!/usr/bin/env python3
"""Capturas de cada pantalla, con cada situacion preparada en la RAM.  uso: STELLA=... capturas.py carpeta"""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from emu import Emu
out=os.path.abspath(sys.argv[1]); os.makedirs(out,exist_ok=True); e=Emu(); L=[]
def viva(): e['inv']=0; e['dying']=0
def go(n,k='',v=False):
    for i in range(n):
        if v: viva()
        e.step(k)
def sh(n,k=''): e.step(k,shot=True); e.shot(None,(5,3)).save(f'{out}/{n}.png'); L.append(n)
def ph(p,s=0,sc='000000',**kw):
    e['phase']=p; e['sub']=s if p==0 else 0; e['loopn']=0; e['state']=2; e['req']=1; e['lives']=4; go(3)
    if p: e['sub']=s
    for i in range(3): e['score',i]=int(sc[2*i:2*i+2],16)
    e['still']=0
    for a,b in kw.items(): e[a]=b
    viva()
def obj(j,t,x,y,a=0): e['ot',j]=t; e['ox',j]=x; e['oy',j]=y&255; e['oa',j]=a
def intro(p,n): e['phase']=p; e['state']=1; e['stmr']=100; go(5); sh(n)
CAN,CANT,CAT,OJOS,OJO,GARG,ROCA,CALA,FEM,BOOM=range(1,11)
go(20)
while e['frame']&0x40: go(1)
go(4); sh('01_titulo'); go(64); sh('02_titulo_modo'); e.step('F'); go(120); sh('03_fase1')
# --- fase 1
ph(0,0); go(3); e['hx']=64; e['hy']=24; obj(0,CALA,98,50); obj(1,FEM,60,68); e['tm1']=14; e['m0x']=92; go(6,'U',True); sh('04_ascenso1','U')
ph(0,1,'000250'); e['hx']=96; e['hy']=40; obj(0,FEM,60,26); obj(1,CALA,110,66); e['tm1']=200; go(6,'U',True); sh('05_ascenso2','U')
ph(0,2,'000500'); e['hx']=48; e['hy']=55; obj(0,CALA,84,60); obj(1,FEM,108,18); e['tm1']=200; e['bar']=3; go(6,'R',True); sh('06_ascenso3','R')
ph(0,1,'000250'); e['hx']=70; e['hy']=20; obj(0,FEM,72,38); e['tm1']=200; go(1); go(9,'F',True); sh('07_agarre','F')
ph(0,0); e['hx']=100; e['hy']=5; e['tm1']=200; e['hold']=0; go(1,'U',True); go(1,'UF',True); go(9,'U',True); sh('08_salto','U')
ph(0,0); e['tm1']=250; obj(0,CALA,110,60); go(93,'',True); sh('09_algo_asoma')
ph(0,2,'000500'); e['hx']=80; e['hy']=36; obj(0,CALA,80,50); e['tm1']=200; go(3)
for i in range(60):
    if e['dying']: break
    go(1)
go(8); sh('10_caida')
# --- fase 2
intro(1,'11_fase2')
ph(1,0,'001450',quo=3,hp=1); obj(0,CAN,118,1); obj(1,CAN,18,24); e['tm2']=90; e['tm1']=200; go(1,'R',True); go(6,'RF',True); sh('12_emboscada','R')
ph(1,0,'001650',quo=2,hp=0); obj(1,CANT,18,24); e['tm2']=12; e['m1x']=66; e['m1y']=9; e['m1v']=1; obj(0,CAN,134,1); go(5,'D',True); sh('13_lanza','D')
ph(1,0,'001650',quo=2,hp=0); obj(0,CAN,96,1); obj(1,CAN,138,24); e['tm2']=90; go(1,'R',True); go(3,'RF',True); go(3,'R',True); sh('14_quemarropa','R')
ph(1,0,'002450',hst=3,tm3=0); e['quo']=0; e['bar']=0; go(44); sh('15_se_abre'); go(60); sh('16_michi'); go(82); sh('17_ojos'); go(40); sh('18_entra')
# --- fase 3
intro(2,'19_fase3')
ph(2,0,'002450',bar=2); e['tm2']=250; e['gx']=e['hx']+46; go(4,'',True); go(1,'F',True); go(13,'',True); sh('20_puente')
ph(2,0,'002750',bar=4); e['tm1']=250; e['hx']=44; obj(0,CANT,48,61,2); go(1,'',True); go(20,'R',True); sh('21_femur','R')
ph(2,0,'002750',bar=4); e['tm1']=250; e['hx']=40; obj(0,CANT,46,61,30); go(9,'',True); sh('22_aviso')
ph(2,0,'002900',bar=5); e['tm1']=250; e['tm2']=250; e['gx']=e['hx']+30; e['hst']=1; e['hvy']=0xF6; e['hy']=17; go(5); sh('23_a_la_lava')
ph(2,0,'003500',bar=8); go(60,'',True); sh('24_final_puente')
# --- fase 4
intro(3,'25_fase4')
ph(3,0,'003800',hp=8); go(1); e['tm2']=250; e['oa',2]=0; e['tm1']=128; e['hx']=52; go(1,'F',True); go(7,'',True); sh('26_ojo')
ph(3,0,'003800',hp=7); go(1); e['tm2']=250; e['oa',2]=0; e['tm1']=102; e['hx']=84; go(12,'R',True); sh('27_rayo','R')
ph(3,0,'003800',hp=4); go(1); e['oa',2]=1; e['oa']=0; e['tm1']=178; e['tm2']=250; e['bly']=40; e['blx']=70; e['hx']=88; go(8,'R',True); sh('28_tuerto','R')
ph(3,1,'005800',hp=5); go(1); e['tm2']=250; e['tm1']=1; e['hx']=70; go(3,'',True); obj(1,ROCA,60,11,0); e['tm3']=24; go(8,'F',True); sh('29_boca','F')
ph(3,1,'005800',hp=3); go(1); e['tm2']=250; e['tm1']=1; e['hx']=94; go(3,'',True); obj(1,ROCA,86,11,0); e['tm3']=26; go(6,'D',True); sh('30_agachado','D')
ph(3,2,'005800'); e['las']=0; e['hp']=0; e['tm1']=140; go(12); sh('31_agonia'); e['score',1]=0x83; e['tm1']=2; go(60); sh('32_amanece')
e['state']=3; e['stmr']=60; go(5); sh('33_game_over')
ph(3,0,'003800',hp=8); go(1,'b'); e['oa',2]=1; e['tm1']=120; e['tm2']=250; e['hx']=60; go(10,'b',True); sh('34_blanco_y_negro','b')
print(len(L),'capturas; fuera de 262:',len(e.bad),e.bad[:5])
if len(sys.argv)>2:
    from PIL import Image
    im=[Image.open(f'{out}/{x}.png') for x in L]; w,h=[v*2//5 for v in im[0].size]
    o=Image.new('RGB',((w+8)*6,(h+8)*6),(60,60,60))
    for i,m in enumerate(im): o.paste(m.resize((w,h)),(i%6*(w+8),i//6*(h+8)))
    o.save(sys.argv[2])
