*IMPORT DATA (Brazil_acp.csv) -- creating dataset trend1;
PROC IMPORT OUT= WORK.trend1
            DATAFILE= "Brazil_acp.csv"
            DBMS=CSV REPLACE;
     GETNAMES=YES;
     DATAROW=2;
     guessingrows=400; /* prevents truncation of character variables */
RUN;

*convert the imported date string to a SAS date;
data trend1; set trend1;
    date = input(put(date,$10.), yymmdd10.);
    format date date9.;
run;

proc sort data=trend1;
    by age_group date;
run;

data trend2; set trend1;
    if ach_noj >0 then log_ach_noj=log(ach_noj);
        else log_ach_noj=log(0.5);

    J12_18_pre=J12_18;
        if date>="01Jan2010"d then J12_18_pre=.;

        index=intck("MONTH", "01Jan2004"d, date) +1;
run;

/*Create linear splines with knots at month 48, 60, 72, 84.
  Each takes a value of 0 until the knot and then 1,2,3... afterwards*/
data ds1; set trend2;
where age_group="<1" ;
    if "01Jan2010"d<=date<"01Jan2011"d then period1=0;
    else period1=1;

    if date>="01Jan2011"d then period2=0;
    else period2=1;

    /*linear spline*/
    if index>=60 then spl60=index-60;
        else spl60=0;

    if index>=48 then spl48=index-48;
        else spl48=0;

    if index>=72 then spl72=index-72;
        else spl72=0;
        if index>=84 then spl84=index-84;
        else spl84=0;

    month=month(date);
    year=year(date);
    if year>=2006 then year2006=1; else year2006=0;
    if year>=2008 then year2008=1; else year2008=0;
run;

proc print data=ds1(obs=8);
    var age_group date index J12_18 ach_noj log_ach_noj spl48 spl60 spl72 spl84;
run;

proc means data=ds1 n min max mean;
    var index spl48 spl60 spl72 spl84 J12_18;
run;
