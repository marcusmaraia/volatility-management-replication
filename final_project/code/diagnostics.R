# Additional econometric diagnostics: signal persistence, full spanning estimates,
# and sample mean-variance preference thresholds. All calculations use base R.
options(stringsAsFactors=FALSE)
d <- read.csv("baseline/data/processed/factors_processed.csv")
factors <- c("MKT","SMB","HML")
# Sandwich for OLS. L=0 is White HC0; L>0 uses Bartlett weights and a
# finite-sample n/(n-k) correction, reported with asymptotic normal reference.
sandwich <- function(fit,L=0L) {
  X <- model.matrix(fit); u <- residuals(fit); n <- nrow(X); k <- ncol(X)
  S <- X*u; meat <- crossprod(S)
  if(L>0) for(j in seq_len(L)) {
    G <- crossprod(S[(j+1):n,,drop=FALSE],S[1:(n-j),,drop=FALSE])
    meat <- meat + (1-j/(L+1))*(G+t(G))
  }
  B <- solve(crossprod(X))
  B %*% meat %*% B * if(L>0) n/(n-k) else 1
}
pval <- function(z) 2*pnorm(-abs(z))
# Historical full-sample normalization matches the original replication.
hist <- subset(d,ym>=192608 & ym<=201612)
ref <- read.csv("baseline/results/tables/table3_computed.csv")
spanning <- do.call(rbind,lapply(factors,function(f){
  r <- hist[[f]]; v <- hist[[paste0("vlag_",f)]]
  c0 <- sd(r)/sd(r/v); m <- c0*r/v
  fit <- lm(m~r); b <- coef(fit); h <- sqrt(diag(sandwich(fit,0))); nw <- sqrt(diag(sandwich(fit,3)))
  old <- ref[ref$factor==f,]
  stopifnot(isTRUE(all.equal(unname(1200*b[1]),old$alpha_ann_pct,tolerance=1e-12)),
            isTRUE(all.equal(unname(b[2]),old$beta,tolerance=1e-12)),
            isTRUE(all.equal(unname(1200*h[1]),old$alpha_SE_HC0_ann_pct,tolerance=1e-12)))
  data.frame(factor=f,n=nobs(fit),alpha_ann_pct=unname(1200*b[1]),alpha_hc0_se=unname(1200*h[1]),
    alpha_hc0_z=unname(b[1]/h[1]),alpha_hc0_p=unname(pval(b[1]/h[1])),
    alpha_hc0_lo=unname(1200*(b[1]-qnorm(.975)*h[1])),alpha_hc0_hi=unname(1200*(b[1]+qnorm(.975)*h[1])),
    beta=unname(b[2]),beta_hc0_se=unname(h[2]),beta_hc0_p=unname(pval(b[2]/h[2])),
    adj_R2=summary(fit)$adj.r.squared,alpha_hac_se=unname(1200*nw[1]),alpha_hac_p=unname(pval(b[1]/nw[1])))
}))
write.csv(spanning,"results/spanning_full.csv",row.names=FALSE)
# Explore the statistical premise: compare log realized variance persistence
# and the association of lagged variance with next month's factor excess return.
# Fit separately by period; these are retrospective diagnostics, not forecasts.
samples <- list(Calibration=subset(d,ym>=196307 & ym<=201812),Evaluation=subset(d,ym>=201901 & ym<=202512))
signal <- list()
for(period in names(samples)) for(f in factors) {
  q <- samples[[period]]
  x <- log(q[[paste0("vlag_",f)]]); v <- log(q[[paste0("v_",f)]]); r <- 100*q[[f]]
  stopifnot(all(is.finite(c(x,v,r))),length(x)==if(period=="Calibration")666 else 84)
  for(outcome in c("Log variance","Return (pct)")) {
    y <- if(outcome=="Log variance")v else r
    fit <- lm(y~x); b <- coef(fit); se <- sqrt(diag(sandwich(fit,3))); z <- b[2]/se[2]
    signal[[length(signal)+1]] <- data.frame(sample=period,factor=f,outcome=outcome,n=nobs(fit),
      correlation=cor(x,y),intercept=unname(b[1]),slope=unname(b[2]),
      slope_hac_se=unname(se[2]),slope_hac_p=unname(pval(z)),
      slope_lo=unname(b[2]-qnorm(.975)*se[2]),slope_hi=unname(b[2]+qnorm(.975)*se[2]),
      intercept_hac_se=unname(se[1]),r_squared=summary(fit)$r.squared)
  }
}
signal <- do.call(rbind,signal)
write.csv(signal,"results/signal_regressions.csv",row.names=FALSE)
# CER difference (annual percent) = gap in annual mean + gamma/2 times
# benchmark minus managed annual variance. Positive variance difference
# makes the managed strategy more attractive as gamma increases.
p <- read.csv("results/performance.csv"); preference <- list()
for(f in factors) for(benchmark in c("Unmanaged","Static pre-2019 net","Static realized match")) {
  a <- p[p$factor==f & p$strategy==benchmark,]; b <- p[p$factor==f & p$strategy=="Capped net",]
  dm <- (b$mean_pct-a$mean_pct)/100; dv <- (a$vol_pct/100)^2-(b$vol_pct/100)^2
  threshold <- if(abs(dv)<1e-12) NA_real_ else -2*dm/dv
  if(abs(dv)<1e-12) classification <- if(dm<0)"Benchmark dominates" else "Managed dominates" else
    if(dv>0 && dm>=0) classification <- "Managed dominates" else
    if(dv<0 && dm<=0) classification <- "Benchmark dominates" else
    classification <- if(dv>0)"Managed preferred above threshold" else "Managed preferred below threshold"
  gap <- function(g)100*(dm+g*dv/2)
  stopifnot(isTRUE(all.equal(gap(5),b$CER_pct-a$CER_pct,tolerance=1e-12)))
  preference[[length(preference)+1]] <- data.frame(factor=f,benchmark=benchmark,
    mean_gap_pct=100*dm,annual_variance_advantage=dv,gamma_star=threshold,
    CER_gap_gamma_1=gap(1),CER_gap_gamma_5=gap(5),CER_gap_gamma_10=gap(10),
    CER_gap_gamma_15=gap(15),classification=classification)
}
preference <- do.call(rbind,preference)
write.csv(preference,"results/risk_aversion.csv",row.names=FALSE)
cat("PASS: full spanning estimates match historical replication; signal regressions and CER break-even diagnostics generated.\n")
