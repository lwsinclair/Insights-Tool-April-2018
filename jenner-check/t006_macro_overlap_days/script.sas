/* Derived from the %overlap_days macro in
   "Create data for Insights - Children and youth/STAND_macro_new.sas"
   (Analytics and Insights Team, NZ Treasury). The macro definition is reproduced
   verbatim. It computes the number of overlapping days between two date spells,
   covering all four overlap arrangements (spell 2 inside spell 1; spell 2 finishes
   after spell 1; spell 1 inside spell 2; spell 1 starts after spell 2) and zero
   when the spells are disjoint. This bundle drives it with one row per case. */

%macro overlap_days(start1,end1,start2,end2,days);

if not ((&end1.<&start2.) or (&start1.>&end2.)) then do;
   if (&start1. <= &start2.) and  (&end1. >= (&end2.)) then &days.=(&end2.-&start2.)+1;
   else if (&start1. <= &start2.) and  (&end1. <= (&end2.)) then &days.=(&end1.-&start2.)+1;
   else if (&start1. >= &start2.) and  (&end1. <= (&end2.)) then &days.=(&end1.-&start1.)+1;
   else if (&start1. >= &start2.) and  (&end1. >= (&end2.)) then &days.=(&end2.-&start1.)+1;
end;
else  &days.=0;
%mend;

/* ---- caller: one row per overlap arrangement ---- */
data spell_pairs;
	length scenario $30;
	input scenario $ s1 :date9. e1 :date9. s2 :date9. e2 :date9.;
	format s1 e1 s2 e2 date9.;
	datalines;
spell2_within_spell1 01JAN2016 31DEC2016 01MAR2016 30JUN2016
spell2_finishes_after 01JAN2016 30JUN2016 01MAY2016 31AUG2016
spell1_within_spell2 01MAR2016 30JUN2016 01JAN2016 31DEC2016
spell1_starts_after 01MAY2016 31OCT2016 01JAN2016 30JUN2016
disjoint_spells 01JAN2016 31MAR2016 01OCT2016 31DEC2016
;
run;

data overlaps;
	set spell_pairs;
	overlap = 0;
	%overlap_days(s1, e1, s2, e2, overlap);
run;

proc print data=overlaps noobs;
	var scenario s1 e1 s2 e2 overlap;
	format s1 e1 s2 e2 date9.;
	title 'Overlapping days between two spells, by arrangement (overlap_days macro)';
run;
