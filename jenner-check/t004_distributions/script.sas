/* Adapted from Sample Programs/CSP2024_Program5_Distributions.sas (graulaurak/CSP2024_Wearables)
   Original reads raw.analysis_data from a hardcoded OneDrive path not present in the repo
   and writes plots to a hardcoded gpath. This bundle swaps the libname read for a small
   mock analysis-level dataset with the same columns (avg_steps, week) -- the %dist macro
   (PROC SGPANEL histogram, paneled by timepoint) runs unmodified from source. */

data graphs;
  length week 8;
  input week avg_steps;
  label avg_steps="Step Count" week="Week";
  datalines;
0 6200
0 5400
0 7100
0 4800
13 6900
13 6100
13 8200
13 5300
26 7500
26 6800
26 9000
26 5900
52 8100
52 7300
52 9600
52 6400
;
run;
**************************************************************************
CREATE MACROS
**************************************************************************;

%macro dist(data= ,  outcome=, timepoint=,  imagename=);

	ods graphics on / imagename="&imagename.";
	proc sgpanel data=&data;
	panelby &timepoint.;
	histogram &outcome./fillattrs=(color=purple);
	run;

%mend dist;

**************************************************************************
CREATE FIGURES
**************************************************************************;

%dist(data=graphs , imagename=Dist_steps, outcome=avg_steps, timepoint=week);

ods graphics off;
