# Publication figures from generated results, base R only.
# Colors drawn from the original Beamer presentation: forest, deep, leaf, mint, sage.
options(stringsAsFactors=FALSE)
p<-read.csv("results/paths.csv"); s<-read.csv("results/sensitivity.csv"); a<-read.csv("results/performance.csv")
factors<-c("MKT","SMB","HML")
ink<-"#233B30"; forest<-"#145B3D"; deep<-"#103C2B"; leaf<-"#1C8058"; mint<-"#E8F4EC"; sage<-"#A2BAAC"; amber<-"#BC8021"
cols<-c(sage,forest,leaf); grid<-"#E3ECE5"
dir.create("figures",showWarnings=FALSE)
begin<-function(name,width,height){
  pdf(file.path("figures",paste0(name,".pdf")),width=width,height=height,bg="white",family="Helvetica",pointsize=11,useDingbats=FALSE)
  par(col.axis=ink,col.lab=ink,col.main=deep,fg=sage,bty="n",las=1,mgp=c(2.3,.55,0),tcl=-.25)
}
end<-function()dev.off()
dt<-function(z)as.Date(paste0(z$ym,"01"),"%Y%m%d")
year_ticks<-as.Date(paste0(2019:2025,"-01-01"))
last_month<-as.Date("2025-12-01")
date_limits<-function(x) range(x)+c(-7,7)
# Include the final observation in the axis, rather than stopping at Jan 2025.
market_ticks<-c(year_ticks,last_month)
market_labels<-c(as.character(2019:2025),"Dec '25")
wealth_ticks<-c(year_ticks[c(1,3,5)],last_month)
wealth_labels<-c("'19","'21","'23","Dec '25")
# Use consistent axes across facets; the 1.0 baseline is explicit.
begin("wealth",10,3.7)
par(mfrow=c(1,3),mar=c(3.7,3.8,2.1,1.65),oma=c(2.8,0,0,0),xaxs="i")
for(i in seq_along(factors)){
 f<-factors[i]; z<-p[p$factor==f,]; x<-dt(z); y<-sapply(z[c("raw","net","static_pre")],function(r)cumprod(1+r))
 plot(x,y[,1],type="n",xlim=date_limits(x),ylim=c(.55,2.75),xaxt="n",yaxt="n",xlab="",ylab=if(i==1)"Excess-return wealth index" else "",main=f)
 abline(h=seq(.5,2.5,.5),col=grid);abline(h=1,col=sage,lty=2)
 axis.Date(1,at=wealth_ticks,labels=wealth_labels,cex.axis=.85);axis(2,at=seq(.5,2.5,.5),labels=if(i==1)TRUE else FALSE)
 for(j in 1:3)lines(x,y[,j],col=cols[j],lwd=2.25,lty=c(1,1,2)[j])
}
par(xpd=NA); mtext("Year",side=1,line=.5,outer=TRUE,col=ink)
# Figure-level legend drawn using normalized coordinates.
par(fig=c(0,1,0,1),new=TRUE,mar=rep(0,4));plot.new()
legend("bottom",inset=.025,legend=c("Unmanaged","Managed net","Static pre-2019"),col=cols,lty=c(1,1,2),lwd=2.5,bty="n",horiz=TRUE,text.col=ink,cex=.92,x.intersp=.8)
end()
# Market return and exposure after lagged variance shifts.
begin("market_exposure",8.5,5.15)
par(mfrow=c(2,1),mar=c(2.5,4.5,1.2,1.9),oma=c(.7,0,0,0),xaxs="i")
z<-p[p$factor=="MKT",];x<-dt(z)
plot(x,z$weight,type="n",xlim=date_limits(x),xaxt="n",ylim=c(0,2.15),ylab="Market exposure (times)",xlab="")
abline(h=c(0,.5,1,1.5,2),col=grid);abline(h=1,col=sage,lty=2);lines(x,z$weight,col=forest,lwd=2.35)
axis.Date(1,at=market_ticks,labels=market_labels,cex.axis=.9);text(x[16],1.8,"Cap = 2",col=forest,cex=.9)
plot(x,100*z$raw,type="n",xlim=date_limits(x),xaxt="n",ylim=c(-15,17),ylab="Monthly excess return (%)",xlab="")
abline(h=seq(-15,15,5),col=grid);abline(h=0,col=sage)
segments(x,0,x,100*z$raw,col=ifelse(z$raw>=0,sage,amber),lwd=4)
lines(x,100*z$capped_gross,col=forest,lwd=1.8)
axis.Date(1,at=market_ticks,labels=market_labels,cex.axis=.9)
legend("topright",c("Unmanaged (bars)","Managed gross (line)"),col=c(sage,forest),lty=1,lwd=c(4,2),cex=.88,bty="n",horiz=TRUE,text.col=ink)
end()
# Cost sensitivity. Cap variants distinguished by color, line style and point shape.
begin("sensitivity",10,3.7)
par(mfrow=c(1,3),mar=c(3.8,3.7,2.1,.8),oma=c(3.8,0,0,0))
pal<-c(sage,forest,leaf); lty<-c(2,1,3); pch<-c(16,17,15)
for(i in seq_along(factors)){
 f<-factors[i];z<-s[s$factor==f & s$power==1,];un<-a$sharpe[a$factor==f & a$strategy=="Unmanaged"]
 plot(c(0,50),c(-1,1),type="n",xlab="",ylab=if(i==1)"Annualized Sharpe" else "",main=f,yaxt="n",xaxt="n")
 axis(1,at=c(0,10,25,50));axis(2,at=seq(-1,1,.5),labels=i==1)
 abline(h=seq(-1,1,.5),col=grid);abline(h=un,col=ink,lty=4,lwd=1.4)
 for(j in 1:3){q<-z[z$cap==j,];lines(q$bps,q$sharpe,col=pal[j],lty=lty[j],lwd=2);points(q$bps,q$sharpe,col=pal[j],pch=pch[j],cex=.95)}
}
mtext("Cost (basis points)",side=1,line=.5,outer=TRUE,col=ink)
par(fig=c(0,1,0,1),new=TRUE,mar=rep(0,4));plot.new()
legend("bottom",inset=.005,legend=c("Cap 1","Cap 2","Cap 3","Unmanaged"),col=c(pal,ink),lty=c(lty,4),lwd=2,pch=c(pch,NA),horiz=TRUE,bty="n",text.col=ink,cex=.92)
end()
# Matched-risk diagnostic: one common return axis, equal volatility within each row.
begin("matched_risk",9.6,4)
par(mar=c(4.2,9.2,1.1,1.3),oma=c(3.5,0,0,0),xaxs="i",yaxs="i")
managed<-a[match(paste(factors,"Capped net"),paste(a$factor,a$strategy)),]
static<-a[match(paste(factors,"Static realized match"),paste(a$factor,a$strategy)),]
stopifnot(max(abs(managed$vol_pct-static$vol_pct))<1e-8)
yy<-3:1
ticks<-seq(-4,10,2)
plot(NA_real_,NA_real_,type="n",xlim=range(ticks),ylim=c(.5,3.5),
     xaxt="n",yaxt="n",xlab="",ylab="")
