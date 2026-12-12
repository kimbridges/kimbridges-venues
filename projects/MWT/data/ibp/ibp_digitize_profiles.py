import cv2, numpy as np, json, csv
r=cv2.imread('rect.png',0); d=r<125
PX_KM=40; K0=-11.0
X=lambda km: (km-K0)*PX_KM
species=["Vaccinium peleanum","Styphelia douglasii","Coprosma ernodeoides","Raillardia ciliolata","Deschampsia australis","Dodonaea sandwicensis",
 "Acacia koa v. hawaiiensis","Panicum tenuifolium","Styphelia tameiameiae","Sapindus saponaria","Myoporum sandwicense","Vaccinium reticulatum",
 "Dianella sandwicensis","Dicranopteris emarginata","Cibotium glaucum","Sophora chrysophylla","Metrosideros collina subsp. polymorpha v. incana"]
sites={14:0.32,13:2.72,12:5.68,11:6.95,10:8.0,9:8.6,8:8.99,7:10.96,6:12.35,5:13.74,4:17.34,3:20.92,2:22.96,1:24.56}
zones=[0.0,5.0,8.6,15.53,19.9,22.11,24.11,25.22]
vlines=[5.0,8.6,15.53,19.9,22.11,24.11,25.22,0.32]   # columns to avoid (vertical lines)
x0,x1=int(X(0.0)),int(X(25.2))
# columns that are vertical lines: high dark fraction through the species panel
colfrac=d[300:1860, :].mean(0); vcols=set(np.where(colfrac>0.55)[0])
vcols |= {c+o for c in list(vcols) for o in (-2,-1,1,2)}
top0=289.7; rh=92.67
out=[]; base_info={}
for k,sp in enumerate(species):
  top=top0+k*rh; bot=top+rh
  ys=np.arange(int(top+40),int(bot-2))
  cols=[c for c in range(x0,x1) if c not in vcols]
  rowfrac=[d[y,cols].mean() for y in ys]
  b=int(ys[int(np.argmax(rowfrac))]); base_info[sp]=(b,round(max(rowfrac),3))
  for c in range(x0,x1,4):
    cc=c
    if cc in vcols:
      cand=[c+o for o in range(-6,7) if (c+o) not in vcols]
      if not cand: continue
      cc=min(cand,key=lambda z:abs(z-c))
    # presence on baseline (b-1..b+1)
    on=d[b-1:b+2,cc].any()
    # scan upward for polygon
    y=b-3; last=None; gap=0
    while y>top-70:
      if d[y,cc]:
        last=y; gap=0
      else:
        gap+=1
        if gap>18: break
      y-=1
    h=0.0 if last is None else (b-last)/rh
    out.append(dict(species=sp,km=round(c/PX_KM+K0,3),height=round(h,4),baseline=int(on)))
with open('ibp_profiles_raw.csv','w',newline='') as f:
  w=csv.DictWriter(f,fieldnames=out[0].keys()); w.writeheader(); w.writerows(out)
print(json.dumps(base_info,indent=0))
