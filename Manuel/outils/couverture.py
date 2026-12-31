# Couverture : python3 outils/couverture.py images/cover.png
import numpy as np, matplotlib, sys
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.colors import LinearSegmentedColormap as LSC
from matplotlib.font_manager import FontProperties as FP
from scipy.stats import norm
HV=FP(fname="/usr/share/fonts/truetype/lato/Lato-Heavy.ttf")
LT=FP(fname="/usr/share/fonts/truetype/lato/Lato-Light.ttf")
GI=FP(fname="/usr/share/fonts/truetype/ebgaramond/EBGaramond12-Italic.ttf")
LR=FP(fname="/usr/share/fonts/opentype/linux-libertine/LinLibertine_R.otf")
out=sys.argv[1]
fig=plt.figure(figsize=(8.5,11),dpi=300)
ax0=fig.add_axes([0,0,1,1]); ax0.set_axis_off()
yy=np.linspace(0,1,600)[:,None]*np.ones((1,10))
ax0.imshow(yy,cmap=LSC.from_list("bg",["#06222e","#0b3a4c","#145066"]),aspect="auto",extent=[0,1,0,1],origin="lower")
X,Y=np.meshgrid(np.linspace(0,1,400),np.linspace(0,1,500))
g=np.exp(-((X-.5)**2/0.08+(Y-.48)**2/0.05))
ax0.imshow(g,cmap=LSC.from_list("gl",[(0.6,0.9,1,0),(0.6,0.9,1,0.14)]),extent=[0,1,0,1],origin="lower",aspect="auto")
ax0.set_xlim(0,1); ax0.set_ylim(0,1)
rng=np.random.default_rng(2026)
ax=fig.add_axes([0.10,0.28,0.80,0.42]); ax.set_axis_off()
n=600; x=rng.uniform(1,10,n); y=48+2.4*x+(1+1.15*x)*rng.normal(size=n)
ax.scatter(x,y,s=8,c="#bfe3ef",alpha=0.55,lw=0)
cols=["#f4a582","#f7c873","#fdf3d0","#9ee6c9","#7fc8f8","#b9a7f5","#f5a3c7"]
xs=np.linspace(1,10,100)
for t,c in zip([.05,.1,.25,.5,.75,.9,.95],cols):
    ax.plot(xs,48+2.4*xs+(1+1.15*xs)*norm.ppf(t),color=c,lw=2.3 if t==.5 else 1.7,alpha=0.95)
ax.set_xlim(0.5,10.5); ax.set_ylim(20,105)
fig.text(.5,.885,"Régression quantile",ha="center",va="center",color="white",fontsize=54,fontproperties=HV)
fig.text(.5,.825,"au-delà de la moyenne",ha="center",va="center",color="#f7c873",fontsize=32,fontproperties=GI)
ax0.plot([.33,.67],[.792,.792],color="#f7c873",lw=.9,alpha=.8)
fig.text(.5,.765,"Lire le centre, la dispersion et les queues d'une distribution conditionnelle",ha="center",va="center",color="#d8eef5",fontsize=13.5,fontproperties=LT)
fig.text(.5,.742,"un manuel appuyé par une application",ha="center",va="center",color="#d8eef5",fontsize=13,fontproperties=LT)
fig.text(.5,.215,"QUANTILE CONDITIONNEL  ·  PERTE QUANTILE  ·  PROCESSUS QUANTILE  ·  PSEUDO-R¹",ha="center",va="center",color="#a9d8e6",fontsize=10.5,fontproperties=LT)
fig.text(.5,.098,"Daniel Coulombe",ha="center",va="center",color="white",fontsize=26,fontproperties=LR)
ax0.plot([.43,.57],[.073,.073],color="#f7c873",lw=.8,alpha=.8)
fig.text(.5,.052,"2026",ha="center",va="center",color="#d8eef5",fontsize=14,fontproperties=LT)
fig.savefig(out,dpi=300)
