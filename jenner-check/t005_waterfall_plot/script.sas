/* Adapted from Sample Programs/CSP2024_Program6_WaterfallPlot.sas (graulaurak/CSP2024_Wearables)
   Original reads raw.newdata from a hardcoded OneDrive path not present in the repo and
   writes plots to a hardcoded gpath. This bundle swaps the libname read for a small mock
   dataset with the same columns (clean_id, week, new_group, weight_kg) -- the self-join
   for baseline/52-week weight, the percent-change calc, the descending sort, and the
   %pasta waterfall macro (PROC SGPLOT vbar) all run unmodified from source. */

data newdata;
  length clean_id $6;
  input clean_id $ week new_group weight_kg;
  datalines;
S001 0 0 95.4
S001 52 0 88.1
S002 0 1 82.0
S002 52 1 83.5
S003 0 0 110.2
S003 52 0 101.7
S004 0 1 76.5
S004 52 1 74.0
S005 0 0 90.0
S005 52 0 92.3
;
run;
**************************************************************************
READ IN THE DATA
**************************************************************************;
proc sql;
create table wide as
select a.clean_id, a.new_group as randomized_group, a.weight_kg as weight0, b.weight_kg as weight52
from newdata(where=(week=0)) a left join newdata(where=(week=52)) b
on a.clean_id=b.clean_id;
quit;

data wide;
set wide;
where weight0^=. and weight52^=.;
pctn=((weight52-weight0)/weight0)*100;
label pctn="Percent Weight Change (%) at 52 Weeks" randomized_group="Randomized Group";
run;

proc sort data=wide;
by descending pctn;
run;

data wide;
set wide;
position+1;
run;

**************************************************************************
CREATE MACROS
**************************************************************************;

%macro pasta(data= ,group=,  outcome=, position=, xlabel=, ylabel=, rand=, imagename=);

	ods graphics on / imagename="&imagename.";
	proc sgplot data=&data;
	vbar &position./response=&outcome. group=&group.;
	xaxis display=none;
	styleattrs datacontrastcolors=(black black) datacolors=(pink blue);
	run;

%mend pasta;

**************************************************************************
CREATE FIGURES
**************************************************************************;

%pasta(data=wide ,group=randomized_group, imagename=Waterfall_weight, outcome=pctn, position=position, xlabel=Study Week, ylabel=Average Step Count, rand=randomized_group);

ods graphics off;
