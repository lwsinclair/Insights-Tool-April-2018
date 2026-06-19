/* Derived from "Create data for Insights - Children and youth/FORMATS_new.sas"
   (Analytics and Insights Team, NZ Treasury). A representative subset of the
   project's PROC FORMAT library is reproduced here verbatim, then applied to a
   small sample of education / qualification codes to confirm the value formats
   parse and map exactly as written: the tertiary qualification format ($lv8id),
   the tertiary subsector format ($subsector), and the NCEA highest-attainment
   grouping (HA_grouped). */

proc format;
	value $lv8id
		"40","41","46", "60", "96", "98"      ="Level 1-3 certificates"
		"36"-"37","43"                        ="Level 4 Certificates"
		"30"-"35"                       ="Certificates and Diploma Level 5-7"
		"20","21","25"                       ="Bachelor degrees"
		"12"-"14"                       ="Honours, postgrad dipl"
		"11"                            ="Masters degrees"
		"01","10"                       ="Doctoral degrees"
		"90", "97", "99"                ="Non formal programmes"
		Other                           ="Error";
run;

proc format;
	value $subsector
		"1","3"="Universities"
		"2"="Polytechnics"
		"4"="Wananga"
		"5","6"="Private Training Establishments";
run;

proc format;
	value HA_grouped
		42,41,40='Level 4 Qualification or above'
		39,38,37,36='NCEA level 3 Qualification'
		35='Other NQF Qualification at level 3'
		29,28,27,26='NCEA level 2 Qualification'
		25='Other NQF Qualification at level 2'
		19,18,17,16='NCEA level 1 Qualification'
		15='Other NQF Qualification at level 1';
run;

/* Apply the formats to a small sample of qualification records */
data quals;
	length qual_code $2 subsector_code $1;
	input qual_code $ subsector_code $ ncea_highest;
	qual_label    = put(qual_code, $lv8id.);
	subsector     = put(subsector_code, $subsector.);
	ncea_label    = put(ncea_highest, HA_grouped.);
datalines;
40 1 42
36 2 27
30 4 19
11 3 35
99 5 15
;
run;

proc print data=quals noobs;
	var qual_code qual_label subsector ncea_highest ncea_label;
	title "Education / qualification code labels (NZ Treasury Insights formats)";
run;

proc freq data=quals;
	tables subsector / nocum;
	title "Distribution by tertiary subsector";
run;
