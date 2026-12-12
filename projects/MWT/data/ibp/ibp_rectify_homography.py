import cv2, numpy as np
a=cv2.imread('fig76.jpg',0)
def line(p,q): p=np.array([*p,1.]); q=np.array([*q,1.]); return np.cross(p,q)
def inter(l1,l2): r=np.cross(l1,l2); return r[:2]/r[2]
# vertical lines (image) for 5.0 km and 24.15 km, from Hough segments
V5=line((968,415),(987,2143)); V24=line((1639,1529),(1650,2146))
# use a longer segment for the 24 km line: (1617,377)-(1646,2007) is ~22.? check later
Htop=line((821,145),(1744,165)); Hbot=line((801,1803),(1697,1799))
src=np.float32([inter(V5,Htop),inter(V24,Htop),inter(V5,Hbot),inter(V24,Hbot)])
print(src)
km5,km24=5.0,24.15
dst=np.float32([[km5,0],[km24,0],[km5,1],[km24,1]])
H=cv2.getPerspectiveTransform(src,dst)
def to_fig(x,y):
  p=H@np.array([x,y,1.]); return p[:2]/p[2]
np.save('H.npy',H)
# checks: other vertical segments -> km at both ends
for seg in [(1331,641,1353,2114),(1474,274,1499,1929),(1549,338,1578,2022),(1617,377,1646,2007),(1676,283,1703,1818),(790,262,797,877),(1093,603,1102,1330),(1103,1243,1113,2194)]:
  k1=to_fig(seg[0],seg[1]); k2=to_fig(seg[2],seg[3]); print(seg, np.round(k1,3), np.round(k2,3))
for seg in [(847,1492,1584,1492),(803,1595,1692,1595),(804,1699,1737,1697),(1058,878,1679,885),(844,1183,1683,1188),(1032,674,1677,682)]:
  k1=to_fig(seg[0],seg[1]); k2=to_fig(seg[2],seg[3]); print('H',seg, np.round(k1,4), np.round(k2,4))
