import cv2, numpy as np
a=cv2.imread('fig76.jpg',0); H=np.load('H.npy')
PX_KM=40; PX_V=1500; K0=-11.0; V0=-0.12
S=np.array([[PX_KM,0,-K0*PX_KM],[0,PX_V,-V0*PX_V],[0,0,1.]])
W=int((27.5-K0)*PX_KM); Hh=int((1.42-V0)*PX_V)
r=cv2.warpPerspective(a,S@H,(W,Hh),flags=cv2.INTER_CUBIC,borderValue=255)
cv2.imwrite('rect.png',r)
np.save('S.npy',S); print(r.shape)
