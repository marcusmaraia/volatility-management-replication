# Fixed-calibration strategy and exploratory diagnostics (base R only).
# Run from final_project root: Rscript code/extension.R
options(stringsAsFactors=FALSE, scipen=8)
dir.create("results", showWarnings=FALSE)
dir.create("figures", showWarnings=FALSE)
d <- read.csv("baseline/data/processed/factors_processed.csv")
train <- subset(d, ym >= 196307 & ym <= 201812)
test <- subset(d, ym >= 201901 & ym <= 202512)
stopifnot(nrow(train)==666, nrow(test)==84,
          all(test$ym == as.vector(outer(1:12, 2019:2025, function(m,y) y*100+m))))
factors <- c("MKT","SMB","HML")
sr <- function(x) sqrt(12)*mean(x)/sd(x)
cer <- function(x) 1200*(mean(x)-2.5*var(x))
metrics <- function(x) {
  wealth <- c(1,cumprod(1+x))
  c(mean_pct=1200*mean(x),vol_pct=100*sqrt(12)*sd(x),sharpe=sr(x),
    CER_pct=cer(x),drawdown_pct=100*min(wealth/cummax(wealth)-1))
}
weights <- function(f,p,cap,frame) {
  v <- train[[paste0("vlag_",f)]]; r <- train[[f]]
  c0 <- sd(r)/sd(r/v^p)
  list(c=c0,w=pmin(cap,c0/frame[[paste0("vlag_",f)]]^p))
}
net <- function(w,r,bps) {
  turnover <- abs(diff(c(0,w)))
  list(y=w*r-turnover*bps/10000,t=turnover)
}
# Resample the paired paths, not their constituent daily data or estimated rules.
# Matrix rows are bootstrap draws; circular block indexes preserve contemporaneous pairing.
boot <- function(x,y,L,seed,B=5000L) {
  RNGkind("Mersenne-Twister","Inversion","Rejection"); set.seed(seed)
  n <- length(x); nb <- ceiling(n/L)
  idx <- t(vapply(seq_len(B), function(i) {
    starts <- sample.int(n,nb,replace=TRUE)
    as.vector(outer(0:(L-1L),starts-1L,"+"))[seq_len(n)] %% n + 1L
  },numeric(n)))
  a <- matrix(x[idx],nrow=B); b <- matrix(y[idx],nrow=B)
  moments <- function(z) {
    m <- rowMeans(z); v <- rowSums((z-m)^2)/(n-1)
    list(sr=sqrt(12)*m/sqrt(v),cer=1200*(m-2.5*v))
  }
  ma<-moments(a); mb<-moments(b)
  z<-mb$sr-ma$sr; zz<-mb$cer-ma$cer
  obs<-sr(y)-sr(x); oc<-cer(y)-cer(x)
  ci<-quantile(z,c(.025,.975),names=FALSE); cc<-quantile(zz,c(.025,.975),names=FALSE)
  pval<-function(z,obs)(1+sum(abs(z-obs)>=abs(obs)))/(B+1)
  c(delta_SR=obs,lo=ci[1],hi=ci[2],p=pval(z,obs),
    delta_CER=oc,CER_lo=cc[1],CER_hi=cc[2],CER_p=pval(zz,oc))
}
# Constant-only HAC with Bartlett lag 3, n/(n-1) covariance correction,
# normal asymptotic reference. Units are annual percentage points.
hac_mean <- function(x,L=3L) {
  n<-length(x); mu<-mean(x); u<-x-mu
  meat<-sum(u^2)
  for(j in seq_len(L)) meat<-meat+2*(1-j/(L+1))*sum(u[(j+1):n]*u[1:(n-j)])
  se<-sqrt(meat/n^2*n/(n-1))
  c(mean_gap_pct=1200*mu,HAC_p=2*pnorm(-abs(mu/se)),
    HAC_lo=1200*(mu-qnorm(.975)*se),HAC_hi=1200*(mu+qnorm(.975)*se))
}
main<-paths<-sensitivity<-inference<-regimes<-decomposition<-calibration<-list()
base<-read.csv("baseline/results/paths/extension_paths.csv")
for(k in seq_along(factors)) {
  f<-factors[k]; r<-test[[f]]; tr<-train[[f]]; v<-test[[paste0("vlag_",f)]]
  wc<-weights(f,1,2,test); w<-wc$w; wt<-weights(f,1,2,train)$w
  ne<-net(w,r,10); y<-ne$y; t<-ne$t
  q<-sd(wt*tr)/sd(tr); qm<-sd(y)/sd(r)
  static<-net(rep(q,length(r)),r,10)$y; oracle<-qm*r
  unit<-net(rep(1,length(r)),r,10)$y; wu<-weights(f,1,Inf,test)$w
  threshold<-as.numeric(quantile(train[[paste0("vlag_",f)]],.75))
  calibration[[f]]<-data.frame(factor=f,c=wc$c,train_n=nrow(train),fixed_static=q,
    realized_matched=qm,high_variance_threshold=threshold,average_weight=mean(w),
    cap_months=sum(w==2),turnover=mean(t),annual_cost_pct=1200*mean(.001*t))
  variants<-list("Unmanaged"=r,"Uncapped gross"=wu*r,"Capped gross"=w*r,
    "Capped net"=y,"Static pre-2019 net"=static,"Static realized match"=oracle,
    "Unmanaged entry cost"=unit)
  for(nm in names(variants)) main[[length(main)+1L]]<-data.frame(factor=f,strategy=nm,
    as.list(metrics(variants[[nm]])),check.names=FALSE)
  paths[[f]]<-data.frame(ym=test$ym,factor=f,raw=r,weight=w,uncapped_weight=wu,
    turnover=t,capped_gross=w*r,net=y,static_pre=static,static_oracle=oracle,lag_variance=v)
  gap<-data.frame(factor=f,exposure_effect=1200*(mean(w)-1)*mean(r),
    timing_effect=1200*mean((w-mean(w))*(r-mean(r))),cost_effect=-1200*mean(.001*t),
    total=1200*mean(y-r))
  decomposition[[f]]<-gap
  stopifnot(isTRUE(all.equal(gap$total,sum(gap[2:4]),tolerance=1e-12)))
  high<-v>=threshold
  groups<-list("high/positive"=high & r>0,"high/nonpositive"=high & r<=0,
    "other/positive"=!high & r>0,"other/nonpositive"=!high & r<=0)
  for(nm in names(groups)) {
    mask<-groups[[nm]]
    regimes[[length(regimes)+1L]]<-data.frame(factor=f,group=nm,n=sum(mask),
      avg_weight=mean(w[mask]),avg_raw_pct=100*mean(r[mask]),
      gross_gap_ann_pct=1200*sum((w[mask]-1)*r[mask])/length(r))
  }
  for(power in c(.5,1)) for(cap in 1:3) for(bps in c(0,10,25,50)) {
    ww<-weights(f,power,cap,test)$w; z<-net(ww,r,bps)
    sensitivity[[length(sensitivity)+1L]]<-data.frame(factor=f,power=power,cap=cap,bps=bps,
      avg_weight=mean(ww),turnover=mean(z$t),as.list(metrics(z$y)),check.names=FALSE)
  }
  for(L in c(3L,6L,12L)) for(bench in c("Unmanaged","Static pre-2019 net")) {
    x<-if(bench=="Unmanaged")r else static
    b<-boot(x,y,L,5200L+100L*(k-1L)+L)
    inference[[length(inference)+1L]]<-data.frame(factor=f,benchmark=bench,block=L,
      as.list(b),as.list(hac_mean(y-x)),check.names=FALSE)
  }
  original<-base[base$factor==f,]
  stopifnot(isTRUE(all.equal(y,original$capped_net,tolerance=1e-12)),
            isTRUE(all.equal(w,original$capped_exposure,tolerance=1e-12)))
}
bind<-function(x){q<-do.call(rbind,x);rownames(q)<-NULL;q}
a<-bind(main); s<-bind(sensitivity); inf<-bind(inference); p<-bind(paths)
inf$holm_p<-ave(inf$p,inf$benchmark,inf$block,FUN=function(x)p.adjust(x,method="holm"))
stopifnot(nrow(a)==21,nrow(s)==72,nrow(inf)==18,nrow(p)==252)
outputs<-list(performance=a,paths=p,calibration=bind(calibration),sensitivity=s,
  inference=inf,regimes=bind(regimes),decomposition=bind(decomposition))
# Standalone training and evaluation descriptive statistics.
desc<-list()
for(sample in c("Calibration","Evaluation")) {
 frame<-if(sample=="Calibration")train else test
 for(f in c(factors,"RF")) desc[[length(desc)+1L]]<-data.frame(sample=sample,factor=f,
    n=nrow(frame),mean_pct=100*mean(frame[[f]]),sd_pct=100*sd(frame[[f]]),
    min_pct=100*min(frame[[f]]),max_pct=100*max(frame[[f]]))
}
outputs$descriptive<-bind(desc)
for(nm in names(outputs)) write.csv(outputs[[nm]],file.path("results",paste0(nm,".csv")),row.names=FALSE)
cat("PASS: 666 calibration / 84 evaluation months; primary returns and exposures agree with baseline R; decomposition sums.\n")
