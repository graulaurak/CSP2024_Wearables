/* Adapted from Sample Programs/CSP2024_Program3_PA.sas (graulaurak/CSP2024_Wearables)
   The %pa macro classifies minute-by-minute MET data into sedentary/LPA/MPA/VPA/MVPA
   bands and rolls it up to a day-level dataset. The repo defines the macro but never
   calls it -- this bundle adds a caller plus mock minute-level MET/step data matching
   the macro's documented inputs (subject, timepoint, date, time, METs, stepcount). */

data minlevel;
  length subject $6;
  informat date mmddyy10.;
  format date mmddyy10.;
  input subject $ timepoint date :mmddyy10. time mets stepcount;
  datalines;
P001 1 01/10/2024 480 1.0 0
P001 1 01/10/2024 481 2.2 30
P001 1 01/10/2024 482 4.5 60
P001 1 01/10/2024 483 7.1 110
P001 1 01/10/2024 484 1.1 0
P001 2 02/10/2024 480 1.0 0
P001 2 02/10/2024 481 3.5 45
P002 1 01/10/2024 540 1.2 0
P002 1 01/10/2024 541 5.9 90
P002 1 01/10/2024 542 6.8 120
P002 1 01/10/2024 543 1.0 0
P003 1 01/10/2024 600 2.6 20
P003 1 01/10/2024 601 1.3 0
P003 1 01/10/2024 602 8.2 150
;
run;

%macro pa (data= , outdata= ,  subject= ,timepoint=, date= , time= , mets =);

**********************************************
PART 1: Read in the data and create variables of interest
***********************************************;

data &outdata;
set &data;
*Create flags for PA variables;
if &METs=< 1.5 then sedentary=1; else sedentary=0;
if &METs>1.5 and &METs<3 then lpa=1; else lpa=0;
if &METs>=3 and &METs<6 then mpa=1; else mpa=0;
if &METs>=6 then vpa=1; else vpa=0;
if &METs>=3 then mvpa=1; else mvpa=0;

min=1;
run;

**********************************************
PART 2: Create day-level dataset
***********************************************;

proc sql;
create table dl_&outdata as
select &subject,&timepoint, &date, sum(min) as Total_mins,
						sum(stepcount) as steps,
						sum(sedentary) as sedentary,
						sum(lpa) as lpa,
						sum(mpa) as mpa,
						sum(vpa) as vpa,
						sum(mvpa) as mvpa
from &outdata
group by &subject,&timepoint, &date;
quit;

%mend pa;

%pa(data=minlevel, outdata=pa_min, subject=subject, timepoint=timepoint, date=date, time=time, mets=mets);

proc print data=dl_pa_min noobs;
run;
