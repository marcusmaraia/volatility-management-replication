# Generate all LaTeX tables from computed CSVs (base R).
options(stringsAsFactors=FALSE)
dir.create("paper/tables",showWarnings=FALSE)
readbase<-function(n)read.csv(file.path("baseline/results",n))
readout<-function(n)read.csv(file.path("results",paste0(n,".csv")))
factors<-c("MKT","SMB","HML")
fmt<-function(x,d=3)sprintf(paste0("%.",d,"f"),x)
tab<-function(name,headers,rows,align=paste0("l",paste(rep("r",length(headers)-1),collapse=""))) {
  lines<-c(paste0("\\begin{tabular}{",align,"}"),"\\toprule",
    paste0(paste(headers,collapse=" & ")," \\\\"),"\\midrule",
    vapply(rows,function(row)paste0(paste(row,collapse=" & ")," \\\\"),character(1)),
    "\\bottomrule","\\end{tabular}")
  writeLines(lines,file.path("paper/tables",paste0(name,".tex")))
}
a<-readbase("tables/table1_comparison.csv"); b<-readbase("tables/table3_comparison.csv"); c<-readbase("tables/table5_comparison.csv")
h<-readbase("inference/historical_tests.csv"); alpha<-readbase("inference/table3_HC0_alpha_tests.csv")
pv<-function(fac,an,met)h$p_two_sided[h$factor==fac & h$analysis==an & h$metric==met]
rows<-lapply(factors,function(fac){
  x<-a[a$factor==fac,]; y<-b[b$factor==fac,]
  c(fac,fmt(x$original_SR_computed),fmt(x$managed_SR_computed),fmt(x$managed_SR_published,2),
    fmt(pv(fac,"Table 1","Sharpe")),fmt(y$alpha_ann_pct_computed),fmt(y$alpha_ann_pct_published,2),
    fmt(alpha$p_two_sided[alpha$factor==fac],4))
})
tab("historical",c("Factor","Raw SR","Managed SR","Pub. managed SR","$p$ (SR)","$\\alpha$ (\\%)","Pub. $\\alpha$","$p$ ($\\alpha$)"),rows)
rows<-lapply(factors,function(fac){
 z<-c[c$factor==fac,]
 c(fac,fmt(z$original_SR_computed),fmt(z$combo_SR_computed),fmt(z$original_SR_published,2),
 fmt(z$combo_SR_published,2),fmt(pv(fac,"Table 5","Sharpe")),fmt(z$delta_CER_pct_computed),
 fmt(pv(fac,"Table 5","CER annual pct")))
})
tab("realtime",c("Factor","Raw SR","Combo SR","Pub. raw","Pub. combo","$p$ (SR)","$\\Delta$ CER","$p$ (CER)"),rows)
p<-readout("performance"); rows<-list()
for(fac in factors)for(label in c("Unmanaged","Uncapped gross","Capped gross","Capped net","Static pre-2019 net","Static realized match")){
 x<-p[p$factor==fac & p$strategy==label,]
 rows[[length(rows)+1]]<-c(if(label=="Unmanaged")fac else "",label,fmt(x$mean_pct,2),fmt(x$vol_pct,2),
  fmt(x$sharpe),fmt(x$CER_pct,2),fmt(x$drawdown_pct,2))
}
tab("performance",c("Factor","Strategy","Mean (\\%)","Vol. (\\%)","SR","CER (\\%)","MDD (\\%)"),rows,"llrrrrr")
d<-readout("calibration")
tab("calibration",c("Factor","$c$","$\\bar w$","Cap hits","Turnover","Cost (\\%)","Static $q$","Oracle $q^*$"),
 lapply(seq_len(nrow(d)),function(i){x<-d[i,];c(x$factor,fmt(x$c,6),fmt(x$average_weight),x$cap_months,fmt(x$turnover),fmt(x$annual_cost_pct),fmt(x$fixed_static),fmt(x$realized_matched))}))
