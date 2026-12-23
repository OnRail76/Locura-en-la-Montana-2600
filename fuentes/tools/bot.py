"""Jugador automatico: lee la RAM y devuelve los mandos de cada cuadro."""
GAPS=[[48,72,40,60],[60,40,72,48],[72,48,60,40]]          # de arriba abajo, como en gen_gfx.py
OFF=150
LADO=('L',-99)
R=0                                                       # cuadros de reflejo que debe adelantar
def sg(v): return v-256 if v>200 else v
def f1(e,i):
    hx,hy=e['hx'],e['hy']
    if e['hst'] or e['spr']: return ''
    n=(hy+10)//16                                          # saliente que toca: 0 = el de abajo
    if n<4:
        g=GAPS[e['sub']][3-n]; c=[g+4,156-g-8]; t=min(c,key=lambda x:abs(x-hx))
    else: t=hx
    k='' if abs(t-hx)<2 else 'R' if t>hx else 'L'
    lim=16*(n+1)-12
    if not k or hy<lim: k+='U'
    vis=lambda x:hy+11>=16 and (hy+11)%16<3                # cabeza en el hueco: de lado no hay sitio
    v=[.75,.875,1.125,1.375][e['loopn']]
    for j in range(4):
        if j==3: t,ox,oy=(8,e['m0x'],79+v*e['tm1']) if e['m0y']<150 else (0,0,0)
        else: t,ox,oy=e['ot',j],e['ox',j],sg(e['oy',j])
        if t in(8,9):
            dx=ox-hx; dy=oy-hy
            if abs(dx)<13+(4 if t==9 else 0) and -4<dy<24+(R+10)*v:
                if vis(0): return 'D'
                
                global LADO                                # elige lado una vez y lo mantiene
                if i-LADO[1]>25 or i<LADO[1]: LADO=('L' if dx>0 and hx>47 or dx<=0 and hx>105 else 'R',i)
                LADO=(LADO[0],i); return LADO[0]
            if k.endswith('U') and abs(dx)<16 and 0<dy<40+R*v: k=k[:-1]      # espera a que pase
    return k
def f2(e,i):
    if e['hst']==3: return ''
    if e['m1y']<OFF:
        d=e['m1x']-80; 
        if abs(d)<34+R*2: return 'D'
    if e['ot'] in(1,2):
        k='R' if e['ox']>76 else 'L'; return k+('F' if i%4<2 and e['oy']<4 else '')
    if e['ot',1]: return 'R' if e['ox',1]>76 else 'L'
    return ''
def f3(e,i):
    hx=e['hx']; k=''; gx=e['gx']-32 if e['gx'] else 999
    sp=[1.25,1.75,2.25,2.75][e['loopn']]
    if -4+R*sp<gx-(hx+4)<(4+R)*sp: k='F'
    if e['ot',1]==9:
        d=e['ox',1]-hx
        if abs(d)<13: return k+('L' if d>0 and hx>20 else 'R')
    if e['ot']==2 and abs(e['ox']-hx)<12: return k+('R' if hx<60 else 'L')
    return k+('L' if hx>44 else 'R' if hx<36 else '')
def f4(e,i):
    hx=e['hx']; 
    if e['hp']==0: return ''
    if e['bly']<40 and -6<e['blx']-4-hx<14: return 'L' if e['blx']-4>=hx+3 and hx>24 else 'R'
    if e['ot',1]==7:
        d=e['ox',1]-hx
        if abs(d)<18: return 'D'
    if e['sub']==0:
        x=[48,96][e['oa',2]]+4; t=e['tm1']
        if 56<t<112+R: x+=-26 if x<80 else 26            # fuera del rayo
    else: x=76
    k='' if abs(x-hx)<3 else 'R' if x>hx else 'L'
    return k+('F' if abs(x-hx)<7 and (e['ot']==5 or e['ot']==6) else '')
F=[f1,f2,f3,f4]
def keys(e,i): return '' if e['dying'] else F[e['phase']](e,i)
