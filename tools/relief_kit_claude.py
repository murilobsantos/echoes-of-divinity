import sys, os
sys.path.insert(0,"/home/claude/echoes-of-divinity/tools")
import numpy as np
from PIL import Image
import fix_entrada_assets as F
COOL,WARM,BRONZE,bayer,ramp=F.COOL,F.WARM,F.BRONZE,F.bayer,F.ramp

def stone_block(w, h, top=6, seed=1, warm_p=.2, chips=True, lift=0.0):
    """Bloco de pedra em corte lateral: topo iluminado + face com juntas + sombra de contato (4px)."""
    rng=np.random.default_rng(seed)
    face_h=h-top
    courses=[];y=0
    while y<face_h:
        ch=16 if face_h-y>=16 else face_h-y
        courses.append((y,y+ch)); y+=ch
    idx,warm,mortar=F.masonry(w,face_h,courses,(36,72),warm_p,rng,base_mu=3.3+lift,base_sd=.45,warm_drop=.8)
    yy=np.mgrid[0:face_h,0:w][0]
    idx=idx+np.interp(yy[:,0],[0,face_h*.5,face_h],[0.4,-0.3,-1.6])[:,None]
    xx=np.mgrid[0:face_h,0:w][1]
    idx=idx+np.clip(1-xx/10,0,1)*0.9-np.clip((xx-(w-10))/10,0,1)*1.1      # luz na quina esquerda, sombra na direita
    idx[mortar]=.7; warm[mortar]=0
    face=ramp(idx,warm)
    # topo (superficie de caminhar): faixa clara com granulacao
    tidx=np.full((top,w),5.2+lift*1.2)+rng.normal(0,.5,(top,w)); tw=np.zeros((top,w)); tw[:, :]=(rng.random((top,w))<.35)
    tidx[0]=7.0; tidx[1]+=.6; tidx[-1]=2.0                                   # fio de luz no alto, linha escura embaixo
    topc=ramp(tidx,tw)
    body=np.vstack([topc,face]); a=np.full((h,w),255.0)
    # rachadura vertical
    cx=int(rng.integers(w//4,w*3//4))
    for j in range(top+3,h-2):
        cx+=int(rng.choice([-1,0,0,1])); 
        if 0<cx<w: body[j,cx]=COOL[0]
    if chips:
        for (ox,oy,sx) in [(0,0,1),(w-1,0,-1),(0,h-1,1),(w-1,h-1,-1)]:
            for k in range(int(rng.integers(2,5))):
                for m in range(int(rng.integers(1,4))):
                    x=ox+sx*m; y=oy+(k if oy==0 else -k)
                    if 0<=x<w and 0<=y<h: a[y,x]=0
    out=np.dstack([body,a]).astype(np.uint8)
    img=Image.fromarray(out,"RGBA")
    # sombra de contato embaixo
    sh=np.zeros((4,w,4),np.uint8); 
    for r,al in enumerate([110,70,40,18]): sh[r,:,:3]=(11,13,18); sh[r,:,3]=al
    canvas=Image.new("RGBA",(w,h+4),(0,0,0,0)); canvas.alpha_composite(img,(0,0)); canvas.alpha_composite(Image.fromarray(sh,"RGBA"),(0,h))
    return canvas

def rubble(w,h,seed,n=6):
    rng=np.random.default_rng(seed); cv=Image.new("RGBA",(w,h),(0,0,0,0)); px=cv.load()
    for _ in range(n):
        sw=int(rng.integers(4,9)); sh_=int(rng.integers(3,6)); x0=int(rng.integers(0,max(1,w-sw))); y0=h-sh_-int(rng.integers(0,3))
        base=rng.normal(3.6,.6)
        for j in range(sh_):
            for i in range(sw):
                if j==0 and (i<1 or i>sw-2): continue
                v=base+(1.6 if j==0 else 0)+(0.8 if i==0 else 0)-(1.2 if j==sh_-1 else 0)-(0.9 if i==sw-1 else 0)
                c=COOL[int(np.clip(round(v),0,7))]; px[x0+i,y0+j]=tuple(int(t) for t in c)+(255,)
    return cv

def chain(links, seed=0, rw=9, rh=13, tone=0.0, frame=0, frames=4, sway=2.0):
    """Corrente: aneis de frente com furo visivel + barras de perfil so nas juncoes, contorno escuro, placa de ancoragem, elo final aberto."""
    n=links; gap=rh+3
    H=6+n*gap+rh+8; W=rw+16
    img=np.zeros((H,W,4),np.uint8); occ=np.zeros((H,W),bool)
    def put(x,y,c):
        if 0<=x<W and 0<=y<H: img[y,x]=[*[int(t) for t in c],255]; occ[y,x]=True
    ax=W//2
    for j in range(6):
        for i in range(-6,7):
            v=3+(1.5 if j==0 else 0)-(1 if j==5 else 0)+(0.8 if i<-3 else 0)-(0.8 if i>3 else 0)+tone
            put(ax+i,j,COOL[int(np.clip(round(v),0,7))])
    put(ax-4,2,COOL[1]); put(ax+4,2,COOL[1])
    for k in range(n):
        y0=6+k*gap
        sw=sway*np.sin(2*np.pi*frame/frames+k*.5)*(k/max(1,n))**1.1
        cx=ax+int(round(sw))
        yy,xx=np.mgrid[0:rh,0:rw]
        e1=((xx-(rw-1)/2)/(rw/2))**2+((yy-(rh-1)/2)/(rh/2))**2<=1
        e2=((xx-(rw-1)/2)/(rw/2-2.3))**2+((yy-(rh-1)/2)/(rh/2-2.3))**2<=1
        ring=e1&~e2
        last=(k==n-1)
        for j in range(rh):
            for i in range(rw):
                if not ring[j,i]: continue
                if last and j>rh-5 and abs(i-rw//2)<=1: continue
                v=3.3+tone+(1.5 if i<rw*.35 else 0)-(1.4 if i>rw*.62 else 0)+(0.7 if j<2 else 0)-(0.9 if j>rh-3 else 0)
                put(cx-rw//2+i,y0+j,COOL[int(np.clip(round(v),0,7))])
        if not last:
            bw=4; bh=9; by=y0+rh-3
            for j in range(bh):
                for i in range(bw):
                    v=3.5+tone+(1.3 if i==0 else 0)-(1.2 if i==bw-1 else 0)+(0.5 if j in(0,1) else 0)
                    put(cx-bw//2+i,by+j,COOL[int(np.clip(round(v),0,7))])
    # contorno escuro de 1px
    out=img.copy()
    for y in range(H):
        for x in range(W):
            if occ[y,x]: continue
            if any(0<=y+dy<H and 0<=x+dx<W and occ[y+dy,x+dx] for dx,dy in((1,0),(-1,0),(0,1),(0,-1))):
                out[y,x]=[11,13,18,255]
    return Image.fromarray(out,"RGBA")
if __name__=="__main__":
    out="/home/claude/qa/kit/"
    stone_block(163,38,seed=3).save(out+"terrace_163x38.png")
    stone_block(30,22,top=5,seed=7).save(out+"step_30x22.png")
    for f in range(4): chain(14,seed=1,frame=f).save(out+f"chain_near_{f}.png")
    print("kit ok")