d<-readout("decomposition")
tab("decomp",c("Factor","Exposure","Timing","Cost","Total"),lapply(seq_len(nrow(d)),function(i)c(d$factor[i],fmt(unlist(d[i,2:5]),2))))
d<-readout("regimes")
tab("regimes",c("Factor","High, $r>0$","High, $r\\leq0$","Other, $r>0$","Other, $r\\leq0$"),lapply(factors,function(fac)c(fac,fmt(d$gross_gap_ann_pct[d$factor==fac],2))))
d<-readout("inference")
rows<-lapply(factors,function(fac){
 q<-d[d$factor==fac & d$benchmark=="Unmanaged",]; x<-q[q$block==12,]
 c(fac,fmt(x$delta_SR),paste(fmt(x$lo),fmt(x$hi),sep=", "),fmt(q$p[q$block==3],4),fmt(q$p[q$block==6],4),fmt(x$p,4),fmt(x$holm_p,4),fmt(x$HAC_p))
})
tab("inference",c("Factor","$\\Delta$ SR","95\\% CI (12)","$p_3$","$p_6$","$p_{12}$","Holm","HAC $p$"),rows)
s<-readout("sensitivity");rows<-list()
for(fac in factors)for(power in c(.5,1)){
 q<-s[s$factor==fac & s$power==power,];v<-q[q$cap==2 & q$bps==10,]
 rows[[length(rows)+1]]<-c(fac,fmt(power,1),fmt(v$sharpe),fmt(min(q$sharpe)),fmt(max(q$sharpe)),fmt(v$drawdown_pct,1))
}
tab("grid",c("Factor","Power","SR (2,10)","Min SR","Max SR","MDD (\\%)"),rows)
d<-readout("descriptive")
tab("descriptive",c("Sample","Factor","$N$","Mean","SD","Min.","Max."),
 lapply(seq_len(nrow(d)),function(i){x<-d[i,];c(if(i %in% c(1,5))x$sample else "",x$factor,x$n,fmt(x$mean_pct,2),fmt(x$sd_pct,2),fmt(x$min_pct,2),fmt(x$max_pct,2))}),"llrrrrr")
# Complete historical spanning regression estimates.
r<-readout("spanning_full")
tab("spanning_full",c("Factor","$\\hat\\alpha$ (\\%)","HC0 SE","95\\% CI","$\\hat\\beta$","HC0 SE","Adj. $R^2$","HAC $p_\\alpha$"),
 lapply(seq_len(nrow(r)),function(i){x<-r[i,];c(x$factor,fmt(x$alpha_ann_pct,3),fmt(x$alpha_hc0_se,3),
 paste0("[",fmt(x$alpha_hc0_lo,2),", ",fmt(x$alpha_hc0_hi,2),"]"),fmt(x$beta),fmt(x$beta_hc0_se),fmt(x$adj_R2),fmt(x$alpha_hac_p,4))}))
# Lagged variance regressions: six factor x period rows, both dependent variables.
r<-readout("signal_regressions")
pformat<-function(p)if(p<.001)"$<.001$" else fmt(p,3)
rr<-list()
for(period in c("Calibration","Evaluation"))for(fac in factors) {
  x<-r[r$sample==period & r$factor==fac & r$outcome=="Log variance",]
  y<-r[r$sample==period & r$factor==fac & r$outcome=="Return (pct)",]
  rr[[length(rr)+1]]<-c(if(fac=="MKT")period else "",fac,fmt(x$slope),fmt(x$slope_hac_se),
    fmt(x$correlation),pformat(x$slope_hac_p),fmt(y$slope),fmt(y$slope_hac_se),pformat(y$slope_hac_p))
}
tab("signal",c("Sample","Factor","$\\hat\\phi$","SE","Corr.","$p_\\phi$","$\\hat\\delta$","SE","$p_\\delta$"),rr,"llrrrrrrr")
# Risk-aversion break-even against the two deployable comparisons.
r<-readout("risk_aversion");rr<-list()
for(fac in factors)for(bench in c("Unmanaged","Static pre-2019 net")) {
  x<-r[r$factor==fac & r$benchmark==bench,]
  threshold<-if(x$classification=="Managed dominates")"Dominates" else fmt(x$gamma_star,2)
  rr[[length(rr)+1]]<-c(if(bench=="Unmanaged")fac else "",if(bench=="Unmanaged")"Unit" else "Fixed static",
    threshold,fmt(x$CER_gap_gamma_1,2),fmt(x$CER_gap_gamma_5,2),fmt(x$CER_gap_gamma_10,2),fmt(x$CER_gap_gamma_15,2))
}
tab("risk_aversion",c("Factor","Benchmark","$\\gamma^*$","$\\gamma=1$","$\\gamma=5$","$\\gamma=10$","$\\gamma=15$"),rr,"llrrrrr")
