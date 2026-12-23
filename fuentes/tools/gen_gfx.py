#!/usr/bin/env python3
"""Genera gfx.asm y tablas.asm (banco 1) y tipos.asm (constantes para los dos bancos).
Sprites en ASCII, de arriba abajo; cada fila = 2 lineas de pantalla y UN color (regla del TIA).
Escenarios: fondo = roca (un color por zona); playfield = lo oscuro (cielo, cueva, ojos, boca), con color por fila."""
import random
HA,SK,BL,PA,BO,GU=0x26,0x3E,0x86,0x24,0x0C,0x0A      # sombrero, piel, camisa, pantalon, botas, escopeta
W,SI,RD,DR,CS,OR,YE,GR,MI,OJ=0x0E,0x0A,0x42,0x44,0x3A,0x28,0x1E,0x06,0x0C,0x9C    # MI: Michi plateado; OJ: sus ojos
def S(txt):
    o=[]
    for l in txt.strip('\n').split('\n'):
        a,c=l.rsplit(None,1); a=a.strip(); assert len(a)==8,(l,)
        o.append((int(''.join('0' if x=='.' else '1' for x in a),2),eval(c)))
    assert len(o)==10,(txt,len(o)); return o
def P(rows,cols): return S('\n'.join(a+' '+c for a,c in zip(rows.split(),cols.split())))
CG='HA HA SK BL GU BL BL PA PA BO'; CN='HA HA SK BL SK BL BL PA PA BO'; CD='HA HA HA HA HA HA SK GU PA BO'; CX='DR RD DR RD RD DR RD RD DR RD'
P0=[('H_A',P('..####.. .######. ..###... ..####.. .####### .##.#... ..####.. ..##.##. ..#..##. .##..##.',CG)),
('H_D',P('........ ........ ........ ........ ..####.. .######. ..###... .####### .######. .##..##.',CD)),
('H_CL',P('..####.. .######. #.####.. #.####.# ########  ..####.# ..####.. .##.##.. .#...##. ......#.',CN)),
('H_CJ',P('#.####.# #.####.# #.####.# ########  .######. ..####.. ..####.. ..##.##. ..#...#. ..#...#.',CN)),
('H_RA',P('..####.. .######. ..###... ..####.. .#.###.# #..##.#. ..####.. ..##.##. .##...## .#.....#',CN)),
('H_RB',P('..####.. .######. ..###... ..####.. ..####.. ..####.. ..####.. ...##... ..###... ...##...',CN)),
('H_RJ',P('..####.. .######. ..###..# ..#####. .#.##... #..##... ..#####. .##...## ##...... #.......',CN)),
('H_UA',P('..####.# .######. ..###..# ..####.# .####### .######. ..####.. ..##.##. .##...#. .#....##',CG)),
('H_UB',P('..####.# .######. ..###..# ..####.# .####### .######. ..####.. ...##... ..###... ...##...',CG)),
('H_X',P('#..##..# .#.##.#. ..####.. #.####.# .######. ..####.. .#####.. #.####.# ..#..#.. .#....#.',CX))]
Z2='\n........ W\n........ W'
def low(t): return S('\n'.join(['........ W']*2)+'\n'+t.strip('\n'))
P1=[('CANA',S("""
#..##..# RD
.#.##.#. OR
.######. W
.#.##.#. W
..####.. W
.######. CS
#.####.# CS
..####.. RD
..#..##. CS
.##..... CS""")),('CANB',S("""
#..##..# RD
.#.##.#. OR
.######. W
.#.##.#. W
..####.. W
.######. CS
#.####.# CS
..####.. RD
.##..#.. CS
.....##. CS""")),('CANT',S("""
#..##..# RD
##.##.## OR
#.####.# W
#.#..#.# W
#.####.# W
.######. CS
..####.. CS
..####.. RD
..#..#.. CS
.##..##. CS""")),('CATA',S("""
........ W
........ W
...#...# 0x0A
...##### MI
....#.#. OJ
#..##### W
#..####. 0x0A
.######. MI
.######. 0x0A
.#.##.#. W""")),('EYES',S("""
........ W
........ W
........ W
........ W
#......# MI
##....## MI
........ W
.##..##. OJ
.##..##. OJ
........ W""")),('OJO',S("""
..####.. YE
.######. YE
###..### YE
##....## YE
##.##.## DR
##.##.## DR
##....## YE
###..### YE
.######. 0x1A
..####.. 0x18""")),('GARG',S("""
..####.. 0x34
.######. 0x36
.######. 0x38
########  0x3A
###..### 0x3A
###..### 0x3A
########  0x38
.######. 0x36
..####.. 0x34
...##... 0x32""")),('ROCA',low("""
..####.. 0x2A
.##.###. 0x28
######.# 0x28
#.###### 0x26
######## 0x26
##.###.# 0x24
.######. 0x24
..#.##.. 0x22""")),('ROCB',low("""
..##.#.. 0x2A
.######. 0x28
#.###.## 0x28
######## 0x26
######.# 0x26
#.###### 0x24
.###.##. 0x24
..####.. 0x22""")),('CALA',low("""
.######. W
######## W
#..##..# W
#..##..# W
###..### W
.######. 0x0C
.#.##.#. 0x0C
.#.##.#. 0x0A""")),('FEMA',low("""
.##..... W
###..... W
.###.... W
...##... 0x0C
...##... 0x0C
....###. W
.....### W
.....##. W""")),('FEMB',low("""
.....##. W
.....### W
....###. W
...##... 0x0C
...##... 0x0C
.###.... W
###..... W
.##..... W""")),('BOOM',low("""
#..#..#. RD
.#.##.#. OR
..####.. YE
###..### W
.##..##. W
..####.. YE
.#.##.#. OR
#..#..#. RD""")),('NUL',S('\n'.join(['........ W']*10)))]
# tipos de objeto de P1: (nombre, grafico, salto de animacion, NUSIZ1)
TY=[('NADA','NUL',0,0),('CAN','CANA',10,0),('CANT','CANT',0,0),('CAT','CATA',0,0),('OJOS','EYES',0,0),('OJO','OJO',0,5),
 ('GARG','GARG',0,5),('ROCA','ROCA',10,0),('CALA','CALA',0,0),('FEM','FEMA',10,0),('BOOM','BOOM',0,0),('BOOM2','BOOM',0,5)]