abline(v=ticks,col=grid); abline(v=0,col=sage,lty=2,lwd=1.2)
axis(1,at=ticks)
axis(2,at=yy,labels=sprintf("%s  (%.2f%% vol.)",factors,managed$vol_pct),
     tick=FALSE,las=1,cex.axis=.95)
segments(managed$mean_pct,yy,static$mean_pct,yy,col=sage,lwd=3)
points(managed$mean_pct,yy,pch=17,col=forest,cex=1.65)
points(static$mean_pct,yy,pch=15,col=leaf,cex=1.65)
text(managed$mean_pct,yy+.18,sprintf("%.2f",managed$mean_pct),col=forest,cex=.90)
text(static$mean_pct,yy+.18,sprintf("%.2f",static$mean_pct),col=deep,cex=.90)
mtext("Annualized mean excess return (%)",side=1,line=2.1,col=ink)
par(oma=rep(0,4),fig=c(0,1,0,1),new=TRUE,mar=rep(0,4));plot.new()
legend("bottom",inset=.012,legend=c("Managed net","Static realized match (ex post)"),
       col=c(forest,leaf),pch=c(17,15),pt.cex=1.35,horiz=TRUE,bty="n",
       text.col=ink,cex=.95,x.intersp=.8)
end()
cat("PASS: four vector PDF figures generated using base R and the original green slide palette.\n")
