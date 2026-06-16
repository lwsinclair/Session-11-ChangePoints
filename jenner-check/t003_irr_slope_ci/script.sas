/* Averaged slope of the change-point (spline) term, with 95% confidence
   intervals, expressed as an incidence rate ratio (IRR).

   After model averaging, each candidate-knot model contributes a slope
   estimate (estimate_adj) and a standard deviation (sd_adj), weighted by its
   Akaike weight. The pooled variance combines within-model variance and the
   between-model spread of the slope estimates. The slope is from a model with
   a log link, so a one-unit change in time multiplies the rate by exp(beta),
   and the per-year change is exp(beta*12). */

/*weighted per-knot slope contributions (one row per candidate knot)*/
data parm_spl4;
    input cp estimate_adj sd_adj w_Akaike one;
    datalines;
61  -0.0205  0.0042  0.0672  1
67  -0.0223  0.0040  0.2404  1
73  -0.0231  0.0041  0.5569  1
79  -0.0218  0.0044  0.1333  1
85  -0.0240  0.0060  0.0022  1
;
run;

/*weighted average of the slope estimates across models*/
proc means data=parm_spl4 nway noprint;
    var estimate_adj;
    class one;
    weight W_akaike;
    output out=ave_parm mean=beta_spl_adj;
run;

/*the variance for each model = within-model variance (sd^2) plus the
  between-model spread (difference of each slope from the pooled average)*/
data ave_slope3;
    merge parm_spl4 ave_parm;
    by one;
    ave_var_piece = (sd_adj**2 + (beta_spl_adj-estimate_adj)**2);
run;
proc means data=ave_slope3 nway noprint;
    class one;
    var ave_var_piece estimate_adj;
    weight w_akaike;
    output out=variance mean=variance estimate_adj;
run;

/*the confidence intervals are the mean +/- 1.96*stderr*/
data ave_slope_CIs;
    merge ave_parm variance;
    by one;
    ave_slope_LCL = beta_spl_adj - 1.96*sqrt(variance);
    ave_slope_UCL = beta_spl_adj + 1.96*sqrt(variance);

    /*the slope is from a log-link model: interpret as an IRR.
      Per-year change uses exp(beta*12).*/
    IRR_per_month     = exp(beta_spl_adj);
    IRR_per_year      = exp(beta_spl_adj*12);
    IRR_per_year_LCL  = exp(ave_slope_LCL*12);
    IRR_per_year_UCL  = exp(ave_slope_UCL*12);
run;

proc print data=ave_slope_CIs;
    var beta_spl_adj IRR_per_month IRR_per_year IRR_per_year_LCL IRR_per_year_UCL;
run;