# ------------------------------------------------------- columnas de playfield. c = 0..15: PF1 (0-7) y PF2 (8-15), de fuera al centro
random.seed(7)
def pf1(f): return sum(128>>c for c in range(8) if f(c))
def pf2(f): return sum(1<<(c-8) for c in range(8,16) if f(c))
def col(n,f,g): return [g(lambda c,r=r:f(r,c)) for r in range(n)]
J=[random.choice([0,0,1,1,2]) for _ in range(40)]
edge=lambda r:1+r*3//95+J[r//4%40]                          # pared de la fase 1: borde mellado
E1=col(96,lambda r,c:c<edge(r),pf1)
def cueva(r,c):
    if r<=41: return c>=(9 if r<8 else 10 if r<24 else 11 if r<34 else 12 if r<38 else 13 if r<40 else 14)
    if 46<=r<=50: return c in(11,13,15)                     # calavera tallada sobre la entrada
    if 53<=r<=57: return c==15
    if 59<=r<=67: return 10<=c<=13 and not(r in(59,67) and c in(10,13))
    if r>=70: return c<=(r-70)//2-1
    return (r,c) in GRIETAS
GRIETAS={(62,3),(61,3),(60,4),(59,4),(58,4),(57,5),(56,5),(55,4),(54,4),(36,6),(35,6),(34,5),(33,5),(32,6),(31,7),(30,7),(48,2),(47,2),(46,1),(45,1),(65,6),(64,7),(63,7)}
def cara(r,c,abierta=False):
    if r>=64: w=3+(r-64)*7/15
    elif r>=40: w=1.2+(r-40)*2/24
    else: w=1.2
    if c<w+(J[r//3%40]-1)*.6: return True
    if 50<=r<=63: return 7<=c<=12 and r<=63-(c-7)*1.3 and not(r<52 and c in(7,12))
    if 45<=r<=48: return c==14
    if 21<=r<=41:
        if abierta:
            if c<3 or (r>39 or r<22) and c<5: return False
            if r>=36: return not((c-3)%4!=3 and (r-35)>=2*abs((c-3)%4-1)+1 or r==41)
            if r<=26: return not((c-1)%4!=3 and (27-r)>=2*abs((c-1)%4-1)+1)
            return True
        if c<4: return False
        if r in(30,31): return True
        if 32<=r<=36: return c%2==0 
        if 25<=r<=29: return c%2==1
    return False
def lava3(r,c): return r>=62 and (79-r)<[9,5,2,7,12,6,3,1,4,8,14,9,5,2,6,3][c]      # estalactitas (se repite, no se refleja)
E2=col(80,cueva,pf1); 
c3=lambda r,c:lava3(r,c)
# en repeticion, PF2 va de izquierda a derecha con D0 primero: vale la misma funcion
E4=col(80,cara,pf1)
A1=E1+E2+E4; PF1off=dict(P1=0,P2=96,P4=176); assert len(A1)==256
F2=col(80,cueva,pf2); F4=col(80,cara,pf2); FO=col(80,lambda r,c:cara(r,c,True),pf2)[20:45]
F3=[pf2(lambda c,r=r:lava3(r,c)) for r in range(80)][58:]
A2=F2+F4+FO+[0]*3+F3; O2,O4,OO,O3,OZ=0,80,160-20,188-58,213   # los ceros del final hacen de zona lisa
A2+= [0]*(256-len(A2)); assert len(A2)==256,len(A2)
cielo=([0x20]*5+[0x22,0x20,0x22,0x22,0x32,0x22,0x32,0x32,0x32,0x42,0x32,0x42,0x42,0x42,0x40]+[0x40]*6+[0x52,0x40,0x52,0x40]+[0x52]*8+[0x50,0x52]+[0x50]*8
  +[0x62,0x50,0x62,0x50]+[0x60]*10+[0x70,0x60,0x70]+[0x70]*10+[0x80,0x70,0x80]+[0x80]*30)[:96]
losa=([0x04]*4+[0x02]*1+[0x06]*4+[0x02])*4+[0x04]*2+[0]*38
fuego=[0]*21+[0x42,0x42,0x40,0x40,0x40,0x40,0,0,0,0,0,0,0,0,0x40,0x40,0x40,0x40,0x42,0x42]+[0]*23+[0x40,0x40,0x42,0x40,0x42,0x42,0x52,0x42,0x52,0x52,0x50,0x60,0x50,0x60,0x60,0x60]
assert len(cielo)==96 and len(losa)==80 and len(fuego)==80,(len(cielo),len(losa),len(fuego))
A3=cielo+losa+fuego
# ------------------------------------------------------- escenarios: (color de suelo, color puente, [(zend, FP0, FP1, FP2, fondo sig, base PF2, kernel)], fondo inicial, base PF2 inicial)
ZH=5
lay=[]
GAPS=[[48,72,40,60,0],[60,40,72,48,0],[72,48,60,40,0]]          # hueco de cada saliente, de arriba abajo
ROCK=[[0xF2,0xF2,0xF2,0x22,0x22],[0x26,0x26,0xF4,0xF4,0xF2],[0x08,0x08,0x06,0x06,0xF6]]
for s in range(3):
    zs=[]
    for i,z in enumerate([64,48,32,16,0]):
        a=(GAPS[s][i]-16)//4; f=lambda c:not(a<=c<a+4) if i<4 else True
        zs.append((z,0xF0,pf1(f),pf2(f),ROCK[s][min(i+1,4)],OZ-([64,48,32,16,0]+[0])[i+1],'KRow'))
    lay.append((0,cielo[8*s],zs,ROCK[s][0],OZ-64))
cv=lambda r:(pf1(lambda c:cueva(r,c)),pf2(lambda c:cueva(r,c)))
lay.append((0,0,[(23,0xF0,0xF0,cv(22)[1],0xF0,O2,'KRow'),(0,0xF0,0xFF,0xFF,0,O2,'KRow')],0xF2,O2))
lay.append((0x26,0,[(58,0xF0,0xFF,0xFF,0x40,OZ-24,'KRow'),(24,0,0,0,0x40,OZ-0,'BRow')],0x00,O3))
fa=lambda r,ab=False:(pf1(lambda c:cara(r,c,ab)),pf2(lambda c:cara(r,c,ab)))
for ab in(0,0,1):
    a,b=fa(43); lay.append((0,0,[(44,0xF0,a,b,0x22,OO if ab else O4,'KRow'),(20,0xF0,0xFF,0xFF,0x04,OZ,'KRow'),(0,0xF0,0xFF,0xFF,0,OZ,'KRow')],0x24,O4))
# ------------------------------------------------------- salida
o=["; Generado por tools/gen_gfx.py: no editar a mano"]
hx=lambda b:",".join(v if isinstance(v,str) else f"${int(v)&255:02X}" for v in b)
def _db(n,b):
    b=list(b); o.append(n)
    for i in range(0,len(b),16): o.append("        .byte "+hx(b[i:i+16]))
C=[[] for _ in range(7)]; LO=[]
def ent(*v): [C[i].append(x) for i,x in enumerate(v)]
for cf,cz,zs,b0,p0 in lay:
    ent(82,0,0,0,b0,p0,'<KRow'); LO.append(len(C[0]))
    for z,f0,f1,f2,b,p,k in zs: ent(z,f0,f1,f2,b,p,'<'+k)
print("entradas de zona",len(C[0]))
o0={};d0=[];a=72; cl=[]; ci=[]
for nm,s in P0:
    o0[nm]=a; d0+=[x for x,c in s[::-1]]; a+=10
    c=[c for x,c in s[::-1]]
    if c not in cl: cl.append(c)
    ci.append(cl.index(c))
base=a; cdat=[x for c in cl for x in c]; assert base+len(cdat)<=256,base+len(cdat)
o1={};d1=[];a=80
for nm,s in P1: o1[nm]=a; d1+=s[::-1]; a+=10
assert a<=256
print("P0",base+len(cdat),"P1",a)
T={}
def tb(n,v): T[n]=list(v)
for n,v in zip("ZEND FP0 FP1 FP2 ZBK ZPR ZKV".split(),C): tb(n,v)
tb("LAYO",LO);tb("LCF",[l[0] for l in lay]);tb("LCZ",[l[1] for l in lay]);tb("LNZ",[len(l[2]) for l in lay])
tb("LPF",[0,8,16,96,96,176,176,176])                      # la fase 3 toma las grietas de la 2
tb("LPC",[0,8,16,96,176,176,176,176])
tb("TYG",[o1[t[1]] for t in TY]);tb("TYA",[t[2] for t in TY]);tb("TYN",[t[3] for t in TY])
# tablones: periodo de 16 pixeles, 3 de madera y 1 de aire
pl=lambda k,i:(i+k)%4!=3
tb("LP0",[sum(16<<i for i in range(4) if pl(k,i)) for k in range(4)]+[0xF0,0])
tb("LP1",[sum(128>>i for i in range(8) if pl(k,i)) for k in range(4)]+[0xFF,0])
tb("LP2",[sum(1<<i for i in range(8) if pl(k,i)) for k in range(4)]+[0xFF,0])
tb("BCO",[0x28]*4+[0x22,0])
tb("BRW",[5]*17+[4,5,0,0,0]); tb("GAPM",[0]*16+[255]*6)
tb("LavC",[0x44,0x44,0x46,0x38,0x3A,0x2A,0x1C,0x1E,0x1C,0x2A,0x3A,0x38,0x46,0x44,0x42,0x42])
F=["###|# #|# #|# #|###"," # |## | # | # |###","###|  #|###|#  |###","###|  #| ##|  #|###","# #|# #|###|  #|  #","###|#  |###|  #|###","###|#  |###|# #|###","###|  #|  #| # | # ","###|# #|###|# #|###","###|# #|###|  #|###"]
tb("DIGITS",[int(r.replace('#','1').replace(' ','0'),2)<<3 for q in F for r in q.split('|')[::-1]])
tb("ICOH",[0xFF,0x7E,0x18,0x3C,0x7E,0xFF,0x3C,0x3C]);tb("ICOM",[0x3C,0x7E,0xE7,0xFF,0xDB,0xFF,0xE7,0xC3])
tb("BARM",[0]+[(0xFF<<(8-k))&255 for k in range(1,9)])
tb("P0GT",list(o0.values()));tb("P0CT",[base+10*i for i in ci])
def fill(room):
    for n in sorted(T,key=lambda n:-len(T[n])):
        if len(T[n])<=room: v=T.pop(n); _db(n,v); room-=len(v)
    return room
def page(name,data,off):
    o.append("        ALIGN 256"); o.append(name); r=fill(off); o.append(f"        ds {name}+{off}-*"); _db(name+"D",data); return r,fill(256-off-len(data))
print("huecos",page("P0S_G",d0+cdat,72),page("P1S_G",[g for g,c in d1],80),page("P1S_C",[c for g,c in d1],80))
o.append("        ALIGN 256"); _db("PF1P",A1)
o.append("        ALIGN 256"); _db("PF2P",A2)
o.append("        ALIGN 256"); _db("PFC",A3)
rest=["; Generado por tools/gen_gfx.py: tablas sueltas"]; pag,o=o,rest
for n in sorted(T,key=lambda n:-len(T[n])):
    v=T.pop(n); o.append(f'        IF ((. & $FF) + {len(v)}) > 256\n        ALIGN 256\n        ENDIF'); _db(n,v)
open('tablas.asm','w').write("\n".join(o)+"\n"); open('gfx.asm','w').write("\n".join(pag)+"\n")
c=["; Generado por tools/gen_gfx.py"]
c+=[f"{k} = {i}" for i,k in enumerate(o0)]+[f"T_{t[0]} = {i}" for i,t in enumerate(TY)]
open("huecos.asm","w").write("; Generado por tools/gen_gfx.py: hueco de cada saliente, de abajo arriba\nGapT    .byte "+",".join(str(g[4-i] if i else 0) for g in GAPS for i in range(5))+"\n")
open('tipos.asm','w').write("\n".join(c)+"\n")
