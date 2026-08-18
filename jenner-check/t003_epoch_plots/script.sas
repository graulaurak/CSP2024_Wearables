/* Adapted from Sample Programs/CSP2024_Program4_EpochPlots.sas (graulaurak/CSP2024_Wearables)
   Original reads raw.sample_min_by_min from a hardcoded OneDrive path
   (C:\Users\graul\OneDrive - The University of Colorado Denver\...\Data for Course) that
   isn't in the repo, and writes plot images to a hardcoded gpath. This bundle swaps the
   libname read for a small mock minute-by-minute dataset with the same columns
   (dtdate, mets, stepcount) and drops the local gpath (ODS GRAPHICS still renders, just
   without writing PNGs to a fixed disk path) -- the datepart/timepart derivation and both
   the per-date SGPLOT series and the paneled %minfig macro run unmodified from source.

READ IN THE RAW DATA
**************************************************************************/
data raw_sample;
  informat dtdate datetime20.;
  format dtdate datetime20.;
  input dtdate :datetime20. mets stepcount;
  datalines;
10JUL2019:08:00:00 1.0 0
10JUL2019:08:01:00 2.5 40
10JUL2019:08:02:00 6.3 110
10JUL2019:09:00:00 1.2 0
10JUL2019:09:01:00 4.1 70
11JUL2019:08:00:00 1.1 0
11JUL2019:08:01:00 3.3 55
11JUL2019:08:02:00 7.0 120
12JUL2019:08:00:00 1.0 0
12JUL2019:08:01:00 2.9 45
;
run;

data test;
set raw_sample;
METm=mets/60;
date=datepart(dtdate);
time=timepart(dtdate);
format date mmddyy10. time time9.;
if date<"13JUL19"d;
run;

**************************************************************************
OPTION 1: SEPARATE GRAPH PER DATE
**************************************************************************;
proc sort data=test;
by date;
run;

proc sgplot data=test;
by date;
series x=time y=stepcount;
run;


**************************************************************************
OPTION 2: PANELED GRAPH
**************************************************************************;

%macro minfig(data=, imagename=, datevar=, timevar=, outcomevar=);

ods graphics on / imagename="&imagename.";
proc sgpanel data=&data. noautolegend;
panelby &datevar./columns=1 rows=7;
loess x=&timevar. y=&outcomevar./lineattrs=(thickness=2 color=black) nomarkers ;
run;

%mend;

%minfig(data=test, imagename=StepCount-MinbyMin, datevar=date, timevar=time , outcomevar=stepcount);
%minfig(data=test, imagename=METm-MinbyMin, datevar=date, timevar=time , outcomevar=METm);
