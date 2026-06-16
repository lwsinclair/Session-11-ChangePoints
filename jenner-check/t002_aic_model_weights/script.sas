/* AIC model-averaging weights (the AIC_WEIGHTS macro logic).

   The change-point search fits one negative-binomial model per candidate knot
   (cp) and records each model's AIC. Here we take those per-knot AIC scores
   (modelfit_CP) and turn them into Akaike weights: the best (lowest-AIC) model
   gets the most weight; weights are scaled to sum to 1 across all knots. */

/*per-knot AIC scores from the change-point search (one row per candidate knot)*/
data modelfit_CP;
    input cp criterion $ 4-30 value;
    datalines;
0   AIC                       712.40
61  AIC                       684.48
67  AIC                       681.93
73  AIC                       680.25
79  AIC                       683.11
85  AIC                       691.29
;
run;

/*keep the AIC score from each model*/
data aic1; set modelfit_CP;
    where criterion="AIC";
    one=1; /*a convenient key to merge results back after collapsing*/
run;
proc sort data=aic1;
    by value;
run;

/*obtain the AIC score for the best (minimum-AIC) model*/
proc means noprint data=aic1 nway;
    var value;
    class one;
    output out=minaic min=minvari;
run;

/*Delta AIC = difference between each model's AIC and the best AIC;
  wnum is the raw relative likelihood of each model*/
data aic2;
    merge aic1 minaic;
    by one;
    delta_aic = value - minvari;
    wnum=exp((-0.5 * delta_aic));
run;

/*scale the weights so they sum to one across all candidate knots*/
proc means data=aic2 nway noprint;
    var wnum;
    class one;
    output out=wdenominator sum=wden;
run;

/*GIVES THE AIC WEIGHTS*/
data aicw;
    merge aic2 wdenominator;
    by one;
    w_Akaike= wnum/wden; /*scaled AIC weight, adds to 1 across all models*/
    keep cp value delta_aic w_akaike;
run;
proc sort data=aicw;
    by descending w_akaike;
run;

proc print data=aicw;
    var cp value delta_aic w_akaike;
run;

/*what is the total weight (probability) that the change happened at/after the
  vaccine introduction (cp>=73)?*/
proc means data=aicw sum;
    where cp>=73;
    var w_akaike;
run;
