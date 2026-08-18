/* Adapted from Sample Programs/CSP2024_Program8_SpaghettiPlots.sas (graulaurak/CSP2024_Wearables)
   Original reads raw.analysis_data from a hardcoded OneDrive path not present in the repo
   and writes plots to a hardcoded gpath. This bundle swaps the libname read for a small
   mock analysis-level dataset with the same columns (clean_id, week, avg_steps,
   randomized_group) and drops the fixed gpath -- the script's own teaching structure
   (the %pasta macro redefined four times, each call progressively adding axis values,
   labels, and a randomized-group overlay) runs unmodified from source. */

data analysis_data;
  length clean_id $6;
  input clean_id $ randomized_group week avg_steps;
  datalines;
S001 0 0  6200
S001 0 13 6500
S001 0 26 6800
S001 0 52 7000
S002 1 0  5400
S002 1 13 5900
S002 1 26 6300
S002 1 52 6600
S003 0 0  7100
S003 0 13 7300
S003 0 26 7600
S003 0 52 7800
S004 1 0  4800
S004 1 13 5100
S004 1 26 5300
S004 1 52 5500
;
run;
**************************************************************************
CREATE MACROS
**************************************************************************;
%macro pasta(data= ,person=,  outcome=, timepoint=);

	proc sort data=&data;
	by &person &timepoint;
	run;

	PROC SGPLOT DATA=&data;
	SERIES x=&timepoint y=&outcome/group=&person;
	LOESS  x=&timepoint y=&outcome/ nomarkers lineattrs=(color=black thickness=3);
	RUN;

%mend pasta;

**************************************************************************
CALL MACROS
**************************************************************************;
%pasta(data=analysis_data ,person=clean_id,  outcome=avg_steps, timepoint=week);



**************************************************************************
ADDITIONAL, STUDY-DEPENDENT MODIFICATIONS

Consideration 1: Timepoints
**************************************************************************;

%macro pasta(data= ,person=,  outcome=, timepoint=);

	proc sort data=&data;
	by &person &timepoint;
	run;

	PROC SGPLOT DATA=&data;
	SERIES x=&timepoint y=&outcome/group=&person;
	LOESS  x=&timepoint y=&outcome/ nomarkers lineattrs=(color=black thickness=3);
	XAXIS values=(0,13,26,52);
	RUN;

%mend pasta;

%pasta(data=analysis_data ,person=clean_id,  outcome=avg_steps, timepoint=week);

**************************************************************************
ADDITIONAL, STUDY-DEPENDENT MODIFICATIONS

Consideration 2: Labeled axes
**************************************************************************;

%macro pasta(data= ,person=,  outcome=, timepoint=, xlabel=, ylabel=);

	proc sort data=&data;
	by &person &timepoint;
	run;

	PROC SGPLOT DATA=&data;
	SERIES x=&timepoint y=&outcome/group=&person;
	LOESS  x=&timepoint y=&outcome/ nomarkers lineattrs=(color=black thickness=3);
	XAXIS values=(0,13,26,52) label="&xlabel";
	YAXIS label="&ylabel";
	RUN;

%mend pasta;

%pasta(data=analysis_data ,person=clean_id,  outcome=avg_steps, timepoint=week, xlabel=Study Week, ylabel=Average Step Count);


**************************************************************************
ADDITIONAL, STUDY-DEPENDENT MODIFICATIONS

Consideration 3: Randomized groups
**************************************************************************;

%macro pasta(data= ,person=,  outcome=, timepoint=, xlabel=, ylabel=, rand=, imagename=);

	proc sort data=&data;
	by &person &timepoint;
	run;
	ods graphics on / imagename="&imagename.";
	PROC SGPLOT DATA=&data;
	SERIES x=&timepoint y=&outcome/group=&person transparency=.7;
	LOESS  x=&timepoint y=&outcome/ nomarkers lineattrs=(thickness=3) group=&rand;
	XAXIS values=(0,13,26,52) label="&xlabel";
	YAXIS label="&ylabel";
	RUN;

%mend pasta;


%pasta(data=analysis_data ,person=clean_id, imagename=Spaghetti_steps, outcome=avg_steps, timepoint=week, xlabel=Study Week, ylabel=Average Step Count, rand=randomized_group);
